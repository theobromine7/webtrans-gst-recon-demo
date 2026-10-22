if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_trip_closing_adv_drs') and type = 'P')
begin
   drop procedure lgt_sp_trip_closing_adv_drs;
end

go
   
                
 CREATE proc [dbo].[lgt_sp_trip_closing_adv_drs]                                                      
( @DRSHeadID int,
@nLoginBranch int,
@nLoginAccount int,
@nLoginUser int,
@LoginDeptID int,              
@finYearID int
)                                             
                                 
as       
Begin

--select @DRSHeadID = row_id from TBL_TEMPOSHEET_HEAD where  ts_head2trip=@DRSHeadID;
select @DRSHeadID =@DRSHeadID;
	declare @notApplyadvanceposting int,@parantreference_row_id int ;
  select @notApplyadvanceposting=def_value from TBL_APP_CONFIG_VAR where var_name='Lgt_Is_StopAdvancePosting';
  set @notApplyadvanceposting=ISNULL(@notApplyadvanceposting,0); 
declare @sCustomErrMsg varchar(500);
   
declare @bIsCallNewRefinedNumScheme bit = isnull(
		(select cast(def_value as bit) from tbl_app_config_var where upper(var_name) = 'RWF_REFINED_MIGRATED_NUM_SCHEME'),0);

	Declare @VehicleVendor int ;                                    
  Declare @temposheetNo varchar(150); 
	declare @Debit_RowID int = dbo.rwf_fn_getAppListElmRowId('VOUVHER_TYPE','DEBIT');         
	declare @Credit_RowID int = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CREDIT');         
	declare @Cash_RowID int = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CASH');         

	Declare @_f_row_id  int,@_f_object_id int;                                
	set @_f_row_id=@DRSHeadID;  
	
	select top 1 @_f_object_id=tbl_id from tbl_nms with(nolock) where name ='TEMPOSHEET_HEAD'                                  
      
	declare @nBpBooking int = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','BOOKING_BP');  
	declare @BILLING_BP int = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','BILLING_BP'); 
	declare @DELIVERY_PLANNED int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DELIVERY_PLANNED');        
	declare @AGAINSTREFERENCE int = dbo.rwf_fn_getAppListElmRowId('REFERNCE_TYPE','AGAINSTREFERENCE');       
	declare @NEWREFERENCE int = dbo.rwf_fn_getAppListElmRowId('REFERNCE_TYPE','NEWREFERENCE');        
	declare @vch_status2app_elm int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');      
       
	declare @tdate as datetime            
            
	select top 1 @VehicleVendor= ISNULL(vendor2bus_Cust,0),@temposheetNo=temposheet_no,@tdate =tdate    
	from TBL_TEMPOSHEET_HEAD with(nolock) where row_id=@DRSHeadID;                                    
        
	declare @Topay_rowID int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','TO_PAY');          
	declare @PAID_rowID int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','PAID');        
                               
	Declare @CGS_rowID int,@SGS_rowID int,@IGS_rowID int,@UGS_rowID int                                    
                          
	select top 1 @CGS_rowID=row_id from TBL_CHRG_HEAD with(nolock) where chrg_code='@CGS'                            
	select top 1 @SGS_rowID=row_id  from TBL_CHRG_HEAD with(nolock) where chrg_code='@SGS'                           
	select top 1 @IGS_rowID=row_id from TBL_CHRG_HEAD with(nolock) where chrg_code='@IGS'                          
	select top 1 @UGS_rowID=row_id from TBL_CHRG_HEAD with(nolock) where chrg_code='@UGS'                     
    Declare @JWF_GST_STATE_COMPARE int,@JWF_BUS_ACC_STATE int,@JWF_APPLY_GST int                                             
	select top 1 @JWF_GST_STATE_COMPARE= isnull(def_value,0) from TBL_APP_CONFIG_VAR with(nolock) where var_name='JWF_GST_STATE_COMPARE'                                            
	select top 1 @JWF_BUS_ACC_STATE=isnull(def_value,0) from TBL_APP_CONFIG_VAR with(nolock) where var_name='JWF-BUS-ACC-STATE'                    
	select top 1 @JWF_APPLY_GST=isnull(def_value,0) from TBL_APP_CONFIG_VAR with(nolock) where  var_name ='JWF-APPLY-GST'                  
   
	declare @ChlnType as varchar(20),@chltyperowid as int        
	select @ChlnType = elm.name ,@chltyperowid = elm.row_id from tbl_app_list_elm elm , tbl_app_list e         
	where e.row_id = elm.list_elm2app_list and elm.elm_ref ='CASHINVOICE' and e.list_ref ='CHALLEN_TYPE' 
	declare @TotalPCAmount float;                                                      
	declare @chal_type2app_elm int,@chal_sale_sub_type varchar(10),@challen_id varchar(50),@siteid float,@vch_remarks varchar(150);                                                              
	set @siteid =1                                                       
	set @vch_remarks='Temposheet Number: '+cast(@temposheetNo as varchar(150))+' ; '                                                      
	set @chal_type2app_elm=268435627;set @chal_sale_sub_type='PR';  
	
	declare @bus_cust_ledger2ledgers int, @AdvPCAmount float,@VehicleRowId int,
	@vmaster_row_id int, @series_id varchar(200), @vdetails_row_id int , @reference_row_id int;                                                      
	 
	 select top 1  @bus_cust_ledger2ledgers=bus_cust_ledger2ledgers from tbl_bus_cust with(nolock) where row_id=@VehicleVendor                                                      
         
		 select top 1 @VehicleRowId= ts_vehicle2vehicle from TBL_TEMPOSHEET_HEAD where row_id=@DRSHeadID
		
		select top 1 @bus_cust_ledger2ledgers=isnull(veh2ledger,0) from
		  TBL_VEHICLE_MASTER where row_id=CAST(@VehicleRowId as int)                                            
	   	
		--select top 1  @bus_cust_ledger2ledgers=bus_cust_ledger2ledgers from tbl_bus_cust with(nolock) where row_id=@VehicleVendor                                                      

	
	declare @chal_doc_type2app_elm int = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','TEMPOSHEET');          
       
	        
       
	select @TotalPCAmount= isnull(SUM(amount),0) from TBL_TS_PURCHASE_CHARGES with(nolock)       
			where ts_purchase_chrg2ts_head=@DRSHeadID                                 
			and ts_purchase_chrg2chrg_head not in (select row_id from  tbl_chrg_head with(nolock) where chrg_code in ('@BAL','@Adv'))        
		                    
	                                    
                                         
	--Advance Amount Start      
