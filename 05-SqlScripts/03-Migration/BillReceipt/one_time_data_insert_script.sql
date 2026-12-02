INSERT INTO tbl_receipts_head
SELECT *
FROM TBL_BILL_RECEIPTS

GO
--select * from TBL_BILL_RECEIPTS
--select * from tbl_receipts_head


-- RECEIPT DETAIL TABLE

INSERT INTO TBL_RECEIPT_DET
(
    row_id,
    amount,
    recdet2rec_head,
    recdet2chalen_head,
    balance,
    tds,
    excess_amt,
    recd_amt,
    bill_rec2trip_head,
    bill_rec2trip_close,
    pay_type2app_elm,
    _f_obj_id,
    _f_row_id,
    f_obj_id,
    deduction_reason,
    cr_balance,
    dr_payed,
    deduction,
    is_payment,
    amt_for_pstng_det,
    row_id_onAcc_setl_amt,
    Setled_amt_onAcc_setl_amt
)
SELECT
    row_id,
    amount,
   bill_chal_det2bill_receipt,
    bill_chal2challan,
    balance,
    tds,
    excess_amt,
    recd_amt,
    bill_rec2trip_head,
    bill_rec2trip_close,
    pay_type2app_elm,
    _f_obj_id,
    _f_row_id,
    f_obj_id,
    deduction_reason,
    cr_balance,
    dr_payed,
    deduction,
    is_payment,
    amt_for_pstng_det,
    row_id_onAcc_setl_amt,
    Setled_amt_onAcc_setl_amt
FROM TBL_BILL_CHALLANS_DET
WHERE
ISNULL(is_payment,0)=0;
GO

-- ON ACCOUNT TABLE

INSERT INTO TBL_RECEIPT_ON_ACCOUNT_DETAILS
(
row_id,
on_account_details2receipt_head,
balance_amount,
settled_amount,
on_account_id2receipt_head,
is_payment,
set_amt_sup_bp,
balance_amt
)
SELECT 

row_id,
on_account_details2receipt_head,
balance_amount,
settled_amount,
on_account_id2receipt_head,
is_payment,
set_amt_sup_bp,
balance_amt

FROM TBL_BILL_RECEIPT_ON_ACCOUNT_DETAILS
WHERE ISNULL(is_payment,0)=0;
GO



--payment start 


INSERT INTO tbl_payment_head
(
row_id,
billdate,
receipt_type,
chq_dt,
chq_no,
chq_bank,
bill_number,
status,
reserv1,
reserv3,
reserv4,
receipt_type2app_elm,
bill_for2bus_cust,
bill_type2app_elm,
bill_createdfor2bus_acc,
bill_createdfor2bus_dept,
bill_createdby2user,
trans_against,
trans_nature,
total_inv_rec_amt,
total_inv_est_amt,
note,
chq_bank2ledgers,
is_edit,
bill_recfor2branch,
_f_row_id,
_f_obj_id,
deposit_slip,
slip_date,
payment_advise,
payment_date,
trans_no,
pos_id,
chqamount,
bill_remarks,
bankchrgamt,
createdDate,
updatedDate,
createdBy,
updatedBy,
createdIp,
updatedIp,
createdBranch,
updatedBranch,
entry_date,
isFinal,
OnAccount,
OnAccountAmt,
on_account_settled_amount,
uploadimg_cnt,
attachment_id,
not_allow,
net_pay,
is_posting_dn
)

SELECT 
row_id,
billdate,
receipt_type,
chq_dt,
chq_no,
chq_bank,
bill_number,
status,
reserv1,
reserv3,
reserv4,
receipt_type2app_elm,
bill_for2bus_cust,
bill_type2app_elm,
bill_createdfor2bus_acc,
bill_createdfor2bus_dept,
bill_createdby2user,
trans_against,
trans_nature,
total_inv_rec_amt,
total_inv_est_amt,
note,
chq_bank2ledgers,
is_edit,
bill_recfor2branch,
_f_row_id,
_f_obj_id,
deposit_slip,
slip_date,
payment_advise,
payment_date,
trans_no,
pos_id,
chqamount,
bill_remarks,
bankchrgamt,
createdDate,
updatedDate,
createdBy,
updatedBy,
createdIp,
updatedIp,
createdBranch,
updatedBranch,
entry_date,
isFinal,
OnAccount,
OnAccountAmt,
on_account_settled_amount,
uploadimg_cnt,
attachment_id,
not_allow,
net_pay,
is_posting_dn
FROM tbl_Payment_receipts

GO

-- payment DETAIL TABLE

INSERT INTO TBL_PAYMENT_DET
(
    row_id,
    amount,
    paydet2pay_head,
    paydet2refrence,
    balance,
    tds,
    excess_amt,
    recd_amt,
    bill_rec2trip_head,
    bill_rec2trip_close,
    pay_type2app_elm,
    _f_obj_id,
    _f_row_id,
    f_obj_id,
    deduction_reason,
    cr_balance,
    dr_payed,
    deduction,
    is_payment,
    amt_for_pstng_det,
    row_id_onAcc_setl_amt,
    Setled_amt_onAcc_setl_amt
)
SELECT
    row_id,
    amount,
    bill_chal_det2bill_receipt,
    bill_chal2challan,
    balance,
    tds,
    excess_amt,
    recd_amt,
    bill_rec2trip_head,
    bill_rec2trip_close,
    pay_type2app_elm,
    _f_obj_id,
    _f_row_id,
    f_obj_id,
    deduction_reason,
    cr_balance,
    dr_payed,
    deduction,
    is_payment,
    amt_for_pstng_det,
    row_id_onAcc_setl_amt,
    Setled_amt_onAcc_setl_amt
FROM TBL_BILL_CHALLANS_DET 
WHERE ISNULL(is_payment,0)=1;
GO


-- payment ON ACCOUNT TABLE




INSERT INTO tbl_payment_on_account_details
(
  row_id,
on_account_details2payment_head,
on_account_id2payment_id,
balance_amount,
settled_amount,
is_payment,
set_amt_sup_bp,
balance_amt
)
SELECT
   row_id,
on_account_details2receipt_head,
on_account_id2receipt_head,
balance_amount,
settled_amount,
is_payment,
set_amt_sup_bp,
balance_amt
FROM TBL_BILL_RECEIPT_ON_ACCOUNT_DETAILS 
WHERE ISNULL(is_payment,0)=1;
GO

