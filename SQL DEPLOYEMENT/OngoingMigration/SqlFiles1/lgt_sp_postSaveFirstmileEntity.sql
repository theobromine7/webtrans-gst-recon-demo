
--exec lgt_sp_postSaveFirstmileEntity 
--                @FmileHeadID = 1122334493,
--                @LoginBranchID = 268436333,
--                @LoginAccountID = 268435457,
--                @LoginUserID = '268435552',   
--                @LoginDeptID = '268435502', 
--                @isNew = '0',
--                @sLRLastStatusIDs = '', 
--                @sDeletedGcRowIds = '',
--                @sAddedGCRowIds = '',
--                @JsonData = '',
--                @finYearID= '268435465',
--                @sUpdatedGCRowIds= '',
--                @LoginGodownId= -1


--ALTER DATABASE WEBTRANS_DNXTEST
--SET COMPATIBILITY_LEVEL = 130;
--go
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_postSaveFirstmileEntity') and type = 'P')
begin
   drop procedure lgt_sp_postSaveFirstmileEntity;
end

go
   
                
 CREATE proc [dbo].[lgt_sp_postSaveFirstmileEntity]                                                      
( 
@FmileHeadID int,
@LoginBranchID int,
@LoginAccountID int,
@LoginUserID int,
@LoginDeptID int,
@isNew int,              
@sLRLastStatusIDs varchar(max),
@sDeletedGcRowIds varchar(max),
@sAddedGCRowIds varchar(max),              
@JsonData varchar(max),
@finYearID int,                  
@sUpdatedGCRowIds varchar(max),
@LoginGodownId int=null
)                                            
                                
as       
Begin           
        
declare @sCustomErrMsg varchar(500);        
-- Validate added LR if valid for delivery        
   declare @sInvalidLrId varchar(8000);         
   exec dbo.lgt_sp_validateLrForDelivery @FmileHeadID,@sAddedGCRowIds,@sInvalidLrId OUTPUT;         
   if len( @sInvalidLrId ) > 0        
 begin         
  set @sCustomErrMsg = 'LR already delivered or delivery planned LrIds:'+@sInvalidLrId        
   goto Custom_Error_Exit;         
 end        
                          
Declare @VehicleVendor int ;                                    
  Declare @temposheetNo varchar(150);   
  -------------------NEW MODE ---------------------------------
 if(@isNew = 1)                                                      
 begin                                        
		DECLARE @getTempno VARCHAR(20);                                      
                                  
		EXEC lgt_sp_GetTemposheetNumber @LoginBranchID, @getTempno output                                      
                                    
		update TBL_FIRSTMILE_HEAD set temposheet_no=@getTempno,savethrangularpage=1  where row_id=@FmileHeadID                                    
		set @temposheetNo=@getTempno;                               
 End                              
 ----------------- NEW END -------------------------------------  
 declare @postamt float
 	select @postamt=  isnull(amount,0) from TBL_FIRSTMILE_CHARGES where ts_purchase_chrg2ts_head=@FmileHeadID;
