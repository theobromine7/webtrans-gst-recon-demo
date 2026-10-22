 
 if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_postSaveCashInvoiceEntity') and type = 'P')
begin
   drop procedure lgt_sp_postSaveCashInvoiceEntity;
end

go        
 
 
create proc [dbo].[lgt_sp_postSaveCashInvoiceEntity]                                     
(@ChHDID int,@LoginBranchID int,@LoginAccountID int,@LoginUserID int,@LoginDeptID int,@isNew int,
@sLRLastStatusIDs varchar(max),@sDeletedGcRowIds varchar(max),@sAddedGCRowIds varchar(max),@JsonData varchar(max),@finYearID int
, @LoginGodownId int=null,@ApproveRowid int=null
)                             
   
as                                      
begin      
  

  ---Approve challenapprovestatus start logic-------
 declare @ApprovechallenRowId int = dbo.rwf_fn_getAppListElmRowId('CS_APPROVE_STATUS','APPROVE');           
  declare @InitiatedchallenRowId int = dbo.rwf_fn_getAppListElmRowId('CS_APPROVE_STATUS','INITIATE');  


IF (@ApproveRowid > 0 )
BEGIN
    UPDATE TBL_CHALLEN_HEAD_SALES
    SET approvestatus2applist = @ApprovechallenRowId
    WHERE row_id = @ApproveRowid and approvestatus2applist =@InitiatedchallenRowId and isFinal=1 ;
END

DECLARE @IsApproveRequired INT = 0 ,@ISApproveFromScreen int=0;

SET @IsApproveRequired = isnull((SELECT def_value 
                          FROM tbl_app_config_var 
                          WHERE var_name = 'LGT_IS_APPROVE_REQUIRED'),0);

IF EXISTS (
    SELECT 1
    FROM TBL_CHALLEN_HEAD_SALES
    WHERE approvestatus2applist = @ApproveChallenRowId
      AND row_id = @ChHDID
)
BEGIN
    SET @ISApproveFromScreen = 1;
END
ELSE
BEGIN
    SET @ISApproveFromScreen = 0;
END
---Approve challenapprovestatus end logic-------
 -----------------INSERT ZERO FRT IF NO CHARGE HEAD FOUND----------------------  
  
 declare @notexist as int =isnull((  
 select tbl_lr_head.row_id from tbl_lr_head with (nolock) where         lr_payment_type2app_elm=268435463   and row_id in (select chal_for2challr_head from TBL_CHALLEN_DETAILS_SALES with (nolock)   where chal_for2chal_head =@ChHDID )    and row_id not in 
 (select chal_for2challr_head from TBL_CHALLEN_CHARGES_SALES  with (nolock) where   
 chal_chrg_bp2app_elm=268435565 and chal_for2chal_head =@ChHDID)),0)
 --and row_id not in (Select ts_det2lr_head from TBL_TEMPOSHEET_DET )   
 if @notexist >0  
begin   
 insert into TBL_CHALLEN_CHARGES_SALES   
  (row_id, charges_amount, chal_charges2charg_head,chal_for2chal_head,  
  chal_chrg_bp2app_elm,chal_for2challr_head,createdate,updatedate,_f_row_id,_f_obj_id)    
  select (NEXT VALUE FOR seq_CHALLEN_CHARGES_SALES) , amount,  
  lr_chrg_hd2chrg_hd,@ChHDID, lr_chrg_bp2app_elm  
  ,lr_chrg_item2lr_head, getdate(), getdate(),@ChHDID,1001    
  from tbl_lr_charges  with (nolock)  
  where lr_chrg_item2lr_head =@notexist and lr_chrg_bp2app_elm =268435565  
  
end  
   
 If not exists (select row_id from TBL_CHALLEN_CHARGES_SALES where chal_for2chal_head=@ChHDID)  
 Begin  
  declare @nChargeRowId int, @nLrRowId int, @billing_bp int ;  
  SELECT @nChargeRowId= NEXT VALUE FOR seq_CHALLEN_CHARGES_SALES ;  
            
  EXEC [Usp_Getapp_list_elm] 'BILLING_BP', 'LR_BUSINESS_PROCESS',@billing_bp output   
    
  select @nLrRowId=cast( isnull(item,0) as int) from dbo.SplitString(@sAddedGCRowIds,',')  
  
  insert into TBL_CHALLEN_CHARGES_SALES (row_id, charges_amount, chal_charges2charg_head,chal_for2chal_head,chal_chrg_bp2app_elm,chal_for2challr_head,createdate,updatedate,_f_row_id,_f_obj_id)  
  values (@nChargeRowId, 0, (select row_id from tbl_chrg_head where chrg_code ='@FRT'), @ChHDID,@billing_bp,@nLrRowId, getdate(), getdate(),@ChHDID,1001)  
  
 end  
 -----------------------------------------------------------------------------------  
 declare @Debit_RowID int = dbo.rwf_fn_getAppListElmRowId('VOUVHER_TYPE','DEBIT');           
 declare @Credit_RowID int = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CREDIT');           
          
