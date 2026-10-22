if exists(select 1 from sys.objects where lower(name) = lower('lgt_sp_postSaveSettlementEntity') and type = 'P')
begin
   drop procedure lgt_sp_postSaveSettlementEntity;
end

go         
                   
   -- lgt_sp_postSaveSettlementEntity 555487438,'','',536872878,268435502,268435457,268435552,2026,0,0                                  
                       
   -- lgt_sp_postSaveSettlementEntity 555487438,'','',536872878,268435502,268435457,268435552,2026,0,0                                      
                                        
CREATE proc [dbo].[lgt_sp_postSaveSettlementEntity]                                         
(@settHead int,@sDeletedGcRowIds varchar(max),@sAddedGCRowIds varchar(max),@LoginBranchID int,                                        
@LoginDeptID int,@LoginAccountID int,@LoginUserID int,@finYearID int,@isNew int,@LoginGodownId int=null)                                        
as                                        
begin                           
  Declare @settlement_no varchar(50),@entry_date datetime2,@financialyer2finyear int,@settlement_by int,                
   @remark varchar(150),@isFinal int,@payment_status2app_elm int,@bank2Ledger int,@set_for2bus_cust int,                                        
   @siteid int,@vmaster2vouchertype int,@BILLRECEIPTStblID int,@BILLRECEIPTSdettblID int,                                              
   @ChallenHeadSalestblID int,@tblVoucharDetailstblID int,@tblVmastertblID int ,                
   @settheadpayment_status2app_elm int,@set_for2ts_head int;                                        
              
        declare @drsNo int=0    
  select @drsNo =isnull(set_for2ts_head,0) from TBL_Settlement_Head where row_id=@settHead and settlement_by=1    
  declare @Debit_RowID int = dbo.rwf_fn_getAppListElmRowId('VOUVHER_TYPE','DEBIT');                 
  declare @Credit_RowID int = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CREDIT');                
  declare @RECEIPT_rowID int = dbo.rwf_fn_getAppListElmRowId('BILL_TYPE','RECEIPT');                
  declare @TO_PAY_row_id int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','TO_PAY');                  
  declare @PAID_row_id int = dbo.rwf_fn_getAppListElmRowId('LR_PAYMENT_TYPES','PAID');                  
  declare @LRdeliverStatusId int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DELIVERED');                  
  declare @vch_status2app_elm int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE');                  
  declare @vch_doc_type2app_elm int = dbo.rwf_fn_getAppListElmRowId('CHALLEN_TYPE','CASHINVOICE');                  
  declare @nReturned int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','RETURNED');    
  declare @nReturnedLr int = dbo.rwf_fn_getAppListElmRowId('SETTLEMENT_STATUS','RETURN_T');    
        declare @nDelivered int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','DELIVERED');       
  declare @nRTO int = dbo.rwf_fn_getAppListElmRowId('LR_OPS_STATUS','RTO');              
             
  declare @SETTLED int = dbo.rwf_fn_getAppListElmRowId('TEMPO_SHEET_STATUS','SETTLED');                
  declare @CREATED int = dbo.rwf_fn_getAppListElmRowId('TEMPO_SHEET_STATUS','CREATED');                
  declare @CREDIT int = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CREDIT');                
  declare @CASH int = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES','CASH');                
  declare @DELIVERY_DONE int = dbo.rwf_fn_getAppListElmRowId('SETTLEMENT_STATUS','DELIVERY_DONE');                
                
  declare @RETURN_T int = dbo.rwf_fn_getAppListElmRowId('SETTLEMENT_STATUS','RETURN_T');                
  declare @RTO_T int = dbo.rwf_fn_getAppListElmRowId('SETTLEMENT_STATUS','RTO_T');       
    
  set @ChallenHeadSalestblID=1001;   set @tblVoucharDetailstblID=134;    set @BILLRECEIPTStblID=131;                                     
  set @BILLRECEIPTSdettblID=126;     set @tblVmastertblID=133;                                 
                                         
  select @vmaster2vouchertype=row_id  from TBL_VOUCHERTYPE with(nolock) where vt_name='Receipt'                                         
   set @siteid =1;      
       
   declare @IsPartialSettlemnt int=0;    
   select @IsPartialSettlemnt=isnull(def_value,0) from TBL_APP_CONFIG_VAR where var_name ='LGT_IS_PARTIAL_DS'    
       
   declare @isfinalDrs int=0;    
select @isfinalDrs=isnull(isFinal,0) from TBL_Settlement_Head where row_id=@settHead and settlement_by=1    
declare @ISSETLEMENTTS int=0    
select @ISSETLEMENTTS=isnull(settlement_by,0) from TBL_Settlement_Head where row_id=@settHead ;    
  
