  -- exec lgt_sp_getBillReceiptList 268436497, '%',1
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_extended_postSaveReceiptEntity' and type = 'P')
begin
   drop procedure lgt_sp_extended_postSaveReceiptEntity;
end
      
go

create  procedure [dbo].[lgt_sp_extended_postSaveReceiptEntity] (                      
             
    @nRowId int,  
   @lIsNewEntry bit,     
   @nLoginBranchRowId int,    
   @sFinancialYear varchar(4),     
   @sAddedGcRowIds varchar(3000),    
   @sDeletedGcRowIds varchar(3000),  
   @sJsonEntity varchar(max)  
   ,@nLoginuserRowId int 
 )                  
as                      
begin                       
  declare @sCustomErrMsg varchar(500) = ''                       
                
  declare  @siteid float,@vch_remarks varchar(450);                                    
  set @siteid =1   
  --update settled amound correctlt here start
  update TBL_RECEIPT_ON_ACCOUNT_DETAILS set settled_amount=0 where on_account_details2receipt_head = @nRowId --and is_payment=0
  DECLARE @totalToSettle FLOAT = 0
DECLARE @remaining FLOAT = 0


SELECT @totalToSettle =
    ISNULL(SUM(ISNULL(recd_amt,0) -- + ISNULL(deduction,0)
	),0)
FROM TBL_RECEIPT_DET
WHERE recdet2rec_head = @nRowId --AND is_payment=0

SET @remaining = @totalToSettle


DECLARE 
    @rowId INT,
    @balance FLOAT,
    @settled FLOAT,
    @available FLOAT,
    @applyAmount FLOAT

DECLARE settle_cursor CURSOR FOR
SELECT row_id, balance_amount, settled_amount
FROM TBL_RECEIPT_ON_ACCOUNT_DETAILS
WHERE on_account_details2receipt_head = @nRowId --AND  is_payment=0
ORDER BY row_id   

OPEN settle_cursor

FETCH NEXT FROM settle_cursor INTO @rowId, @balance, @settled

WHILE @@FETCH_STATUS = 0 AND @remaining > 0
BEGIN
    SET @available = @balance - @settled

    IF @available < 0
        SET @available = 0

    SET @applyAmount =
        CASE 
            WHEN @remaining <= @available THEN @remaining
            ELSE @available
        END

    IF @applyAmount > 0
    BEGIN
        UPDATE TBL_RECEIPT_ON_ACCOUNT_DETAILS
        SET 
            settled_amount = settled_amount + @applyAmount
        WHERE row_id = @rowId --AND is_payment=0
        AND (settled_amount + @applyAmount) <= balance_amount
    END

    SET @remaining = @remaining - @applyAmount

    FETCH NEXT FROM settle_cursor INTO @rowId, @balance, @settled
END

CLOSE settle_cursor
DEALLOCATE settle_cursor


UPDATE tbl_receipts_head
SET net_pay =
    ISNULL((
        SELECT SUM(ISNULL(recd_amt,0) 
		--+ ISNULL(deduction,0) 
		)
        FROM TBL_RECEIPT_DET
        WHERE recdet2rec_head = @nRowId  --and is_payment=0
    ),0)
    -
    ISNULL((
        SELECT SUM(ISNULL(settled_amount,0))
        FROM TBL_RECEIPT_ON_ACCOUNT_DETAILS
        WHERE on_account_details2receipt_head = @nRowId -- AND  is_payment=0
    ),0)
WHERE row_id = @nRowId


 
                        
  declare @billdate as datetime, @total_amount float ,@tdsamt float,@dedamt float  
  , @excessamt float                     
   ,@bill_createdby2branch int ,@bill_createdfor2bus_acc int,   
   @transactionDate datetime2,@transactionId varchar(max),
   @bill_createdfor2bus_dept int,                       
   @bill_createdby2user int ,  @paymode as int,                    
   @bill_for2bus_cust int,  @bill_number varchar(20), 
   @frombr varchar(250), @tobranch varchar(250)  ,@bankledgers int , @is_final int                   
              declare @RefrenceId varchar(max)
			  select @RefrenceId= bill_number from tbl_receipts_head where row_id=@nRowId
			  
			  

 

  select @bill_number = bill_number, @billdate =billdate,@bill_createdby2branch =  
  bill_recfor2branch, @bill_createdfor2bus_acc = bill_createdfor2bus_acc                      
  ,@bill_createdfor2bus_dept = bill_createdfor2bus_dept , @paymode= receipt_type2app_elm, 
  @bill_createdby2user = bill_createdby2user, @bill_for2bus_cust = bill_for2bus_cust
  ,@total_amount = total_inv_rec_amt,@bankledgers = isnull(chq_bank2ledgers,0)
  , @is_final = isnull(isfinal,0),@transactionDate=chq_dt,@transactionId=trans_no
   from tbl_receipts_head WITH (NOLOCK) where row_id= @nRowId                      
 --declare @settleamt float=0;
 --SELECT 
 --   @settleamt =
 --       ISNULL((
 --           SELECT SUM(ISNULL(recd_amt,0))
 --           FROM tbl_bill_challans_det
 --           WHERE recdet2rec_head = @nRowId AND  is_payment=0
 --       ),0)
 --       -
 --       ISNULL((
 --           SELECT OnAccountAmt
 --           FROM TBL_BILL_RECEIPTS
 --           WHERE row_id IN (
 --               SELECT on_account_id2receipt_head
 --               FROM TBL_RECEIPT_ON_ACCOUNT_DETAILS
 --               WHERE on_account_details2receipt_head = @nRowId AND  is_payment=0
 --           )
 --       ),0);
 declare @settleamt float=0;

-- Calculate total received amount for the challans
declare @total_recd_amt float = 0;
SELECT @total_recd_amt = ISNULL(SUM(ISNULL(recd_amt,0)), 0)
FROM TBL_RECEIPT_DET
WHERE recdet2rec_head = @nRowId  --AND is_payment=0;

-- Calculate total aggregated OnAccountAmt across all linked receipts safely
declare @total_on_account_amt float = 0;
SELECT @total_on_account_amt = ISNULL(SUM(ISNULL(br.OnAccountAmt, 0)), 0)
FROM tbl_receipts_head br
WHERE br.row_id IN (
    SELECT DISTINCT od.on_account_id2receipt_head
    FROM TBL_RECEIPT_ON_ACCOUNT_DETAILS od
    WHERE od.on_account_details2receipt_head = @nRowId  --AND od.is_payment = 0
);