--Declare @Debit_RowID int,@Credit_RowID int;                    
----set @Debit_RowID=268435687; set @Credit_RowID=268435634;                
--EXEC [Usp_Getapp_list_elm] 'CREDIT', 'BILL_RECEIPT_TYPES',@Credit_RowID output                  
--EXEC [Usp_Getapp_list_elm] 'DEBIT', 'VOUVHER_TYPE',@Debit_RowID output                    
Declare @CSAmount float ,@CSNumber varchar(50),@ChequeNumber varchar(50),@ChequeDate datetime2,                                      
@vmaster2vouchertype int,@vch_doc_type2app_elm int,@f_obj_id int,@f_row_id int,                                      
@vch_remarks varchar(max),@csDate datetime2,@series_id varchar(150),@Total_Received_Amount float,@CSTDS float,@CSDeduction float,                                      
@receiptmode2AppElm int,@MOP varchar(150),@CSBankID int,@CSCGST float,@CSSGST float,@CSIGST float, @siteid int,@IsFinal int                                      
set @siteid =1                            
declare @branches2ledgers int;                          
select top 1  @branches2ledgers=branches2ledgers from tbl_branch with (nolock) where row_id =@LoginBranchID                          
                                   
set @f_obj_id=1001                                      
set @f_row_id =@ChHDID                                      
--set @vch_status2app_elm=268435547                      
--EXEC [Usp_Getapp_list_elm] 'ACTIVE', 'OBJECT_STATUS',@vch_status2app_elm output             
        
 declare @vch_status2app_elm int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');          
        
 declare @ChlnType as varchar(20),@chltyperowid as int          
  select @ChlnType = elm.name ,@chltyperowid = elm.row_id from tbl_app_list_elm elm , tbl_app_list e           
  where e.row_id = elm.list_elm2app_list           
  and elm.elm_ref ='CASHINVOICE' and e.list_ref ='CHALLEN_TYPE'                 
                                       
            
 set  @vch_doc_type2app_elm = @chltyperowid        
--select @vch_doc_type2app_elm=row_id from TBL_APP_LIST_ELM with(nolock) where elm_ref = 'CASHINVOICE'                                      
select @vmaster2vouchertype=row_id  from TBL_VOUCHERTYPE with(nolock) where vt_name='Receipt'                       
     
	declare @DELIVERED int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DELIVERED');

   IF(@sAddedGCRowIds<>'')                                      
   BEGIN                                      
		 declare @tAddedLr table (id int, lr_row_id int); declare @nRowCount int, @nIndex int=1;      
         insert into @tAddedLr select ROW_NUMBER() over( order by item asc) AS Id,  cast( isnull(item,0) as int) as lr_row_id 
								from dbo.SplitString(@sAddedGCRowIds,',')
		 select @nRowCount = @@ROWCOUNT;
		while 	(@nIndex <= @nRowCount) 
			begin 	
				print  'cs added lr count' + cast( @nRowCount as varchar) + ' Index ' + cast(@nIndex as varchar)
				select @nLrRowId = lr_row_id from @tAddedLr where id= @nIndex;
				
				set @nIndex=@nIndex+1;

				print 'Added CS LR - ' + cast(@nLrRowId as varchar);

				update TBL_LR_HEAD set lr_ops_status2app_elm=@DELIVERED , OPS_STATUS=@DELIVERED where row_id = @nLrRowId;

				exec lgt_sp_upsert_lr_tracking @nLrRowId,@DELIVERED,@ChHDID,'CS',@LoginBranchID,@LoginUserID;
			
			
			END
    END                                      
                                     
                        