if( @IsPartialSettlemnt=1 )    
begin    
    
    
  update TBL_TEMPOSHEET_HEAD set ts_status2app_elm=@SETTLED where row_id in (select set_for2ts_head from TBL_Settlement_Head where row_id=@settHead)                                        
    
  UPDATE TBL_settlement_detail    
 SET     
  is_final = 1,  is_rec=1,rec_branch2branch = @LoginBranchID, rec_user2user = @LoginUserID,rec_date = GETDATE()   
  ,hamali_amount=0,ddr_amount=0
 WHERE     
    set_for2st_head = @settHead    
   -- AND rec_branch2branch IS NULL    
 and  is_final = 0       
 AND ops_status2app_elm = @nReturnedLr    
    
  UPDATE lr     SET lr.lr_current_br2site =sd.rec_branch2branch  
  --,r_ops_status2app_elm =  @nReturned, OPS_STATUS = @nReturned,    
 , lr.is_return_from_ds=1       
    
  FROM TBL_LR_HEAD lr       
  INNER JOIN TBL_settlement_detail sd          ON sd.lr2lr_head = lr.row_id      
 INNER JOIN TBL_Settlement_Head sh          ON sh.row_id = sd.set_for2st_head       
 WHERE sh.row_id = @settHead         
 AND sd.ops_status2app_elm = @nReturnedLr    
 and  lr.link2temposheet=@drsNo     
  and  lr.lr_ops_status2app_elm <>  @nDelivered   
 and isnull(sd.is_final,0) <>0;    
  
  
  if( @ISSETLEMENTTS=1) begin    
  
         delete from TBL_CHALLEN_DETAILS_SALES where chal_for2chal_head in              
         (select challen2challen_head from TBL_settlement_detail with(nolock) where set_for2st_head=@settHead               
         and isnull(ops_status2app_elm,0) in (@RETURN_T,@RTO_T) )     
                
        delete from TBL_CHALLEN_CHARGES_SALES where chal_for2chal_head in              
         (select challen2challen_head from TBL_settlement_detail with(nolock) where set_for2st_head=@settHead               
         and isnull(ops_status2app_elm,0) in (@RETURN_T,@RTO_T) )                                        
                 
         delete from TBL_CHALLEN_HEAD_SALES where row_id in               
         (select challen2challen_head from TBL_settlement_detail with(nolock) where set_for2st_head=@settHead              
         and isnull(ops_status2app_elm,0) in (@RETURN_T,@RTO_T) )                             
                 
         update TBL_settlement_detail set challen2challen_head=null, payment_status2app_elm=null where row_id in               
         (select row_id from TBL_settlement_detail with(nolock) where set_for2st_head=@settHead and               
         isnull(ops_status2app_elm,0) in (@RETURN_T,@RTO_T) )     
           
   end    
  
   declare @FinalCount int =0;    
         select @FinalCount=  count(*) from TBL_settlement_detail where set_for2st_head=@settHead and is_final=0;    
         if(@FinalCount=0)    
         begin    
         update TBL_Settlement_Head set isFinal=1 where row_id=@settHead    
         end    
                     
  end    
    
UPDATE TBL_settlement_detail    
SET     
    is_final = 1,    
    rec_branch2branch = @LoginBranchID,    
    rec_user2user = @LoginUserID,    
    rec_date = GETDATE()    
WHERE     
    set_for2st_head = @settHead    
    --AND rec_branch2branch IS NULL    
 and  is_final = 0    
    AND ISNULL(is_rec, 0) = 1;    
    
    
  if @isNew = 1                                        
  begin                                        
   EXEC lgt_sp_GetSettlementNumber @LoginBranchID,@settlement_no output                                        
                                        
   update tbl_settlement_head set settlement_no=@settlement_no,savethrangularpage =1,set2godown=@LoginGodownId where row_id=@settHead                                        
  end              
      
  -- additional amount logic start    
  DECLARE @challenheadRowId INT;    
DECLARE @ADCHeadId INT;    
DECLARE @rowId_challen_chargesale INT;    
declare @AdditionalCharge int;    
    
select @AdditionalCharge=additionalcharge from TBL_settlement_detail where  set_for2st_head=@settHead    
    
-- Step 1: Get challenhead    
SELECT @challenheadRowId = challen2challen_head    
FROM TBL_settlement_detail    
WHERE set_for2st_head = @settHead;    
  -- Step 2: Get chal_charges2charg_head for ADC    
SELECT @ADCHeadId = row_id    
FROM TBL_CHRG_HEAD    
WHERE chrg_code = '@ADC';    
    
-- Step 3: Check if record already exists in TBL_CHALLEN_CHARGES_SALES    
IF EXISTS (    
    SELECT 1    
    FROM TBL_CHALLEN_CHARGES_SALES    
    WHERE chal_for2chal_head = @challenheadRowId    
      AND chal_charges2charg_head = @ADCHeadId    
)    
BEGIN    
    -- If record exists  Update charges_amount    
    UPDATE TBL_CHALLEN_CHARGES_SALES    
    SET charges_amount = @AdditionalCharge    
    WHERE chal_for2chal_head = @challenheadRowId    
      AND chal_charges2charg_head = @ADCHeadId;    
END    
ELSE    
BEGIN    
        
     SELECT @rowId_challen_chargesale = NEXT VALUE FOR dbo.seq_CHALLEN_CHARGES_SALES;      
      
    
    -- Step 5: Insert new record (reusing other values from any existing row for same challenhead)    
    INSERT INTO TBL_CHALLEN_CHARGES_SALES    
    (    
        row_id,    
        chal_for2chal_head,    
        chal_charges2charg_head,    
        charges_amount,    
        _f_row_id,    
        _f_obj_id,    
        createdate,    
  chal_for2challr_head    
  ,chal_chrg_bp2app_elm    
      
    
    
    )    
    SELECT     
        @rowId_challen_chargesale,    
        @challenheadRowId,    
        @ADCHeadId,    
        @AdditionalCharge,    
        _f_row_id,    
        _f_obj_id,    
        GETDATE()    
  ,chal_for2challr_head    
  ,chal_chrg_bp2app_elm    
      
    
    FROM TBL_CHALLEN_CHARGES_SALES    
    WHERE chal_for2chal_head = @challenheadRowId    
    -- just take one record for template    
    ORDER BY row_id ASC OFFSET 0 ROWS FETCH NEXT 1 ROWS ONLY;    
