  if exists (select 1 from sys.all_objects where lower(name) = lower('lgt_GCwise_CashinvoicePosting') and type = 'P')
	drop procedure lgt_GCwise_CashinvoicePosting;

go                                           
          
create proc [dbo].[lgt_GCwise_CashinvoicePosting]                            
--declare                        
@sAddedGCRowIds int-- =812421947                       
as                          
begin                         
        begin try                
DECLARE                         
@LoginBranchID int ,                        
@tdate datetime,                        
@LoginAccountID int,                        
@BookingAmount float=0,                     
@LRpaytype int,   
@LrReceiptMode int,
@LoginDeptID int ,                        
@LoginUserID int ,                        
@_f_object_id int =20  ,                        
@vmaster2vouchertype int ,                        
@lr_id varchar(20),                          
@debitLedgerrowid int,                      
@vch_remarks   varchar(200)   ,                                                          
@nChallenHead_RowId int  ,@tobranchrowid int   , @olddata int  ,@lrfmcust  int                  
  ,@chqdate datetime, @chqno varchar(20)     ,@lr_gdnbranch as int ,@paymode as int              
                   
 select @tdate = creation_dt,@LoginBranchID = lr_frm2branch,@LoginAccountID = lr_created_for2account    ,@LrReceiptMode=lr_reciptmode2app_elm                     
   , @LoginDeptID =lr_created2bus_dept,@LoginUserID = lr_create2user,                        
    @LRpaytype= lr_payment_type2app_elm   ,@lr_id = lr_id   ,@tobranchrowid = lr_to2branch                    
 , @olddata =isnull( lr_chrg2chrg_tmpl,0),@debitLedgerrowid = isnull(lr_bank2ledger,0) -- 0 for new data.. 1 for old (before migrtion) data                
 ,@lr_gdnbranch = isnull(lr_gdn2branch,0)        
 ,@chqno=chequeNo,@chqdate=cheque_dt    , @lrfmcust = lr_franchise2bus_cust ,@paymode =lr_reciptmode2app_elm    
 from tbl_lr_head  where row_id = @sAddedGCRowIds        
       
           --insert into cs_series_log_lr values( @LoginBranchID,@lr_gdnbranch,@sAddedGCRowIds)         
      
     --select * from  cs_series_log_lr      
     --select lr_gdn2branch ,* from tbl_lr_head where lr_id in ('CHD0084261' )      
      
      
      
      
      
  if @olddata =1 -- for old data logic                
  begin                
 goto NoPosting                
  end                
        
       
 if isnull(@lrfmcust,0) >0       
 begin      
 --FM lrs      
 exec [lgt_GCwise_CashinvoicePosting_ForFM] @sAddedGCRowIds      
 goto NoPosting         
 end           
             
   Declare @To_branchname as varchar(150) = (select branch_name from tbl_Branch with (nolock) where row_id  = @tobranchrowid)          
          
                
 declare @booking_bp int = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','BOOKING_BP');                     
 declare @TOPAYtype int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','TO_PAY');                      
 declare @PAIDpaytype int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','PAID');                      
 declare @vch_status2app_elm int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');                      
 declare @Debit_RowID int = dbo.rwf_fn_getAppListElmRowId('VOUVHER_TYPE','DEBIT');                     
 declare @Credit_RowID int = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CREDIT');                     
 declare @Cash_RowID int = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CASH');                     
              
     
  
 select @BookingAmount = (select sum(amount) from tbl_lr_Charges with (nolock) where                        
  lr_chrg_item2lr_head =@sAddedGCRowIds and lr_chrg_bp2app_elm =@booking_bp)                        
                         
                        
  declare @lrc as table                         
  (lrrowid int,                         
  lr_chargeheadrowid int,                        
  lrchrgamt float,                         
  LedgerRowid int,                        
  rowindex int identity(1,1) )                        
                        
 insert into @lrc                         
  select                         
   tlrc.lr_chrg_item2lr_head ,                         
   tlrc.lr_chrg_hd2chrg_hd ,                        
   sum(amount) as amt,                        
   isnull(chrg.chrg_income2ledger,0)                        
      from tbl_lr_Charges tlrc with (nolock)                        
   inner join TBL_CHRG_HEAD chrg with (nolock) on chrg.row_id = tlrc.lr_chrg_hd2chrg_hd                        
   where tlrc.lr_chrg_item2lr_head = @sAddedGCRowIds and tlrc.lr_chrg_bp2app_elm = @booking_bp                        
   group by  lr_chrg_item2lr_head , lr_chrg_hd2chrg_hd,isnull(chrg.chrg_income2ledger,0)       
                        
   declare @cntlrc as int, @startcnt as int =1                        
   set @cntlrc = (select count(*) from @lrc)                        
                        
                        
  declare @ChlnType as varchar(20),@chltyperowid as int                        
  select @ChlnType = elm.name ,@chltyperowid = elm.row_id from tbl_app_list_elm elm , tbl_app_list e                         
  where e.row_id = elm.list_elm2app_list                         
  and elm.elm_ref ='CASHINVOICE' and e.list_ref ='CHALLEN_TYPE'                         
  --select @ChlnType,@chltyperowid                   
                      
 begin                        
   
 declare @isfinal_on as int =1  
  
 if  @Cash_RowID <>@paymode --only for chq    
 begin   
   set @isfinal_on=isnull((select isnull(def_value ,0) from tbl_app_config_Var  
  where var_name ='IsFinalTickForPaidGC'),0)  
 end  
                        
  declare @chrowid int                         
 select @chrowid = (select top 1 row_id from [TBL_CHALLEN_HEAD_SALES] where                         
   _f_obj_id = 20 and _f_row_id =@sAddedGCRowIds and chal_sale_sub_type = @ChlnType                        
    and chal_type2app_elm= @chltyperowid )                        
 if   exists(select top 1 row_id from  [TBL_CHALLEN_HEAD_SALES]  with(nolock)  where row_id =@chrowid)                                             
   begin                      
    delete from TBL_CHALLEN_HEAD_SALES where row_id = @chrowid   and row_id >0                      
    delete from TBL_CHALLEN_DETAILS_SALES where chal_for2chal_head = @chrowid  and row_id >0                      
    delete from TBL_CHALLEN_CHARGES_SALES where chal_for2chal_head = @chrowid and row_id >0                       
  end                        
                        
 if @PAIDpaytype = @LRpaytype --Paid posting and create CS                         
