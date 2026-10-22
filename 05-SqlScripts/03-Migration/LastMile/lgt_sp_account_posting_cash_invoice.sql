 
 if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_account_posting_cash_invoice') and type = 'P')
begin
   drop procedure lgt_sp_account_posting_cash_invoice;
end

go        
 
 
create proc [dbo].[lgt_sp_account_posting_cash_invoice]                                     
(@ChHDID int,@LoginBranchID int,@LoginAccountID int,@LoginUserID int,@LoginDeptID int,@isNew int,@finYearID int
, @LoginGodownId int=null,@ApproveRowid int=null
)                             
   
as                                      
begin 
declare @bIsCallNewRefinedNumScheme bit = isnull(
			(select cast(def_value as bit) from tbl_app_config_var where upper(var_name) = 'RWF_REFINED_MIGRATED_NUM_SCHEME'),
		0);
   DECLARE @IsApproveRequired INT = 0 ,@ISApproveFromScreen int=0;  
  
SET @IsApproveRequired = isnull((SELECT def_value   
                          FROM tbl_app_config_var   
                          WHERE var_name = 'LGT_IS_APPROVE_REQUIRED'),0); 
   declare @paymodecashRoWid int = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CASH');             

  declare @paymodecash int;
  select @paymodecash=isnull(receiptmode2AppElm,0) from TBL_CHALLEN_HEAD_SALES where row_id=@ChHDID;

  if(@paymodecash=@paymodecashRoWid and(@ApproveRowid=-1 or @ApproveRowid is null) and @IsApproveRequired=1)
  begin
  set @ApproveRowid=@ChHDID;
  end


 declare @ApprovechallenRowId int = dbo.rwf_fn_getAppListElmRowId('CS_APPROVE_STATUS','APPROVE');           
  declare @InitiatedchallenRowId int = dbo.rwf_fn_getAppListElmRowId('CS_APPROVE_STATUS','INITIATE');  


IF (@ApproveRowid > 0 )
BEGIN
    UPDATE TBL_CHALLEN_HEAD_SALES
    SET approvestatus2applist = @ApprovechallenRowId
    WHERE row_id = @ApproveRowid and (approvestatus2applist =@InitiatedchallenRowId  or approvestatus2applist is null ) 
	and isFinal=1 ;
END

--DECLARE @IsApproveRequired INT = 0 ,@ISApproveFromScreen int=0;

--SET @IsApproveRequired = isnull((SELECT def_value 
--                          FROM tbl_app_config_var 
--                          WHERE var_name = 'LGT_IS_APPROVE_REQUIRED'),0);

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
 declare @Debit_RowID int = dbo.rwf_fn_getAppListElmRowId('VOUVHER_TYPE','DEBIT');           
 declare @Credit_RowID int = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CREDIT');           
          
                   
Declare @CSAmount float ,@CSNumber varchar(50),@ChequeNumber varchar(50),@ChequeDate datetime2,                                      
@vmaster2vouchertype int,@vch_doc_type2app_elm int,@f_obj_id int,@f_row_id int,                                      
@vch_remarks varchar(max),@csDate datetime2,@series_id varchar(150),@Total_Received_Amount float,@CSTDS float,@CSDeduction float,                                      
@receiptmode2AppElm int,@MOP varchar(150),@CSBankID int,@CSCGST float,@CSSGST float,@CSIGST float, @siteid int,@IsFinal int                                      
set @siteid =1                            
declare @branches2ledgers int;    

         set @branches2ledgers =0;             
  

DECLARE @GodownWiseCashLedger INT = 0  
  
SET @GodownWiseCashLedger = isnull((SELECT def_value   
                          FROM tbl_app_config_var   
                          WHERE var_name = 'LGT_IS_GODOWNWISE_CASHLEDGER'),0);  
	 
	 					  
	 IF @GodownWiseCashLedger = 1 
  BEGIN                          
	select top 1  @branches2ledgers=ISNULL(branches2ledgers,0) from tbl_branch with (nolock) where row_id =@LoginGodownId --@LoginBranchID                            
  END
  
  					                                            
   IF @branches2ledgers = 0 
  BEGIN                                      
  select top 1  @branches2ledgers=branches2ledgers from tbl_branch with (nolock) where row_id =@LoginBranchID                                            
    END 
	

                        
      declare @PaymentType int ;
	  select @PaymentType= receiptmode2AppElm,@f_obj_id=isnull(_f_obj_id,1001)
	  ,@f_row_id= isnull(_f_row_id,@ChHDID) from tbl_challen_head_sales where row_id=@ChHDID
--set @f_obj_id=1001                                      
--set @f_row_id =@ChHDID                                      
             
        
 declare @vch_status2app_elm int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');          
        
 declare @ChlnType as varchar(20),@chltyperowid as int          
  select @ChlnType = elm.name ,@chltyperowid = elm.row_id from tbl_app_list_elm elm , tbl_app_list e           
  where e.row_id = elm.list_elm2app_list           
  and elm.elm_ref ='CASHINVOICE' and e.list_ref ='CHALLEN_TYPE'                 
                                       
            
 set  @vch_doc_type2app_elm = @chltyperowid        
--select @vch_doc_type2app_elm=row_id from TBL_APP_LIST_ELM with(nolock) where elm_ref = 'CASHINVOICE'                                      
select @vmaster2vouchertype=row_id  from TBL_VOUCHERTYPE with(nolock) where vt_name='Receipt'                       
     
	declare @DELIVERED int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DELIVERED');
select @CSCGST=ISNULL(CGST,0),@CSSGST=ISNULL(SGST,0),@CSIGST=ISNULL(IGST,0),@CSBankID=ISNULL(bank2Ledger,0),@receiptmode2AppElm=receiptmode2AppElm,@CSTDS=ISNULL(TDS,0),@CSDeduction=ISNULL(Deduction,0),@Total_Received_Amount=Total_Received_Amount,        
 
@csDate=create_dt, @CSAmount=ISNULL(total_amount,0),@CSNumber=ISNULL(challen_id,''),                  
@ChequeNumber=transaction_id,@ChequeDate=transaction_date,@IsFinal=isnull(isFinal,0) from TBL_CHALLEN_HEAD_SALES with(nolock) where row_id=@ChHDID              
                                    
select @MOP=elm_ref from TBL_APP_LIST_ELM with(nolock) where row_id=@receiptmode2AppElm  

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
	_f_row_id = @frowidchallen AND _f_obj_id = @fobjidchallen and   vmaster2vouchertype=@vmaster2vouchertype;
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

                                       
                             
  declare @vdetails_row_id    as [int]          
  exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output                                    
        
                                    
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
             
            if not exists (select 1 from TBL_LEDGERS where row_id=@CRLedger)
			            THROW 51004, 'ledger not found in ledger master for ADHOCK app variable.', 1;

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
  --if not exists (select 1 from TBL_LEDGERS where row_id=@voucherdetail2ledgers)
  -- THROW 51001, 'Credit ledger not Availlble in ledger master.', 1;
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
 end
 go