END;    
    
      
                   
    declare @setlementtype int=-1;    
    select @setlementtype= settlement_by from TBL_Settlement_Head where row_id=@settHead    
    
    
    
    
     ---    
                                        
  select top 1 @settlement_no=settlement_no,@entry_date=entry_date, @financialyer2finyear=financialyer2finyear,                                        
  @settlement_by=settlement_by,@remark=remark,@isFinal=isFinal,@payment_status2app_elm=payment_status2app_elm,                                        
  @bank2Ledger=bank2Ledger,@set_for2bus_cust=set_for2bus_cust, @settheadpayment_status2app_elm=isnull(payment_status2app_elm,0),@set_for2ts_head=set_for2ts_head                                          
  from tbl_settlement_head with(nolock) where row_id=@settHead                                        
                        update TBL_settlement_detail set   settlement_by= @settlement_by where   set_for2st_head=    @settHead       
  declare @branches2ledgers int;                                          
  select top 1  @branches2ledgers=branches2ledgers from tbl_branch with (nolock) where row_id =@LoginBranchID                                          
                                        
   if(@sAddedGCRowIds<>'')                                                      
   begin                                        
                                        
    update TBL_CHALLEN_HEAD_SALES set chal_status=@SETTLED,isFinal=1 where row_id in      
    (select cast( isnull(item,0) as int) as item from dbo.SplitString(@sAddedGCRowIds,','))                                        
                                 
        
    update LH set LH.ToPayPaymentStatus2App_Elm=SD.payment_status2app_elm                     
      from TBL_settlement_detail SD inner join TBL_LR_HEAD LH  on LH.row_id=SD.lr2lr_head                 
      where SD.challen2challen_head in (select cast( isnull(item,0) as int) as item                     
      from dbo.SplitString(@sAddedGCRowIds,','))                    
      and SD.set_for2st_head=@settHead and isnull(SD.ops_status2app_elm,0) not in (@RTO_T,@RETURN_T)           
      and lh.lr_payment_type2app_elm=@TO_PAY_row_id                    
                    
    update LH set LH.PaidPaymentStatus2App_Elm=SD.payment_status2app_elm                     
      from TBL_settlement_detail SD inner join TBL_LR_HEAD LH                    
      on LH.row_id=SD.lr2lr_head                    
      where SD.challen2challen_head in (select cast( isnull(item,0) as int) as item from dbo.SplitString(@sAddedGCRowIds,','))                                        
      and SD.set_for2st_head=@settHead and isnull(SD.ops_status2app_elm,0)               
      not in (@RTO_T,@RETURN_T) and lh.lr_payment_type2app_elm=@PAID_row_id                    
                                        
   end                                        
                                        
   if(@sDeletedGcRowIds <>'')    ------------------------------------------------------------------------------                     
   begin                                        
     update TBL_CHALLEN_HEAD_SALES set chal_status=null, isFinal=1 where row_id in                 
     (select cast( isnull(item,0) as int) as item from dbo.SplitString(@sDeletedGcRowIds,','))                   
                     
     update LH set LH.lr_ops_status2app_elm=CDS.last_lr_ops_status2app_elm , LH.OPS_STATUS=CDS.last_lr_ops_status2app_elm                     
     FROM TBL_CHALLEN_DETAILS_SALES CDS                    
      inner join TBL_LR_HEAD LH on LH.row_id= CDS.chal_for2challr_head                    
     WHERE CDS.chal_for2chal_head IN                    
       (select cast( isnull(item,0) as int) as item from dbo.SplitString(@sDeletedGcRowIds,','))                              
                                        
    if @settlement_by =1                                        
      begin                                        
       declare @temposheetIds varchar(max)                                        
       select distinct @temposheetIds=COALESCE(@temposheetIds + ', ', '') + set_for2ts_head  from TBL_settlement_detail where challen2challen_head in  (select cast( isnull(item,0) as int) as item from dbo.SplitString(@sDeletedGcRowIds,','))              
   
        
                    
       update TBL_TEMPOSHEET_HEAD set ts_status2app_elm=@CREATED where row_id in (select cast( isnull(item,0) as bigint) as item from dbo.SplitString(@temposheetIds,','))                                        
     end                                        
                                        
   end                                        
   --Change status @sDeletedGcRowIds to null for TBL_CHALLEN_HEAD_SALES End ---                                        
   -----------------------------------------------------------------------------------------------------------                                       
  -- if settlement type is temposheet Start--- --################################################################################                                          
 if @settlement_by <>1                                      
begin 
 update CHS set CHS.TDS= isnull(CHS.TDS,0)+isnull(SD.TDS,0),
       CHS.Deduction= isnull(CHS.Deduction,0) +SD.Deduction,
       CHS.Total_Received_Amount=  ISNULL( CHS.Total_Received_Amount,0)+ SD.Total_Received_Amount,                    
     CHS.receiptmode2AppElm=SD.payment_status2app_elm,
	 CHS.bank2Ledger=SD.bank2Ledger                    
     from TBL_settlement_detail SD                     
      inner join TBL_CHALLEN_HEAD_SALES CHS on SD.challen2challen_head=CHS.row_id                    
     where 
	 SD.set_for2st_head=@settHead  and  isnull(SD.payment_status2app_elm,0)<>@CREDIT                     
      --and SD.ops_status2app_elm=@DELIVERY_DONE                    
                    
     update
	 CDS set CDS.TDS= isnull(CDS.TDS,0) +isnull(SD.TDS,0),
	 CDS.Deduction=  isnull(CDS.Deduction,0) + isnull(SD.Deduction,0)      
	 ,CDS.RecievedAmount= isnull(CDS.RecievedAmount,0) + SD.Total_Received_Amount 
	 ,CDS.is_partial=1,CDS.is_allow=1
      from TBL_settlement_detail SD                     
      inner join TBL_CHALLEN_HEAD_SALES CHS on SD.challen2challen_head=CHS.row_id                    
      inner join TBL_CHALLEN_DETAILS_SALES CDS on CHS.row_id=CDS.chal_for2chal_head                    
      where SD.set_for2st_head=@settHead  and  isnull(SD.payment_status2app_elm,0)<>@CREDIT  
	  and isnull(SD.is_rec,0)=1 and isnull(SD.is_posting_dn,0)=0

	  -- updating to not miss match value allow for next only when rec in first
	  update CDS set CDS.is_partial=1,CDS.is_allow=0
      from TBL_settlement_detail SD                     
      inner join TBL_CHALLEN_HEAD_SALES CHS on SD.challen2challen_head=CHS.row_id                    
      inner join TBL_CHALLEN_DETAILS_SALES CDS on CHS.row_id=CDS.chal_for2chal_head                    
      where SD.set_for2st_head=@settHead  and  isnull(SD.payment_status2app_elm,0)<>@CREDIT  
	  and isnull(SD.is_rec,0)=0 and isnull(SD.is_posting_dn,0)=0
      --and SD.ops_status2app_elm=@DELIVERY_DONE 

