 if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_postSavePaymentEntity' and type = 'P')
begin
   drop procedure lgt_sp_postSavePaymentEntity;
end

go 
  
  
create procedure [dbo].[lgt_sp_postSavePaymentEntity](  
   @nRowId int,  
   @lIsNewEntry bit,     
   @nLoginBranchRowId int,    
   @sFinancialYear varchar(4),     
   @sAddedGcRowIds varchar(3000),    
   @sDeletedGcRowIds varchar(3000), 
   @nLoginuserRowId int=null,
   
   @sJsonEntity varchar(max)  
)     
as  
begin   
   declare @sCustomErrMsg varchar(500) = '';  
  declare @IsPostingDn int=0;
	select @IsPostingDn=isnull(is_posting_dn,0) from TBL_PAYMENT_HEAD  where row_id = @nRowId
	if(@IsPostingDn=1)
	BEGIN
    THROW 50001,
    'Paymrent Entry already Approved. Please Refresh.',
    1;
END;
 if @lIsNewEntry= 1  
 begin  
     declare @bill_number varchar(20)                       
      EXEC lgt_sp_GetBillingRecieptNumber @nLoginBranchRowId,@bill_number output                         
     
   update TBL_PAYMENT_HEAD set bill_number = 'PAY' +@bill_number where row_id = @nRowId  
      
  
   end  
  
      UPDATE a  
   SET a.total_inv_rec_amt = (  
      SELECT SUM(b.recd_amt)  
      FROM TBL_PAYMENT_DET b  
      WHERE b.paydet2pay_head = a.row_id  
   )  
   FROM TBL_PAYMENT_HEAD a  
   WHERE a.row_id = @nRowId;  
  
   -- Update total chllen reeived amount   
     
 update ch set ch.Total_Received_Amount= r.total_received_amount   
 from  TBL_CHALLEN_HEAD_SALES ch  JOIN (SELECT SUM(isnull(a.recd_amt,0))   
 + SUM(isnull(a.TDS,0)) + SUM(isnull(a.deduction,0)) total_received_amount ,   
 b.challen_id,  b.row_id FROM TBL_PAYMENT_DET A with (nolock)  
   JOIN TBL_CHALLEN_HEAD_SALES B  with (nolock) ON a.paydet2refrence = b.row_id  
  group by b.challen_id, b.row_id   
  having b.row_id in (select paydet2refrence from TBL_PAYMENT_DET c   
   with (nolock) where c.paydet2pay_head=@nRowId)  
  ) as r on ch.row_id = r.row_id  
  
  
  
  
  
update TBL_PAYMENT_HEAD set not_allow=1 where row_id in(   select on_account_id2payment_id from tbl_payment_on_account_details  where  on_account_details2payment_head = @nRowId --and is_payment=1
)  
declare @is_final int=0;  
select @is_final=isnull(isFinal,0) from TBL_PAYMENT_HEAD where row_id=@nRowId  
DECLARE @totalToSettle FLOAT = 0  
DECLARE @remaining FLOAT = 0  
  update tbl_payment_on_account_details set settled_amount=0 where on_account_details2payment_head = @nRowId  --and is_payment=1
  
  
SELECT @totalToSettle =  
    ISNULL(SUM(ISNULL(recd_amt,0) +ISNULL(deduction,0)),0)  
FROM TBL_PAYMENT_DET  
WHERE paydet2pay_head = @nRowId  --and is_payment=1
            DECLARE @Initiated INT = dbo.rwf_fn_getAppListElmRowId('RECEIPT_STATUS','INITIATED');
          DECLARE @Approve INT = dbo.rwf_fn_getAppListElmRowId('RECEIPT_STATUS','APPROVED');
		  if(@is_final=1)
  begin
  update TBL_PAYMENT_HEAD set status=@Approve where row_id=@nRowId
  end
  else
  begin
    update TBL_PAYMENT_HEAD set status=@Initiated where row_id=@nRowId

  end

SET @remaining = @totalToSettle  
  
  
DECLARE   
    @rowId INT,  
    @balance FLOAT,  
    @settled FLOAT,  
    @available FLOAT,  
    @applyAmount FLOAT  
  