-- Set final scalar calculation safely
SET @settleamt = @total_recd_amt - @total_on_account_amt;
   declare  @vmaster_row_id  as [int] =0,@vmaster2vouchertype as int =0                      
   ,@vch_doc_type2app_elm as int=0 ,@finYearID as int   =0  ,@Parentreference_row_id int                          
    
	select @vmaster2vouchertype=row_id  from TBL_VOUCHERTYPE with(nolock) where vt_name='Receipt'                        
 
   set @vmaster_row_id =0                      
   select top 1 @vmaster_row_id=row_id from TBL_VMASTER with(nolock) where _f_row_id=@nRowId
   and _f_obj_id=131                          
    and vmaster2vouchertype =@vmaster2vouchertype and row_id >0                    
                      
  if   exists(select top 1 row_id from  tbl_vmaster  with(nolock) where row_id =@vmaster_row_id)                             
  begin                            
    delete from tbl_vmaster where row_id =@vmaster_row_id        and row_id >0  
	delete from [TBL_REFERENCE ] where ref_vch_no2voucherdetail in (select row_id from
			    TBL_VOUCHER_DETAIL where voucherdetail2vmaster=@vmaster_row_id   and row_id >0)
	 delete from TBL_VOUCHER_DETAIL where voucherdetail2vmaster=@vmaster_row_id   and row_id >0                            
  end                      
            
   if @is_final =0                      
	begin                      
		set @sCustomErrMsg = replace('Receipt posting will post after Final Tick clicked. ', '{0}',                       
						@bill_number);                      
		goto Normal_Exit;                      
	end  
			

   select @total_amount = sum(recd_amt) + sum(isnull(tds,0)) + sum(isnull(deduction,0)) 
   , @dedamt= sum(isnull(deduction,0)) , @tdsamt =sum(isnull(tds,0)),
   @excessamt =  sum(isnull(excess_amt,0))
   from TBL_RECEIPT_DET WITH (NOLOCK) 
   where recdet2rec_head = @nRowId
   --select @total_amount=(@total_amount);
   declare @Net_Pay float;
   select @Net_Pay =net_pay from tbl_receipts_head where row_id=@nRowId;
   declare  @voucherdetail2ledgers as int=0,@branchledger as int=0                      
   select @voucherdetail2ledgers = isnull((select bus_cust_ledger2ledgers from tbl_bus_cust  with(nolock)                      
			where row_id =  @bill_for2bus_cust ),0)                      
   	if @voucherdetail2ledgers =0                      
   begin   
   declare @ChallenNo varchar(max);
   SELECT @ChallenNo=bill_number FROM tbl_receipts_head WHERE row_id = @nRowId;

  set @sCustomErrMsg = replace('Ledger Not Link To selected Customer,please link ledger to Customer ,save process aborted','{0}',                      
  @ChallenNo);                      
   goto Custom_Error_Exit;                      
   end  
   Declare @Debit_RowID int,@Credit_RowID int                      
		declare   @againstREFERENCE as int =268435683                    
		declare   @OnAccountREFERENCE as int =268435684                    
		set @Debit_RowID=268435687; set @Credit_RowID=268435634;                     
                       
  
   select  top 1 @finYearID=row_id from TBL_FIN_YEAR with(nolock) where (YEAR(year1))=
   YEAR(@billdate)-1                       
   and (YEAR(year2))= YEAR(@billdate)                       
                         
                     
   --set @vch_remarks='  Bill receipt:'+ @bill_number       
declare  @custname as varchar(200),@paymodedetails as varchar(200)                          
   select @custname = isnull((select cust_name from tbl_bus_cust  with(nolock)                          
   where row_id =  @bill_for2bus_cust ),0)  
   select  @paymodedetails = (select top 1 elm_ref from tbl_app_list_elm where 
   row_id = @paymode)

  --declare @referenceid as varchar(100)  
  --  select @referenceid = (select top 1 challen_id
  -- from TBL_CHALLEN_HEAD_SALES    r with (nolock),  
  -- TBL_BILL_CHALLANS_DET  bd  with (nolock) where bd.recdet2chalen_head = r.row_id  and isnull(bd.is_payment,0)=0
  -- and recdet2rec_head = @nRowId)  
  DECLARE @referenceid VARCHAR(MAX);

SELECT @referenceid = STUFF((
    SELECT ',' + r.challen_id
    FROM TBL_CHALLEN_HEAD_SALES r WITH (NOLOCK)
    INNER JOIN TBL_RECEIPT_DET bd WITH (NOLOCK)
        ON bd.recdet2chalen_head = r.row_id
    WHERE --bd.is_payment = 0 AND 
	bd.recdet2rec_head = @nRowId
	 FOR XML PATH(''), TYPE
).value('.', 'NVARCHAR(MAX)'), 1, 1, '');
     set @vch_remarks='Receipt NO.-'+ isnull(@bill_number,'') +','
   + isnull(@paymodedetails,'') +' , ISSUED TO '  + isnull(@custname ,'')    
   + ' against :' +isnull(@referenceid ,'')
       
  set @vmaster_row_id =0                      
  declare @OnAccount int,@onAccountAmt float;
select @OnAccount = isnull(OnAccount,0) ,@onAccountAmt=isnull(OnAccountAmt,0)  from tbl_receipts_head where row_id=@nRowId


  if @total_amount <>0   

     begin 
	 if(@Net_Pay < 0)
	 begin
	 set @Net_Pay=0;
	 end
	 select @vmaster_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 133                       
   update tbl_rowids  set offset = offset +1  where tbl_id = 133                                                             
   select @vmaster_row_id = POWER(2,28)*@siteid + isnull(@vmaster_row_id,1)                                    
                           
                      
   declare @series_id as varchar(50)                      
   Declare @tblseries_id table(InvoiceNumber varchar(50) )                        
   delete from @tblseries_id                      
   insert into @tblseries_id(InvoiceNumber) exec lgt_sp_GetCashSeriesNumber @nLoginBranchRowId                           
   SELECT @series_id=InvoiceNumber FROM @tblseries_id                         
                           
  declare  @BILLRECEIPTStblID int  =131     
                                       
     insert into   tbl_vmaster  (                      
      row_id, vch_date ,vch_remarks,  create_date,                       
      doc_num, vmaster2vouchertype ,vmaster2branch ,vmaster2busdept, vch_createdfor2bus_acc,                      
      vch_createdby2user ,vch_belongs2fin_year, vch_status2app_elm, series_id,                       
      vch_doc_type2app_elm, is_edit ,_f_row_id, _f_obj_id,chqdate,chqno )                      
     values                      
      (@vmaster_row_id,@billdate ,@vch_remarks,getdate(),@bill_number,@vmaster2vouchertype,                      
      @bill_createdby2branch   , @bill_createdfor2bus_dept,@bill_createdfor2bus_acc,                       
      @bill_createdby2user,@finYearID ,268435647                      
     ,@series_id,  @vch_doc_type2app_elm,0,@nRowId,@BILLRECEIPTStblID ,@transactionDate,@transactionId
 )                      
                      
      declare @vdetails_row_id    as [int]                                                                                                                     
      select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                   
      update tbl_rowids  set offset = offset +1  where tbl_id = 134                                                 
      select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                          
  ---credit to vendor ledger                      
     declare @iscustwise int=0;
	 select @iscustwise= ISNULL(is_super_biling,0) from tbl_receipts_head where row_id=@nRowId
	 if(@iscustwise=0)
	 begin
	 insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers                      
    ,vch_amt_type2app_elm,narration)                      
    values (@vdetails_row_id,@Net_Pay+@tdsamt +@dedamt,@vmaster_row_id,@voucherdetail2ledgers
	,@Credit_RowID,'Credit') 
 
