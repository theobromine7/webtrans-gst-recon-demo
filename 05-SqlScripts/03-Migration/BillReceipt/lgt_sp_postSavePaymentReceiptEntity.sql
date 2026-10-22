  if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_postSavePaymentReceiptEntity' and type = 'P')
begin
   drop procedure lgt_sp_postSavePaymentReceiptEntity;
end

go  
create procedure [dbo].[lgt_sp_postSavePaymentReceiptEntity](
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
--create table ffww (testtt int)
--insert into ffww values(@nRowId)

  	declare @sCustomErrMsg varchar(500) = '';
    if @lIsNewEntry= 1
	begin

	   declare @bill_number varchar(20)                     
      EXEC lgt_sp_GetBillingRecieptNumber @nLoginBranchRowId,@bill_number output                       
    --select top 10 * from tbl_bill_receipts               
   
	  update TBL_PAYMENT_RECEIPTS set bill_number = @bill_number where row_id = @nRowId
    
		update onacc
				set onacc.on_account_settled_amount=( isnull(onacc.on_account_settled_amount,0) +isnull( onaccdtl.settled_amount,0))
				from TBL_PAYMENT_RECEIPTS  br 
				inner join tbl_bill_receipt_on_account_details onaccdtl with(nolock) on br.row_id=onaccdtl.on_account_details2receipt_head
				inner join TBL_PAYMENT_RECEIPTS  onacc  with(nolock) on onacc.row_id=onaccdtl.on_account_id2receipt_head
				where br.row_id=@nRowId
				      	and onaccdtl.is_payment=0

	  end
	  else
	  begin
	 update onacc
     set onacc.on_account_settled_amount=( isnull(onacc.on_account_settled_amount,0) +isnull( onaccdtl.settled_amount,0))
     from TBL_PAYMENT_RECEIPTS  br 
   inner join tbl_bill_receipt_on_account_details onaccdtl with(nolock) on br.row_id=onaccdtl.on_account_details2receipt_head
   inner join TBL_PAYMENT_RECEIPTS  onacc  with(nolock) on onacc.row_id=onaccdtl.on_account_id2receipt_head
   where br.row_id=@nRowId
      	and onaccdtl.is_payment=0

 end

 UPDATE a
SET a.total_inv_rec_amt = (
    SELECT SUM(b.recd_amt)
    FROM tbl_bill_challans_det b
    WHERE b.bill_chal_det2bill_receipt = a.row_id
)
FROM TBL_PAYMENT_RECEIPTS a
 WHERE a.row_id = @nRowId; 

 -- Update total chllen reeived amount 
   
	
 
 exec lgt_sp_extended_postSavePaymentEntity 	@nRowId  ,  @lIsNewEntry  , 
 @nLoginBranchRowId  , @sFinancialYear  , @sAddedGcRowIds  ,   @sDeletedGcRowIds  ,  @sJsonEntity
 
 update ch set ch.Total_Received_Amount= (isnull(ch.Total_Received_Amount,0)+ r.total_received_amount )
	from [TBL_REFERENCE ]  ch  	JOIN	
	(SELECT SUM(isnull(a.recd_amt,0)) + SUM(isnull(a.TDS,0)) + 
	SUM(isnull(a.deduction,0)) total_received_amount , b.referenceid,  b.row_id
    FROM tbl_bill_challans_det A 
	 JOIN [TBL_REFERENCE ]  B ON a.bill_chal2challan = b.row_id and a.bill_chal_det2bill_receipt=@nRowId and A.is_payment=0

		group by b.referenceid, b.row_id 
		having b.row_id in (select bill_chal2challan from tbl_bill_challans_det c where c.bill_chal_det2bill_receipt=@nRowId)
		) as r on ch.row_id = r.row_id

 
  goto Normal_Exit;

  

Custom_Error_Exit:
   throw 50001, @sCustomErrMsg, 0;
  

Normal_Exit:

end;

go
