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
)   
as
begin 
  	declare @sCustomErrMsg varchar(500) = '';

	if @lIsNewEntry= 1
	begin
     declare @bill_number varchar(20)                     
      EXEC lgt_sp_GetBillingRecieptNumber @nLoginBranchRowId,@bill_number output                       
    --select top 10 * from tbl_bill_receipts               
   
	  update TBL_BILL_RECEIPTS set bill_number =  'REC' +@bill_number where row_id = @nRowId
    
 --update onacc
 --set onacc.on_account_settled_amount=( isnull(onacc.on_account_settled_amount,0) +isnull( onaccdtl.settled_amount,0))
 --from TBL_BILL_RECEIPTS  br 
 --  inner join tbl_bill_receipt_on_account_details onaccdtl with(nolock) on br.row_id=onaccdtl.on_account_details2receipt_head
 --  inner join TBL_BILL_RECEIPTS  onacc  with(nolock) on onacc.row_id=onaccdtl.on_account_id2receipt_head

	--  where br.row_id=@nRowId
	--  end
	--  else
	--  begin
	--     update onacc
 --set onacc.on_account_settled_amount=( isnull(onacc.on_account_settled_amount,0) +isnull( onaccdtl.settled_amount,0))
 --from TBL_BILL_RECEIPTS  br 
 --  inner join tbl_bill_receipt_on_account_details onaccdtl with(nolock) on br.row_id=onaccdtl.on_account_details2receipt_head
 --  inner join TBL_BILL_RECEIPTS  onacc  with(nolock) on onacc.row_id=onaccdtl.on_account_id2receipt_head

 --   where br.row_id=@nRowId 
	  end

	     UPDATE a
   SET a.total_inv_rec_amt = (
      SELECT SUM(b.recd_amt)
      FROM tbl_bill_challans_det b
      WHERE b.bill_chal_det2bill_receipt = a.row_id and is_payment=0
   )
   FROM TBL_BILL_RECEIPTS a
   WHERE a.row_id = @nRowId;

   -- Update total chllen reeived amount 
   
	update ch set ch.Total_Received_Amount= r.total_received_amount 
	from  TBL_CHALLEN_HEAD_SALES ch  JOIN	(SELECT SUM(isnull(a.recd_amt,0)) 
	+ SUM(isnull(a.TDS,0)) + SUM(isnull(a.deduction,0)) total_received_amount , 
	b.challen_id,  b.row_id FROM tbl_bill_challans_det A with (nolock)
			JOIN TBL_CHALLEN_HEAD_SALES B  with (nolock) ON a.bill_chal2challan = b.row_id
		group by b.challen_id, b.row_id 
		having b.row_id in (select bill_chal2challan from tbl_bill_challans_det c 
		 with (nolock) where c.bill_chal_det2bill_receipt=@nRowId)
		) as r on ch.row_id = r.row_id


--;WITH AllSettlements AS
--(
--    SELECT 
--        o.on_account_id2receipt_head AS OnAccountReceiptId,
--        SUM(ISNULL(o.settled_amount,0)) AS TotalSettled
--    FROM tbl_bill_receipt_on_account_details o
--    WHERE o.on_account_details2receipt_head = @nRowId
--    GROUP BY o.on_account_id2receipt_head
--)

--UPDATE onacc
--SET onacc.on_account_settled_amount =
--    CASE 
--        WHEN ISNULL(a.TotalSettled,0) >= ISNULL(onacc.OnAccountAmt,0)
--            THEN ISNULL(onacc.OnAccountAmt,0)
--        ELSE ISNULL(a.TotalSettled,0)
--    END
--FROM TBL_BILL_RECEIPTS onacc
--LEFT JOIN AllSettlements a 
--    ON onacc.row_id = a.OnAccountReceiptId
--WHERE onacc.row_id IN
--(
--    SELECT on_account_id2receipt_head
--    FROM tbl_bill_receipt_on_account_details
--    WHERE on_account_details2receipt_head = @nRowId
--);


update TBL_BILL_RECEIPTS set not_allow=1 where row_id in(   select on_account_id2receipt_head from tbl_bill_receipt_on_account_details  where  on_account_details2receipt_head = @nRowId)
declare @is_final int=0;
select @is_final=isnull(isFinal,0) from TBL_BILL_RECEIPTS where row_id=@nRowId
DECLARE @totalToSettle FLOAT = 0
DECLARE @remaining FLOAT = 0
  update tbl_bill_receipt_on_account_details set settled_amount=0 where on_account_details2receipt_head = @nRowId and is_payment=0


SELECT @totalToSettle =
    ISNULL(SUM(ISNULL(recd_amt,0) + ISNULL(deduction,0)),0)
FROM tbl_bill_challans_det
WHERE bill_chal_det2bill_receipt = @nRowId and is_payment=0

SET @remaining = @totalToSettle


DECLARE 
    @rowId INT,
    @balance FLOAT,
    @settled FLOAT,
    @available FLOAT,
    @applyAmount FLOAT

DECLARE settle_cursor CURSOR FOR
SELECT row_id, balance_amount, settled_amount
FROM tbl_bill_receipt_on_account_details
WHERE on_account_details2receipt_head = @nRowId and is_payment=0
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
      
		UPDATE tbl_bill_receipt_on_account_details
SET settled_amount = ISNULL(settled_amount,0) + @applyAmount
WHERE row_id = @rowId and is_payment=0
AND (ISNULL(settled_amount,0) + @applyAmount) <= balance_amount

    END

    SET @remaining = @remaining - @applyAmount

    FETCH NEXT FROM settle_cursor INTO @rowId, @balance, @settled
END

CLOSE settle_cursor
DEALLOCATE settle_cursor


UPDATE TBL_BILL_RECEIPTS
SET net_pay =
    ISNULL((
        SELECT SUM(ISNULL(recd_amt,0) 
		+ ISNULL(deduction,0) )
        FROM tbl_bill_challans_det
        WHERE bill_chal_det2bill_receipt = @nRowId
    ),0)
    -
    ISNULL((
        SELECT SUM(ISNULL(settled_amount,0))
        FROM tbl_bill_receipt_on_account_details
        WHERE on_account_details2receipt_head = @nRowId
    ),0)
WHERE row_id = @nRowId


 if @is_final =1 
 begin
exec lgt_sp_extended_postSaveReceiptEntity 	@nRowId  ,  @lIsNewEntry  , 
 @nLoginBranchRowId  , @sFinancialYear  , @sAddedGcRowIds  ,   @sDeletedGcRowIds  ,  @sJsonEntity
 update TBL_BILL_RECEIPTS set not_allow=0 where row_id in(   select on_account_id2receipt_head from tbl_bill_receipt_on_account_details  where  on_account_details2receipt_head = @nRowId)
 ;WITH SettlementSummary AS
(
    SELECT 
        on_account_id2receipt_head,
        SUM(CAST(ISNULL(settled_amount,0) AS DECIMAL(18,2))) AS TotalSettled
    FROM tbl_bill_receipt_on_account_details
    WHERE on_account_details2receipt_head = @nRowId and is_payment=0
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
FROM TBL_BILL_RECEIPTS BR
INNER JOIN SettlementSummary S
    ON BR.row_id = S.on_account_id2receipt_head;

--;WITH S AS
--(
--    SELECT 
--        on_account_id2receipt_head,
--        SUM(CAST(ISNULL(settled_amount,0) AS DECIMAL(18,2))) AS TotalSettled
--    FROM tbl_bill_receipt_on_account_details
--    WHERE on_account_details2receipt_head = @nRowId
--    GROUP BY on_account_id2receipt_head
--)
--UPDATE BR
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