DECLARE @StartOffset BIGINT
DECLARE @InsertCount INT


SELECT @StartOffset = offset
FROM tbl_rowids WITH (UPDLOCK, HOLDLOCK)
WHERE tbl_id = 136
SELECT @InsertCount = COUNT(*)
FROM TBL_RECEIPT_DET
WHERE recdet2rec_head = @nRowId --AND is_payment=0
-- Update offset correctly
UPDATE tbl_rowids
SET offset = offset + @InsertCount
WHERE tbl_id = 136


INSERT INTO [TBL_REFERENCE ]
(
    row_id,
    referenceid,
    amount,
    referencedate,
    ref_vch_no2voucherdetail,
    ref_branch2branch,
    ref_type2app_elm,
    amt_type2app_elm,
    party2Buscust,
    parent_ref2Reference,
    Total_Received_Amount,
    Ref_FromDocument
)
SELECT
    POWER(2,28)*@siteid +
    @StartOffset +
    ROW_NUMBER() OVER (ORDER BY d.recdet2chalen_head)-1,

    ch.challen_id,
    ISNULL(d.recd_amt,0) + ISNULL(d.deduction,0) + ISNULL(d.tds,0),
    @billdate,
    @vdetails_row_id,
    @bill_createdby2branch,
    @againstREFERENCE,
    @Credit_RowID,
    @bill_for2bus_cust,
    0,
    0,
    'RECEIPT'

FROM TBL_RECEIPT_DET d
INNER JOIN tbl_challen_head_sales ch
    ON ch.row_id = d.recdet2chalen_head
WHERE d.recdet2rec_head = @nRowId  --AND d.is_payment=0



   ---on account reference record insert start
				  

	IF EXISTS (
    SELECT 1 
    FROM TBL_RECEIPT_ON_ACCOUNT_DETAILS
    WHERE on_account_details2receipt_head = @nRowId
    AND ISNULL(settled_amount,0) > 0  --AND  is_payment=0
)
BEGIN

    DECLARE @StartOffset1 BIGINT
    DECLARE @InsertCount1 INT

    -- Lock and get starting offset
    SELECT @StartOffset1 = offset
    FROM tbl_rowids WITH (UPDLOCK, HOLDLOCK)
    WHERE tbl_id = 136

    -- Count rows to insert
    SELECT @InsertCount1 = COUNT(*)
    FROM TBL_RECEIPT_ON_ACCOUNT_DETAILS
    WHERE on_account_details2receipt_head = @nRowId
    AND ISNULL(settled_amount,0) > 0  -- AND  is_payment=0

    -- Insert rows
    INSERT INTO [TBL_REFERENCE ]
    (
        row_id,
        referenceid,
        amount,
        referencedate,
        ref_vch_no2voucherdetail,
        ref_branch2branch,
        ref_type2app_elm,
        amt_type2app_elm,
        party2Buscust,
        parent_ref2Reference,
        Total_Received_Amount,
        Ref_FromDocument
		,_f_row_id
    )
    SELECT
        POWER(2,28)*@siteid + 
        @StartOffset1 + ROW_NUMBER() OVER (ORDER BY d.row_id)-1,

        br.bill_number,
        d.settled_amount,
        @billdate,
        @vdetails_row_id,
        @bill_createdby2branch,
        @againstREFERENCE,
		
        @Debit_RowID,
        @bill_for2bus_cust,
        0,
        0,
        'RECEIPT'
		,br.row_id

    FROM TBL_RECEIPT_ON_ACCOUNT_DETAILS d
    INNER JOIN tbl_receipts_head br
        ON br.row_id = d.on_account_id2receipt_head
    WHERE d.on_account_details2receipt_head = @nRowId
    AND ISNULL(d.settled_amount,0) > 0  --AND  d.is_payment=0

    -- Update offset exactly by inserted count
    UPDATE tbl_rowids
    SET offset = offset + @InsertCount1
    WHERE tbl_id = 136