if(@isNew=1)                                      
begin                                      
		DECLARE @getCashNumber VARCHAR(150); 
		 DECLARE @docTypeRowId INT;
			SELECT @docTypeRowId = row_id 
			FROM TBL_DOCUMENT_TYPES 
			WHERE doc_type = 'CASHINVOICE';
		EXEC lgt_sp_GetCashInvoiceNumber  @LoginBranchID, @LoginGodownId  , @getCashNumber output                       
		update TBL_CHALLEN_HEAD_SALES set challen_id=@getCashNumber,         
		chal_type2app_elm=@chltyperowid, chal_sale_sub_type=@ChlnType, chal_doc_type2app_elm =
		 @docTypeRowId,challen_god2godown=@LoginGodownId , _F_OBJ_ID = 1001,_f_row_id=@ChHDID,approvestatus2applist=@InitiatedchallenRowId
		 where row_id=@ChHDID;     
end                      
                      
select @CSCGST=ISNULL(CGST,0),@CSSGST=ISNULL(SGST,0),@CSIGST=ISNULL(IGST,0),@CSBankID=ISNULL(bank2Ledger,0),@receiptmode2AppElm=receiptmode2AppElm,@CSTDS=ISNULL(TDS,0),@CSDeduction=ISNULL(Deduction,0),@Total_Received_Amount=Total_Received_Amount,        
 
@csDate=create_dt, @CSAmount=ISNULL(total_amount,0),@CSNumber=ISNULL(challen_id,''),                  
@ChequeNumber=transaction_id,@ChequeDate=transaction_date,@IsFinal=isnull(isFinal,0) from TBL_CHALLEN_HEAD_SALES with(nolock) where row_id=@ChHDID              
--set @vch_remarks= 'CS Number: ' +@CSNumber+' ; CS Amount: '+cast(@CSAmount as varchar(20))+';';                                      
select @MOP=elm_ref from TBL_APP_LIST_ELM with(nolock) where row_id=@receiptmode2AppElm       

   --arc-2-2-25     
  update TBL_CHALLEN_HEAD_SALES set isFinal = @IsFinal where row_id = @ChHDID    
  update TBL_settlement_detail set settlement_by = @receiptmode2AppElm where challen2challen_head = @ChHDID      
  --arc-2-2-25    
   update TBL_CHALLEN_DETAILS_SALES set CSAmount =  isnull(AdditionalCharges,0)   
   , RecievedAmount =isnull( BookingAmount,0) +isnull(AdditionalCharges,0) - isnull(Deduction,0)  
   where  chal_for2chal_head = @ChHDID and CSAmount <>isnull( BookingAmount,0) +isnull(AdditionalCharges,0)  
    
	
  if @MOP not in ('CASH','CREDIT') begin
	set @csDate =(select  transaction_date from tbl_challen_head_sales where
	row_id = @ChHDID and @IsFinal =1)  
	update TBL_CHALLEN_HEAD_SALES set create_dt = @csDate where row_id = @ChHDID  and @IsFinal =1
end
 

