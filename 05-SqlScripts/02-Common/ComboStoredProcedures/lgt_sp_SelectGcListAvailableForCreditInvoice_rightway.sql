    
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_SelectGcListAvailableForCreditInvoice_rightway') and type = 'P')
begin
   drop procedure lgt_sp_SelectGcListAvailableForCreditInvoice_rightway;
end

go

  
          
                  
 --   lgt_sp_SelectGcListAvailableForCreditInvoice_rightway 20,'%','','',268436064, 268507463 
        

CREATE procedure [dbo].[lgt_sp_SelectGcListAvailableForCreditInvoice_rightway](                                                            
 @nTopRows int,                                                            
 @sUserSearchText varchar(30),                                                            
 @sUmbrellaSearchText varchar(30)='',                                                            
 @sExcludeRowIds varchar(2000)='',                                                            
 @sLoginBranchRowId varchar(15),                                                        
 @sCustRowId varchar(15)                                                        
                                                             
)                                                             
as                                                            
begin try                                    
	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint, @sCustomErrMsg varchar(255) = '';                                                              
                                                            
	declare @LoginBranchControlingbranch  varchar(15)                                                       
	set @LoginBranchControlingbranch='';                                                      
     
	declare @ControllingBrWiseLR  int                                                                     
	select @ControllingBrWiseLR = cast( def_value as int) from tbl_app_config_var  with(nolock)   where var_name='ControllingBrWiseLR_inCS'                                                                    
	
	if @ControllingBrWiseLR =1                                                                    
	begin                                                                    
		select @LoginBranchControlingbranch = isnull(rep_branch2branch,0) from tbl_branch with(nolock)  where row_id = @sLoginBranchRowId                                                                    
	end  else begin set @LoginBranchControlingbranch=-1  end                                                     
     
	declare @ONBOOKING_Row_Id int,@ONDELIVERYRow_ID int, @ONPOD_Row_ID int,@BILL_CLOSED_Row_ID int,@DELIVERED_Row_ID int, @nTBB int;    
	select @ONBOOKING_Row_Id=dbo.rwf_fn_getAppListElmRowId( 'BILLINGCRITERIA','ONBOOKING')    
	select @ONDELIVERYRow_ID=dbo.rwf_fn_getAppListElmRowId( 'BILLINGCRITERIA','ONDELIVERY')    
	select @ONPOD_Row_ID=dbo.rwf_fn_getAppListElmRowId( 'BILLINGCRITERIA','ONPOD')    
	select @BILL_CLOSED_Row_ID =dbo.rwf_fn_getAppListElmRowId( 'LR_BILLING_STATUS','BILL_CLOSED')    
	select @DELIVERED_Row_ID=dbo.rwf_fn_getAppListElmRowId( 'LR_OPS_STATUS','DELIVERED')   
	select @nTBB=dbo.rwf_fn_getAppListElmRowId( 'LR_PAYMENT_TYPES','TBB')   
   

   select distinct top (@nTopRows)                                                            
	a.row_id as Code, a.lr_id as Text,                                             
   cast(a.creation_dt as varchar(10)) as LrCreatedDate,                                            
    f.cust_name + ' ('+isnull(f.note,'')+ + ')' as LrConsignor,
    e.cust_name + ' ('+isnull(e.note,'')+ + ')' as LrConsignee,
	a.grand_total as GCamount,
	a.lr_cor2bc_cust ,
	k.name as TransportMode
	, corcity.city_name as from_city
	, concity.city_name as to_city
   from tbl_lr_head a  with(nolock) 
	-- inner join tbl_app_list_elm b  with(nolock)  on a.lr_ops_status2app_elm = b.row_id 
	 inner join tbl_bus_cust c  with(nolock) on a.lr_billingparty2bc_cust=c.row_id
	 --inner join tbl_branch d  with(nolock) on a.lr_to2branch = d.row_id  
	 inner join tbl_bus_cust e  with(nolock) on a.lr_con2bc_cust = e.row_id 
	left join tbl_bus_cust f  with(nolock) on a.lr_cor2bc_cust = f.row_id 
	 inner join TBL_BRANCH j  with(nolock) on a.lr_frm2branch = j.row_id 
	 left join tbl_branch CB  with(nolock)    on CB.row_id = c.billing_station2branch
	 left join TBL_APP_LIST_ELM k on k.row_id = a.lr_transmode2app_elm
	 inner JOIN TBL_MULTI_ADDRESS coradd WITH(NOLOCK) ON coradd.address2bus_cust = f.row_id
	 inner JOIN TBL_MULTI_ADDRESS conadd WITH(NOLOCK) ON conadd.address2bus_cust = e.row_id
	 LEFT JOIN tbl_area corarea WITH(NOLOCK) ON corarea.row_id = coradd.address2area
	LEFT JOIN tbl_area conarea WITH(NOLOCK) ON conarea.row_id = conadd.address2area
	LEFT JOIN tbl_city corcity WITH(NOLOCK) ON corcity.row_id = corarea.area_belongs2city
	LEFT JOIN tbl_city concity WITH(NOLOCK) ON concity.row_id = conarea.area_belongs2city
	  where 
			--a.lr_payment_type2app_elm = @nTBB and
			( (c.billingcriteria2app_elm is null or  c.billingcriteria2app_elm = @ONBOOKING_Row_Id)
			OR (c.billingcriteria2app_elm = @ONDELIVERYRow_ID AND a.lr_ops_status2app_elm = @DELIVERED_Row_ID)
			OR (c.billingcriteria2app_elm = @ONPOD_Row_ID AND a.lr_ops_status2app_elm = @DELIVERED_Row_ID AND a.is_pod_upload = 1)
			)
		and  isnull(a.lr_billing_status2app_elm,0) <> @BILL_CLOSED_Row_ID
		and  ( (case when @ControllingBrWiseLR =1 and isnull(c.billing_station2branch,0) <> 0 then    CB.rep_branch2branch  when  @ControllingBrWiseLR =1 then j.rep_branch2branch else -1 end) = @LoginBranchControlingbranch
				OR (case when isnull(c.billing_station2branch,0) <> 0 then    c.billing_station2branch  else a.lr_frm2branch end) = @sLoginBranchRowId)
		and a.lr_id like @sUserSearchText                         
		and a.lr_billingparty2bc_cust=@sCustRowId 
	   
    
              
                          
goto Normal_Exit;                                
                                
Custom_Error_Exit:                                
 raiserror (@sCustomErrMsg, 0, 0) with nowait;                                
                                
Normal_Exit:                                
                                
end try                                    
begin catch                                     
 select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();                                
 raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;                                
end catch; 