DECLARE settle_cursor CURSOR FOR  
SELECT row_id, balance_amount, settled_amount  
FROM tbl_payment_on_account_details  
WHERE on_account_details2payment_head = @nRowId  --and is_payment=1 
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
        
  UPDATE tbl_payment_on_account_details  
SET settled_amount = ISNULL(settled_amount,0) + @applyAmount  
WHERE row_id = @rowId   --and is_payment=1
AND (ISNULL(settled_amount,0) + @applyAmount) <= balance_amount  
  
    END  
  
    SET @remaining = @remaining - @applyAmount  
  
    FETCH NEXT FROM settle_cursor INTO @rowId, @balance, @settled  
END  
  
CLOSE settle_cursor  
DEALLOCATE settle_cursor  
  
  
UPDATE TBL_PAYMENT_HEAD  
SET net_pay =  
    ISNULL((  
        SELECT SUM(ISNULL(recd_amt,0) + ISNULL(deduction,0))  
        FROM TBL_PAYMENT_DET  
        WHERE paydet2pay_head = @nRowId  
    ),0)  
    -  
    ISNULL((  
        SELECT SUM(ISNULL(settled_amount,0))  
        FROM tbl_payment_on_account_details  
        WHERE on_account_details2payment_head = @nRowId  
    ),0)  
WHERE row_id = @nRowId  
  
  update ch set ch.is_not_allow=1
	from [TBL_REFERENCE ]  ch  	JOIN	
	(SELECT SUM(isnull(a.recd_amt,0)) + SUM(isnull(a.TDS,0)) + 
	SUM(isnull(a.deduction,0)) total_received_amount , b.referenceid,  b.row_id
    FROM TBL_PAYMENT_DET A 
	 JOIN [TBL_REFERENCE ]  B ON a.paydet2refrence = b.row_id and a.paydet2pay_head=@nRowId --and is_payment=1
		group by b.referenceid, b.row_id 
		having b.row_id in (select paydet2refrence from TBL_PAYMENT_DET c where c.paydet2pay_head=@nRowId)
		) as r on ch.row_id = r.row_id
 
 if @is_final =1   
 begin  

 --
 update TBL_PAYMENT_HEAD set is_posting_dn=1 where row_id=@nRowId
 update ch set ch.Total_Received_Amount= (isnull(ch.Total_Received_Amount,0)+ r.total_received_amount ),ch.is_not_allow=0
	from [TBL_REFERENCE ]  ch  	JOIN	
	(SELECT SUM(isnull(a.recd_amt,0)) + SUM(isnull(a.TDS,0)) + 
	SUM(isnull(a.deduction,0)) total_received_amount , b.referenceid,  b.row_id
    FROM TBL_PAYMENT_DET A 
	 JOIN [TBL_REFERENCE ]  B ON a.paydet2refrence = b.row_id and a.paydet2pay_head=@nRowId  --and is_payment=1
		group by b.referenceid, b.row_id 
		having b.row_id in (select paydet2refrence from TBL_PAYMENT_DET c where c.paydet2pay_head=@nRowId)
		) as r on ch.row_id = r.row_id

 --
exec lgt_sp_account_posting_payment  @nRowId  ,  @lIsNewEntry  ,   
 @nLoginBranchRowId  , @sFinancialYear  , @sAddedGcRowIds  ,   @sDeletedGcRowIds  ,  @sJsonEntity  ,@nLoginuserRowId
 update TBL_PAYMENT_HEAD set not_allow=0 where row_id in(   select on_account_id2payment_id from tbl_payment_on_account_details  where  on_account_details2payment_head = @nRowId)  
 ;WITH SettlementSummary AS  
(  
    SELECT   
        on_account_id2payment_id,  
        SUM(CAST(ISNULL(settled_amount,0) AS DECIMAL(18,2))) AS TotalSettled  
    FROM tbl_payment_on_account_details  
    WHERE on_account_details2payment_head = @nRowId  --and is_payment=1
    GROUP BY on_account_id2payment_id  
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
FROM TBL_PAYMENT_HEAD BR  
INNER JOIN SettlementSummary S  
    ON BR.row_id = S.on_account_id2payment_id;  
  
 end  
   goto Normal_Exit;  
  
  
Custom_Error_Exit:  
   throw 50001, @sCustomErrMsg, 0;  
  
Normal_Exit:  
  
end;  
    