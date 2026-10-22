/* 
   Date          : 20-10-2023, 31-10-2023, 28-11-2023
   SP Name       : lgt_sp_postSaveGdmEntity
   Description   : This SP will change LR status for added and deleted GC nos from GDM.  Commit is part of GDM save commit.
   Special Note  : As this SP gets called from another core GDM try and catch .. DB transaction no begin..commit ..try catch
*/
--lgt_sp_postSaveBillReceiptEntity
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_postSavePaymentReceiptEntity' and type = 'P')
begin
   drop procedure lgt_sp_postSavePaymentReceiptEntity;
end
go
create procedure lgt_sp_postSavePaymentReceiptEntity(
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
    update onacc
 set onacc.on_account_settled_amount=( isnull(onacc.on_account_settled_amount,0) +isnull( onaccdtl.settled_amount,0))
 from TBL_PAYMENT_RECEIPTS  br 
   inner join tbl_bill_receipt_on_account_details onaccdtl with(nolock) on br.row_id=onaccdtl.on_account_details2receipt_head
   inner join TBL_PAYMENT_RECEIPTS  onacc  with(nolock) on onacc.row_id=onaccdtl.on_account_id2receipt_head
  where br.row_id=@nRowId
	  end
	  else
	  begin
	 update onacc
     set onacc.on_account_settled_amount=( isnull(onacc.on_account_settled_amount,0) +isnull( onaccdtl.settled_amount,0))
     from TBL_PAYMENT_RECEIPTS  br 
   inner join tbl_bill_receipt_on_account_details onaccdtl with(nolock) on br.row_id=onaccdtl.on_account_details2receipt_head
   inner join TBL_PAYMENT_RECEIPTS  onacc  with(nolock) on onacc.row_id=onaccdtl.on_account_id2receipt_head
   where br.row_id=@nRowId 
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
   
	update ch set ch.Total_Received_Amount= (isnull(ch.Total_Received_Amount,0)+ r.total_received_amount )
	from 
	TBL_REFERENCE  ch 
	JOIN	(SELECT SUM(isnull(a.recd_amt,0)) + SUM(isnull(a.TDS,0)) + SUM(isnull(a.deduction,0)) total_received_amount , b.referenceid,  b.row_id

		FROM tbl_bill_challans_det A 
			JOIN TBL_REFERENCE  B ON a.bill_chal2challan = b.row_id and a.bill_chal_det2bill_receipt=@nRowId
		group by b.referenceid, b.row_id 
		having b.row_id in (select bill_chal2challan from tbl_bill_challans_det c where c.bill_chal_det2bill_receipt=@nRowId)
		) as r on ch.row_id = r.row_id

   goto Normal_Exit;

  

Custom_Error_Exit:
   throw 50001, @sCustomErrMsg, 0;
  

Normal_Exit:

end;

go



