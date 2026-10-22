--ALTER DATABASE WEBTRANS_DNXTEST
--SET COMPATIBILITY_LEVEL = 130;
--go
if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_postSaveDRSEntity') and type = 'P')
begin
   drop procedure lgt_sp_postSaveDRSEntity;
end

go
   
                
 CREATE proc [dbo].[lgt_sp_postSaveDRSEntity]                                                      
( @DRSHeadID int,@LoginBranchID int,@LoginAccountID int,@LoginUserID int,@LoginDeptID int,@isNew int,              
@sLRLastStatusIDs varchar(max),@sDeletedGcRowIds varchar(max),@sAddedGCRowIds varchar(max),              
@JsonData varchar(max),@finYearID int,                  
@sUpdatedGCRowIds varchar(max),@LoginGodownId int=null)                                            
                                
as       
Begin           
        declare @notApplyadvanceposting int;
  select @notApplyadvanceposting=def_value from TBL_APP_CONFIG_VAR where var_name='Lgt_Is_StopAdvancePosting';
  set @notApplyadvanceposting=ISNULL(@notApplyadvanceposting,0); 
declare @sCustomErrMsg varchar(500);
   
declare @bIsCallNewRefinedNumScheme bit = isnull(
		(select cast(def_value as bit) from tbl_app_config_var where upper(var_name) = 'RWF_REFINED_MIGRATED_NUM_SCHEME'),
	0);

-- Validate added LR if valid for delivery        
   declare @sInvalidLrId varchar(8000);         
   exec dbo.lgt_sp_validateLrForDelivery @DRSHeadID,@sAddedGCRowIds,@sInvalidLrId OUTPUT;         
   if len( @sInvalidLrId ) > 0        
 begin         
  set @sCustomErrMsg = 'LR already delivered or delivery planned LrIds:'+@sInvalidLrId        
   goto Custom_Error_Exit;         
 end        
                          
Declare @VehicleVendor int ;                                    
  Declare @temposheetNo varchar(150);   

     DECLARE @nVehicleTypeOwn INT =
    dbo.rwf_fn_getAppListElmRowId('VEHICLE_OWNER_TYPE', 'OWNED');

	

	UPDATE lhs
    SET lhs.ts_head2trip = NULL
    FROM TBL_TEMPOSHEET_HEAD lhs
    JOIN tbl_vehicle_master vm
    ON vm.row_id = lhs.ts_vehicle2vehicle
    WHERE lhs.row_id = @DRSHeadID
    AND vm.vehicle_ownership2app_elm <> @nVehicleTypeOwn;
	
    UPDATE lhs
    SET lhs.ts_head2trip = t.row_id
    FROM TBL_TEMPOSHEET_HEAD lhs
    JOIN tbl_vehicle_master vm
    ON vm.row_id = lhs.ts_vehicle2vehicle
    JOIN tbl_trip t
    ON t.vehicle_no = vm.row_id
    AND t.is_final_close = 0              -- ? or active status condition
    WHERE lhs.row_id = @DRSHeadID
    AND vm.vehicle_ownership2app_elm = @nVehicleTypeOwn;
  -------------------NEW MODE ---------------------------------

 if(@isNew = 1)                                                      
 begin                                        
		DECLARE @getTempno VARCHAR(20);                                      
                                  
		EXEC lgt_sp_GetTemposheetNumber @LoginBranchID, @getTempno output                                      
                                    
		update TBL_TEMPOSHEET_HEAD set temposheet_no=@getTempno,savethrangularpage=1 
		,tempo2godown=@LoginGodownId where row_id=@DRSHeadID                                    
		set @temposheetNo=@getTempno;                               
 End                              
 ----------------- NEW END -------------------------------------                            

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
		 --- Insert ToPay GC Booking charges to  table TBL_CHALLEN_CHARGES_SALES  ---
		declare @tLrCharges table (LrRowId int,ChargeHeadRowId int,  Amount float,BusinessProcessRowId int)
		insert into @tLrCharges exec [lgt_sp_geToPayLrBookingCharges] @sAddedGCRowIds

		--INSERT INTO TBL_CHALLEN_CHARGES_SALES
		--		SELECT NEXT VALUE FOR dbo.seq_CHALLEN_CHARGES_SALES AS row_id, amount charges_amount, 0	reserv2	, 0 reserv3, 0	reserv4,
		--			ChargeHeadRowId chal_charges2charg_head, null chal_for2chal_head, 0	reserv5, 0	reserv6, BusinessProcessRowId	chal_chrg_bp2app_elm,
		--			LrRowId chal_for2challr_head,	getdate(),	getdate(), @_f_row_id _f_row_id, @_f_object_id _f_obj_id
					
		--			--,0 is_aux,qty '0',unit '0',rate '0',description '0',start_km '0',end_km '0'
		--		from @tLrCharges
		INSERT INTO TBL_CHALLEN_CHARGES_SALES