END
end
ELSE
BEGIN
    DECLARE
        @challanDetRowId BIGINT,
        @challanRowId BIGINT,
        @challanId VARCHAR(100),
        @challanBusCust BIGINT,
        @challanLedger BIGINT,
        @challanCustName VARCHAR(500),

        @recdAmount FLOAT,
        @deductionAmount FLOAT,
        @tdsAmount FLOAT,

        @SetlAmtFromDetInOnAct FLOAT,
        @RemainingAmtForPosting FLOAT,

        @OnAccDetRowId BIGINT,
        @OnAccReceiptRowId BIGINT,
        @referenceRecId VARCHAR(100), 
		@referenceRecIdRowId int,
        @balanceAmt FLOAT,
        @alreadySettleAmt FLOAT,
        @setAmt FLOAT,
        @SettleAmts FLOAT,

        @ConcatRowIds VARCHAR(MAX),
        @ConcatAmts VARCHAR(MAX),
        @TotalSettledAmount FLOAT,

        @reference_row_id BIGINT;

    ---------------------------------------------------------
    -- 1. DEFINE A TEMPORARY LOGIC STORAGE TABLE 
    ---------------------------------------------------------
    DECLARE @TmpVoucherPosting TABLE (
        ChallanDetRowId BIGINT,
        ChallanLedger INT,
        ChallanId VARCHAR(100),
        ChallanBusCust INT,
        CalculatedPostingAmt FLOAT, -- RemainingAmtForPosting + tds + deduction
        RecdAmount FLOAT,
        DeductionAmount FLOAT,
        TdsAmount FLOAT,
        GeneratedVoucherDetailRowId BIGINT NULL -- Will be populated post-grouping
    );

    ---------------------------------------------------------
    -- CHALLAN CURSOR
    ---------------------------------------------------------
    DECLARE challan_cursor CURSOR FOR
    SELECT
        d.row_id,
        d.recdet2chalen_head,
        ch.challen_id,
        ch.chal_for2bus_cust,
        ISNULL(bc.bus_cust_ledger2ledgers, 0),
        bc.cust_name,
        ISNULL(d.recd_amt, 0),
        ISNULL(d.deduction, 0),
        ISNULL(d.tds, 0)
    FROM TBL_RECEIPT_DET d
    INNER JOIN tbl_challen_head_sales ch ON ch.row_id = d.recdet2chalen_head
    LEFT JOIN tbl_bus_cust bc ON bc.row_id = ch.chal_for2bus_cust
    WHERE d.recdet2rec_head = @nRowId
      --AND ISNULL(d.is_payment, 0) = 0
    ORDER BY d.row_id;

    OPEN challan_cursor;
    FETCH NEXT FROM challan_cursor INTO
        @challanDetRowId, @challanRowId, @challanId, @challanBusCust, 
        @challanLedger, @challanCustName, @recdAmount, @deductionAmount, @tdsAmount;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        IF (ISNULL(@challanLedger, 0) = 0)
        BEGIN
            RAISERROR('Ledger Not Linked For Customer : %s', 16, 1, @challanCustName);
            CLOSE challan_cursor;
            DEALLOCATE challan_cursor;
            RETURN;
        END

        SET @SetlAmtFromDetInOnAct = @recdAmount; 
        SET @RemainingAmtForPosting = @SetlAmtFromDetInOnAct;
        
        SET @ConcatRowIds = '';
        SET @ConcatAmts = '';
        SET @TotalSettledAmount = 0;

        ---------------------------------------------------------
        -- ON ACCOUNT CURSOR 
        ---------------------------------------------------------
        DECLARE onacc_cursor CURSOR FOR
        SELECT
            od.row_id,
            od.on_account_id2receipt_head,
            ISNULL(od.balance_amount, 0),
            ISNULL(od.set_amt_sup_bp, 0),
            br.bill_number
			,br.row_id
        FROM TBL_RECEIPT_ON_ACCOUNT_DETAILS od
        INNER JOIN tbl_receipts_head br ON br.row_id = od.on_account_id2receipt_head
        WHERE od.on_account_details2receipt_head = @nRowId
         -- AND ISNULL(od.is_payment, 0) = 0
          AND (ISNULL(od.balance_amount, 0) - ISNULL(od.set_amt_sup_bp, 0)) > 0 
        ORDER BY od.row_id;

        OPEN onacc_cursor;
        FETCH NEXT FROM onacc_cursor INTO @OnAccDetRowId, @OnAccReceiptRowId, @balanceAmt, @alreadySettleAmt, @referenceRecId,@referenceRecIdRowId;

        WHILE @@FETCH_STATUS = 0 AND @RemainingAmtForPosting > 0
        BEGIN
            SET @setAmt = @balanceAmt - @alreadySettleAmt;

            IF (@setAmt >= @RemainingAmtForPosting)
                SET @SettleAmts = @RemainingAmtForPosting;
            ELSE
                SET @SettleAmts = @setAmt;

            UPDATE TBL_RECEIPT_ON_ACCOUNT_DETAILS
            SET set_amt_sup_bp = @SettleAmts
            WHERE row_id = @OnAccDetRowId;

            SET @ConcatRowIds = CASE WHEN @ConcatRowIds = '' THEN CAST(@OnAccReceiptRowId AS VARCHAR(MAX)) ELSE @ConcatRowIds + ',' + CAST(@OnAccReceiptRowId AS VARCHAR(MAX)) END;
            SET @ConcatAmts = CASE WHEN @ConcatAmts = '' THEN CAST(@SettleAmts AS VARCHAR(MAX)) ELSE @ConcatAmts + ',' + CAST(@SettleAmts AS VARCHAR(MAX)) END;
            
            SET @TotalSettledAmount = @TotalSettledAmount + @SettleAmts;
            SET @RemainingAmtForPosting = @RemainingAmtForPosting - @SettleAmts;

            ---------------------------------------------------------
            -- INSERT ON-ACCOUNT REFERENCES (TEMPORARILY USING VALUE 0 FOR VOUCHER REFLINK)
            ---------------------------------------------------------
            SELECT TOP 1 @reference_row_id = offset FROM tbl_rowids WITH (UPDLOCK, HOLDLOCK) WHERE tbl_id = 136;
            UPDATE tbl_rowids SET offset = offset + 1 WHERE tbl_id = 136;
            SET @reference_row_id = POWER(2, 28) * ISNULL(@siteid, 1) + ISNULL(@reference_row_id, 1);

            INSERT INTO [TBL_REFERENCE ] (
                row_id, referenceid, amount, referencedate, ref_vch_no2voucherdetail,
                ref_branch2branch, ref_type2app_elm, amt_type2app_elm, party2Buscust,
                parent_ref2Reference, Total_Received_Amount, Ref_FromDocument,_f_row_id
            )
            VALUES (
                @reference_row_id, @referenceRecId, @SettleAmts, @billdate, 
                0, -- Will map later dynamically using Ledger criteria 
                @bill_createdby2branch, @againstREFERENCE, @Debit_RowID, @challanBusCust, 0, 0, 
				' RECEIPT ONACCOUNT_SETTLEMENT',@referenceRecIdRowId
            );

            FETCH NEXT FROM onacc_cursor INTO @OnAccDetRowId, @OnAccReceiptRowId, @balanceAmt, @alreadySettleAmt, @referenceRecId,@referenceRecIdRowId;
        END;

        CLOSE onacc_cursor;
        DEALLOCATE onacc_cursor;

        UPDATE TBL_RECEIPT_DET
        SET 
            amt_for_pstng_det = @RemainingAmtForPosting,
            row_id_onAcc_setl_amt = CASE WHEN @ConcatRowIds = '' THEN NULL ELSE @ConcatRowIds END,
            Setled_amt_onAcc_setl_amt = CASE WHEN @ConcatAmts = '' THEN NULL ELSE @ConcatAmts END
        WHERE row_id = @challanDetRowId;

        ---------------------------------------------------------
        -- STAGE DATA INTO WORK-SET INSTEAD OF DIRECT LIVE WRITE
        ---------------------------------------------------------
        INSERT INTO @TmpVoucherPosting (ChallanDetRowId, ChallanLedger, ChallanId, ChallanBusCust, CalculatedPostingAmt, RecdAmount, DeductionAmount, TdsAmount)
        VALUES (@challanDetRowId, @challanLedger, @challanId, @challanBusCust, (@RemainingAmtForPosting + @tdsAmount + @deductionAmount), @recdAmount, @deductionAmount, @tdsAmount);

        ---------------------------------------------------------
        -- COMPULSORY FIRST CHALLAN HEAD REFERENCE ENTRY (TEMPORARILY USING 0)
        ---------------------------------------------------------
        SELECT TOP 1 @reference_row_id = offset FROM tbl_rowids WITH (UPDLOCK, HOLDLOCK) WHERE tbl_id = 136;
        UPDATE tbl_rowids SET offset = offset + 1 WHERE tbl_id = 136;
        SET @reference_row_id = POWER(2, 28) * ISNULL(@siteid, 1) + ISNULL(@reference_row_id, 1);

        INSERT INTO [TBL_REFERENCE ] (
            row_id, referenceid, amount, referencedate, ref_vch_no2voucherdetail,
            ref_branch2branch, ref_type2app_elm, amt_type2app_elm, party2Buscust,
            parent_ref2Reference, Total_Received_Amount, Ref_FromDocument
        )
        VALUES (
            @reference_row_id, @challanId, (@recdAmount + @deductionAmount + @tdsAmount), @billdate, 
            0, -- Will map later dynamically using Ledger criteria
            @bill_createdby2branch, @againstREFERENCE, @Credit_RowID, @challanBusCust, 0, 0, 'RECEIPT'
        );

        FETCH NEXT FROM challan_cursor INTO
            @challanDetRowId, @challanRowId, @challanId, @challanBusCust, 
            @challanLedger, @challanCustName, @recdAmount, @deductionAmount, @tdsAmount;
    END;

    CLOSE challan_cursor;
    DEALLOCATE challan_cursor;

    ---------------------------------------------------------
    -- 2. SUMMARIZE, GENERATE IDS AND POST GROUPED LEDGERS
    ---------------------------------------------------------
    DECLARE @CurrentLedger INT, @SummedAmt FLOAT, @MergedChallanIds VARCHAR(MAX), @voucherdetail_row_id_new BIGINT;

    DECLARE grouped_post_cursor CURSOR FOR
    SELECT 
        ChallanLedger, 
        SUM(CalculatedPostingAmt),
        STUFF((SELECT ',' + t2.ChallanId FROM @TmpVoucherPosting t2 WHERE t2.ChallanLedger = t1.ChallanLedger FOR XML PATH('')), 1, 1, '')
    FROM @TmpVoucherPosting t1
    GROUP BY ChallanLedger;

    OPEN grouped_post_cursor;
    FETCH NEXT FROM grouped_post_cursor INTO @CurrentLedger, @SummedAmt, @MergedChallanIds;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        -- Generate one voucher detail ID per ledger group
        SELECT TOP 1 @voucherdetail_row_id_new = offset FROM tbl_rowids WITH (UPDLOCK, HOLDLOCK) WHERE tbl_id = 134;
        UPDATE tbl_rowids SET offset = offset + 1 WHERE tbl_id = 134;
        SET @voucherdetail_row_id_new = POWER(2, 28) * ISNULL(@siteid, 1) + ISNULL(@voucherdetail_row_id_new, 1);

        -- Write Grouped Entry
        INSERT INTO TBL_VOUCHER_DETAIL (
            row_id, amount, voucherdetail2vmaster, voucherdetail2ledgers, vch_amt_type2app_elm, narration
        )
        VALUES (
            @voucherdetail_row_id_new, @SummedAmt, @vmaster_row_id, @CurrentLedger, @Credit_RowID, 'Credit - ' + ISNULL(@MergedChallanIds, '')
        );

        -- Update temporary runtime log map with the generated ID
        UPDATE @TmpVoucherPosting 
        SET GeneratedVoucherDetailRowId = @voucherdetail_row_id_new 
        WHERE ChallanLedger = @CurrentLedger;

        ---------------------------------------------------------
        -- 3. LINK BACK THE REFERENCES ACCURATELY USING THE CURRENT ID
        ---------------------------------------------------------
        -- Update Challan Reference types
        UPDATE r
        SET r.ref_vch_no2voucherdetail = @voucherdetail_row_id_new
        FROM [TBL_REFERENCE ] r
        INNER JOIN @TmpVoucherPosting tmp ON tmp.ChallanId = r.referenceid AND tmp.ChallanLedger = @CurrentLedger
        WHERE r.ref_vch_no2voucherdetail = 0 AND r.Ref_FromDocument = 'RECEIPT';

        -- Update On-Account Reference types matching current ledger branch properties
        UPDATE r
        SET r.ref_vch_no2voucherdetail = @voucherdetail_row_id_new
        FROM [TBL_REFERENCE ] r
        WHERE r.ref_vch_no2voucherdetail = 0 
          AND r.Ref_FromDocument = 'ONACCOUNT_SETTLEMENT'
          AND r.party2Buscust IN (SELECT ChallanBusCust FROM @TmpVoucherPosting WHERE ChallanLedger = @CurrentLedger);

        FETCH NEXT FROM grouped_post_cursor INTO @CurrentLedger, @SummedAmt, @MergedChallanIds;
    END;

    CLOSE grouped_post_cursor;
    DEALLOCATE grouped_post_cursor;