end
if @settlement_by =1                                      
begin                                        
                    
                                           
     update TBL_TEMPOSHEET_HEAD set ts_status2app_elm=@SETTLED where row_id=@set_for2ts_head                                        
         
        
     declare @settlement_detail table(  Id int primary key, lr_row_id int, ops_status int)                                                 
     declare @nnnLRCounts int = 0, @nnnLRIndex int = 0                                                  
        
     insert into @settlement_detail (Id,lr_row_id,ops_status)                                                  
     select ROW_NUMBER() over( order by lr2lr_head asc) AS Id, lr2lr_head as lr_row_id,ops_status2app_elm  ops_status                                        
     from TBL_settlement_detail where set_for2st_head=@settHead and is_final=1   and (is_posting_dn=0 or is_posting_dn is null)   
        
     set @nnnLRCounts=@@rowcount;  set @nnnLRIndex = 1;          
     while (@nnnLRIndex <= @nnnLRCounts)                                                               
      begin      
    
       Declare @lr_row_id int, @ops_status int;       
       select @lr_row_id=lr_row_id, @ops_status=ops_status  from @settlement_detail where Id=@nnnLRIndex;       
    
       set @ops_status = case when @ops_status=@DELIVERY_DONE then @nDelivered     
             when   @ops_status=@RETURN_T then @nReturned     
             when   @ops_status=@RTO_T then @nRTO end ;    
          
    
           
       update tbl_lr_head set lr_ops_status2app_elm =  @ops_status, OPS_STATUS = @ops_status    
       where row_id =@lr_row_id and link2temposheet=@drsNo   
    and lr_ops_status2app_elm <> @nDelivered and OPS_STATUS <> @nDelivered;    
          
          
       exec lgt_sp_upsert_lr_tracking @lr_row_id,@ops_status,@settHead,'SETTLEMENT',@LoginBranchID,@LoginUserID    
    
    
    
       set @nnnLRIndex = @nnnLRIndex + 1;    
      end    
        
       
    
     --update TBL_CHALLEN_HEAD_SALES set receiptmode2AppElm = @CREDIT,chal_status=null      ,isFinal=@isFinal           
     --where row_id in  ( select challen2challen_head from TBL_settlement_detail with(nolock) where                 
     --      set_for2st_head=@settHead and payment_status2app_elm=@CREDIT                     
     --      and ops_status2app_elm=@DELIVERY_DONE    
     --    )                    
     UPDATE CH SET     
    CH.receiptmode2AppElm = @CREDIT,    
    CH.chal_status = NULL,    
    CH.isFinal = SD.is_final       
    
FROM TBL_CHALLEN_HEAD_SALES CH    
INNER JOIN TBL_settlement_detail SD WITH (NOLOCK)    
    ON CH.row_id = SD.challen2challen_head    
    
WHERE     
    SD.set_for2st_head = @settHead    
    AND SD.payment_status2app_elm = @CREDIT    
    AND SD.ops_status2app_elm = @DELIVERY_DONE    
     -- and   SD.is_posting_dn=0;    
     update CHS set CHS.TDS=SD.TDS,CHS.Deduction=SD.Deduction,CHS.Total_Received_Amount=                
     SD.Total_Received_Amount,                    
     CHS.receiptmode2AppElm=SD.payment_status2app_elm,CHS.bank2Ledger=SD.bank2Ledger                    
     from TBL_settlement_detail SD                     
      inner join TBL_CHALLEN_HEAD_SALES CHS on SD.challen2challen_head=CHS.row_id                    
     where SD.set_for2st_head=@settHead  and  isnull(SD.payment_status2app_elm,0)<>@CREDIT                     
      and SD.ops_status2app_elm=@DELIVERY_DONE                    
                    
     update CDS set CDS.TDS=SD.TDS,CDS.Deduction=SD.Deduction                    
      from TBL_settlement_detail SD                     
      inner join TBL_CHALLEN_HEAD_SALES CHS on SD.challen2challen_head=CHS.row_id                    
      inner join TBL_CHALLEN_DETAILS_SALES CDS on CHS.row_id=CDS.chal_for2chal_head                    
      where SD.set_for2st_head=@settHead  and  isnull(SD.payment_status2app_elm,0)<>@CREDIT                     
      and SD.ops_status2app_elm=@DELIVERY_DONE                    
                                       
end                                        
                                         
     declare @tblchallenpost table (chal_index int primary key,challen_head int,CGST float,SGST float,IGST float,CSAMOUNT float,                                        
          TDS float,Deduction float,payment_status2app_elm int,Total_Received_Amount float,CSBankID int,set_for2ts_head int,                                        
          transaction_date date,transaction_id varchar(150),rec_branch2branch int)                                        
     declare @nchalCounts int = 0, @nchalIndex int = 0       
     declare @nchrgCounts int = 0, @nchrgIndex int = 0                                                      
                                      declare  @Addlr_payment_type2app_elm int;                                        
                       declare @booking_bp int = dbo.rwf_fn_getAppListElmRowId('LR_BUSINESS_PROCESS','BOOKING_BP');          
      Declare @chrgAmtvd float;    declare @CRLedger as int      
       declare @olddata as int             
     declare @aChrgeRowIds table (                                                        
      chrg_index int  ,                                                      
      chrg_row_id int primary key,                                                          
      chrg_amt float                          
       );      
      declare @BILLRECEIPTS_row_id    as [int]     
 declare @challen_head int,@CGST float,@SGST float,@IGST float,@CSAMOUNT float,    
            @TDS float,@Deduction float,    
            @MOP varchar(150),@receiptmode2AppElm int,    
            @Total_Received_Amount float,@CSBankID int,    
            @set_for2ts_headBill int,@transaction_date date,    
            @transaction_id varchar(150)    
    declare @vmaster_row_id int;     
      declare @f_row_id int,@f_obj_id int;        
     DECLARE @GCno VARCHAR(MAX)   DECLARE @PGCno VARCHAR(MAX)                             
 Declare @PartyName varchar(150) declare @tempoNo varchar(150) DECLARE @TGCno VARCHAR(MAX)  ;     
     declare @vch_remarks varchar(max)    
      declare @bill_number varchar(150);     
    declare @BankName varchar(250);     declare @BILLRECEIPTS_det_row_id    as [int]      
         declare @vdetails_row_id    as [int]    declare @voucherdetail2ledgers int                         
 Declare @tblseries_id table(InvoiceNumber varchar(50) )                                         
      declare @series_id varchar(150)                                        
      DECLARE @getSeriesId VARCHAR(20);     
IF(@IsPartialSettlemnt=1)    
 BEGIN    
