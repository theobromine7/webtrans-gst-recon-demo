if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectGcListAvailableForPendingforBill') and type = 'P')
begin
   drop procedure lgt_sp_SelectGcListAvailableForPendingforBill;
end

go
--select * from TBL_BRANCH where branch_name like '%ahm%'
-- lgt_sp_SelectGcListAvailableForPendingforBill '2026/4/01', '2026/07/11','268437318'  , '' ,'indent'                          
                              
CREATE procedure [dbo].[lgt_sp_SelectGcListAvailableForPendingforBill](                                                                          
 @FromDate date,                                                                          
 @ToDate date,                                                                         
 @sLoginBranchRowId varchar(15),                                                                      
 @sCustRowId varchar(max)                                                                      
   , @sSearchType varchar(20) = ''                                                                        
                                                                        
)                                                                           
as                                                                          
begin try                                                  
	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                                                                            
                                                                          
	declare @LoginBranchControlingbranch  int                                                                    
	                                                                   
	declare @ControllingBrWiseLR  int                                                                     
	select @ControllingBrWiseLR = cast( def_value as int) from tbl_app_config_var  with(nolock)   where var_name='ControllingBrWiseLR_inCS'                                                                    
	
	if @ControllingBrWiseLR =1                                                                    
	begin                                                                    
		select @LoginBranchControlingbranch = isnull(rep_branch2branch,0) from tbl_branch with(nolock)  where row_id = @sLoginBranchRowId                                                                    
	end  else begin set @LoginBranchControlingbranch=-1  end                                                                
	
	
	Declare @CGS_rowID int,@SGS_rowID int,@IGS_rowID int,@UGS_rowID int, @lr_chrg_bp2app_elm int,@TBB int;                                 
    declare @ONBOOKING_Row_Id int,@ONDELIVERYRow_ID int, @ONPOD_Row_ID int,
	@CANCELLED_Row_ID int,@BILL_CLOSED_Row_ID int,@DELIVERED_Row_ID int;
	
	select top 1 @CGS_rowID=row_id from TBL_CHRG_HEAD with(nolock) where chrg_code='@CGS'                              
	select top 1 @SGS_rowID=row_id  from TBL_CHRG_HEAD with(nolock) where chrg_code='@SGS'                             
	select top 1 @IGS_rowID=row_id from TBL_CHRG_HEAD with(nolock) where chrg_code='@IGS'                            
	select top 1 @UGS_rowID=row_id from TBL_CHRG_HEAD with(nolock) where chrg_code='@UGS'                          
	select @lr_chrg_bp2app_elm=row_id from tbl_app_list_elm  with(nolock)  where elm_ref = 'BOOKING_BP'          
	 
	select @ONBOOKING_Row_Id=dbo.rwf_fn_getAppListElmRowId( 'BILLINGCRITERIA','ONBOOKING')  
	select @ONDELIVERYRow_ID=dbo.rwf_fn_getAppListElmRowId( 'BILLINGCRITERIA','ONDELIVERY')  
	select @ONPOD_Row_ID=dbo.rwf_fn_getAppListElmRowId( 'BILLINGCRITERIA','ONPOD')  
	select @BILL_CLOSED_Row_ID =dbo.rwf_fn_getAppListElmRowId( 'LR_BILLING_STATUS','BILL_CLOSED')  
	select @DELIVERED_Row_ID=dbo.rwf_fn_getAppListElmRowId( 'LR_OPS_STATUS','DELIVERED')  
	select @TBB=dbo.rwf_fn_getAppListElmRowId( 'LR_PAYMENT_TYPES','TBB')  
       select @CANCELLED_Row_ID=dbo.rwf_fn_getAppListElmRowId( 'LR_OPS_STATUS','CANCELLED')    
 
       
 begin        
    -- Step 1: Store filtered results in a temporary table
SELECT 
    a.row_id AS LRRowID,
    a.lr_id AS LrId,
    isnull(a.indentid2Indent_Head,0) AS IndentHeadId,
    isnull(i.lr_id,'') AS IndentId,
    CAST(a.creation_dt AS VARCHAR(10)) AS LrCreatedDate,
    a.lr_con2bc_cust AS LrConsinorID,
    e.cust_name AS LrConsignee,
    d.branch_name AS LrToBranch,
    j.branch_name AS LrFromBranch,
    a.lr_total_qty AS LrTotalQuantity,
    a.lr_total_weight AS LrTotalWeight,
    c.cust_name AS BillingParty,
    a.lr_billingparty2bc_cust AS BillingPartyID,
    a.lr_ops_status2app_elm AS LastLrOpsStatus2AppElm