END;
--ELSE
--BEGIN
--    DECLARE
--        @challanDetRowId BIGINT,
--        @challanRowId BIGINT,
--        @challanId VARCHAR(100),
--        @challanBusCust BIGINT,
--        @challanLedger BIGINT,
--        @challanCustName VARCHAR(500),

--        @recdAmount FLOAT,
--        @deductionAmount FLOAT,
--        @tdsAmount FLOAT,

--        @SetlAmtFromDetInOnAct FLOAT,
--        @RemainingAmtForPosting FLOAT,

--        @OnAccDetRowId BIGINT,
--        @OnAccReceiptRowId BIGINT,
--        @referenceRecId VARCHAR(100), 

--        @balanceAmt FLOAT,
--        @alreadySettleAmt FLOAT,
--        @setAmt FLOAT,
--        @SettleAmts FLOAT,

--        -- Variables to accumulate comma-separated values for multiple settlements
--        @ConcatRowIds VARCHAR(MAX),
--        @ConcatAmts VARCHAR(MAX),
--        @TotalSettledAmount FLOAT,

--        @reference_row_id BIGINT,
--        @voucherdetail_row_id BIGINT

--    ---------------------------------------------------------
--    -- CRITICAL SAFETY CHECK: Ensure global setup variables don't break
--    -- (If these are assigned above your ELSE block, apply TOP 1 to them there!)
--    ---------------------------------------------------------