begin                  
 SELECT @nChallenHead_RowId=NEXT VALUE FOR seq_CHALLEN_HEAD_SALES;                           
 DECLARE @ChallenInvoice_No VARCHAR(150),@nBaseCounter int,@nserlen   int,@sPrefix varchar(10);                                                    
                      
  EXEC lgt_sp_GetCashInvoiceNumber  @LoginBranchID,@lr_gdnbranch, @ChallenInvoice_No output                         
  --EXEC [dbo].[lgt_sp_GetCashInvoiceNumber_ex] @LoginBranchID,1,@ChallenInvoice_No output,                        
  --@nBaseCounter output,@nserlen   output, @sPrefix    output                                 
                          
 INSERT INTO [dbo].[TBL_CHALLEN_HEAD_SALES]                                                    
  ([row_id],[challen_id],[create_dt],[total_amount],[chal_createdby2branch],[chal_createdfor2bus_acc]                        
  ,[chal_createdfor2bus_dept],[chal_createdby2user],[_f_row_id] ,[_f_obj_id],                        
  isFinal,chal_sale_sub_type,                        
  chal_type2app_elm,receiptmode2AppElm)                                                              
  values(@nChallenHead_RowId,@ChallenInvoice_No,@tdate,@BookingAmount, @LoginBranchID,                        
  @LoginAccountID ,@LoginDeptID,@LoginUserID,@sAddedGCRowIds,@_f_object_id,@isfinal_on,                        
  @ChlnType,@chltyperowid,@LrReceiptMode)                                                              
  --Insert in TBL_CHALLEN_HEAD_SALES End               
                               
  declare @ChallenDetail_RowId as int                        
  SELECT @ChallenDetail_RowId=NEXT VALUE FOR seq_CHALLEN_DETAILS_SALES ;                        
  INSERT INTO [dbo].[TBL_CHALLEN_DETAILS_SALES]                                                              
   ([row_id], [chal_for2chal_head],[chal_for2challr_head],[BookingAmount],[AdditionalCharges],                        
   [CSAmount], RecievedAmount, [createdate])                                                              
  values (@ChallenDetail_RowId,@nChallenHead_RowId, @sAddedGCRowIds,                        
  @BookingAmount,0,@BookingAmount,@BookingAmount, @tdate )                                                              
  --Insert in TBL_CHALLEN_DETAILS_SALES End                                       
                        
                        
                          
 set @startcnt   =1                        
  declare @Challencharges_RowId as int =0                        
  while @startcnt<= @cntlrc                          
  begin                        
    set @Challencharges_RowId   =0                        
    SELECT @Challencharges_RowId=NEXT VALUE FOR seq_CHALLEN_CHARGES_SALES ;                        
                        
    INSERT INTO [dbo].[TBL_CHALLEN_CHARGES_SALES]                        
    ( row_id ,charges_amount,chal_charges2charg_head, chal_for2chal_head,                        
    chal_chrg_bp2app_elm, chal_for2challr_head ,createdate ,_f_row_id ,_f_obj_id)                        
    select @Challencharges_RowId,  (lrchrgamt) ,tlrc.lr_chargeheadrowid, @nChallenHead_RowId                        
    , @booking_bp , @sAddedGCRowIds , getdate(),@sAddedGCRowIds , 20                        
    from  @lrc tlrc                         
    where   tlrc.lrrowid = @sAddedGCRowIds   and tlrc.rowindex = @startcnt                        
                            
                        
   set @startcnt = @startcnt +1                        
   end                        
                   
                   
                        
  select @vmaster2vouchertype  =  row_id from   TBL_VOUCHERTYPE with (nolock)  where vt_name ='Receipt'            
              
           
  set @debitLedgerrowid =   case when  isnull(@debitLedgerrowid,0)  =0 then                 
  isnull((select  branches2ledgers from tbl_branch with (nolock) where row_id = @LoginBranchID ) ,0) else @debitLedgerrowid end                       
                          
                        
                          
  set @vch_remarks= 'CS Number: ' +@ChallenInvoice_No+' ; CS Amount: '+ cast(@BookingAmount as varchar(20))                        
       +' ; GC No: '+cast(@lr_id as varchar(20))+' DelBranch:'+ @To_branchname +' ;';                          
                        
  --goto voucherposting                        
                        
   end                       
                        