INTO #TempLR
FROM tbl_lr_head a WITH (NOLOCK)
left join TBL_INDENT_HEAD i WITH (NOLOCK) ON a.indentid2Indent_Head = i.row_id
INNER JOIN tbl_app_list_elm b WITH (NOLOCK) ON a.lr_ops_status2app_elm = b.row_id
INNER JOIN tbl_bus_cust c WITH (NOLOCK) ON a.lr_billingparty2bc_cust = c.row_id
INNER JOIN tbl_branch d WITH (NOLOCK) ON a.lr_to2branch = d.row_id
INNER JOIN tbl_bus_cust e WITH (NOLOCK) ON a.lr_con2bc_cust = e.row_id
INNER JOIN tbl_branch j WITH (NOLOCK) ON a.lr_frm2branch = j.row_id
LEFT JOIN tbl_branch CB WITH (NOLOCK) ON CB.row_id = c.billing_station2branch
WHERE 
    (
        (c.billingcriteria2app_elm IS NULL OR c.billingcriteria2app_elm = @ONBOOKING_Row_Id)
        OR (c.billingcriteria2app_elm = @ONDELIVERYRow_ID AND a.lr_ops_status2app_elm = @DELIVERED_Row_ID)
        OR (c.billingcriteria2app_elm = @ONPOD_Row_ID AND a.lr_ops_status2app_elm = @DELIVERED_Row_ID AND a.is_pod_upload = 1)
    )
    AND ISNULL(a.lr_billing_status2app_elm, 0) <> @BILL_CLOSED_Row_ID
    AND ISNULL(a.lr_payment_type2app_elm, 0) = @TBB
    AND (
        (@ControllingBrWiseLR = 1 AND ISNULL(c.billing_station2branch, 0) <> 0 AND CB.rep_branch2branch = @LoginBranchControlingbranch)
        OR (@ControllingBrWiseLR = 1 AND j.rep_branch2branch = @LoginBranchControlingbranch)
        OR (ISNULL(c.billing_station2branch, 0) <> 0 AND c.billing_station2branch = @sLoginBranchRowId)
        OR (a.lr_frm2branch = @sLoginBranchRowId)
    )
    AND (@sCustRowId IS NULL OR @sCustRowId = '' OR a.lr_billingparty2bc_cust IN (
        SELECT CAST(ISNULL(item, 0) AS INT) FROM dbo.SplitString(@sCustRowId, ',')
    ))
	and (isnull(@sSearchType, '') <> 'indent' or a.indentid2Indent_Head is not null)  
  
    AND a.creation_dt BETWEEN @FromDate AND @ToDate
	and isnull(a.lr_ops_status2app_elm,0) <> @CANCELLED_Row_ID;

-- Step 2: Join with TBL_LR_CHARGES
SELECT 
    t.LRRowID,
    t.LrId,
    t.IndentId,t.IndentHeadId,
    t.LrCreatedDate,
    cust1.cust_name AS LrConsinor,
    t.LrConsignee,
    t.LrToBranch,
    t.LrFromBranch,
    t.LrTotalQuantity,
    t.LrTotalWeight,
    t.BillingParty,
    ISNULL(LC.TotalAmount, 0) AS TotalAmount,
    0 AS shodetails,
    0 AS TickCheck,
    t.BillingPartyID,
    t.LastLrOpsStatus2AppElm,
    0 AS CSAmount,
    0 AS RecievedAmount,
    0 AS CGST,
    0 AS SGST,
    0 AS IGST
FROM #TempLR t
LEFT JOIN tbl_bus_cust cust1 WITH (NOLOCK) ON cust1.row_id = t.LrConsinorID
LEFT JOIN (
    SELECT 
        lr_chrg_item2lr_head AS lr_row_id,
        ISNULL(SUM(amount), 0) AS TotalAmount
    FROM TBL_LR_CHARGES WITH (NOLOCK)
    WHERE 
        lr_chrg_hd2chrg_hd NOT IN (@CGS_rowID, @SGS_rowID, @IGS_rowID, @UGS_rowID)
        AND lr_chrg_bp2app_elm = @lr_chrg_bp2app_elm
    GROUP BY lr_chrg_item2lr_head
) LC ON LC.lr_row_id = t.LRRowID;

-- Clean up
DROP TABLE #TempLR;
       
 end        
        
                             
                                      
goto Normal_Exit;                                              
                         
Custom_Error_Exit:                                              
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                                              
                                              
Normal_Exit:                                              
                                              
end try                                                  
begin catch                                                   
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                                              
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                                              
end catch; 