if(@MOP <> 'CREDIT')                                      
begin                                      
             
 --Is Final Start            
            
 --if @IsFinal=1  
  if (@IsApproveRequired=0 and @IsFinal=1) or (@IsApproveRequired=1 and  @ISApproveFromScreen = 1 and @IsFinal=1)

 begin            
            
    DECLARE @GCno VARCHAR(MAX)='' ,  @fobjidchallen int=-1, @frowidchallen int=-1, @vmaster_row_id int;                    
                   
    select  @GCno=COALESCE(@GCno + ', ', '') + LH.lr_id 
		from TBL_CHALLEN_DETAILS_SALES CDS with(nolock)                                
			 inner join TBL_LR_HEAD LH with(nolock) on LH.row_id=CDS.chal_for2challr_head                                
    where CDS.chal_for2chal_head=@ChHDID                        
                                
    set @vch_remarks= 'CS Number: ' +@CSNumber+' ; CS Amount: '+cast(@CSAmount as varchar(20))+' ; GC No: '+cast(@GCno as varchar(max))+';';            
      
      
		select @fobjidchallen= _f_obj_id,  @frowidchallen= _f_row_id  from TBL_CHALLEN_HEAD_SALES where row_id=@ChHDID      
		     
            
      
  DECLARE @getSeriesId VARCHAR(20);  
  declare @nGenerateSeries int = 1 

  --EXEC lgt_sp_GetSeriesNumber  @LoginBranchID,@getSeriesId output  
  while (@nGenerateSeries > 0) -- this blok is to avoid duplicate series number error
		begin
			EXEC lgt_sp_GetSeriesNumber  @LoginBranchID,@getSeriesId output
			select @nGenerateSeries = count(1) from tbl_vmaster where series_id =@getSeriesId
			  set @series_id=@getSeriesId     

		end

	  DECLARE @ExistingVmasterId INT;

    --SELECT TOP 1 @ExistingVmasterId = row_id
    --FROM TBL_VMASTER WITH (NOLOCK)
    --WHERE _f_row_id = @ChHDID AND _f_obj_id = @fobjidchallen;

   
	SELECT TOP 1 @ExistingVmasterId = row_id FROM TBL_VMASTER WITH (NOLOCK) WHERE
	_f_row_id = @frowidchallen AND _f_obj_id = @fobjidchallen;
   IF @ExistingVmasterId IS NULL
    BEGIN
        EXEC lgt_sp_CreateRowID 1, 133, @vmaster_row_id OUTPUT;

        INSERT INTO TBL_VMASTER
        (row_id, vch_date, vch_remarks, chqno, create_date, chqdate, doc_num,
         vmaster2vouchertype, vmaster2branch, vmaster2busdept, vch_createdfor2bus_acc,
         vch_createdby2user, vch_belongs2fin_year, vch_status2app_elm, series_id,
         vch_doc_type2app_elm, is_edit, _f_row_id, _f_obj_id, APIEntry)
        VALUES
        (@vmaster_row_id, @csDate, @vch_remarks, @ChequeNumber, GETDATE(), @ChequeDate,
         @CSNumber, @vmaster2vouchertype, @LoginBranchID, @LoginDeptID, @LoginAccountID,
         @LoginUserID, @finYearID, @vch_status2app_elm, @series_id, @vch_doc_type2app_elm,
         0, @f_row_id, @f_obj_id, 0);
    END
    ELSE
    BEGIN
        SET @vmaster_row_id = @ExistingVmasterId;

        UPDATE TBL_VMASTER
        SET vch_remarks = @vch_remarks,
            chqno = @ChequeNumber,
            chqdate = @ChequeDate
        WHERE row_id = @ExistingVmasterId;

        DELETE FROM TBL_VOUCHER_DETAIL WHERE voucherdetail2vmaster = @ExistingVmasterId;
    END

    -- Now continue with voucher detail inserts (they will use @vmaster_row_id)
    -- Debit & Credit parts (same as your code)
--END
--    insert into TBL_VMASTER (row_id,vch_date,vch_remarks,chqno,create_date,chqdate,doc_num,vmaster2vouchertype,vmaster2branch,vmaster2busdept,vch_createdfor2bus_acc,vch_createdby2user,vch_belongs2fin_year,vch_status2app_elm,series_id,vch_doc_type2app_elm 
    
--,  is_edit,_f_row_id,_f_obj_id,APIEntry)                                      
--     values (@vmaster_row_id,@csDate,@vch_remarks,@ChequeNumber,GETDATE(),@ChequeDate,@CSNumber,@vmaster2vouchertype,                  
--   @LoginBranchID,@LoginDeptID,@LoginAccountID,@LoginUserID,@finYearID,@vch_status2app_elm,@series_id,@vch_doc_type2app_elm,0,                  
--   @f_row_id,@f_obj_id,0)                                      
                                   
                  
                                      
      -- debit part start                                      