--    ---------------------------------------------------------
--    -- CHALLAN CURSOR
--    ---------------------------------------------------------
--    DECLARE challan_cursor CURSOR FOR
--    SELECT
--        d.row_id,
--        d.recdet2chalen_head,
--        ch.challen_id,
--        ch.chal_for2bus_cust,
--        ISNULL(bc.bus_cust_ledger2ledgers, 0),
--        bc.cust_name,
--        ISNULL(d.recd_amt, 0),
--        ISNULL(d.deduction, 0),
--        ISNULL(d.tds, 0)
--    FROM tbl_bill_challans_det d
--    INNER JOIN tbl_challen_head_sales ch ON ch.row_id = d.recdet2chalen_head
--    LEFT JOIN tbl_bus_cust bc ON bc.row_id = ch.chal_for2bus_cust
--    WHERE d.recdet2rec_head = @nRowId
--      AND ISNULL(d.is_payment, 0) = 0
--    ORDER BY d.row_id;

--    OPEN challan_cursor;
--    FETCH NEXT FROM challan_cursor INTO
--        @challanDetRowId, @challanRowId, @challanId, @challanBusCust, 
--        @challanLedger, @challanCustName, @recdAmount, @deductionAmount, @tdsAmount;

--    WHILE @@FETCH_STATUS = 0
--    BEGIN
--        ---------------------------------------------------------
--        -- CUSTOMER LEDGER VALIDATION
--        ---------------------------------------------------------
--        IF (ISNULL(@challanLedger, 0) = 0)
--        BEGIN
--            RAISERROR('Ledger Not Linked For Customer : %s', 16, 1, @challanCustName);
--            CLOSE challan_cursor;
--            DEALLOCATE challan_cursor;
--            RETURN;
--        END

--        ---------------------------------------------------------
--        -- SETUP INITIAL VALUES FOR CURRENT CHALLAN DET
--        ---------------------------------------------------------
--        SET @SetlAmtFromDetInOnAct = @recdAmount; --+ @deductionAmount;
--        SET @RemainingAmtForPosting = @SetlAmtFromDetInOnAct;
        
--        SET @ConcatRowIds = '';
--        SET @ConcatAmts = '';
--        SET @TotalSettledAmount = 0;

--        ---------------------------------------------------------
--        -- GENERATE VOUCHER DETAIL ROW_ID UPFRONT
--        ---------------------------------------------------------
--        SELECT TOP 1 @voucherdetail_row_id = offset FROM tbl_rowids WITH (UPDLOCK, HOLDLOCK) WHERE tbl_id = 134;
--        UPDATE tbl_rowids SET offset = offset + 1 WHERE tbl_id = 134;
--        SET @voucherdetail_row_id = POWER(2, 28) * ISNULL(@siteid, 1) + ISNULL(@voucherdetail_row_id, 1);

--        ---------------------------------------------------------
--        -- ON ACCOUNT CURSOR 
--        ---------------------------------------------------------
--        DECLARE onacc_cursor CURSOR FOR
--        SELECT
--            od.row_id,
--            od.on_account_id2receipt_head,
--            ISNULL(od.balance_amount, 0),
--            ISNULL(od.set_amt_sup_bp, 0),
--            br.bill_number
--        FROM TBL_RECEIPT_ON_ACCOUNT_DETAILS od
--        INNER JOIN TBL_BILL_RECEIPTS br ON br.row_id = od.on_account_id2receipt_head
--        WHERE od.on_account_details2receipt_head = @nRowId
--          AND ISNULL(od.is_payment, 0) = 0
--          AND (ISNULL(od.balance_amount, 0) - ISNULL(od.set_amt_sup_bp, 0)) > 0 
--        ORDER BY od.row_id;

--        OPEN onacc_cursor;
--        FETCH NEXT FROM onacc_cursor INTO @OnAccDetRowId, @OnAccReceiptRowId, @balanceAmt, @alreadySettleAmt, @referenceRecId;

--        WHILE @@FETCH_STATUS = 0 AND @RemainingAmtForPosting > 0
--        BEGIN
--            SET @setAmt = @balanceAmt - @alreadySettleAmt;

--            ---------------------------------------------------------
--            -- SETTLEMENT LOGIC 
--            ---------------------------------------------------------
--            IF (@setAmt >= @RemainingAmtForPosting)
--            BEGIN
--                SET @SettleAmts = @RemainingAmtForPosting;
--            END
--            ELSE
--            BEGIN
--                SET @SettleAmts = @setAmt;
--            END

--            ---------------------------------------------------------
--            -- UPDATE ON ACCOUNT RECORD
--            ---------------------------------------------------------
--            UPDATE TBL_RECEIPT_ON_ACCOUNT_DETAILS
--            SET set_amt_sup_bp = @SettleAmts
--            WHERE row_id = @OnAccDetRowId;

--            ---------------------------------------------------------
--            -- CONCATENATE ROW_IDS AND SETTLED AMOUNTS
--            ---------------------------------------------------------
--            SET @ConcatRowIds = CASE WHEN @ConcatRowIds = '' THEN CAST(@OnAccReceiptRowId AS VARCHAR(MAX)) ELSE @ConcatRowIds + ',' + CAST(@OnAccReceiptRowId AS VARCHAR(MAX)) END;
--            SET @ConcatAmts = CASE WHEN @ConcatAmts = '' THEN CAST(@SettleAmts AS VARCHAR(MAX)) ELSE @ConcatAmts + ',' + CAST(@SettleAmts AS VARCHAR(MAX)) END;
            
--            SET @TotalSettledAmount = @TotalSettledAmount + @SettleAmts;
--            SET @RemainingAmtForPosting = @RemainingAmtForPosting - @SettleAmts;

--            ---------------------------------------------------------
--            -- INSERT ON-ACCOUNT CONDITIONAL REFERENCES
--            ---------------------------------------------------------
--            SELECT TOP 1 @reference_row_id = offset FROM tbl_rowids WITH (UPDLOCK, HOLDLOCK) WHERE tbl_id = 136;
--            UPDATE tbl_rowids SET offset = offset + 1 WHERE tbl_id = 136;
--            SET @reference_row_id = POWER(2, 28) * ISNULL(@siteid, 1) + ISNULL(@reference_row_id, 1);

--            INSERT INTO [TBL_REFERENCE ] (
--                row_id, referenceid, amount, referencedate, ref_vch_no2voucherdetail,
--                ref_branch2branch, ref_type2app_elm, amt_type2app_elm, party2Buscust,
--                parent_ref2Reference, Total_Received_Amount, Ref_FromDocument
--            )
--            VALUES (
--                @reference_row_id,
--                @referenceRecId, 
--                @SettleAmts,
--                @billdate,
--                @voucherdetail_row_id,
--                @bill_createdby2branch,
--                @againstREFERENCE,
--                @Debit_RowID,
--                @challanBusCust,
--                0, 0, 'ONACCOUNT_SETTLEMENT'
--            );

