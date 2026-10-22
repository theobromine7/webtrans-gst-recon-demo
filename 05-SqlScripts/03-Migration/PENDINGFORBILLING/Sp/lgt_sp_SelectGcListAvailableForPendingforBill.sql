if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectGcListAvailableForPendingforBill') and type = 'P')
begin
   drop procedure lgt_sp_SelectGcListAvailableForPendingforBill;
end

go

-- lgt_sp_SelectGcListAvailableForPendingforBill '2024-01-01','2025-09-02',268436333,'2568618'                           
                              
CREATE procedure [dbo].[lgt_sp_SelectGcListAvailableForPendingforBill](                                                                          
 @FromDate date,                                                                          
 @ToDate date,                                                                         
 @sLoginBranchRowId int,                                                                      
 @sCustRowId varchar(max)                                                                      
                                                                           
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
	
	
	Declare @CGS_rowID int,@SGS_rowID int,@IGS_rowID int,@UGS_rowID int, @lr_chrg_bp2app_elm int;                                 
    declare @ONBOOKING_Row_Id int,@ONDELIVERYRow_ID int, @ONPOD_Row_ID int,@BILL_CLOSED_Row_ID int,@DELIVERED_Row_ID int;
	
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
        
       
 begin        
    select                                                                         
			a.row_id as LRRowID,
			a.lr_id as LrId,                                                           
			cast(a.creation_dt as varchar(10)) as LrCreatedDate,                                                          
			(select cust_name from tbl_bus_cust where row_id = a.lr_con2bc_cust) as LrConsinor,
			(select row_id from tbl_bus_cust where row_id = a.lr_con2bc_cust) as LrConsinorRow_id,
				e.row_id as LrConsigneeRow_id, 
			e.cust_name as LrConsignee,   
			city_from.city_name as LrFromCity,
			city_to.city_name as LrToCity,

			d.branch_name as LrToBranch,j.branch_name as LrFromBranch,              
				a.lr_total_qty as LrTotalQuantity, a.lr_total_weight as LrTotalWeight,              
			c.cust_name as BillingParty,              
			(select isnull(sum(LC.amount),0)  from TBL_LR_CHARGES LC with(nolock) where             
			lr_chrg_hd2chrg_hd not in (@CGS_rowID,@SGS_rowID,@IGS_rowID,@UGS_rowID)   and                          
			LC.lr_chrg_item2lr_head =a.row_id and LC.lr_chrg_bp2app_elm=@lr_chrg_bp2app_elm) as TotalAmount,
		   
			0 as shodetails, 0 as TickCheck,        
			a.lr_billingparty2bc_cust as BillingPartyID,a.lr_ops_status2app_elm as LastLrOpsStatus2AppElm,0 as CSAmount,0 as RecievedAmount,             
			0 as CGST,0 as SGST,0 as IGST            
              

	 from tbl_lr_head a  with(nolock) 
			inner join tbl_app_list_elm b  with(nolock)  on a.lr_ops_status2app_elm = b.row_id 
			inner join tbl_bus_cust c  with(nolock) on a.lr_billingparty2bc_cust=c.row_id
			inner join tbl_branch d  with(nolock) on a.lr_to2branch = d.row_id  
			inner join tbl_bus_cust e  with(nolock) on a.lr_con2bc_cust = e.row_id 
			inner join TBL_BRANCH j  with(nolock) on a.lr_frm2branch = j.row_id 
			left join tbl_branch CB  with(nolock)    on CB.row_id = c.billing_station2branch
			--
			left join TBL_BUS_CUST busfrom on busfrom.row_id=a.lr_con2bc_cust
			left join TBL_ADDRESS addr_from on addr_from.row_id = busfrom.bc2primary_addr
    
			left join TBL_AREA area_from on area_from.row_id = addr_from.address2area
			left join TBL_CITY city_from on city_from.row_id = area_from.area_belongs2city


			left join TBL_BUS_CUST busto on busto.row_id=a.lr_cor2bc_cust
			left join TBL_ADDRESS addr_to on addr_to.row_id = busto.bc2primary_addr
			left join TBL_AREA area_to on area_to.row_id = addr_to.address2area
			left join TBL_CITY city_to on city_to.row_id = area_to.area_belongs2city
--
	  where 
		
			( (c.BillingCriteria is null or  c.BillingCriteria = @ONBOOKING_Row_Id)
			OR (c.BillingCriteria = @ONDELIVERYRow_ID AND a.lr_ops_status2app_elm = @DELIVERED_Row_ID)
			OR (c.BillingCriteria = @ONPOD_Row_ID AND a.lr_ops_status2app_elm = @DELIVERED_Row_ID AND a.is_pod_upload = 1)
			)
			and  isnull(a.lr_billing_status2app_elm,0) <> @BILL_CLOSED_Row_ID
			--and  ( (case when @ControllingBrWiseLR =1 and isnull(c.billing_station2branch,0) <> 0 then    CB.rep_branch2branch  when  @ControllingBrWiseLR =1 then j.rep_branch2branch else -1 end) = @LoginBranchControlingbranch
			--		OR (case when isnull(c.billing_station2branch,0) <> 0 then    c.billing_station2branch  else a.lr_frm2branch end) = @sLoginBranchRowId)
			and (@sCustRowId IS NULL OR @sCustRowId = ''
				OR a.lr_billingparty2bc_cust IN (SELECT CAST(ISNULL(item, 0) AS INT) FROM dbo.SplitString(@sCustRowId, ','))      
			)
			and a.creation_dt between  @FromDate and @ToDate 
       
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