select @AdvPCAmount= isnull(SUM(amount),0) from TBL_TS_PURCHASE_CHARGES with(nolock)      
			where ts_purchase_chrg2ts_head=@DRSHeadID                                                       
			and ts_purchase_chrg2chrg_head in (select row_id from  tbl_chrg_head with(nolock) where chrg_code in ('@Adv'))       
	
declare @vmaster2vouchertypePay int;                                                      
	select @vmaster2vouchertypePay=row_id from  TBL_VOUCHERTYPE with(nolock) where vt_name='payment'                                                      
	                                    
	delete from [TBL_REFERENCE ] where ref_vch_no2voucherdetail in
	(select row_id from TBL_VOUCHER_DETAIL where voucherdetail2vmaster in
	(select row_id from TBL_VMASTER where doc_num=@temposheetNo and _f_row_id=@DRSHeadID
	and _f_obj_id=@_f_object_id and vmaster2vouchertype=@vmaster2vouchertypePay))

	delete  from TBL_VOUCHER_DETAIL where voucherdetail2vmaster in
	(select row_id from TBL_VMASTER where doc_num=@temposheetNo and _f_row_id=@DRSHeadID
	and _f_obj_id=@_f_object_id and vmaster2vouchertype=@vmaster2vouchertypePay)

	delete from TBL_VMASTER where doc_num=@temposheetNo and _f_row_id=@DRSHeadID
	and _f_obj_id=@_f_object_id and vmaster2vouchertype=@vmaster2vouchertypePay

	  exec  lgt_sp_CreateRowID 1, 133,@vmaster_row_id output                                
                                                       
                            
	DECLARE @getSeriesIds VARCHAR(20);                                    
	EXEC lgt_sp_GetSeriesNumber  @nLoginBranch,@getSeriesIds output                                    
	set @series_id=@getSeriesIds                                  
                                          
	insert into TBL_VMASTER (row_id,vch_date,vch_remarks,create_date,doc_num,vmaster2vouchertype,vmaster2branch,vmaster2busdept,vch_createdfor2bus_acc,vch_createdby2user,vch_belongs2fin_year,vch_status2app_elm,series_id,                            
	vch_doc_type2app_elm,is_edit,_f_row_id,_f_obj_id,APIEntry)                                                              
	values (@vmaster_row_id,@tdate,@vch_remarks,GETDATE(),@temposheetNo,@vmaster2vouchertypePay,@nLoginBranch,@LoginDeptID,@nLoginAccount,@nLoginUser,@finYearID,@vch_status2app_elm,@series_id,
	@chal_doc_type2app_elm,0,@_f_row_id,@_f_object_id,0)            
   
   
   exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output                                                  
	             
	insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                                              
	values (@vdetails_row_id,@AdvPCAmount,@vmaster_row_id,@bus_cust_ledger2ledgers,@Debit_RowID,'Debit')                                     
            
	exec  lgt_sp_CreateRowID 1, 136,@reference_row_id output                                                
                                                     
	insert into [TBL_REFERENCE ](row_id,referenceid,amount,ref_vch_no2voucherdetail,
	ref_branch2branch,ref_type2app_elm,amt_type2app_elm,referencedate
	,party2Buscust, parent_ref2Reference,Total_Received_Amount,Ref_FromDocument)                                                               
	values (@reference_row_id,@temposheetNo,@AdvPCAmount,@vdetails_row_id,
	@nLoginBranch,@AGAINSTREFERENCE,@Debit_RowID,@tdate,@VehicleVendor,
	@parantreference_row_id,0,'DRS')
	                                                         
  --      Declare @totalrecvdRefamt1 as float 
	 --set @totalrecvdRefamt1 =  (select sum(isnull(amount,0))
	 -- from [TBL_REFERENCE ] with (nolock) where parent_ref2Reference = @parantreference_row_id) 

	 -- update [TBL_REFERENCE ] set Total_Received_Amount = @totalrecvdRefamt1 
	 -- where row_id= @parantreference_row_id        
                                                     
	       
             
	declare @branches2ledgers int;                          
	select top 1  @branches2ledgers=branches2ledgers from tbl_branch with (nolock) where row_id =@nLoginBranch              
		exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output      
	 
	 insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                                              
	values (@vdetails_row_id,@AdvPCAmount,@vmaster_row_id,@branches2ledgers,@Credit_RowID,'Credit')                                                         
    
	
end

                           