end                        
             
     if @isfinal_on = 0 begin goto NoPosting end  
  
  
  
if @TOPAYtype = @LRpaytype --topay Voucher SALE posting                        
                       
begin                         
                         
  select @vmaster2vouchertype  =  row_id from   TBL_VOUCHERTYPE where vt_name ='Sales'                        
  set @vch_remarks= '  GC No: '+cast(@lr_id as varchar(20)) +' DelBranch:'+ @To_branchname +'  ;';             
              
  set @debitLedgerrowid =(select def_Value from TBL_APP_CONFIG_VAR  with (nolock) where var_name ='ADHOCK')            
  --isnull((select  link.debitledger from TBL_BRANCH_LINKING link where                        
  --link.branch_rowid = @tobranchrowid ) ,0)                        
                      
end                      
                    
                        
                    
                         
 declare @vchrowid int                         
 select @vchrowid = (select top 1 row_id from tbl_vmaster where                   
 _f_obj_id = 20 and _f_row_id =@sAddedGCRowIds and vch_doc_type2app_elm = @chltyperowid )                       
  --and vmaster2vouchertype= @vmaster2vouchertype )                        
 if   exists(select   row_id from  tbl_vmaster  with(nolock)  where row_id =@vchrowid)                                             
   begin                         
     delete from TBL_VOUCHER_DETAIL where                          
     exists (select row_id from tbl_vmaster v   with(nolock)  where  _f_obj_id = 20 and                        
  _f_row_id =@sAddedGCRowIds                         
  and vch_doc_type2app_elm = @chltyperowid --and vmaster2vouchertype= @vmaster2vouchertype                          
  and voucherdetail2vmaster =v.row_id and v.row_id >0)                        
                        
    delete   from tbl_vmaster where  _f_obj_id = 20 and _f_row_id =@sAddedGCRowIds                         
  and vch_doc_type2app_elm = @chltyperowid --and vmaster2vouchertype= @vmaster2vouchertype                         
  and  row_id >0                       
                        
  end                        
                    
if @LRpaytype in (@PAIDpaytype,@TOPAYtype)                         
                        
