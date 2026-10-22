

      -- tbl_branch 
            
-- lgt_sp_SelectGcListAvailableForPendingforBill '2025/01/01', '2025/02/28','268436064'  , ''                           
                              
 declare                                                                        
 @FromDate date = '2024/01/01',                                                                          
 @ToDate date='2025/02/28',                                                                         
 @sLoginBranchRowId varchar(15)='268436064',                                                                      
 @sCustRowId varchar(max)  =''                                                                    
                                                                           
                                                                        
begin try                                                  
 declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                                                                            
                                                                          
  declare @LoginBranchControlingbranch  varchar(15)                                                                     
 set @LoginBranchControlingbranch='';                                                                    
 declare @ControllingBrWiseLR  varchar(15)                                                                     
  select @ControllingBrWiseLR = def_value from tbl_app_config_var  with(nolock)   where var_name='ControllingBrWiseLR_inCS'                                                                    
  if @ControllingBrWiseLR ='1'                                                                    
  begin                                                                    
   select @LoginBranchControlingbranch = isnull(rep_branch2branch,0) from tbl_branch with(nolock)  where row_id = @sLoginBranchRowId                                                                    
   print @LoginBranchControlingbranch;                                                                    
  end                                                                    
  else                                                                    
  begin                                                                    
  set @LoginBranchControlingbranch ='1'                                                                    
  end                                                                    
  Declare @CGS_rowID int,@SGS_rowID int,@IGS_rowID int,@UGS_rowID int                                
  --set @CGS_rowID=268435624;set @SGS_rowID=268435625; set @IGS_rowID=268435626; set @UGS_rowID=268435627;                                                                
                                                           
 select top 1 @CGS_rowID=row_id from TBL_CHRG_HEAD with(nolock) where chrg_code='@CGS'                              
select top 1 @SGS_rowID=row_id  from TBL_CHRG_HEAD with(nolock) where chrg_code='@SGS'                             
select top 1 @IGS_rowID=row_id from TBL_CHRG_HEAD with(nolock) where chrg_code='@IGS'                            
select top 1 @UGS_rowID=row_id from TBL_CHRG_HEAD with(nolock) where chrg_code='@UGS'                          
               declare @lr_chrg_bp2app_elm int;                                            