(
    row_id,
    charges_amount,
    reserv2,
    reserv3,
    reserv4,
    chal_charges2charg_head,
    chal_for2chal_head,
    reserv5,
    reserv6,
    chal_chrg_bp2app_elm,
    chal_for2challr_head,
    createdate,
    updatedate,
    _f_row_id,
    _f_obj_id
)
SELECT  
    NEXT VALUE FOR dbo.seq_CHALLEN_CHARGES_SALES,
    amount,                      
    '0',                           
    0,                           
    0,                         
    ChargeHeadRowId,
    NULL,
    0,
    0,
    BusinessProcessRowId,
    LrRowId,
    GETDATE(),
    GETDATE(),
    @_f_row_id,
    @_f_object_id
FROM @tLrCharges;

		------------To Pay end----------------------------------------------------------------------

			declare @tmposheet_det table(Id int primary key,ts_det2lr_head int, ts_det2ts_head int,walkin_partyname varchar(100) )                            
                          
			declare @nnnLRCounts int = 0, @nnnLRIndex int = 0                                              
			
			INSERT INTO @tmposheet_det (Id,ts_det2lr_head,ts_det2ts_head,walkin_partyname)                                              
			select ROW_NUMBER() over( order by row_id asc) AS Id,ts_det2lr_head,ts_det2ts_head,walkin_partyname                                      
			from TBL_TEMPOSHEET_DET where ts_det2ts_head=@DRSHeadID 
							and ts_det2lr_head in (select cast( isnull(item,0) as int) as item from dbo.SplitString(@sAddedGCRowIds,','))                                              
                       
			set @nnnLRCounts=@@rowcount;  set @nnnLRIndex = 1;                                               
			               
			DECLARE @ChallenInvoice_No VARCHAR(150),@nBaseCounter int,@nserlen   int,@sPrefix varchar(10);                                    
              
			--EXEC [dbo].[lgt_sp_GetCashInvoiceNumber] @LoginBranchID,@LoginGodownId,@ChallenInvoice_No output-- ,@LoginGodownId
			
           EXEC [dbo].[lgt_sp_GetCashInvoiceNumber_ex] @LoginBranchID,@nnnLRCounts,@ChallenInvoice_No output,@nBaseCounter output,@nserlen   output, @sPrefix    output                 
                  
         
                
			while (@nnnLRIndex <= @nnnLRCounts)                                                           
			begin                                                 
					Declare @ts_det2lr_head int, @ts_det2ts_head int, @walkin_partyname varchar(100), @BookingAmount float, @ChallenCharges float ;                                                  
                                      
					select @ts_det2lr_head=ts_det2lr_head,@ts_det2ts_head=ts_det2ts_head,@walkin_partyname=walkin_partyname from @tmposheet_det where Id=@nnnLRIndex                                              
			                  
					-----@ChallenCharges Start   ----------------------------                      
                        
					select @ChallenCharges= sum(isnull(charges_amount,0))                   
							,@BookingAmount= sum(case when chal_chrg_bp2app_elm=@nBpBooking then isnull(charges_amount,0) else 0 end)                                          
					from TBL_CHALLEN_CHARGES_SALES with(nolock)  
					where chal_for2challr_head=@ts_det2lr_head and _f_row_id=@ts_det2ts_head and _f_obj_id=@_f_object_id                   
                                         
					--@ChallenCharges End      ----@BookingAmount End    ---------------------        
				
					--@CSAmount start  ---------------------------------                                            
					Declare @CSAmount float;                                              
					set @CSAmount= ISNULL(@ChallenCharges,0)                                   
					--@CSAmount End                                              
                                              
					------ Calulate GST start  ------------------------------------------                  
					Declare @CGST int,@SGST int,@IGST int,@UGST int                   
					if(@JWF_APPLY_GST = 1)                  
					begin                  
							declare @LRIDCSAmount Varchar(200)                                              
							set @LRIDCSAmount= CAST(@ts_det2lr_head as varchar(50)) +':'+cast(@CSAmount as varchar(50))   
							
							Declare @GSTData table(  lrID int, CGST float,	SGST float, IGST float, UGST float)
							
							insert into @GSTData (lrID,CGST,SGST,IGST,UGST)                                              
							exec lgt_sp_CalculateGSTLRWise @JWF_GST_STATE_COMPARE,@JWF_BUS_ACC_STATE,@LRIDCSAmount;                                               
                                             
							select @CGST=CGST,@SGST=SGST,@IGST=IGST,@UGST=UGST from @GSTData                    
					end               
					else  begin                
							set @CGST=0;set @SGST=0;set @IGST=0;set @UGST=0                  
					end                  
					-------- Calulate GST end --------------------------------------------------------------                                              
                            
					DECLARE @ChallenInvoiceNo VARCHAR(150);                                    
               
					--select  @ChallenInvoiceNo=dbo.lgt_fn_generate_id (@nBaseCounter, @nnnLRIndex, @nserlen, @sPrefix)                
               
					/* Pradeep 25-05-2026 call new num scheme or call existing num scheme SP */  
					if (@bIsCallNewRefinedNumScheme = 1)
						exec lgt_sp_get_next_document_no @sDocType = 'CS',  @nLinkedRowId = @LoginBranchID, @sFinancialYear = '', @sNewDocNo = @ChallenInvoiceNo output;
					else 
						EXEC lgt_sp_GetCashInvoiceNumber  @LoginBranchID,@LoginGodownId, @ChallenInvoiceNo output;  --arc0908_25
					
					--Get TBL_CHALLEN_HEAD_SALES invoiceNo End                                              
					--Total Total_Received_Amount start  ------------------------------------------                                            
					Declare @Total_Received_Amount float                                              
					set @Total_Received_Amount=@CSAmount+@IGST+@CGST+@SGST+@UGST                                              
					--Total Total_Received_Amount start                                              
                                            
					--Insert in TBL_CHALLEN_HEAD_SALES Start  ---------------------------------------                                            
					declare @nChallenHead_RowId int          
					SELECT @nChallenHead_RowId=NEXT VALUE FOR seq_CHALLEN_HEAD_SALES;
					declare @partrowid int;
					select @partrowid=lr_con2bc_cust from tbl_lr_head where row_id=@ts_det2lr_head;
					INSERT INTO [dbo].[TBL_CHALLEN_HEAD_SALES]                                              
					([row_id],[challen_id],[create_dt],[total_amount],[CGST],[SGST],[IGST],[UGST],[chal_createdby2branch],[chal_createdfor2bus_acc]        
					,[chal_createdfor2bus_dept],[chal_createdby2user],[_f_row_id] ,[_f_obj_id],isFinal,chal_sale_sub_type,chal_type2app_elm,chal_for2bus_cust,challen_god2godown)                                              
					values(@nChallenHead_RowId,@ChallenInvoiceNo,@tdate,@CSAmount,@CGST,@SGST,@IGST,@UGST,@LoginBranchID,@LoginAccountID        
					,@LoginDeptID,@LoginUserID,@DRSHeadID,@_f_object_id,0,@ChlnType,@chltyperowid,@partrowid,@LoginGodownId)  
					                          -- null- @VehicleVendor 

					
					                                         
					--Insert in TBL_CHALLEN_DETAILS_SALES Start                                              
					declare @ChallenDetail_RowId int,@last_lr_ops_status2app_elm int                                               
					SELECT @ChallenDetail_RowId=NEXT VALUE FOR seq_CHALLEN_DETAILS_SALES;                                              
					select top 1 @last_lr_ops_status2app_elm=lr_ops_status2app_elm from TBL_LR_HEAD with(nolock) where row_id=@ts_det2lr_head                                              
                                              
					INSERT INTO [dbo].[TBL_CHALLEN_DETAILS_SALES]                                          
					([row_id],[chal_for2chal_head],[chal_for2challr_head],[BookingAmount],[AdditionalCharges],[CSAmount],[Receiver],[createdate],[CGST],[SGST],[IGST],[last_lr_ops_status2app_elm],_f_obj_id)                                              
					values (@ChallenDetail_RowId,@nChallenHead_RowId,@ts_det2lr_head,@BookingAmount,@ChallenCharges,@CSAmount,@walkin_partyname,GETDATE(),@CGST,@SGST,@IGST,@last_lr_ops_status2app_elm,269)                                              
					
					--Insert in TBL_CHALLEN_DETAILS_SALES End                                              
					--Update in TBL_CHALLEN_CHARGES_SALES Start                                              
					update TBL_CHALLEN_CHARGES_SALES set chal_for2chal_head=@nChallenHead_RowId                                               
					where chal_for2challr_head=@ts_det2lr_head and _f_row_id=@ts_det2ts_head and _f_obj_id=@_f_object_id                                               
					--Insert in TBL_CHALLEN_CHARGES_SALES End                                              
                                            
					--Update in TBL_TEMPOSHEET_DET Start                                 
					update TBL_TEMPOSHEET_DET set ts_challen2challen_head=@nChallenHead_RowId                                               
					where ts_det2lr_head=@ts_det2lr_head and ts_det2ts_head=@ts_det2ts_head                                               
					--update in TBL_TEMPOSHEET_DET End                                            
					--print 'update in TBL_TEMPOSHEET_DET End ';
					
					--------- Update LR STATUS ------------------------
					update TBL_LR_HEAD set lr_ops_status2app_elm=@DELIVERY_PLANNED, 
					ops_status=@DELIVERY_PLANNED,link2temposheet=@DRSHeadID,ToPayPaymentStatus2App_Elm=@Cash_RowID  where row_id=@ts_det2lr_head

					exec lgt_sp_upsert_lr_tracking @ts_det2lr_head,@DELIVERY_PLANNED,@ts_det2ts_head,'DRS',@LoginBranchID,@LoginUserID

					set @nnnLRIndex=@nnnLRIndex+1;                                           
                                 
			end                                               
	End              
    ----------------------- ADDED END  ----------------------------------    
	           
	-- ------------------- DELETED START --------------------------------                                              
                                                 
	if(@sDeletedGcRowIds<>'')                                               
	Begin                                  
		delete from TBL_CHALLEN_HEAD_SALES where row_id in ( select chal_for2chal_head from TBL_CHALLEN_DETAILS_SALES where chal_for2challr_head in (                   
		select cast( isnull(item,0) as int) as item from dbo.SplitString(@sDeletedGcRowIds,',')))                  
                  
		delete from TBL_CHALLEN_CHARGES_SALES where  chal_for2challr_head in (                   
		select cast( isnull(item,0) as int) as item from dbo.SplitString(@sDeletedGcRowIds,','))                                             
		delete from TBL_CHALLEN_DETAILS_SALES where  chal_for2challr_head in (                   
		select cast( isnull(item,0) as int) as item from dbo.SplitString(@sDeletedGcRowIds,','))    
		------ Delete from lr tracking
		Delete FROM tbl_lr_tracking WHERE _f_row_id = @ts_det2ts_head AND _f_obj_id = 269 
						 and lr_id2lr_head in ( select cast( isnull(item,0) as int) as item from dbo.SplitString(@sDeletedGcRowIds,',')) 
						