--            FETCH NEXT FROM onacc_cursor INTO @OnAccDetRowId, @OnAccReceiptRowId, @balanceAmt, @alreadySettleAmt, @referenceRecId;
--        END;

--        CLOSE onacc_cursor;
--        DEALLOCATE onacc_cursor;

--        ---------------------------------------------------------
--        -- UPDATE THE FINAL RESULTS IN CHALLAN DETAIL
--        ---------------------------------------------------------
--        UPDATE tbl_bill_challans_det
--        SET 
--            amt_for_pstng_det = @RemainingAmtForPosting,
--            row_id_onAcc_setl_amt = CASE WHEN @ConcatRowIds = '' THEN NULL ELSE @ConcatRowIds END,
--            Setled_amt_onAcc_setl_amt = CASE WHEN @ConcatAmts = '' THEN NULL ELSE @ConcatAmts END
--        WHERE row_id = @challanDetRowId;

--        ---------------------------------------------------------
--        -- INSERT MAIN VOUCHER DETAIL RECORD
--        ---------------------------------------------------------
--        INSERT INTO TBL_VOUCHER_DETAIL (
--            row_id, amount, voucherdetail2vmaster, voucherdetail2ledgers, vch_amt_type2app_elm, narration
--        )
--        VALUES (
--            @voucherdetail_row_id,
--            @RemainingAmtForPosting + @tdsAmount + @deductionAmount, 
--            @vmaster_row_id,
--            @challanLedger,
--            @Credit_RowID,
--            'Credit - ' + ISNULL(@challanId, '')
--        );

        
--        -- COMPULSORY FIRST CHALLAN HEAD REFERENCE ENTRY

--        SELECT TOP 1 @reference_row_id = offset FROM tbl_rowids WITH (UPDLOCK, HOLDLOCK) WHERE tbl_id = 136;
--        UPDATE tbl_rowids SET offset = offset + 1 WHERE tbl_id = 136;
--        SET @reference_row_id = POWER(2, 28) * ISNULL(@siteid, 1) + ISNULL(@reference_row_id, 1);

--        INSERT INTO [TBL_REFERENCE ] (
--            row_id, referenceid, amount, referencedate, ref_vch_no2voucherdetail,
--            ref_branch2branch, ref_type2app_elm, amt_type2app_elm, party2Buscust,
--            parent_ref2Reference, Total_Received_Amount, Ref_FromDocument
--        )
--        VALUES (
--            @reference_row_id,
--            @challanId, 
--            (@recdAmount + @deductionAmount +@tdsAmount), 
--            @billdate,
--            @voucherdetail_row_id,
--            @bill_createdby2branch,
--            @againstREFERENCE,
--            @Credit_RowID,
--            @challanBusCust,
--            0, 0, 'RECEIPT'
--        );

--        FETCH NEXT FROM challan_cursor INTO
--            @challanDetRowId, @challanRowId, @challanId, @challanBusCust, 
--            @challanLedger, @challanCustName, @recdAmount, @deductionAmount, @tdsAmount;
--    END;

--    CLOSE challan_cursor;
--    DEALLOCATE challan_cursor;
--END;

--on account reference record insert end
 --if @paymode ='CASH' --credit posting cash    
 if @bankledgers =0--if cash 
     begin                      
		  select @branchledger = isnull((select branches2ledgers from tbl_branch  with(nolock)                      
			where row_id =  @bill_createdby2branch ),0)                      
                         
			if @branchledger =0                      
			begin                      
				set @sCustomErrMsg = replace('branch Ledgers is not linked with the Ledger , save process aborted','{0}',                      
								@bill_number);                      
				goto Custom_Error_Exit;                      
			end   
			IF NOT EXISTS (
    SELECT 1 
    FROM tbl_ledgers WITH (NOLOCK)
    WHERE row_id = @branchledger
)
BEGIN
    SET @sCustomErrMsg = REPLACE(
        'branch Ledgers is not linked with the Ledger , save process aborted', '{0}',
        @bill_number
    );
    GOTO Custom_Error_Exit;
END
			select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                   
			update tbl_rowids  set offset = offset +1  where tbl_id = 134                         
			select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                          
               if(@Net_Pay=0)
			   begin
			insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers                      
			,vch_amt_type2app_elm,narration )                                    
			values (@vdetails_row_id,@Net_Pay,@vmaster_row_id,@branchledger,@Debit_RowID,'DEBIT')                        
           end
		   else
		   begin
		    	insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers                      
			,vch_amt_type2app_elm,narration )                                    
			values (@vdetails_row_id,(@Net_Pay),@vmaster_row_id,@branchledger,@Debit_RowID,'DEBIT')                        
          
		   end
	end
else
 begin
       	select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                   
			update tbl_rowids  set offset = offset +1  where tbl_id = 134                         
			select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                          
                   if(   @Net_Pay=0) begin
			insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers                      
			,vch_amt_type2app_elm,narration )                                    
			values (@vdetails_row_id,(@Net_Pay),@vmaster_row_id,@bankledgers,@Debit_RowID,'DEBIT')                        
                                
             end
			 else begin
			 	insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers                      
			,vch_amt_type2app_elm,narration )                                    
			values (@vdetails_row_id,(@Net_Pay),@vmaster_row_id,@bankledgers,@Debit_RowID,'DEBIT')                        
              
			 end
     end               
	end	 

	declare @IsOnAccount int=0;
	select @IsOnAccount= isnull(onaccount,0) from tbl_receipts_head where row_id=@nRowId
	if(@IsOnAccount=1)
	begin
	declare @PayModeType int,	 @Onaccountledger int, @OnaccountAmount float,@branchledgeroAC int,@branchAc int;
	 select @PayModeType =isnull(receipt_type2app_elm,0) from tbl_receipts_head where row_id=@nRowId
	 select @branchAc=isnull(bill_recfor2branch,0) from tbl_receipts_head where row_id=@nRowId
	 select @branchledgeroAC=isnull(branches2ledgers,0) from TBL_BRANCH where row_id=@branchAc
	 select @OnaccountAmount =isnull(OnAccountAmt,0) from tbl_receipts_head where row_id=@nRowId

	 if(@branchledgeroAC=0)
	 BEGIN
    SET @sCustomErrMsg = REPLACE(
        'branch Ledgers is not linked with the Ledger , save process aborted', '{0}',
        @bill_number
    );
    GOTO Custom_Error_Exit;