delete @tblchallenpost;    
INSERT INTO @tblchallenpost    
(    
    chal_index,challen_head,CGST,SGST,IGST,CSAMOUNT,    
    TDS,Deduction,payment_status2app_elm,    
    Total_Received_Amount,CSBankID,set_for2ts_head,    
    transaction_date,transaction_id,rec_branch2branch    
)     
SELECT     
     ROW_NUMBER() OVER (ORDER BY challen2challen_head),    
    challen2challen_head,    
    SUM(ISNULL(CGST,0)),    
    SUM(ISNULL(SGST,0)),    
    SUM(ISNULL(IGST,0)),    
    SUM(ISNULL(CSAMOUNT,0)),    
    SUM(ISNULL(TDS,0)),    
    SUM(ISNULL(Deduction,0)),    
    MAX(ISNULL(payment_status2app_elm,0)),    
    SUM(ISNULL(Total_Received_Amount,0)),    
    MAX(ISNULL(bank2Ledger,0)),    
    MAX(ISNULL(set_for2ts_head,0)),    
    MAX(transaction_date),    
    MAX(transaction_id),    
    isnull(rec_branch2branch,@LoginBranchID)    
FROM TBL_settlement_detail    
WHERE set_for2st_head=@settHead    
AND challen2challen_head IS NOT NULL    
AND payment_status2app_elm <> (@CREDIT)    
AND ISNULL(ops_status2app_elm,0) NOT IN (@RETURN_T,@RTO_T)    
AND ISNULL(rec_branch2branch,0) <> 0    
AND ISNULL(is_rec,0) = 1    
AND ISNULL(is_posting_dn,0) = 0    
--AND ( --        @setlementtype <> 1  --        OR ISNULL(is_rec,0) = 1 --    )    
-- AND ( --        @setlementtype <> 1  --        OR ISNULL(is_posting_dn,0) = 0 --    )    
GROUP BY challen2challen_head,rec_branch2branch;    
   
 -- select * from @tblchallenpost  ;    
SET @nchalCounts =( select count(*) from @tblchallenpost) ;    
SET @nchalIndex = 1;    
    