if(@postamt>0) begin
 exec Lgt_Sp_FirstMile_Posting @FmileHeadID;
 end
	declare @Debit_RowID int = dbo.rwf_fn_getAppListElmRowId('VOUVHER_TYPE','DEBIT');         
	declare @Credit_RowID int = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CREDIT');         
         
	Declare @_f_row_id  int,@_f_object_id int;                                
	set @_f_row_id=@FmileHeadID;                                
	select top 1 @_f_object_id=tbl_id from tbl_nms with(nolock) where name ='TEMPOSHEET_HEAD'                                  
      
	declare @nBpBooking int = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','BOOKING_BP');  
	declare @BILLING_BP int = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','BILLING_BP'); 
	declare @DELIVERY_PLANNED int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DELIVERY_PLANNED');        
	declare @AGAINSTREFERENCE int = dbo.rwf_fn_getAppListElmRowId('REFERNCE_TYPE','AGAINSTREFERENCE');       
	declare @NEWREFERENCE int = dbo.rwf_fn_getAppListElmRowId('REFERNCE_TYPE','NEWREFERENCE');        
	declare @vch_status2app_elm int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');      
    declare @COLLECTION_DONE_ID INT = dbo.rwf_fn_getAppListElmRowId('LR_COLLECTION_STATUS','COLLECTION_DONE');    
	   print @COLLECTION_DONE_ID;


	declare @tdate as datetime            
            
	select top 1 @VehicleVendor= ISNULL(vendor2bus_Cust,0),@temposheetNo=temposheet_no,@tdate =tdate    
	from TBL_FIRSTMILE_HEAD with(nolock) where row_id=@FmileHeadID;                                    
        
	declare @Topay_rowID int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','TO_PAY');          
	declare @PAID_rowID int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','PAID');        
                               
	Declare @CGS_rowID int,@SGS_rowID int,@IGS_rowID int,@UGS_rowID int                                    
                          
	select top 1 @CGS_rowID=row_id from TBL_CHRG_HEAD with(nolock) where chrg_code='@CGS'                            
	select top 1 @SGS_rowID=row_id  from TBL_CHRG_HEAD with(nolock) where chrg_code='@SGS'                           
	select top 1 @IGS_rowID=row_id from TBL_CHRG_HEAD with(nolock) where chrg_code='@IGS'                          
	select top 1 @UGS_rowID=row_id from TBL_CHRG_HEAD with(nolock) where chrg_code='@UGS'                     
                  
	-------------  New challen Logic Start  ------------------------------------------------                                    
                                     
	Declare @JWF_GST_STATE_COMPARE int,@JWF_BUS_ACC_STATE int,@JWF_APPLY_GST int                                             
	select top 1 @JWF_GST_STATE_COMPARE= isnull(def_value,0) from TBL_APP_CONFIG_VAR with(nolock) where var_name='JWF_GST_STATE_COMPARE'                                            
	select top 1 @JWF_BUS_ACC_STATE=isnull(def_value,0) from TBL_APP_CONFIG_VAR with(nolock) where var_name='JWF-BUS-ACC-STATE'                    
	select top 1 @JWF_APPLY_GST=isnull(def_value,0) from TBL_APP_CONFIG_VAR with(nolock) where  var_name ='JWF-APPLY-GST'                  
   
	declare @ChlnType as varchar(20),@chltyperowid as int        
	select @ChlnType = elm.name ,@chltyperowid = elm.row_id from tbl_app_list_elm elm , tbl_app_list e         
	where e.row_id = elm.list_elm2app_list and elm.elm_ref ='CASHINVOICE' and e.list_ref ='CHALLEN_TYPE' 

    ----------------------- ADDED START  ----------------------------------    
      
	if(@sAddedGCRowIds<>'')                                               
	begin  
		 --- Insert ToPay GC Booking charges to  table tbl_CHALLEN_CHARGES_SALES  ---
		declare @tLrCharges table (LrRowId int,ChargeHeadRowId int,  Amount float,BusinessProcessRowId int)
		insert into @tLrCharges exec [lgt_sp_geToPayLrBookingCharges] @sAddedGCRowIds
		--select * from @tLrCharges
		print 'check'
		--INSERT INTO tbl_CHALLEN_CHARGES_SALES
		--		SELECT NEXT VALUE FOR dbo.seq_CHALLEN_CHARGES_SALES AS row_id, 
		--		amount charges_amount, 0	reserv2	, 0 reserv3, 0	reserv4,
		--			ChargeHeadRowId chal_charges2charg_head, null chal_for2chal_head,
		--			0	reserv5, 0	reserv6, BusinessProcessRowId	chal_chrg_bp2app_elm,
		--			LrRowId chal_for2challr_head,	getdate(),	getdate(),
		--			@_f_row_id _f_row_id, @_f_object_id _f_obj_id,0 is_aux,qty,unit,rate ,[description],start_km ,end_km
		--			from @tLrCharges
				
				INSERT INTO tbl_CHALLEN_CHARGES_SALES
(
    row_id, charges_amount, reserv2, reserv3, reserv4,
    chal_charges2charg_head, chal_for2chal_head,
    reserv5, reserv6, chal_chrg_bp2app_elm,
    chal_for2challr_head, createdate, updatedate,
    _f_row_id, _f_obj_id, is_aux
)
SELECT 
    NEXT VALUE FOR dbo.seq_CHALLEN_CHARGES_SALES,
    Amount,
    0,0,0,
    ChargeHeadRowId,
    NULL,
    0,0,
    BusinessProcessRowId,
    LrRowId,
    GETDATE(), GETDATE(),
    @_f_row_id, @_f_object_id, 0
FROM @tLrCharges;