select @lr_chrg_bp2app_elm=row_id from tbl_app_list_elm  with(nolock)  where elm_ref = 'BOOKING_BP'          
    
   declare @ONBOOKING_Row_Id int,@ONDELIVERYRow_ID int, @ONPOD_Row_ID int,@BILL_CLOSED_Row_ID int,@DELIVERED_Row_ID int  
 select @ONBOOKING_Row_Id=dbo.rwf_fn_getAppListElmRowId( 'BILLINGCRITERIA','ONBOOKING')  
 select @ONDELIVERYRow_ID=dbo.rwf_fn_getAppListElmRowId( 'BILLINGCRITERIA','ONDELIVERY')  
  select @ONPOD_Row_ID=dbo.rwf_fn_getAppListElmRowId( 'BILLINGCRITERIA','ONPOD')  
  select @BILL_CLOSED_Row_ID =dbo.rwf_fn_getAppListElmRowId( 'LR_BILLING_STATUS','BILL_CLOSED')  
   select @DELIVERED_Row_ID=dbo.rwf_fn_getAppListElmRowId( 'LR_OPS_STATUS','DELIVERED')  
 
 
 print '@LoginBranchControlingbranch' + @LoginBranchControlingbranch
        
 if(@LoginBranchControlingbranch='0')        
 Begin        
   select                                                                           
 a.row_id as LRRowID, a.lr_id as LrId,                                                             
   cast(a.creation_dt as varchar(10)) as LrCreatedDate,                                                            
    f.cust_name as LrConsinor,e.cust_name as LrConsignee,                
  d.branch_name as LrToBranch,j.branch_name as LrFromBranch,                
     a.lr_total_qty as LrTotalQuantity, a.lr_total_weight as LrTotalWeight,                
  cs.cust_name as BillingParty,                
  (select isnull(sum(LC.amount),0)  from TBL_LR_CHARGES LC with(nolock) where               
  lr_chrg_hd2chrg_hd not in (@CGS_rowID,@SGS_rowID,@IGS_rowID,@UGS_rowID)   and                            
   LC.lr_chrg_item2lr_head =a.row_id and LC.lr_chrg_bp2app_elm=@lr_chrg_bp2app_elm) as TotalAmount,0 as shodetails, 0 as TickCheck,          
   a.lr_billingparty2bc_cust as BillingPartyID,a.lr_ops_status2app_elm as LastLrOpsStatus2AppElm,0 as CSAmount,0 as RecievedAmount,               
   0 as CGST,0 as SGST,0 as IGST              
                 
 from tbl_lr_head a  with(nolock) , 
	 TBL_BRANCH j  with(nolock),                                    
	  tbl_app_list_elm b  with(nolock) , 
	  tbl_branch d  with(nolock) ,  
	  tbl_bus_cust f  with(nolock), 
	  tbl_bus_cust e  with(nolock)  ,
	  tbl_branch CB  with(nolock),                
	  tbl_bus_cust cs with(nolock)          
                                                         
  where a.lr_ops_status2app_elm = b.row_id                                                                            
			and   a.lr_to2branch = d.row_id                                                                       
		 and   a.lr_con2bc_cust = e.row_id                                                                           
	  and   a.lr_cor2bc_cust = f.row_id                                                             
	  and   a.lr_frm2branch = j.row_id                                             
	  and a.lr_current_br2site=CB.row_id                        
	  and a.lr_billingparty2bc_cust=cs.row_id                
	  and a.lr_billing_status2app_elm not in (@BILL_CLOSED_Row_ID)                                      
		--and   (b.elm_ref <> 'DELIVERED' or b.elm_ref <>'CANCELLED')                                           
	  and 1= case                                          
				 when f.billingcriteria2app_elm  = @ONBOOKING_Row_Id  then 1                          
				 when f.billingcriteria2app_elm =@ONDELIVERYRow_ID and a.lr_ops_status2app_elm =@DELIVERED_Row_ID then 1                                          
				 when f.billingcriteria2app_elm=@ONPOD_Row_ID and a.lr_ops_status2app_elm =@DELIVERED_Row_ID and a.is_pod_upload=1 then 1
				 when a.lr_ops_status2app_elm =@DELIVERED_Row_ID then 1
				else 0                            
			end                                          
		and   (a.lr_current_br2site in (select row_id from tbl_branch with(nolock) where rep_branch2branch=@sLoginBranchRowId) or a.lr_current_br2site = @sLoginBranchRowId)                                            
                       
     and   1 = case                                                                            
					when isnull(@sCustRowId,'') <> '' and (a.lr_billingparty2bc_cust in ((select cast( isnull(item,0) as int) as item from dbo.SplitString(@sCustRowId,',')) )  ) then 1                                                  
					when isnull(@sCustRowId,'') = '' and  ISNULL(a.lr_billingparty2bc_cust,0) > 0  then 1                                                                        
					else 0                                                                            
			  end           
                                        
  and CAST(a.entry_date as date) between  CAST(@FromDate as date) and CAST(@ToDate as date)         
 end        
 else        
 begin   
 print 'else part'
    select top 100                                                                        
 a.row_id as LRRowID, a.lr_id as LrId                                                          
  -- cast(a.creation_dt as varchar(10)) as LrCreatedDate,                                                          
  --  f.cust_name as LrConsinor,e.cust_name as LrConsignee,              
  --d.branch_name as LrToBranch,j.branch_name as LrFromBranch,              
  --   a.lr_total_qty as LrTotalQuantity, a.lr_total_weight as LrTotalWeight,              
  --cs.cust_name as BillingParty,              
  --(select isnull(sum(LC.amount),0)  from TBL_LR_CHARGES LC with(nolock) where             
  --lr_chrg_hd2chrg_hd not in (@CGS_rowID,@SGS_rowID,@IGS_rowID,@UGS_rowID)   and                          
  -- LC.lr_chrg_item2lr_head =a.row_id and LC.lr_chrg_bp2app_elm=@lr_chrg_bp2app_elm) as TotalAmount,0 as shodetails, 0 as TickCheck,        
  -- a.lr_billingparty2bc_cust as BillingPartyID,a.lr_ops_status2app_elm as LastLrOpsStatus2AppElm,0 as CSAmount,0 as RecievedAmount,             
  -- 0 as CGST,0 as SGST,0 as IGST            
  ,a.lr_billing_status2app_elm             
 from tbl_lr_head a  with(nolock) 
 inner join tbl_app_list_elm b  with(nolock)  on a.lr_ops_status2app_elm = b.row_id 
 inner join tbl_bus_cust c  with(nolock) on a.lr_billingparty2bc_cust=c.row_id
 inner join tbl_branch d  with(nolock) on a.lr_to2branch = d.row_id  
 inner join tbl_bus_cust e  with(nolock) on a.lr_con2bc_cust = e.row_id 
 inner join TBL_BRANCH j  with(nolock) on a.lr_frm2branch = j.row_id 
inner join tbl_branch CB  with(nolock)    on a.lr_current_br2site=CB.row_id 


 -- tbl_bus_cust cs with(nolock)              
                                                       
  where 1=1
	and ( (c.billingcriteria2app_elm is null or  c.billingcriteria2app_elm = @ONBOOKING_Row_Id)
		OR (c.billingcriteria2app_elm = @ONDELIVERYRow_ID AND a.lr_ops_status2app_elm = @DELIVERED_Row_ID)
		OR (c.billingcriteria2app_elm = @ONPOD_Row_ID AND a.lr_ops_status2app_elm = @DELIVERED_Row_ID AND a.is_pod_upload = 1)
		)
	and  isnull(a.lr_billing_status2app_elm,0) <> @BILL_CLOSED_Row_ID
	and   (case when isnull(c.billing_station2branch,0) <> 0 then    a.billing_station2branch  else a.lr_created_at2branch end) = @sLoginBranchRowId
	and ((@sCustRowId IS NULL OR @sCustRowId = '')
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