WHILE(@nchalIndex <= @nchalCounts)    
BEGIN    
print 'count'    
print @nchalIndex    
print @nchalCounts    
    
    DECLARE @rec_branch2branch INT;    
    
    SELECT     
        @challen_head=challen_head,    
        @CGST=CGST,@SGST=SGST,@IGST=IGST,    
        @CSAMOUNT=CSAMOUNT,@TDS=TDS,    
        @Deduction=Deduction,    
        @receiptmode2AppElm=payment_status2app_elm,    
        @Total_Received_Amount=Total_Received_Amount,    
        @CSBankID=CSBankID,    
        @set_for2ts_headBill=set_for2ts_head,    
        @transaction_date=transaction_date,    
        @transaction_id=transaction_id,    
        @rec_branch2branch=rec_branch2branch    
    FROM @tblchallenpost    
    WHERE chal_index=@nchalIndex;    
    
       
    EXEC lgt_sp_GetBillingRecieptNumber @rec_branch2branch,@bill_number OUTPUT;    
    EXEC lgt_sp_GetSeriesNumber @rec_branch2branch,@getSeriesId OUTPUT;    
  -- declare @nGenerateSeries int = 1    -- while (@nGenerateSeries > 0) -- this blok is to avoid duplicate series number error    
  --begin    
  -- EXEC lgt_sp_GetSeriesNumber  @LoginBranchID,@series_id output    
  -- select @nGenerateSeries = count(1) from tbl_vmaster where series_id =@series_id    
  --end       
    ----------------------------------------------------------    
    -- BILL RECEIPT    
    ----------------------------------------------------------    
   select @BILLRECEIPTS_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = @BILLRECEIPTStblID                                                                                                             
      update tbl_rowids  set offset = offset +1  where tbl_id = @BILLRECEIPTStblID       
    INSERT INTO TBL_BILL_RECEIPTS    
    (    
        row_id,billdate,receipt_type,chq_dt,chq_no,chq_bank,bill_number,    
        receipt_type2app_elm,bill_for2bus_cust,bill_type2app_elm,    
        bill_createdfor2bus_acc,bill_createdfor2bus_dept,bill_createdby2user,    
        total_inv_rec_amt,chq_bank2ledgers,is_edit,    
        bill_recfor2branch,_f_row_id,_f_obj_id,chqamount,bill_remarks    
    )    
    VALUES    
    (    
        @BILLRECEIPTS_row_id,GETDATE(),'REC',@transaction_date,@transaction_id,@BankName,@bill_number,    
        @receiptmode2AppElm,@set_for2bus_cust,@RECEIPT_rowID,    
        @LoginAccountID,@LoginDeptID,@LoginUserID,    
        @CSAMOUNT,@CSBankID,1,    
        @rec_branch2branch,    
        @challen_head,@ChallenHeadSalestblID,@CSAMOUNT,@remark    
    );    
 print '@BILLRECEIPTS_row_id'    
 print @BILLRECEIPTS_row_id    
    
 select @MOP=elm.elm_ref from TBL_APP_LIST_ELM elm with(nolock), TBL_APP_LIST e with(nolock)                
      where elm.row_id=@receiptmode2AppElm  and e.row_id = elm.list_elm2app_list               
      and e.list_ref ='BILL_RECEIPT_TYPES'                                       
                  
     --select @MOP=elm_ref from TBL_APP_LIST_ELM with(nolock) where row_id=@receiptmode2AppElm                  
                    select top 1  @branches2ledgers=branches2ledgers from tbl_branch with (nolock) where row_id =@rec_branch2branch                                          
    
     if(@MOP='CASH')                                                      
     begin                                                      
      set @voucherdetail2ledgers=@branches2ledgers                                                      
     end                                                      
     else                                            
     begin                                                      
     set @voucherdetail2ledgers=@CSBankID                                                      
     end         
                                             
     if(@settlement_by=1)        --drswise                                
     begin                              
                                  
     set @TGCno='';                            
     select  @TGCno=COALESCE(@TGCno + ', ', '') + LH.lr_id from TBL_settlement_detail CDS with(nolock)                                        
     inner join TBL_LR_HEAD LH with(nolock) on LH.row_id=CDS.lr2lr_head                                        
     where CDS.challen2challen_head=@challen_head and CDS.set_for2st_head=@settHead                             
                                           
     select @tempoNo=temposheet_no from TBL_TEMPOSHEET_HEAD where row_id=@set_for2ts_headBill                                        
     set @vch_remarks= 'Settlement Number: ' +@settlement_no+' ; Temposheet No: '+cast(@tempoNo as varchar(20))+' ; GC No: '+cast(@TGCno as varchar(max))+';';                                         
     end                                        
    else if(@settlement_by=2)      --gcwise                                  
     begin                                        
                                            -- DECLARE @GCno VARCHAR(MAX)                             
      set @GCno='';                            
     select  @GCno=COALESCE(@GCno + ', ', '') + LH.lr_id from TBL_settlement_detail CDS with(nolock)                                        
     inner join TBL_LR_HEAD LH with(nolock) on LH.row_id=CDS.lr2lr_head                                        
     where CDS.challen2challen_head=@challen_head and CDS.set_for2st_head=@settHead                                
                                        
     set @vch_remarks= 'Settlement Number: ' +@settlement_no+' ; GC No: '+cast(@GCno as varchar(max))+';';                                         
     end                                        
    else if(@settlement_by=3)       --party                                 
     begin                                        
                   
     set @PGCno='';                            
     select  @PGCno=COALESCE(@PGCno + ', ', '') + LH.lr_id from TBL_settlement_detail CDS with(nolock)                                         
     inner join TBL_LR_HEAD LH with(nolock) on LH.row_id=CDS.lr2lr_head                                        
     where CDS.challen2challen_head=@challen_head and CDS.set_for2st_head=@settHead                                        
                                                
     select top 1 @PartyName=cust_name from TBL_BUS_CUST with(nolock) where row_id=@set_for2bus_cust                                        
                                        
     set @vch_remarks= 'Settlement Number: ' +@settlement_no+'; '+@PartyName+' ; GC No: '+cast(@PGCno as varchar(max))+';';                                         
                                            
     end                
    
  select @vmaster_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = @tblVmastertblID                                                                   
      update tbl_rowids  set offset = offset +1  where tbl_id = @tblVmastertblID                                                                               
      select @vmaster_row_id = POWER(2,28)*@siteid + isnull(@vmaster_row_id,1)        
          
    INSERT INTO TBL_VMASTER    
    (    
        row_id,vch_date,vch_remarks,chqno,create_date,chqdate,doc_num,    
        vmaster2vouchertype,vmaster2branch,vmaster2busdept,    
        vch_createdfor2bus_acc,vch_createdby2user,vch_belongs2fin_year,    
        vch_status2app_elm,series_id,vch_doc_type2app_elm,    
        is_edit,_f_row_id,_f_obj_id,APIEntry    
    )    
    VALUES    
    (    
        @vmaster_row_id,GETDATE(),@vch_remarks,@transaction_id,GETDATE(),    
        @transaction_date,@settlement_no,@vmaster2vouchertype,    
        @rec_branch2branch,    
        @LoginDeptID,@LoginAccountID,@LoginUserID,@finYearID,    
        @vch_status2app_elm,@getSeriesId,@vch_doc_type2app_elm,    
        0,@BILLRECEIPTS_row_id,@BILLRECEIPTStblID,0    
    );    
 select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = @tblVoucharDetailstblID                                                                                    
      update tbl_rowids  set offset = offset +1  where tbl_id = @tblVoucharDetailstblID                                                                                                                                          
      select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)        
    
    INSERT INTO TBL_VOUCHER_DETAIL    
    (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)    
    VALUES    
    (@vdetails_row_id,@Total_Received_Amount,@vmaster_row_id,@voucherdetail2ledgers,@Debit_RowID,'Debit');    
    
     if(@TDS <> 0)                                        
      begin                                                      
                                                                                                                                          
       select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = @tblVoucharDetailstblID                                                                                                                                           
      update tbl_rowids  set offset = offset +1  where tbl_id = @tblVoucharDetailstblID                                                                                                                                          
      select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                                                      
                                                      
      select top 1 @voucherdetail2ledgers=ISNULL(chrg_expenses2ledger,0) from TBL_CHRG_HEAD with(nolock) where chrg_code='@TDS'                                                      
                    
                                        
      insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                                      
      values (@vdetails_row_id,@TDS,@vmaster_row_id,@voucherdetail2ledgers,@Debit_RowID,'Debit')                                                      
      end                                                      
                                                      
     if(@Deduction <> 0)                                            
      begin                                                      
                                                                                                            
       select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = @tblVoucharDetailstblID                            
      update tbl_rowids  set offset = offset +1  where tbl_id = @tblVoucharDetailstblID                                                                                                                                    
      select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                                                      
                                                      
      select top 1 @voucherdetail2ledgers=ISNULL(chrg_expenses2ledger,0) from TBL_CHRG_HEAD with(nolock) where chrg_code='@DED'                                                      
                                                           
                                                      
      insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                                      
      values (@vdetails_row_id,@Deduction,@vmaster_row_id,@voucherdetail2ledgers,@Debit_RowID,'Debit')                                                      
      end     
    
      
   if @CGST <> 0                                                      
       begin                                                      
      select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = @tblVoucharDetailstblID                                                                                                                                           
      update tbl_rowids  set offset = offset +1  where tbl_id = @tblVoucharDetailstblID                                                                                               
      select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                                                      
                                                      
      select top 1 @voucherdetail2ledgers=ISNULL(chrg_income2ledger,0) from TBL_CHRG_HEAD with(nolock) where chrg_code='@CGS'                                                      
                                                      
      insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                                      
      values (@vdetails_row_id,@CGST,@vmaster_row_id,@voucherdetail2ledgers,@Credit_RowID,'Credit')                                   
     end                                                      
                                                      
       if @SGST <> 0                                                      
     begin                                                      
      select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = @tblVoucharDetailstblID                                                                                                                                           
      update tbl_rowids  set offset = offset +1  where tbl_id = @tblVoucharDetailstblID                                                                                                                                          
      select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                                          
                                                      
      select top 1 @voucherdetail2ledgers=ISNULL(chrg_income2ledger,0) from TBL_CHRG_HEAD with(nolock) where chrg_code='@SGS'                                                      
                                                      
      insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                                      
      values (@vdetails_row_id,@SGST,@vmaster_row_id,@voucherdetail2ledgers,@Credit_RowID,'Credit')                                                      
     end                                                      
                                                      
      if @IGST <> 0                                                      
     begin                                      
      select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = @tblVoucharDetailstblID                                                                                        
      update tbl_rowids  set offset = offset +1  where tbl_id = @tblVoucharDetailstblID                                                          
      select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                                                      
                           
      select top 1 @voucherdetail2ledgers=ISNULL(chrg_income2ledger,0) from TBL_CHRG_HEAD with(nolock) where chrg_code='@IGS'                                                      
                                                 
      insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                              
      values (@vdetails_row_id,@IGST,@vmaster_row_id,@voucherdetail2ledgers,@Credit_RowID,'Credit')                                                      
     end            
    
    --charge insert start                                            
     --charge insert start                                                      
                                                      
                
                     
       delete from  @aChrgeRowIds                     
                    
                   
         
      select @Addlr_payment_type2app_elm =lr.lr_payment_type2app_elm ,         
      @olddata =isnull(lr_chrg2chrg_tmpl,0) from tbl_lr_head lr , TBL_CHALLEN_DETAILS_SALES cd                   
       where cd.chal_for2challr_head = lr.row_id and cd.chal_for2chal_head =@challen_head                   
                        
                  
    if @Addlr_payment_type2app_elm = @TO_PAY_row_id                 
      begin        
      if @olddata = 1         
       begin                  
      insert into @aChrgeRowIds (chrg_index,chrg_row_id,chrg_amt)                                                        
       select  row_number() over(order by isnull(b.debitledger,0) asc) as row_num,                  
      isnull(b.debitledger,0) ,sum(charges_amount)                      
      from TBL_CHALLEN_CHARGES_SALES  ccS with(nolock) inner join TBL_CHALLEN_HEAD_SALES s                   
      on s.row_id = ccs.chal_for2chal_head inner join TBL_BRANCH_LINKING b  on b.branch_rowid =                   
      s.chal_createdby2branch                            
      where ccS.chal_for2chal_head=@challen_head and chal_chrg_bp2app_elm = @booking_bp                  
      group by  isnull(b.debitledger,0)                  
     end        
     else ---new gc       
      begin        
          
     set @CRLedger = (select def_Value from TBL_APP_CONFIG_VAR  with (nolock) where var_name ='ADHOCK')              
              
     insert into @aChrgeRowIds (chrg_index,chrg_row_id,chrg_amt)                                                        
      select  row_number() over(order by @CRLedger asc) as row_num,                  
        @CRLedger ,sum(charges_amount)                      
        from TBL_CHALLEN_CHARGES_SALES  ccS with(nolock)         
        where ccS.chal_for2chal_head=@challen_head and chal_chrg_bp2app_elm = @booking_bp                  
              
       end        
        
      set @nchrgCounts = isnull((select count(*) from @aChrgeRowIds),0);                   
                  
      insert into @aChrgeRowIds (chrg_index,chrg_row_id,chrg_amt)                                                        
     select  row_number() over(order by crgh.chrg_income2ledger asc) +@nchrgCounts as row_num,                  
     crgh.chrg_income2ledger ,                  
     sum(charges_amount)                                                 
     from TBL_CHALLEN_CHARGES_SALES  ccS with(nolock)                                                      
     inner join TBL_CHRG_HEAD crgh with(nolock) on ccS.chal_charges2charg_head=crgh.row_id                                                      
     where ccS.chal_for2chal_head=@challen_head and chal_chrg_bp2app_elm not in ( @booking_bp)                  
     group by crgh.chrg_income2ledger                   
                    
                    
     set @nchrgCounts = (select count(*) from @aChrgeRowIds);                   
                  
                      
       end                  
     else               
                  
       begin                   
                   
       insert into @aChrgeRowIds (chrg_index,chrg_row_id,chrg_amt)                                            
      select  row_number() over(order by crgh.chrg_income2ledger asc) as row_num,                  
      crgh.chrg_income2ledger ,sum(charges_amount)                                                 
      from TBL_CHALLEN_CHARGES_SALES  ccS with(nolock)                                                      
      inner join TBL_CHRG_HEAD crgh with(nolock) on ccS.chal_charges2charg_head=crgh.row_id                                                      
      where ccS.chal_for2chal_head=@challen_head group by crgh.chrg_income2ledger                   
                
             
      set @nchrgCounts = @@rowcount;                   
       end                  
                  
                     
                    
                 --tsd 
                  if(@settlement_by<>1)
				  begin
				        set @nchrgCounts = 1;                   

				  end
       set @nchrgIndex = 1;                                                      
                  
    while (@nchrgIndex <= @nchrgCounts)                                                       
       begin                                                        
                                                        
                         
                   
     select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = @tblVoucharDetailstblID                                                                                    
      update tbl_rowids  set offset = offset +1  where tbl_id = @tblVoucharDetailstblID                                                                                                                                          
      select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                                                      
                                 
       set @chrgAmtvd =0                   
       set @voucherdetail2ledgers =0                  
                  if(@settlement_by=1)
				  begin
       select top 1 @voucherdetail2ledgers=ISNULL(chrg_row_id,0),@chrgAmtvd=ISNULL(chrg_amt,0) from @aChrgeRowIds                   
       where chrg_index=@nchrgIndex   
	   end
	   else
	   begin
	    set @CRLedger = (select def_Value from TBL_APP_CONFIG_VAR  with (nolock) where var_name ='ADHOCK')              
		SELECT  @chrgAmtvd = ISNULL(SUM( ISNULL(Total_Received_Amount, 0) + ISNULL(Deduction, 0) ), 0)FROM TBL_settlement_detail
		 WHERE set_for2st_head = @settHead
           AND is_rec = 1
		  and challen2challen_head=@challen_head
         AND isnull(is_posting_dn,0) = 0
          AND payment_status2app_elm <> @CREDIT;
		set @voucherdetail2ledgers=@CRLedger;
	   end
                     
    if(@chrgAmtvd > 0)                                              
      begin                                              
     insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                                      
     values (@vdetails_row_id,@chrgAmtvd,@vmaster_row_id,@voucherdetail2ledgers,@Credit_RowID,'Credit')                                                      
                      
     end                  
     set @nchrgIndex=@nchrgIndex+1;                    
                       
       end                                                      
                                              
                                     
                                        
      set @nchalIndex=@nchalIndex+1;                                         
 end            
    --        while (@nchrgIndex <= @nchrgCounts)                                                   
				--   begin                                                    
				----	Declare @chrgAmtvd float;                                                  
                     
				--   --select @nchrgIndex,@nchrgCounts,1111 as ttt              
				--	select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = @tblVoucharDetailstblID                                                                                
				--	 update tbl_rowids  set offset = offset +1  where tbl_id = @tblVoucharDetailstblID                                                                                                                                      
				--	 select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                                                  
                             
				--	  set @chrgAmtvd =0               
				--	  set @voucherdetail2ledgers =0              
              
				--   select top 1 @voucherdetail2ledgers=ISNULL(chrg_row_id,0),@chrgAmtvd=ISNULL(chrg_amt,0) from @aChrgeRowIds               
				--   where chrg_index=@nchrgIndex                       
                 
				--   if(@chrgAmtvd > 0)                                          
				--	 begin                                          
				--	insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers,vch_amt_type2app_elm,narration)                                                  
				--	values (@vdetails_row_id,@chrgAmtvd,@vmaster_row_id,@voucherdetail2ledgers,@Credit_RowID,'Credit')                                                  
                  
				--	end              
				--		 set @nchrgIndex=@nchrgIndex+1;                
				--	--select 'vv' as vv ,@vmaster_row_id               
				--   end                                                  
                                                  
				--	--charge insert end                                                  
                                                  
				--   --credit part end                            
                                    
				--	 set @nchalIndex=@nchalIndex+1;                                     
				--   end     
