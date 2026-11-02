/* 
   Date          : 20-10-2023, 31-10-2023, 28-11-2023
   SP Name       : lgt_sp_postSaveGdmEntity
   Description   : This SP will change LR status for added and deleted GC nos from GDM.  Commit is part of GDM save commit.
   Special Note  : As this SP gets called from another core GDM try and catch .. DB transaction no begin..commit ..try catch
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_postSaveBillReceiptEntity' and type = 'P')
begin
   drop procedure lgt_sp_postSaveBillReceiptEntity;
end

go  
  

create procedure [dbo].[lgt_sp_postSaveBillReceiptEntity](
   @nRowId int,
   @lIsNewEntry bit,   
   @nLoginBranchRowId int,  
   @sFinancialYear varchar(4),   
   @sAddedGcRowIds varchar(3000),  
   @sDeletedGcRowIds varchar(3000),
   @sJsonEntity varchar(max)
   ,@nLoginuserRowId int=null
)   
as
begin 
  	declare @sCustomErrMsg varchar(500) = '';
	declare @IsPostingDn int=0;
	select @IsPostingDn=isnull(is_posting_dn,0) from tbl_receipts_head  where row_id = @nRowId
	if(@IsPostingDn=1)
	BEGIN
    THROW 50001,
    'Receipt Entry already Approved. Please Refresh.',
    1;
END;
	if @lIsNewEntry= 1
	begin
     declare @bill_number varchar(20)                     
      EXEC lgt_sp_GetBillingRecieptNumber @nLoginBranchRowId,@bill_number output                       
    --select top 10 * from tbl_bill_receipts               
   
	  update tbl_receipts_head set bill_number =  'REC' +@bill_number where row_id = @nRowId
    

	  end

	     UPDATE a
   SET a.total_inv_rec_amt = (
      SELECT SUM(b.recd_amt)
      FROM TBL_RECEIPT_DET b
      WHERE b.recdet2rec_head = a.row_id  --and is_payment=0
   )
   FROM tbl_receipts_head a
   WHERE a.row_id = @nRowId;

   -- A reference used by an initiated receipt must not be selectable in another
   -- receipt/payment. Deleted references are released before the current set is locked.
   UPDATE dbo.TBL_REFERENCE
      SET is_not_allow = 0
    WHERE row_id IN
    (
        SELECT TRY_CAST(items AS INT)
        FROM dbo.Split_01(@sDeletedGcRowIds, ',')
        WHERE TRY_CAST(items AS INT) IS NOT NULL
    );

   UPDATE R
      SET R.is_not_allow = 1
     FROM dbo.TBL_REFERENCE R
     INNER JOIN dbo.TBL_RECEIPT_DET D ON D.recdet2chalen_head = R.row_id
    WHERE D.recdet2rec_head = @nRowId;

update tbl_receipts_head set not_allow=1 where row_id in(   select on_account_id2receipt_head from TBL_RECEIPT_ON_ACCOUNT_DETAILS  where  on_account_details2receipt_head = @nRowId)
declare @is_final int=0;
select @is_final=isnull(isFinal,0) from tbl_receipts_head where row_id=@nRowId
DECLARE @totalToSettle FLOAT = 0
DECLARE @remaining FLOAT = 0
  update TBL_RECEIPT_ON_ACCOUNT_DETAILS set settled_amount=0 where on_account_details2receipt_head = @nRowId --and is_payment=0
          DECLARE @Initiated INT = dbo.rwf_fn_getAppListElmRowId('RECEIPT_STATUS','INITIATED');
          DECLARE @Approve INT = dbo.rwf_fn_getAppListElmRowId('RECEIPT_STATUS','APPROVED');
		  if(@is_final=1)
  begin
  update tbl_receipts_head set status=@Approve where row_id=@nRowId
  end
  else
  begin
    update tbl_receipts_head set status=@Initiated where row_id=@nRowId

  end

SELECT @totalToSettle =
    ISNULL(SUM(ISNULL(recd_amt,0) + ISNULL(deduction,0)),0)
FROM TBL_RECEIPT_DET
WHERE recdet2rec_head = @nRowId --and is_payment=0

SET @remaining = @totalToSettle


DECLARE 
    @rowId INT,
    @balance FLOAT,
    @settled FLOAT,
    @available FLOAT,
    @applyAmount FLOAT
	declare @bill_for2bus_cust int=0;
	select  @bill_for2bus_cust = bill_for2bus_cust   from tbl_receipts_head  where row_id= @nRowId 
  declare  @voucherdetail2ledgers  int=0,@branchledger as int=0                        
   select @voucherdetail2ledgers = isnull((select bus_cust_ledger2ledgers from tbl_bus_cust  with(nolock)                        
   where row_id =  @bill_for2bus_cust ),0) 
     
--   IF @voucherdetail2ledgers <= 0
--BEGIN
--    THROW 50001,
--    'Ledger Not Linked To Selected Customer. Please link ledger to customer. Save process aborted.',
--    1;
--END
DECLARE settle_cursor CURSOR FOR
SELECT row_id, balance_amount, settled_amount
FROM TBL_RECEIPT_ON_ACCOUNT_DETAILS
WHERE on_account_details2receipt_head = @nRowId --and is_payment=0
ORDER BY row_id   

OPEN settle_cursor

FETCH NEXT FROM settle_cursor INTO @rowId, @balance, @settled

WHILE @@FETCH_STATUS = 0 AND @remaining > 0
BEGIN
SET @available = @balance - ISNULL(@settled,0)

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
SET settled_amount = ISNULL(settled_amount,0) + @applyAmount
WHERE row_id = @rowId --and is_payment=0
AND (ISNULL(settled_amount,0) + @applyAmount) <= balance_amount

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
		+ ISNULL(deduction,0) )
        FROM TBL_RECEIPT_DET
        WHERE recdet2rec_head = @nRowId
    ),0)
    -
    ISNULL((
        SELECT SUM(ISNULL(settled_amount,0))
        FROM TBL_RECEIPT_ON_ACCOUNT_DETAILS
        WHERE on_account_details2receipt_head = @nRowId
    ),0)
WHERE row_id = @nRowId


 if @is_final =1 
 begin
           DECLARE @ApprovePayment INT = dbo.rwf_fn_getAppListElmRowId('RECEIPT_STATUS','APPROVED');
	 update tbl_receipts_head set status=@ApprovePayment where row_id=@nRowId

 update tbl_receipts_head set is_posting_dn=1 where row_id=@nRowId

 -- Post the reference balance only at approval. This block runs once because
 -- is_posting_dn prevents a second approval of the same receipt.
 UPDATE R
    SET R.Total_Received_Amount = ISNULL(R.Total_Received_Amount, 0) + X.total_received_amount,
        R.is_not_allow = 0
 FROM dbo.TBL_REFERENCE R
 INNER JOIN
 (
     SELECT D.recdet2chalen_head AS reference_row_id,
            SUM(ISNULL(D.recd_amt,0) + ISNULL(D.tds,0) + ISNULL(D.deduction,0)) AS total_received_amount
     FROM dbo.TBL_RECEIPT_DET D
     WHERE D.recdet2rec_head = @nRowId
     GROUP BY D.recdet2chalen_head
 ) X ON X.reference_row_id = R.row_id;


 exec lgt_sp_account_posting_receipt 	@nRowId  ,  @lIsNewEntry  , 
 @nLoginBranchRowId  , @sFinancialYear  , @sAddedGcRowIds  ,   @sDeletedGcRowIds  ,  @sJsonEntity,@nLoginuserRowId

update tbl_receipts_head set not_allow=0 where row_id in(   select on_account_id2receipt_head from TBL_RECEIPT_ON_ACCOUNT_DETAILS  where  on_account_details2receipt_head = @nRowId)
 ;WITH SettlementSummary AS
(
    SELECT 
        on_account_id2receipt_head,
        SUM(CAST(ISNULL(settled_amount,0) AS DECIMAL(18,2))) AS TotalSettled
    FROM TBL_RECEIPT_ON_ACCOUNT_DETAILS
    WHERE on_account_details2receipt_head = @nRowId --and is_payment=0
    GROUP BY on_account_id2receipt_head
)

UPDATE BR
SET BR.on_account_settled_amount =
    CASE 
        WHEN ISNULL(BR.on_account_settled_amount,0) 
             + ISNULL(S.TotalSettled,0)
             > ISNULL(BR.OnAccountAmt,0)
        THEN ISNULL(BR.OnAccountAmt,0)
        ELSE ISNULL(BR.on_account_settled_amount,0) 
             + ISNULL(S.TotalSettled,0)
    END
FROM tbl_receipts_head BR
INNER JOIN SettlementSummary S
    ON BR.row_id = S.on_account_id2receipt_head;

--;WITH S AS
--(
--    SELECT 
--        on_account_id2receipt_head,
--        SUM(CAST(ISNULL(settled_amount,0) AS DECIMAL(18,2))) AS TotalSettled
--    FROM TBL_RECEIPT_ON_ACCOUNT_DETAILS
--    WHERE on_account_details2receipt_head = @nRowId
--    GROUP BY on_account_id2receipt_head
--)
--UPDATE recdet2rec_head
--SET BR.on_account_settled_amount = ISNULL(S.TotalSettled,0)
--FROM TBL_BILL_RECEIPTS BR
--INNER JOIN S
--    ON BR.row_id = S.on_account_id2receipt_head;


 end
   goto Normal_Exit;


Custom_Error_Exit:
   throw 50001, @sCustomErrMsg, 0;

Normal_Exit:

end;

