
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getBillReceiptEntityGraph' and type = 'P')
begin
   drop procedure lgt_sp_getBillReceiptEntityGraph ;
end

go

-- exec lgt_sp_getBillReceiptEntityGraph 269418015
--269708703
create procedure lgt_sp_getBillReceiptEntityGraph(
	@nEntityRowId int
)	
as
begin
	select  
		a.row_id,
		a.bill_number, 
		a.entry_date,
		a.billdate,receipt_type,chq_dt,chq_no,chq_bank,
		a.isFinal,
		a.OnAccount,
		a.OnAccountAmt,
		a.on_account_settled_amount,
		a.createdDate,
        a.updatedDate,
		a.createdBy,
		a.updatedBy,
		a.createdIp,
		a.updatedIp,
		a.createdBranch,
		a.updatedBranch,
		a.assignee_person2user as AssigneePerson_Code,
		(select fname from TBL_CONTACT where  row_id=a.assignee_person2user) as AssigneePerson_Text,
		a.uploadimg_cnt,
		a.attachment_id,
		a.is_super_biling,

	case 
	when a.isFinal=1 then 1 else 0 end 
	as IsDisable,
		a.[status] as Status_Code, (select top 1 name from tbl_app_list_elm where a.[status] = row_id) as Status_Text,		
		a.receipt_type2app_elm as ReceiptTypeObj_Code, (select top 1 name from tbl_app_list_elm where a.receipt_type2app_elm = row_id) as ReceiptTypeObj_Text,		
		a.bill_for2bus_cust as Customer_Code,
		(select cust_name from tbl_bus_cust where a.bill_for2bus_cust = row_id) as Customer_Text,		
		a.bill_type2app_elm as BillType_Code, (select top 1 name from tbl_app_list_elm where a.bill_type2app_elm = row_id) as BillType_Text,		
		a.bill_createdfor2bus_acc as BusAccount_Code, (select name from TBL_BUS_ACC where row_id= a.bill_createdfor2bus_acc ) as BusAccount_Text,		
		a.bill_createdby2user as BillCreatedBy_Code, (select login_id from tbl_user where row_id= a.bill_createdby2user ) as BillCreatedBy_Text,		
		trans_against,trans_nature,total_inv_rec_amt,total_inv_est_amt,note,is_edit,
		a.chq_bank2ledgers as ChequeBankLedger_Code, (select sub_name from TBL_LEDGERS where row_id= a.chq_bank2ledgers ) as ChequeBankLedger_Text,		
		a.bill_recfor2branch as BillRecForBranch_Code, (select branch_name from TBL_BRANCH where row_id= a.bill_recfor2branch ) as BillRecForBranch_Text,		
		_f_row_id,_f_obj_id,deposit_slip, cast(a.slip_date as varchar(10)) slip_date,payment_advise, cast(a.slip_date as varchar(10))  slip_date,
		trans_no,pos_id,chqamount,bill_remarks,bankchrgamt
	from tbl_receipts_head a
	where row_id = @nEntityRowId;
	
	--Bill receipt Details
	select 
	a.row_id, a.amount, a.recdet2rec_head,a.deduction_reason,
	a.recdet2chalen_head as ChallanId_Code,
	(select challen_id from TBL_CHALLEN_HEAD_SALES where row_id=a.recdet2chalen_head) as ChallanId_Text,
    a.balance,a.tds,a.deduction,a.excess_amt,a.recd_amt,bill_rec2trip_head,bill_rec2trip_close,
			pay_type2app_elm,
			a._f_row_id,
			a.f_obj_id,
			a._f_obj_id,
			b.branch_name as Branch,
	a.deduction_reason as DeductionReason_Code, (select top 1 reason from TBL_REASON_MASTER where a.deduction_reason = row_id) as DeductionReason_Text		
	,ach.total_amount as BillAmount,
	a.is_payment
	from tbl_receipt_det a 
	 LEFT JOIN dbo.TBL_CHALLEN_HEAD_SALES AS Ach  ON Ach.row_id = a.recdet2chalen_head
    LEFT JOIN dbo.TBL_BRANCH AS B ON Ach.chal_createdby2branch = B.row_id
 
WHERE a.recdet2rec_head = @nEntityRowId;

-- deductionaccesssclassmapping
   select
   b.row_id,
   b.access_class as AccessClass,
   b.amount as deductamount
   from TBL_DEDUCTION_ACCES_CLASS_MAPING b
   where row_id = @nEntityRowId;


   ---on account amount against party
SELECT 
    c.row_id,
    c.on_account_details2receipt_head,
    c.on_account_id2receipt_head AS OnaccountReceiptId_Code,   
    r.bill_number AS OnaccountReceiptId_Text,   
	r.OnAccountAmt AS OnAccountAmount,
    r.billdate AS BillReceiptDate,                             
    c.balance_amount,
    c.settled_amount,
	r.OnAccountAmt as TotalOnAccAmount
FROM TBL_RECEIPT_ON_ACCOUNT_DETAILS c
LEFT JOIN tbl_receipts_head r
    ON r.row_id = c.on_account_id2receipt_head  
WHERE c.on_account_details2receipt_head = @nEntityRowId;

	 select 
	   RA.row_id,
	   RA.receipt_attachment2receipt_head,
	   RA.img_name,
	   RA.attachmentid,
	   RA.img_extension,
	   RA.linked_dt
      from 
	   TBL_RECEIPT_ATTACHMENT RA  with (nolock)
	    where 
	          RA.receipt_attachment2receipt_head = @nEntityRowId;
    PRINT('Data fetched')
END





go