END    
    
  exec lgt_sp_extended_postSaveSettlementEntity                 
      @settHead = @settHead,                
      @isNew = @isNew ,                   
      @LoginBranchID = @LoginBranchID,                  
      @finYearID = @finYearID,             
      @sJsonEntity = ''
	    ,@LoginUserID=@LoginUserID; 
          
    
    
                                        
     
 --if @isFinal=1                                   
 -- begin         
   update tbl_settlement_head set final_user2user=@LoginUserID , final_approve_date= GETDATE() where row_id=@settHead;    
   --             UPDATE lr    -- SET  lr.is_return_from_ds=0    -- FROM TBL_LR_HEAD lr    -- INNER JOIN TBL_settlement_detail sd     --     ON sd.lr2lr_head = lr.row_id    -- INNER JOIN TBL_Settlement_Head sh     --     ON sh.row_id = sd.set_for2st_head
  
    -- WHERE sh.row_id = @settHead    --   AND sd.ops_status2app_elm = @nReturnedLr    
   --and isnull(lr.is_return_from_ds,0)<>0;    
                    
                                           
    if (@settlement_by =1  )                                       
    begin                 
               
       --update TBL_CHALLEN_HEAD_SALES set chal_status=null,receiptmode2AppElm=@CREDIT  ,isFinal=@isFinal    where row_id in               
       --( select challen2challen_head from TBL_settlement_detail with(nolock) where set_for2st_head=@settHead and payment_status2app_elm=@CREDIT               
       --and ops_status2app_elm=@DELIVERY_DONE)         
       UPDATE CH    
      SET     
         CH.chal_status = NULL,    
         CH.receiptmode2AppElm = @CREDIT,    
         CH.isFinal = SD.is_final       
    
    FROM TBL_CHALLEN_HEAD_SALES CH    
       INNER JOIN TBL_settlement_detail SD WITH (NOLOCK)    
         ON CH.row_id = SD.challen2challen_head    
  -- and SD.is_posting_dn=0    
    