print 'error'
		------------To Pay end----------------------------------------------------------------------

			declare @tmposheet_det table(Id int primary key,ts_det2lr_head int, ts_det2ts_head int,walkin_partyname varchar(100) )                            
                          
			declare @nnnLRCounts int = 0, @nnnLRIndex int = 0                                              
			
			INSERT INTO @tmposheet_det (Id,ts_det2lr_head,ts_det2ts_head,walkin_partyname)                                              
			select ROW_NUMBER() over( order by ts_det2lr_head asc) AS Id,ts_det2lr_head,ts_det2ts_head,walkin_partyname                                      
			from TBL_FIRSTMILE_DET where ts_det2ts_head=@FmileHeadID 
							and ts_det2lr_head in (select cast( isnull(item,0) as int) as item from dbo.SplitString(@sAddedGCRowIds,','))                                              
                       
			set @nnnLRCounts=@@rowcount;  set @nnnLRIndex = 1;                                               
			               
			DECLARE @ChallenInvoice_No VARCHAR(150),@nBaseCounter int,@nserlen   int,@sPrefix varchar(10);                                    
              
			--EXEC [dbo].[lgt_sp_GetCashInvoiceNumber] @LoginBranchID,@LoginGodownId,@ChallenInvoice_No output-- ,@LoginGodownId
			
           EXEC [dbo].[lgt_sp_GetCashInvoiceNumber_ex] @LoginBranchID,@nnnLRCounts,@ChallenInvoice_No output,@nBaseCounter output,@nserlen   output, @sPrefix    output                 
                  
         
                
			while (@nnnLRIndex <= @nnnLRCounts)                                                           
			begin                                                 
					Declare @ts_det2lr_head int, @ts_det2ts_head int, @walkin_partyname varchar(100), @BookingAmount float, @ChallenCharges float ;                                                  
                                      
					select @ts_det2lr_head=ts_det2lr_head,@ts_det2ts_head=ts_det2ts_head,@walkin_partyname=walkin_partyname from @tmposheet_det where Id=@nnnLRIndex                                              
			         
					
					--------- Update LR STATUS ------------------------
					print 'up lr sts'
					update TBL_LR_HEAD set 
					lr_coll_status2app_elm = @COLLECTION_DONE_ID where row_id=@ts_det2lr_head
					
					
					exec lgt_sp_upsert_lr_tracking @ts_det2lr_head,@COLLECTION_DONE_ID,@ts_det2ts_head,'Firstmile',@LoginBranchID,@LoginUserID

					set @nnnLRIndex=@nnnLRIndex+1;     
                                 
			end                                               
	End              
    ----------------------- ADDED END  ----------------------------------    
	           
	-- ------------------- DELETED START --------------------------------                                              
                                                 
	
	declare @TotalPCAmount float;                                                      
	declare @chal_type2app_elm int,@chal_sale_sub_type varchar(10),@challen_id varchar(50),@siteid float,@vch_remarks varchar(150);                                                              
	set @siteid =1                                                       
	set @vch_remarks='Temposheet Number: '+cast(@temposheetNo as varchar(150))+' ; '                                                      
	set @chal_type2app_elm=268435627;set @chal_sale_sub_type='PR';  
	
	declare @bus_cust_ledger2ledgers int, @AdvPCAmount float;;                                                      
	                                                  
	-- get vendor ledger @bc_type2app_elm Start           
  
	begin   
	select top 1  @bus_cust_ledger2ledgers=bus_cust_ledger2ledgers from tbl_bus_cust with(nolock) where row_id=@VehicleVendor                                                      
	-- get vendor ledger @bc_type2app_elm End                                                      
	end    
	
	declare @chal_doc_type2app_elm int = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','TEMPOSHEET');          
       
	--select top 1 @chal_doc_type2app_elm=row_id from tbl_app_list_elm with(nolock) where ELM_REF='TEMPOSHEET'                                                      
	--Total Amount without adv and balance Start         
       
	select @TotalPCAmount= isnull(SUM(amount),0) from TBL_FIRSTMILE_CHARGES with(nolock)       
			where ts_purchase_chrg2ts_head=@FmileHeadID                                 
			and ts_purchase_chrg2chrg_head not in (select row_id from  tbl_chrg_head with(nolock) where chrg_code in ('@BAL','@Adv'))        
		                    
	--Total Amount without adv and balance End                                     
                                         
	--Advance Amount Start                                                      
	select @AdvPCAmount= isnull(SUM(amount),0) from TBL_FIRSTMILE_CHARGES with(nolock)      
			where ts_purchase_chrg2ts_head=@FmileHeadID                                                       
			and ts_purchase_chrg2chrg_head in (select row_id from  tbl_chrg_head with(nolock) where chrg_code in ('@Adv'))       
	--Advance Amount End 
	
	declare @challenhead_row_id int                                         
                                              
	if(@isNew = 1)                                                      
	begin                                        
		-- Cahllen Head record insert Start                                                      
                                                 
		--Challen head challen_id generate Start                                           
                                        
		DECLARE @getChallenNo VARCHAR(20);                                    
		EXEC lgt_sp_GetChallenHeadNumber @LoginBranchID, @getChallenNo output                                   
		set @challen_id=@getChallenNo                                   
		--Challen head challen_id generate End                                          
                                        
                                                                                      
		select @challenhead_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 122                                                                                                                                           
		update tbl_rowids  set offset = offset +1  where tbl_id = 122                   
		select @challenhead_row_id = POWER(2,28)*@siteid + isnull(@challenhead_row_id,1)                                                        
                                                       
		insert into tbl_challen_head (row_id,challen_id,create_dt,total_amount,chal_createdby2branch,chal_createdfor2bus_acc,                                                      
		chal_createdby2user,chal_createdfor2bus_dept,chal_type2app_elm,chal_doc_type2app_elm,chal_sale_sub_type,  
		_f_row_id,_f_obj_id,chal_for2bus_cust,challen_god2godown)                                                      
		values(@challenhead_row_id,@challen_id,@tdate,@TotalPCAmount,@LoginBranchID,@LoginAccountID,@LoginUserID,@LoginDeptID,                        
		@chal_type2app_elm,@chal_doc_type2app_elm,@chal_sale_sub_type,@_f_row_id,@_f_object_id,@VehicleVendor,@LoginGodownId)                                                      
		-- Cahllen Head record insert End                                           
	end                                                      
	else                                               
	begin                                      
                                                                                     
	if exists (select top 1 row_id from tbl_challen_head with(nolock) where _f_row_id=@FmileHeadID and _f_obj_id=@_f_object_id)                                                      
	begin                                                      
			select @challenhead_row_id=row_id from tbl_challen_head with(nolock) where _f_row_id=@FmileHeadID and _f_obj_id=@_f_object_id;  
    
			update tbl_challen_head set total_amount =@TotalPCAmount,chal_for2bus_cust=@VehicleVendor where row_id=@challenhead_row_id                                                      
                                                        
			if exists(select top 1  row_id from TBL_CHALLEN_DETAILS with(nolock)  where document_id =CAST(@FmileHeadID as varchar(100)))                                                      
			begin                                                     
					delete from TBL_CHALLEN_DETAILS  where document_id =CAST(@FmileHeadID as varchar(100))  
					delete from TBL_CHALLEN_DOCUMENTS where _f_row_id = @FmileHeadID and _f_obj_id = @_f_object_id  
			end                                                      
                                                      
	end                                                      
    ---------------------------------------                                                    
	if exists (select top 1  row_id from TBL_VMASTER with(nolock) where      
	_f_row_id =@FmileHeadID and _f_obj_id=@_f_object_id)                  
	begin                                                      
           
	if exists (select top 1 row_id from [TBL_REFERENCE ] with(nolock) where      
	referenceid = cast(@FmileHeadID as varchar(100)))                                                      
	begin               
            
	delete from [TBL_REFERENCE ]  where  exists (select r.row_id from          
		TBL_VOUCHER_DETAIL r where ref_vch_no2voucherdetail = r.row_id and voucherdetail2vmaster in           
	(select v.row_id from TBL_VMASTER  v with(nolock) where _f_row_id =@FmileHeadID and _f_obj_id=@_f_object_id and row_id >0)   )          
          
          
	end                                                      
                                                        
	delete from TBL_VMASTER  where _f_row_id =@FmileHeadID     and _f_obj_id  = @_f_object_id    and row_id >0             
              
	delete from TBL_VOUCHER_DETAIL where voucherdetail2vmaster in           
	(select row_id from TBL_VMASTER with(nolock) where _f_row_id =@FmileHeadID and _f_obj_id=@_f_object_id and row_id >0)                                                      
                                                                                        
            
	end                                                      
	end                                                      
                                            
                                                   
	--Check if purchase added then only process for next step                                                       
	if exists (select top 1 row_id from TBL_FIRSTMILE_CHARGES with(nolock) where ts_purchase_chrg2ts_head=@FmileHeadID)                                 
	begin                                           
                                              
                              
	declare @vmaster_row_id int,@vmaster2vouchertype int,@series_id varchar(150);                                          
		exec  lgt_sp_CreateRowID 1, 133,@vmaster_row_id output                                        
	                                           
	--Check if Payment amount greater than 0 without adv and bal                                                      
                                                        
	if(@TotalPCAmount > 0)                                 
	begin                                            
	-- Purchase entry for Vmaster table start                                                      
     
     
	declare @ChallenDOCUMENTS_RowId int                        
	--SELECT @ChallenDOCUMENTS_RowId=NEXT VALUE FOR seq_CHALLEN_DOCUMENTS;                      
		select @ChallenDOCUMENTS_RowId =  offset from tbl_rowids  with (updlock) where tbl_id = 124                                                                                          
	update tbl_rowids  set offset = offset +1  where tbl_id = 124                                                           
	select @ChallenDOCUMENTS_RowId = POWER(2,28)*@siteid + isnull(@ChallenDOCUMENTS_RowId,1)                      
                          
	insert  into TBL_CHALLEN_DOCUMENTS (row_id, document_id, document_fld, chal_docs2chal_head ,_f_row_id ,_f_obj_id )                    
	values(@ChallenDOCUMENTS_RowId,@temposheetNo,@FmileHeadID,@challenhead_row_id,@FmileHeadID,@_f_object_id)                    
         
    
  
	select @vmaster2vouchertype=row_id from  TBL_VOUCHERTYPE with(nolock) where vt_name='Purchase'                                                      
                              
                           
	DECLARE @getSeriesId VARCHAR(20);                                    
	EXEC lgt_sp_GetSeriesNumber  @LoginBranchID,@getSeriesId output                                    
	set @series_id=@getSeriesId                                  
                                                
	insert into TBL_VMASTER (row_id,vch_date,vch_remarks,create_date,doc_num,vmaster2vouchertype,vmaster2branch,vmaster2busdept,vch_createdfor2bus_acc,vch_createdby2user,vch_belongs2fin_year,vch_status2app_elm,series_id,                                     
  
	is_edit,_f_row_id,_f_obj_id,APIEntry)                                                              
		values (@vmaster_row_id,@tdate,@vch_remarks,GETDATE(),@FmileHeadID,@vmaster2vouchertype,@LoginBranchID,@LoginDeptID,@LoginAccountID,@LoginUserID,@finYearID,@vch_status2app_elm,@series_id,0,@_f_row_id,@_f_object_id,0)                                   
  
	-- Purchase entry for Vmaster table End                                                      
                                                      
	-- Purchase entry in  TBL_CHALLEN_DETAILS Start                                                      
      
	--update challenID in TBL_FIRSTMILE_CHARGES for charges Start                                                      
	update TBL_FIRSTMILE_CHARGES set ts_purchase_chrg2challen_head=@challenhead_row_id where ts_purchase_chrg2ts_head=@FmileHeadID                                                      
	--update challenID in TBL_FIRSTMILE_CHARGES for charges End                                                      
                                                                
	declare @nchrgCounts int = 0, @nchrgIndex int = 0                                                              
	--declare @aChrgeRowIds table ( chrg_index int,chrg_row_id int primary key,chrg_amt float );      
	declare @aChrgeRowIds table ( chrg_index int,chrg_row_id int ,chrg_amt float );  
	insert into @aChrgeRowIds (chrg_index,chrg_row_id,chrg_amt)                                                                
	select row_number() over(order by ts_purchase_chrg2chrg_head asc) as row_num, ts_purchase_chrg2chrg_head ,amount                                                                
	from TBL_FIRSTMILE_CHARGES with(nolock) where ts_purchase_chrg2ts_head=@FmileHeadID            
	and ts_purchase_chrg2chrg_head not in (select row_id from  tbl_chrg_head with(nolock) where chrg_code in ('@BAL','@Adv'))                                                      
                                                      
	set @nchrgCounts = @@rowcount;                                                                
	set @nchrgIndex = 1;                                                              
	while (@nchrgIndex <= @nchrgCounts)                                                               
	begin                                                         
		declare @Chargedetails_row_id int ;                                                      
		Declare @chrgAmtvd float;Declare @chrgID int;                                                
		select @Chargedetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 123                                          
		update tbl_rowids  set offset = offset +1  where tbl_id = 123                                                              
		select @Chargedetails_row_id = POWER(2,28)*@siteid + isnull(@Chargedetails_row_id,1)                                                              
                                                              
	select top 1 @chrgID=ISNULL(chrg_row_id,0),@chrgAmtvd=ISNULL(chrg_amt,0) from @aChrgeRowIds where chrg_index=@nchrgIndex                                                              
	if(@chrgAmtvd > 0)                                                      
	begin                                                      
	insert into TBL_CHALLEN_DETAILS (row_id,charges_amount,chal_charges2charg_head,chal_for2chal_head,chal_chrg_bp2app_elm,document_id,createdate)                                                              
	values (@Chargedetails_row_id,@chrgAmtvd,@chrgID,@challenhead_row_id,@nBpBooking,@FmileHeadID,GETDATE())                                                           
	set @nchrgIndex=@nchrgIndex+1;                                                      
	end                                                      
	end                                                      
                               
	-- Purchase entry in  TBL_CHALLEN_DETAILS End                                          
                                           
                                                     
	--Purchase charge insert TBL_VOUCHER_DETAIL and [TBL_REFERENCE ] for debit Start                                                              
                                                          
	declare @nchrgVDCounts int = 0, @nchrgVDIndex int = 0,@vdetails_row_id int,@reference_row_id int;                                                              
	declare @aChrgeVDRowIds table ( chrg_index int,chrg_row_id int primary key,chrg_amt float);                             
	declare @voucherdetail2ledgers int=0;                                           
    
	set @voucherdetail2ledgers =isnull((select top 1  isnull(def_value ,0) from TBL_APP_CONFIG_VAR with(nolock)  where var_name='DRSPostingLEDGER') ,0)  
	---DRSPostingLEDGER if drs posting shoudl go to other ledger instead vehicle vendor   
	if @voucherdetail2ledgers =0   
	begin   
	insert into @aChrgeVDRowIds (chrg_index,chrg_row_id,chrg_amt)                                                                
	select row_number() over(order by TCH.chrg_expenses2ledger asc) as row_num, TCH.chrg_expenses2ledger ,sum(TSC.amount)                                                               
	from TBL_FIRSTMILE_CHARGES TSC with(nolock)                                                       
	inner join TBL_CHRG_HEAD TCH with(nolock) on TCH.row_id=TSC.ts_purchase_chrg2chrg_head where TSC.ts_purchase_chrg2ts_head=@FmileHeadID                                                       
	and TSC.ts_purchase_chrg2chrg_head not in (select row_id from  tbl_chrg_head with(nolock) where chrg_code in ('@BAL','@Adv'))                                                       
	group by TCH.chrg_expenses2ledger     
	end  
	else  
	begin  
	insert into @aChrgeVDRowIds (chrg_index,chrg_row_id,chrg_amt)                                                                
	select row_number() over(order by @voucherdetail2ledgers asc) as row_num, @voucherdetail2ledgers ,sum(TSC.amount)                                                               
	from TBL_FIRSTMILE_CHARGES TSC with(nolock)                                                       
	inner join TBL_CHRG_HEAD TCH with(nolock) on TCH.row_id=TSC.ts_purchase_chrg2chrg_head where TSC.ts_purchase_chrg2ts_head=@FmileHeadID                                                       
	and TSC.ts_purchase_chrg2chrg_head not in (select row_id from  tbl_chrg_head with(nolock) where chrg_code in ('@BAL','@Adv'))                                                       
	--group by TCH.chrg_expenses2ledger  
	end  
  
	set @nchrgVDCounts = @@rowcount;                                                                
	set @nchrgVDIndex = 1;                                          
                                            
	while (@nchrgVDIndex <= @nchrgVDCounts)                                                               
	begin                  
	Declare @chrgVDAmt float;                                             
	select top 1 @voucherdetail2ledgers=ISNULL(chrg_row_id,0),@chrgVDAmt=ISNULL(chrg_amt,0) from @aChrgeVDRowIds where chrg_index=@nchrgVDIndex                                                              
	if(@chrgVDAmt > 0)                             
            
	begin                                                 
	-- select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                                                   
	--update tbl_rowids  set offset = offset +1  where tbl_id = 134                                         
	--select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                                                      
		exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output                                                     
	--select @reference_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 136    --unnecessary call                                                                                                                                              
 
	--update tbl_rowids  set offset = offset +1  where tbl_id = 136                                                                              
	--select @reference_row_id = POWER(2,28)*@siteid + isnull(@reference_row_id,1)                                                      
                                      
	insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                                              
	values (@vdetails_row_id,@chrgVDAmt,@vmaster_row_id,@voucherdetail2ledgers,@Debit_RowID,'Debit')                                                         
                                                      
	end                                                      
	set @nchrgVDIndex=@nchrgVDIndex+1;                                                              
	end                               
                                                         
                                                      
	--Purchase charge insert TBL_VOUCHER_DETAIL and [TBL_REFERENCE ] for Debit End                                                      
                                                      
	--Purchase charge insert TBL_VOUCHER_DETAIL and [TBL_REFERENCE ] for Credit Start                                                      
                                                  
		--select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                
		--update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                                                                                                                  
		--select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                                    
		exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output                                                
                                             
		insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                                              
		values (@vdetails_row_id,@TotalPCAmount,@vmaster_row_id,@bus_cust_ledger2ledgers,@Credit_RowID,'Credit')                                                         
		exec  lgt_sp_CreateRowID 1, 136,@reference_row_id output       
	--select @reference_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 136                                    
	-- update tbl_rowids  set offset = offset +1  where tbl_id = 136                                                                                                                                                  
	-- select @reference_row_id = POWER(2,28)*@siteid + isnull(@reference_row_id,1)                                                      
                                        
		insert into [TBL_REFERENCE ](row_id,referenceid,amount,ref_vch_no2voucherdetail,ref_branch2branch,ref_type2app_elm,            
		amt_type2app_elm,referencedate)                                                              
		values (@reference_row_id,@FmileHeadID,@TotalPCAmount,@vdetails_row_id,@LoginBranchID,@NEWREFERENCE,@Credit_RowID,@tdate)                                                         
                                                      
                                                   
	--Purchase charge insert TBL_VOUCHER_DETAIL and [TBL_REFERENCE ] for Credit End                                                      
                                    
                                                      
	--Purchase advance charge Operation end if advance > 0 Start                                         
                                        
	end                                                      
                                                      
                                                      
	if(@AdvPCAmount > 0)    
    
	begin                  
	--insert advc amt in billreceipts     
  
	declare @BILLRECEIPTS_row_id    as [int] =0 ,@BILLRECEIPTStblID int  =131     
		set @BILLRECEIPTS_row_id =0     
     
	set @BILLRECEIPTS_row_id =isnull( (select top 1 row_id from TBL_BILL_RECEIPTS with (nolock)     
	where _f_obj_id = @_f_object_id and _f_row_id = @FmileHeadID),0)            
            
	if @BILLRECEIPTS_row_id >0             
	begin            
	delete from tbl_bill_Challans_Det where bill_chal_det2bill_receipt in             
	(select row_id from TBL_BILL_RECEIPTS where        
	_f_obj_id =  @_f_object_id and _f_row_id = @FmileHeadID)            
	delete from TBL_BILL_RECEIPTS where row_id in (select row_id from TBL_BILL_RECEIPTS            
	where _f_obj_id = @_f_object_id and _f_row_id = @FmileHeadID)            
	end            
	set @BILLRECEIPTS_row_id =0     
  
			select @BILLRECEIPTS_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = @BILLRECEIPTStblID                                                                                                                     
	--   select @BILLRECEIPTS_row_id                  
	--select * from TBL_BILL_RECEIPTS where row_id = @BILLRECEIPTS_row_id                  
		update tbl_rowids  set offset = offset +1  where tbl_id = @BILLRECEIPTStblID                                                   
		select @BILLRECEIPTS_row_id = POWER(2,28)*@siteid + isnull(@BILLRECEIPTS_row_id,1)                         
                           
		declare @bill_number varchar(20)                     
		EXEC lgt_sp_GetBillingRecieptNumber @LoginBranchID,@bill_number output                       
	--select top 10 * from tbl_bill_receipts             
                    
	insert into tbl_bill_receipts (                    
	row_id, billdate ,receipt_type,   bill_number, [status],                    
	receipt_type2app_elm, bill_for2bus_cust, bill_type2app_elm, bill_createdfor2bus_acc,                     
	bill_createdfor2bus_dept, bill_createdby2user  ,total_inv_rec_amt, total_inv_est_amt, note,                     
	chq_bank2ledgers ,is_edit ,bill_recfor2branch, _f_row_id, _f_obj_id                    
		)                    
	values                     
	(@BILLRECEIPTS_row_id,@tdate,'PAY'  ,@bill_number,0,                    
	268435632, @VehicleVendor  ,(268435631)                    
	,@LoginAccountID,@LoginDeptID, @LoginUserID,@AdvPCAmount,@AdvPCAmount,'',                    
	'',0,@LoginBranchID,@_f_row_id,@_f_object_id )                    
     
      
		declare @BILLRECEIPTS_det_row_id    as [int] =0 ,@BILLRECEIPTSdettblID int=126                                                                                                                       
		select @BILLRECEIPTS_det_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = @BILLRECEIPTSdettblID                                                                                                   
		update tbl_rowids  set offset = offset +1  where tbl_id = @BILLRECEIPTSdettblID                                                   
		select @BILLRECEIPTS_det_row_id = POWER(2,28)*@siteid + isnull(@BILLRECEIPTS_det_row_id,1)                         
                        
		insert into tbl_bill_Challans_Det (row_id, amount, bill_chal_det2bill_receipt, bill_chal2challan,                    
		balance, tds ,excess_amt ,recd_amt )                    
		values     (@BILLRECEIPTS_det_row_id,@AdvPCAmount,@BILLRECEIPTS_row_id,@challenhead_row_id  ,@AdvPCAmount,0,0,@AdvPCAmount)                    
             
	end                    
  
  
	begin                                                      
	declare @vmaster2vouchertypePay int;                                                      
	select @vmaster2vouchertypePay=row_id from  TBL_VOUCHERTYPE with(nolock) where vt_name='payment'                                                      
	--Purchase advance charge insert TBL_VMASTER  Start                                           
			exec  lgt_sp_CreateRowID 1, 133,@vmaster_row_id output                                
	--select @vmaster_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 133                                                                                                                                           
	--update tbl_rowids  set offset = offset +1  where tbl_id = 133                                                                                       
	--select @vmaster_row_id = POWER(2,28)*@siteid + isnull(@vmaster_row_id,1)                                                        
                            
	DECLARE @getSeriesIds VARCHAR(20);                                    
	EXEC lgt_sp_GetSeriesNumber  @LoginBranchID,@getSeriesIds output                                    
	set @series_id=@getSeriesIds                                  
                                          
	insert into TBL_VMASTER (row_id,vch_date,vch_remarks,create_date,doc_num,vmaster2vouchertype,vmaster2branch,vmaster2busdept,vch_createdfor2bus_acc,vch_createdby2user,vch_belongs2fin_year,vch_status2app_elm,series_id,                            
	vch_doc_type2app_elm,is_edit,_f_row_id,_f_obj_id,APIEntry)                                                              
	values (@vmaster_row_id,@tdate,@vch_remarks,GETDATE(),@FmileHeadID,@vmaster2vouchertypePay,@LoginBranchID,@LoginDeptID,@LoginAccountID,@LoginUserID,@finYearID,@vch_status2app_elm,@series_id,@chal_doc_type2app_elm,0,@_f_row_id,@_f_object_id,0)            
 
    
      
                                     
	--Purchase advance charge insert TBL_VMASTER  End                                                      
                                                      
	--Purchase advance charge insert TBL_VOUCHER_DETAIL and [TBL_REFERENCE ] for Debit Start                                                      
                                        
			exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output                                                  
	--select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                           
	--update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                                                                                                                  
	--select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                                                       
                  
	insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                                              
	values (@vdetails_row_id,@AdvPCAmount,@vmaster_row_id,@bus_cust_ledger2ledgers,@Debit_RowID,'Debit')                                     
            
	--   select @reference_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 136                                                                         
	--update tbl_rowids  set offset = offset +1  where tbl_id = 136                                                                                       
	--select @reference_row_id = POWER(2,28)*@siteid + isnull(@reference_row_id,1)                                                      
		exec  lgt_sp_CreateRowID 1, 136,@reference_row_id output                                                
                                                     
	insert into [TBL_REFERENCE ](row_id,referenceid,amount,ref_vch_no2voucherdetail,ref_branch2branch,ref_type2app_elm,amt_type2app_elm,referencedate)                                                              
	values (@reference_row_id,@FmileHeadID,@AdvPCAmount,@vdetails_row_id,@LoginBranchID,@AGAINSTREFERENCE,@Debit_RowID,@tdate)                                                        
              
                                                     
	--Purchase advance charge insert TBL_VOUCHER_DETAIL and [TBL_REFERENCE ] for Debit End                                                      
                                                      
	--Purchase advance charge insert TBL_VOUCHER_DETAIL and [TBL_REFERENCE ] for Credit Start                                      
                
             
	declare @branches2ledgers int;                          
	select top 1  @branches2ledgers=branches2ledgers from tbl_branch with (nolock) where row_id =@LoginBranchID              
		exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output      
	--select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                            
	--update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                                                                                             
	--select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                                                       
                                                      
	--select @reference_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 136                                                                                                               
	--update tbl_rowids  set offset = offset +1  where tbl_id = 136                                                                                                     
	--select @reference_row_id = POWER(2,28)*@siteid + isnull(@reference_row_id,1)                                                      
                                                      
	insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                                              
	values (@vdetails_row_id,@AdvPCAmount,@vmaster_row_id,@branches2ledgers,@Credit_RowID,'Credit')                                                         
                                                         
                                                     
	--Purchase advance charge insert TBL_VOUCHER_DETAIL and [TBL_REFERENCE ] for Credit End                                                      
                                                      
	end                                                      
                                                      
	--Purchase advance charge Operation end if advance > 0 End                                                      
                                                      
	end                                                    
                                                    
	if(@JsonData <> '')                                                      
	begin                                                      
	-- delete LR status reverse start                                                      
                                    
	DECLARE @lr_data TABLE (     LrRowId INT,     StatusRowId INT,     DbAction VARCHAR(10) );                                    
                                    
	INSERT INTO @lr_data (LrRowId, StatusRowId, DbAction)       
	SELECT LrRowId, StatusRowId, DbAction FROM OPENJSON(@JsonData) WITH (     LrRowId INT '$.LrRowId',     StatusRowId INT '$.StatusRowId',     DbAction VARCHAR(10) '$.DbAction' );                            
                                    
	update a  set a.lr_ops_status2app_elm=b.StatusRowId, a.OPS_STATUS=b.StatusRowId   
	from tbl_lr_head a inner join @lr_data b on a.row_id = b.LrRowId and DbAction='Delete'                                    
                                                      
	-- delete LR status reverse End                                                      
	end                                                    
            
goto Normal_Exit;        
        
Custom_Error_Exit:        
   throw 50001, @sCustomErrMsg, 0;        
        
Normal_Exit:          
                                                      
End           

go
