--exec rwf_sp_create_seq_for_table @sTableName='tbl_bill_receipts', @sSeqName='seq_bill_receipts';
--exec rwf_sp_create_seq_for_table @sTableName='tbl_bill_challans_det', @sSeqName='seq_bill_challans_det';
--exec rwf_sp_create_seq_for_table @sTableName='tbl_bill_receipt_on_account_details', @sSeqName='seq_tbl_bill_receipt_on_account_details';
--exec rwf_sp_create_seq_for_table @sTableName='tbl_deduction_acces_class_maping', @sSeqName='seq_tbl_deduction_acces_class_maping';
--exec rwf_sp_create_seq_for_table @sTableName='TBL_RECEIPT_ATTACHMENT', @sSeqName='seq_RECEIPT_ATTACHMENT';

----receipt
--exec rwf_sp_create_seq_for_table @sTableName='tbl_bill_receipt_det', @sSeqName='seq_bill_receipt_det';
--exec rwf_sp_create_seq_for_table @sTableName='tbl_payment_receipt_det', @sSeqName='seq_payment_receipt_det';
--exec rwf_sp_create_seq_for_table @sTableName='tbl_bill_payment_on_account_details', @sSeqName='seq_bill_payment_on_account_details';


----receipt


exec rwf_sp_create_seq_for_table @sTableName='tbl_receipts_head', @sSeqName='seq_receipts_head';
exec rwf_sp_create_seq_for_table @sTableName='tbl_receipt_det', @sSeqName='seq_receipt_det';
exec rwf_sp_create_seq_for_table @sTableName='TBL_RECEIPT_ON_ACCOUNT_DETAILS', @sSeqName='seq_RECEIPT_ON_ACCOUNT_DETAILS';


----payment

exec rwf_sp_create_seq_for_table @sTableName='tbl_payment_head', @sSeqName='seq_payment_head';
exec rwf_sp_create_seq_for_table @sTableName='tbl_payment_det', @sSeqName='seq_payment_det';
exec rwf_sp_create_seq_for_table @sTableName='tbl_payment_on_account_details', @sSeqName='seq_payment_on_account_details';



--if require to drop

--IF EXISTS
--(
--    SELECT 1
--    FROM sys.sequences
--    WHERE name = 'seq_receipts_head'
--)
--BEGIN
--    DROP SEQUENCE seq_receipts_head;

--    PRINT 'Sequence Dropped Successfully';
--END
--ELSE
--BEGIN
--    PRINT 'Sequence Not Exists';
--END
--GO