END
IF NOT EXISTS (
    SELECT 1 
    FROM TBL_LEDGERS 
    WHERE row_id = @branchledgeroAC
)
BEGIN
    SET @sCustomErrMsg = REPLACE(
        'Branch Ledger is not available, save process aborted',
        '{0}',
        @bill_number
    );
    GOTO Custom_Error_Exit;
END
	 if(@PayModeType=268435632)--cash
	 begin
	select  @Onaccountledger=@branchledgeroAC ;
	 end
	 else
	 begin
	select  @Onaccountledger=@bankledgers ; 
	 end
	  select @vmaster_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 133                       
   update tbl_rowids  set offset = offset +1  where tbl_id = 133                                                             
   select @vmaster_row_id = POWER(2,28)*@siteid + isnull(@vmaster_row_id,1)                                    
                           
                      
  -- declare @series_id as varchar(50)                      
  -- Declare @tblseries_id table(InvoiceNumber varchar(50) )                        
   delete from @tblseries_id                      
   insert into @tblseries_id(InvoiceNumber) exec lgt_sp_GetCashSeriesNumber @nLoginBranchRowId                           
   SELECT @series_id=InvoiceNumber FROM @tblseries_id                         
                  select @custname = isnull((select cust_name from tbl_bus_cust  with(nolock)                          
   where row_id =  @bill_for2bus_cust ),0)  
   select  @paymodedetails = (select top 1 elm_ref from tbl_app_list_elm where 
   row_id = @paymode)

  insert into   tbl_vmaster  (                      
      row_id, vch_date ,vch_remarks,  create_date,                       
      doc_num, vmaster2vouchertype ,vmaster2branch ,vmaster2busdept, vch_createdfor2bus_acc,                      
      vch_createdby2user ,vch_belongs2fin_year, vch_status2app_elm, series_id,                       
      vch_doc_type2app_elm, is_edit ,_f_row_id, _f_obj_id,chqdate,chqno )                      
     values                      
      (@vmaster_row_id,@billdate ,@vch_remarks,getdate(),@bill_number,@vmaster2vouchertype,                      
      @bill_createdby2branch   , @bill_createdfor2bus_dept,@bill_createdfor2bus_acc,                       
      @bill_createdby2user,@finYearID ,268435647                      
     ,@series_id,  @vch_doc_type2app_elm,0,@nRowId,131,@transactionDate,@transactionId ) 

		select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                   
			update tbl_rowids  set offset = offset +1  where tbl_id = 134                         
			select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                          
                 
			insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers                      
			,vch_amt_type2app_elm,narration )                                    
			values (@vdetails_row_id,(@OnaccountAmount),@vmaster_row_id,@voucherdetail2ledgers,@Credit_RowID,'Credit')                        
                      
			 select @Parentreference_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 136                                                                                                                             
     update tbl_rowids  set offset = offset +1  where tbl_id = 136                                                                                                                                        
     select @Parentreference_row_id = POWER(2,28)*@siteid + isnull(@Parentreference_row_id,1)                                            
                       
   insert into [TBL_REFERENCE ](row_id,referenceid,amount,referencedate, ref_vch_no2voucherdetail,ref_branch2branch,                    
		  ref_type2app_elm,amt_type2app_elm,party2Buscust, parent_ref2Reference,  
		  Total_Received_Amount,Ref_FromDocument)                                                    
     values 
			(@Parentreference_row_id,@RefrenceId,@OnaccountAmount,@billdate, @vdetails_row_id,  
			 @bill_createdby2branch,@OnAccountREFERENCE,@Credit_RowID,@bill_for2bus_cust,0,0,'RECEIPT')      
			 
			 select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                   
			update tbl_rowids  set offset = offset +1  where tbl_id = 134                         
			select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1) 
             
			 	insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers                      
			,vch_amt_type2app_elm,narration )                                    
			values (@vdetails_row_id,(@OnaccountAmount),@vmaster_row_id,@Onaccountledger,@Debit_RowID,'Debit')                        
             

	end

if @dedamt >0 
begin 
	declare @dedLedger as int
		select top 1 @dedLedger=ISNULL(chrg_expenses2ledger,0)
		from TBL_CHRG_HEAD with(nolock) where chrg_code   in ('@DED','@DCT'   )                               
         

		   IF NOT EXISTS (
    SELECT 1 
    FROM tbl_ledgers WITH (NOLOCK)
    WHERE row_id = @dedLedger
)
BEGIN
    SET @sCustomErrMsg = REPLACE(
        'Deduction ChargeHead is not linked with the Ledger , save process aborted', '{0}',
        @bill_number
    );
    GOTO Custom_Error_Exit;
END
--if(@Net_Pay <>0) begin
		   select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                   
			update tbl_rowids  set offset = offset +1  where tbl_id = 134                         
			select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                          
                      
			insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers                      
			,vch_amt_type2app_elm,narration )                                    
			values (@vdetails_row_id,@dedamt,@vmaster_row_id,@dedLedger,@Debit_RowID,'DEBIT')                        
          -- end 
end

if @tdsamt >0 
begin 
--if(@Net_Pay <>0) begin
		declare @tdsLedger as int
		select top 1 @tdsLedger=ISNULL(chrg_expenses2ledger,0)
		from TBL_CHRG_HEAD with(nolock) where chrg_code   in ('@TDS'   )
		
     	select @vdetails_row_id =  offset from tbl_rowids  with (updlock) where tbl_id = 134                                                                                                                   
			update tbl_rowids  set offset = offset +1  where tbl_id = 134                         
			select @vdetails_row_id = POWER(2,28)*@siteid + isnull(@vdetails_row_id,1)                          
                      
			insert into TBL_VOUCHER_DETAIL (row_id,amount,voucherdetail2vmaster,voucherdetail2ledgers                      
			,vch_amt_type2app_elm,narration)                                   
			values (@vdetails_row_id,@tdsamt,@vmaster_row_id,@tdsLedger,@Debit_RowID,'DEBIT')                        
    --end        
end
    declare @validmessage as varchar(150)            
  -- exec [lgt_sp_AccountPostingValidations] @vmaster_row_id,  @validmessage output             
 if len(@validmessage)>1                         
   begin                          
      set @sCustomErrMsg = replace(@validmessage,'{0}',   @bill_number);                          
      goto Custom_Error_Exit;                          
    end                                
  set @sCustomErrMsg =' Receipt Save successfully in Voucher : ' + @series_id                      
                        
   goto Normal_Exit;                      
                      
Custom_Error_Exit:                      
   throw 50001, @sCustomErrMsg, 0;                      
                       
Normal_Exit:                      
                      
 end; 