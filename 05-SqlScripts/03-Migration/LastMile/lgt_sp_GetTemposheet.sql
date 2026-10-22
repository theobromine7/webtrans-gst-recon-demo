if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_GetTemposheet') and type = 'P')
begin
   drop procedure lgt_sp_GetTemposheet;
end

go

  
--lgt_sp_GetTemposheet 555043024,'536872859'          
          
CREATE  PROCEDURE [dbo].[lgt_sp_GetTemposheet]                 
( @TemposheetId int,@sLoginBranchRowId int)              
as              
begin try                            
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                        
 declare @nLoginBranchRowId int = cast(@sLoginBranchRowId as int);              
             
			   -- =============================================
    --CONTROLLING BRANCH LOGIC (same as SelectTemposheet)
    -- =============================================
	declare @IsRecValue int=1;
	select @IsRecValue = isnull(def_value,1) from tbl_app_config_var where var_name ='IS_ISREC_BYDEFAULT_SETTLEMENT';

    DECLARE @ControllingBrWiseLR INT = 0;
    SELECT @ControllingBrWiseLR = def_value
    FROM tbl_app_config_var WITH (NOLOCK)
    WHERE var_name = 'ControlingBranch_Drs_Settlement';

    DECLARE @LoginBranchControllingBranch VARCHAR(15);
    SET @LoginBranchControllingBranch = '';

    IF @ControllingBrWiseLR = 1
    BEGIN
        SELECT @LoginBranchControllingBranch = rep_branch2branch
        FROM tbl_branch WITH (NOLOCK)
        WHERE row_id = @sLoginBranchRowId;
    END
    ELSE
    BEGIN
        SET @LoginBranchControllingBranch = '1';
    END
    -- =============================================

    -- =============================================
    -- MAIN QUERY SECTION
    -- =============================================
    IF @ControllingBrWiseLR = 0
    BEGIN
			 
 select                
  CH.row_id,CH.challen_id, @IsRecValue as IsRec,  (isnull(CH.total_amount,0) +ISNULL(CH.CGST,0)+ISNULL(CH.SGST,0)+ISNULL(CH.IGST,0)) as TotalAmount,
  CONVERT(float,dbo.lgt_fn_challan_lr_pending_amount(CH.row_id,LH.row_id,NULL)) as total_pending_amount,
  ISNULL(CH.latest_settlement_no,'') as LatestSettlementNo,LH.lr_id,          
  (select elm_ref from tbl_app_list_elm  with(nolock)  where LH.lr_payment_type2app_elm = row_id) as LrPayType,
  LH.row_id as lr_head,    
  ISNULL(CH.total_amount,0) as WithoutGSTtotal_amount,ISNULL(CH.CGST,0) as CGST,ISNULL(CH.SGST,0) as SGST,ISNULL(CH.IGST,0) as IGST,
   (select sum(item_act_wt) from tbl_lr_details where lr_details2lr_head = TD.chal_for2challr_head) as LrTotalWeight

 ,LH.lr_total_qty as LrQuantity,
 (select cust_name from tbl_bus_cust where row_id = LH.lr_con2bc_cust) as Consignee,
 (select route_name from tbl_bus_cust where row_id = LH.lr_con2bc_cust) as Consignee_Route,
 (select name from tbl_app_list_elm  with(nolock)  where LH.lr_payment_type2app_elm = row_id) as LrPayType,
   (select name from tbl_app_list_elm  with(nolock)  where LH.lr_del_typ2app_elm = row_id) as LrDeliveryType
 from TBL_TEMPOSHEET_HEAD a with(nolock) 
	inner join TBL_CHALLEN_HEAD_SALES CH with(nolock)  on a.row_id=CH._f_row_id and CH._f_obj_id='269'          
	inner join TBL_CHALLEN_DETAILS_SALES TD with(nolock)   on TD.chal_for2chal_head=ch.row_id           
	inner join TBL_LR_HEAD LH with(nolock)   on LH.row_id=TD.chal_for2challr_head                        
 where a.row_id=@TemposheetId  and a.ts_from2branch =@nLoginBranchRowId order by CH.challen_id;            
           END
    ELSE
    BEGIN
        -- When Controlling Branch Logic is Enabled
        SELECT DISTINCT
            CH.row_id,
            CH.challen_id,
			@IsRecValue as IsRec,
            (ISNULL(CH.total_amount, 0) + ISNULL(CH.CGST, 0) + ISNULL(CH.SGST, 0) + ISNULL(CH.IGST, 0)) AS TotalAmount,
            LH.lr_id,
            (SELECT elm_ref FROM tbl_app_list_elm WITH (NOLOCK) WHERE LH.lr_payment_type2app_elm = row_id) AS LrPayType,
            LH.row_id AS lr_head,
            ISNULL(CH.total_amount, 0) AS WithoutGSTtotal_amount,
            ISNULL(CH.CGST, 0) AS CGST,
            ISNULL(CH.SGST, 0) AS SGST,
            ISNULL(CH.IGST, 0) AS IGST,
            (SELECT SUM(item_act_wt) FROM tbl_lr_details WHERE lr_details2lr_head = TD.chal_for2challr_head) AS LrTotalWeight,
				
            (SELECT cust_name FROM tbl_bus_cust WHERE row_id = LH.lr_con2bc_cust) AS Consignee,
            (SELECT name FROM tbl_app_list_elm WITH (NOLOCK) WHERE LH.lr_payment_type2app_elm = row_id) AS LrPayTypeName,
            (SELECT name FROM tbl_app_list_elm WITH (NOLOCK) WHERE LH.lr_del_typ2app_elm = row_id) AS LrDeliveryType
        FROM TBL_TEMPOSHEET_HEAD a WITH (NOLOCK)
            INNER JOIN TBL_CHALLEN_HEAD_SALES CH WITH (NOLOCK) ON a.row_id = CH._f_row_id AND CH._f_obj_id = '269'
            INNER JOIN TBL_CHALLEN_DETAILS_SALES TD WITH (NOLOCK) ON TD.chal_for2chal_head = CH.row_id
            INNER JOIN TBL_LR_HEAD LH WITH (NOLOCK) ON LH.row_id = TD.chal_for2challr_head
            INNER JOIN tbl_branch br WITH (NOLOCK) ON a.ts_from2branch = br.row_id
            INNER JOIN tbl_branch cbr WITH (NOLOCK) ON br.rep_branch2branch = cbr.rep_branch2branch
        WHERE a.row_id = @TemposheetId
          AND cbr.rep_branch2branch = @LoginBranchControllingBranch order by CH.challen_id;
    END    
goto Normal_Exit;                        
                        
Custom_Error_Exit:                        
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                        
                        
Normal_Exit:                        
                        
end try                            
begin catch                             
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                        
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                        
end catch;
GO