begin                        
VoucherPosting:                    
                    
                
  DECLARE @series_id VARCHAR(20);          
           
  EXEC lgt_sp_GetSeriesNumber  @LoginBranchID,@series_id output           
        
        
 declare  @vmaster_row_id  as [int]                            
 ----SQL Script to generate VMaster Row Id                                                    
 --select @vmaster_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 133                                                                                                                                 
 --      update tbl_rowids  set offset = offset +1  where tbl_id = 133                                                                             
 --      select @vmaster_row_id = POWER(2,28)*1 + isnull(@vmaster_row_id,1)                          
                       
  exec  lgt_sp_CreateRowID 1, 133,@vmaster_row_id output                   
                  
    insert into TBL_VMASTER (row_id,vch_date,vch_remarks, create_date ,doc_num,                        
   vmaster2vouchertype,vmaster2branch,vmaster2busdept,vch_createdfor2bus_acc,                        
   vch_createdby2user,vch_belongs2fin_year,vch_status2app_elm,series_id,vch_doc_type2app_elm                         
    ,  is_edit,_f_row_id,_f_obj_id,APIEntry,chqno,chqdate)                                                    
     values (@vmaster_row_id,@tdate,@vch_remarks, GETDATE() ,@lr_id,@vmaster2vouchertype,                                
    @LoginBranchID,@LoginDeptID,@LoginAccountID,@LoginUserID,0,                        
    @vch_status2app_elm,@series_id,@chltyperowid,0,                                
    @sAddedGCRowIds,20,0,@chqno,@chqdate)                                
                           
    declare @vdetails_row_id    as [int]                                                                                                                                     
     --select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                                   
     --  update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                                 
     --  select @vdetails_row_id = POWER(2,28)*1 + isnull(@vdetails_row_id,1)                         
      exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output                                             
 insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers, vch_amt_type2app_elm,narration)                                                    
     values (@vdetails_row_id,@BookingAmount,@vmaster_row_id, @debitLedgerrowid,@Debit_RowID,'Debit')                                                    
                           
 declare @lrc_ledgerwise as table                         
  (lrrowid int,                           
  lrchrgamt float,                         
  LedgerRowid int,                        
  rowindex int identity(1,1) )                        
   delete from @lrc_ledgerwise                  
                  
   declare @PostingChargeheadwise as int = (select def_value from TBL_APP_CONFIG_VAR with (nolock) where var_name ='ChargeHeadWisePosting')                  
                   
   if @PostingChargeheadwise =1                   
   begin                  
                  
   insert into @lrc_ledgerwise                         
    select tlrc.lrrowid ,                       
    sum(tlrc.lrchrgamt) as amt, isnull(tlrc.LedgerRowid,0)                        
    from @lrc tlrc                        
    group by  tlrc.lrrowid, isnull(tlrc.LedgerRowid,0)                     
   end                  
   else                  
                    
                    
  begin                   
                  
    declare @CRLedger as int                   
    if  @LRpaytype in (@PAIDpaytype)                   
     begin                  
     set @CRLedger =(select def_Value from TBL_APP_CONFIG_VAR  with (nolock) where var_name ='PAID_INCOME_LEDGER')                  
     end                  
    if @LRpaytype in ( @TOPAYtype )                  
     begin                  
      set @CRLedger = (select def_Value from TBL_APP_CONFIG_VAR  with (nolock) where var_name ='TOPAY_INCOME_LEDGER')                  
     end                  
                   
  insert into @lrc_ledgerwise                         
      select tlrc.lrrowid ,                       
      sum(tlrc.lrchrgamt) as amt,    @CRLedger                  
      from @lrc tlrc                        
      group by  tlrc.lrrowid                    
                      
   end                  
                  
   set @cntlrc =0                     
   set @startcnt =1                        
   set @cntlrc = (select count(*) from @lrc_ledgerwise)                        
                          
  while @startcnt<= @cntlrc                          
  begin                        
                           
   --select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                            
   --update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                                 
   --select @vdetails_row_id = POWER(2,28)*1 + isnull(@vdetails_row_id,1)                         
         exec  lgt_sp_CreateRowID 1, 134,@vdetails_row_id output                  
                     
      declare @creditLedgerrowid as int =0, @cramt as float                         
      set @cramt =0                        
      select  @creditLedgerrowid =  LedgerRowid,@cramt = tlrc.lrchrgamt                        
     from  @lrc_ledgerwise tlrc   where   tlrc.lrrowid = @sAddedGCRowIds                         
     and tlrc.rowindex = @startcnt                        
                            
                        
   insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers, vch_amt_type2app_elm,narration)                                                    
    values (@vdetails_row_id,@cramt,@vmaster_row_id, @creditLedgerrowid,@Credit_RowID,'Credit')                                                    
                         
 set @startcnt =@startcnt+1                        
end                        
end                        
                    
   NoPosting:                
   END TRY                                                                                                                            
  BEGIN CATCH                                                                                       
    PRINT ERROR_MESSAGE();                                                  
      DECLARE @ErrorMessage NVARCHAR(4000);                                                                                                                                
   DECLARE @ErrorSeverity INT;                                                                                                                      
   DECLARE @ErrorState INT;                                                                                                                                                                                  
   DECLARE @Errornumber1 INT;                   
   DECLARE @ErrorSP varchar(50),@Errorline int;                                                               
   DECLARE @loguserid nvarchar(120);                                                                                            
                                                                                                        
 SELECT                                                                                              
  @ErrorMessage = ERROR_MESSAGE(),                                                                                                                           
  @ErrorSeverity = ERROR_SEVERITY(),                                                                                                                                      
  @ErrorState = ERROR_STATE(),                      
  @Errornumber1 =  ERROR_NUMBER() ,                                                                                                                                                                                  
  @ErrorSP=ERROR_PROCEDURE(),                                                                                  
  @Errorline=ERROR_LINE(),                                                                                                                                   
  @loguserid=11                                                
          
  INSERT INTO TBL_ErrorMessage  select @Errornumber1,@ErrorSeverity,@ErrorState,@ErrorSP,@ErrorMessage,@Errorline,GETDATE(),@loguserid,'',257,'POST','POST'                                              
                                                        
                                                                                                                                                               
  END CATCH                       
 end  
go