WHERE     
    SD.set_for2st_head = @settHead    
    AND SD.payment_status2app_elm = @CREDIT    
    AND SD.ops_status2app_elm = @DELIVERY_DONE;    
          
      -- update LH set LH.lr_ops_status2app_elm=@nReturned                    
      -- from TBL_settlement_detail SD                     
      -- inner join  tbl_lr_head LH on LH.row_id=SD.lr2lr_head                    
      -- where SD.set_for2st_head=@settHead and isnull(SD.ops_status2app_elm,0) in (@RETURN_T,@RTO_T)       
      -- and LH.link2temposheet=@drsNo    
      ---- and LH.link2temposheet=@drsNo    
      -- and LH.lr_ops_status2app_elm <> @nDelivered and LH.OPS_STATUS <> @nDelivered    
                        
                    
         delete from TBL_CHALLEN_DETAILS_SALES where chal_for2chal_head in              
         (select challen2challen_head from TBL_settlement_detail with(nolock) where set_for2st_head=@settHead               
         and isnull(ops_status2app_elm,0) in (@RETURN_T,@RTO_T) )                                      
                
        delete from TBL_CHALLEN_CHARGES_SALES where chal_for2chal_head in              
         (select challen2challen_head from TBL_settlement_detail with(nolock) where set_for2st_head=@settHead               
         and isnull(ops_status2app_elm,0) in (@RETURN_T,@RTO_T) )                                        
                 
         delete from TBL_CHALLEN_HEAD_SALES where row_id in               
         (select challen2challen_head from TBL_settlement_detail with(nolock) where set_for2st_head=@settHead              
         and isnull(ops_status2app_elm,0) in (@RETURN_T,@RTO_T) )                             
                 
         update TBL_settlement_detail set challen2challen_head=null, payment_status2app_elm=null where row_id in               
         (select row_id from TBL_settlement_detail with(nolock) where set_for2st_head=@settHead and               
         isnull(ops_status2app_elm,0) in (@RETURN_T,@RTO_T) )                           
                    
                                       
    end               
                        
              update TBL_settlement_detail set is_posting_dn=1 where set_for2st_head=@settHead and isnull(is_final,0)=1 and isnull(is_rec,0)=1    
                 
                 
             
               
       
            
                                       
                              
end                     
 go         
              