--------------------------------------------------------                                      
-----SQL Script to generate voucher datsil row_id                             
  declare @vdetails_row_id    as [int]          
  exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output                                    
        
     --select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                     
     --  update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                   
     --  select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                                      
    declare @voucherdetail2ledgers int                                      
    if(@MOP='CASH')                                      
    begin                                      
   set @voucherdetail2ledgers=@branches2ledgers                                      
    end                                      
    else                                      
    begin                                      
     set @voucherdetail2ledgers=@CSBankID                                      
    end                                      
                
    insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                      
    values (@vdetails_row_id,@Total_Received_Amount,@vmaster_row_id,@voucherdetail2ledgers,@Debit_RowID,'Debit')                                      
                                         
   if(@CSTDS <> 0)                                      
    begin              
          exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output                                                                                                                
                                      
		select top 1 @voucherdetail2ledgers=ISNULL(chrg_expenses2ledger,0) from TBL_CHRG_HEAD with(nolock) where chrg_code='@TDS'                                      
                                           
                                      
   insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                      
   values (@vdetails_row_id,@CSTDS,@vmaster_row_id,@voucherdetail2ledgers,@Debit_RowID,'Debit')                                      
    end                                  
                                      
    if(@CSDeduction <> 0)                                      
    begin                                      
         exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output                                                                                                           
		select top 1 @voucherdetail2ledgers=ISNULL(chrg_expenses2ledger,0) from TBL_CHRG_HEAD with(nolock) where chrg_code in ('@DED','@DCT'       )                               
                                           
                                      
	   insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                      
	   values (@vdetails_row_id,@CSDeduction,@vmaster_row_id,@voucherdetail2ledgers,@Debit_RowID,'Debit')                                      
    end                                      
    -- debit part end                                      
                                      
    --credit part start                                      
    if @CSCGST <> 0                                      
    begin           
		exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output        
  
		select top 1 @voucherdetail2ledgers=ISNULL(chrg_income2ledger,0) from TBL_CHRG_HEAD with(nolock) where chrg_code='@CGS'                                      
                                      
	   insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)        
	   values (@vdetails_row_id,@CSCGST,@vmaster_row_id,@voucherdetail2ledgers,@Credit_RowID,'Credit')                                      
    end                                      
                                      
      if @CSSGST <> 0                                      
		begin            
			exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output        
			select top 1 @voucherdetail2ledgers=ISNULL(chrg_income2ledger,0) from TBL_CHRG_HEAD with(nolock) where chrg_code='@SGS'                                      
                                      
			insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                      
			values (@vdetails_row_id,@CSSGST,@vmaster_row_id,@voucherdetail2ledgers,@Credit_RowID,'Credit')                                      
		end                                      
                                      
     if @CSIGST <> 0                                      
		begin                                      
                                        
			exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output                             
			select top 1 @voucherdetail2ledgers=ISNULL(chrg_income2ledger,0) from TBL_CHRG_HEAD with(nolock) where chrg_code='@IGS'                                      
                                      
		   insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                      
		   values (@vdetails_row_id,@CSIGST,@vmaster_row_id,@voucherdetail2ledgers,@Credit_RowID,'Credit')                                      
		end                                      
                                      
    --charge insert start                                      
                                      
    declare @nchrgCounts int = 0, @nchrgIndex int = 0                                      
                                      
      declare @aChrgeRowIds table (                                          
								   chrg_index int,                                      
								   chrg_row_id int primary key,                                          
								   chrg_amt float                                       
								   );                                       
                   
       declare @booking_bp as  int,@Addlr_payment_type2app_elm int             
       EXEC [Usp_Getapp_list_elm] 'BOOKING_BP', 'LR_BUSINESS_PROCESS',@booking_bp output               
              
     --select top 1 @TO_PAY_row_id=row_id from TBL_APP_LIST_ELM with(nolock) where elm_ref='TO_PAY'               
      declare @TO_PAY_row_id int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','TO_PAY');        
         
	   declare @olddata as int      
		select @olddata =isnull( lr_chrg2chrg_tmpl,0) ,---@olddata =0 is new entry, 1 is old entry      
		@Addlr_payment_type2app_elm = lr.lr_payment_type2app_elm from tbl_lr_head lr ,             
		TBL_CHALLEN_DETAILS_SALES cd             
		where cd.chal_for2challr_head = lr.row_id and cd.chal_for2chal_head =@ChHDID            
          
      
       
      
 if @TO_PAY_row_id =@Addlr_payment_type2app_elm             
 begin            
  if @olddata = 1 --before migration gc entry      
 begin      
   insert into @aChrgeRowIds (chrg_index,chrg_row_id,chrg_amt)                                                  
  select  row_number() over(order by isnull(b.debitledger,0) asc) as row_num,            
    isnull(b.debitledger,0) ,sum(charges_amount)                                           
    from TBL_CHALLEN_CHARGES_SALES  ccS with(nolock) inner join TBL_CHALLEN_HEAD_SALES s             
    on s.row_id = ccs.chal_for2chal_head inner join TBL_BRANCH_LINKING b  on b.branch_rowid =             
    s.chal_createdby2branch                      
    where ccS.chal_for2chal_head=@ChHDID and chal_chrg_bp2app_elm = @booking_bp            
    group by  isnull(b.debitledger,0)            
  end      
  else      
  begin ---for new gc entry      
   declare @CRLedger as int      
    set @CRLedger =     
 (select def_Value from TBL_APP_CONFIG_VAR  with (nolock) where var_name ='ADHOCK')    
 --(select def_Value from TBL_APP_CONFIG_VAR  with (nolock) where var_name ='TOPAY_INCOME_LEDGER')            
            
   insert into @aChrgeRowIds (chrg_index,chrg_row_id,chrg_amt)                                                  
    select  row_number() over(order by @CRLedger asc) as row_num,            
    @CRLedger ,sum(charges_amount)                                           
    from TBL_CHALLEN_CHARGES_SALES  ccS with(nolock)        
    where ccS.chal_for2chal_head=@ChHDID and chal_chrg_bp2app_elm = @booking_bp            
           
  end      
  -------------------      
      
   set @nchrgCounts = isnull((select count(*) from @aChrgeRowIds),0);             
            
   insert into @aChrgeRowIds (chrg_index,chrg_row_id,chrg_amt)                                                  
      select  row_number() over(order by crgh.chrg_income2ledger asc) +@nchrgCounts as row_num,            
     crgh.chrg_income2ledger ,            
     sum(charges_amount)                                           
   from TBL_CHALLEN_CHARGES_SALES  ccS with(nolock)                                                
   inner join TBL_CHRG_HEAD crgh with(nolock) on ccS.chal_charges2charg_head=crgh.row_id                                                
   where ccS.chal_for2chal_head=@ChHDID and chal_chrg_bp2app_elm not in ( @booking_bp)            
   group by crgh.chrg_income2ledger             
              
              
    set @nchrgCounts = (select count(*) from @aChrgeRowIds);             
            
 end            
 else      --if Paid credit to charge heads , no change for old/new entries      
       
 begin          
  insert into @aChrgeRowIds (chrg_index,chrg_row_id,chrg_amt)                                        
   select row_number() over(order by crgh.chrg_income2ledger asc) as row_num, crgh.chrg_income2ledger ,sum(charges_amount)                                        
   from TBL_CHALLEN_CHARGES_SALES  ccS with(nolock)                                      
   inner join TBL_CHRG_HEAD crgh with(nolock) on ccS.chal_charges2charg_head=crgh.row_id                                      
   where ccS.chal_for2chal_head=@ChHDID group by crgh.chrg_income2ledger                                       
   set @nchrgCounts = @@rowcount;                                        
   set @nchrgIndex = 1;                   
  end            
   print 'While @aChrgeRowIds'          
 while (@nchrgIndex <= @nchrgCounts)                                       
  begin                                        
  Declare @chrgAmtvd float;                                      
  exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output          
   set @chrgAmtvd =0             
   set @voucherdetail2ledgers =0            
            
 select top 1 @voucherdetail2ledgers=ISNULL(chrg_row_id,0),@chrgAmtvd=ISNULL(chrg_amt,0) from @aChrgeRowIds where chrg_index=@nchrgIndex                                      
  if(@chrgAmtvd > 0)                              
  begin          
   insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                      
   values (@vdetails_row_id,@chrgAmtvd,@vmaster_row_id,@voucherdetail2ledgers,@Credit_RowID,'Credit')                                      
  end             
              
  set @nchrgIndex=@nchrgIndex+1;                
            
   end                                      
                                      
    --charge insert end                                      
                                      
    --credit part end              
            
            
 end            
        
  skip_posting:      
        
 --is Final End            
            
                      
                             
if(@sDeletedGcRowIds <> '')                            
 begin                            
  -- delete LR status reverse start                  
                      
	if(@JsonData <> '')                                          
	 begin                                          
	  -- delete LR status reverse start                                          
                        
	DECLARE @lr_data TABLE (     LrRowId INT,     StatusRowId INT,     DbAction VARCHAR(10) );                        
                        
	INSERT INTO @lr_data (LrRowId, StatusRowId, DbAction) SELECT LrRowId, StatusRowId, DbAction FROM OPENJSON(@JsonData) WITH (     LrRowId INT '$.LrRowId',     StatusRowId INT '$.StatusRowId',     DbAction VARCHAR(10) '$.DbAction' );                        
                        
	update a  set a.lr_ops_status2app_elm=b.StatusRowId  from tbl_lr_head a inner join @lr_data b on a.row_id = b.LrRowId and DbAction='Delete'                        
                                 
	 -- delete LR status reverse End                                          
	 end                             
                            
 -- delete LR status reverse End                            
 end                            
                            
end                                      
end                                      
---end proc                   

go