UPDATE tbl_lr_head 
    SET link2temposheet = NULL 
    WHERE row_id IN (
        SELECT CAST(ISNULL(item, 0) AS INT) 
        FROM dbo.SplitString(@sDeletedGcRowIds, ',')
    );
	End                                              
   ---------------------DELETED END ----------------------------------------------------                                           
	
   ----------------New challen Logic End --------------------------------------------------                                             
                     
                    
	--------------- Update Start --------------------------------------------------------------                                              
                                                 
	if(@sUpdatedGCRowIds<>'')                                               
	Begin                                    
			update CCS set CCs.chal_for2chal_head=CDS.chal_for2chal_head                        
			from TBL_CHALLEN_CHARGES_SALES CCS                   
			inner join  TBL_CHALLEN_DETAILS_SALES CDS on CDS.chal_for2challr_head=CCS.chal_for2challr_head                  
			where CCS._f_row_id=@DRSHeadID and CCS._f_obj_id=@_f_object_id and CCS.chal_for2challr_head in                                
			(select cast( isnull(item,0) as int) as item from dbo.SplitString(@sUpdatedGCRowIds,','))                   
              
			update CDS set CDS.AdditionalCharges= A.AdditionalCharges,CDS.CSAmount=isnull(A.AdditionalCharges,0)+isnull(cds.BookingAmount,0),                
			CDS.[SGST]=A.SGST    ,                
			CDS.[CGST]=A.CGST     ,                
			CDS.[IGST]=A.IGST                
			from                 
			TBL_CHALLEN_DETAILS_SALES CDS                 
			inner join                
			(select ccs.chal_for2challr_head as chal_for2challr_head,     
			sum(isnull(CCS.charges_amount,0)) as AdditionalCharges  
			,(sum(isnull(CCS.charges_amount,0))) as CSAmount,         sum(isnull(TCDS.BookingAmount,0))      as bkamt   ,                
			(select SGST from [dbo].[lgt_fn_CalculateGSTLRWise]                   
			(@JWF_GST_STATE_COMPARE ,@JWF_BUS_ACC_STATE, cast(ccs.chal_for2challr_head as varchar) +':'+ cast((sum(isnull(CCS.charges_amount,0))) as varchar),                  
			@JWF_APPLY_GST))  as SGST   ,                
			(select CGST from [dbo].[lgt_fn_CalculateGSTLRWise]                   
			(@JWF_GST_STATE_COMPARE ,@JWF_BUS_ACC_STATE, cast(ccs.chal_for2challr_head as varchar) +':'+ cast((sum(isnull(CCS.charges_amount,0))) as varchar),                  
			@JWF_APPLY_GST)) as [CGST]    ,                
			(select IGST from [dbo].[lgt_fn_CalculateGSTLRWise]                   
			(@JWF_GST_STATE_COMPARE ,@JWF_BUS_ACC_STATE, cast(ccs.chal_for2challr_head as varchar) +':'+ cast((sum(isnull(CCS.charges_amount,0))) as varchar),     
			@JWF_APPLY_GST))  as IGST                 
			from TBL_CHALLEN_CHARGES_SALES CCS                 
			inner join                
			TBL_CHALLEN_DETAILS_SALES TCDS on CCS.chal_for2challr_head=TCDS.chal_for2challr_head                
			where CCS.chal_for2challr_head in            
			(select cast( isnull(item,0) as int) as item from dbo.SplitString(@sUpdatedGCRowIds,','))                  
			and  CCS.chal_chrg_bp2app_elm=@BILLING_BP                 
			group by ccs.chal_for2challr_head) as A                
			on A.chal_for2challr_head=CDS.chal_for2challr_head                
                
			update CHS set CHS.[total_amount]=CDS.CSAmount,CHS.[CGST]=CDS.CGST,CHS.[SGST]=CDS.SGST,CHS.[IGST]=CDS.IGST                  
			from TBL_CHALLEN_HEAD_SALES CHS inner join TBL_CHALLEN_DETAILS_SALES CDS on CHS.row_id=CDS.chal_for2chal_head                  
			where  CDS.chal_for2challr_head in                                
			(select cast( isnull(item,0) as int) as item from dbo.SplitString(@sUpdatedGCRowIds,','))                   
	End                                              
	--------------- Update  END--------------------------------------------------------------  
	--copy from here
	     Exec lgt_sp_account_posting_drs_purchase
		 @DRSHeadID =@DRSHeadID,
		 @LoginBranchID =@LoginBranchID,
		 @LoginAccountID =@LoginAccountID,
		 @LoginUserID =@LoginUserID
        ,@LoginDeptID =@LoginDeptID,
		 @isNew =@isNew,
		 @finYearID =@finYearID,
		 @LoginGodownId =@LoginGodownId
                                                    
	if(@JsonData <> '')                                                      
	begin                                                      
	-- delete LR status reverse start                                                      
                                    
	DECLARE @lr_data TABLE (     LrRowId INT,     StatusRowId INT,     DbAction VARCHAR(10) );                                    
                                    
	INSERT INTO @lr_data (LrRowId, StatusRowId, DbAction)       
	SELECT LrRowId, StatusRowId, DbAction FROM OPENJSON(@JsonData) WITH (     LrRowId INT '$.LrRowId',     StatusRowId INT '$.StatusRowId',     DbAction VARCHAR(10) '$.DbAction' );                            
                                    
	update a  set a.lr_ops_status2app_elm=b.StatusRowId, a.OPS_STATUS=b.StatusRowId   ,ToPayPaymentStatus2App_Elm=null
	from tbl_lr_head a inner join @lr_data b on a.row_id = b.LrRowId and DbAction='Delete'                                    
                                                      
	-- delete LR status reverse End                                                      
	end                                                    
            
goto Normal_Exit;        
        
Custom_Error_Exit:        
   throw 50001, @sCustomErrMsg, 0;        
        
Normal_Exit:          
                                                      
End           

go
