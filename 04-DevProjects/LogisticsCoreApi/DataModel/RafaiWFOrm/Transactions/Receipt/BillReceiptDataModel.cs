using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Lhs;
using RafaiWFOrm.RafaiWFOrm.Design;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Receipt
{
    public class BillReceiptEntity
    {
        public BillReceiptHead? billReceiptHead { get; set; }
        public List<BillReceiptDetail>? billReceiptDetails { get; set; }

        public List<DeductionAccessMapping> deductionAccessMapping { get; set; }
        public List<OnAccountReference> onAccountReferences { get; set; }

        public List<ReceiptAttachment>? receiptAttachment { get; set; }
        public List<ReceiptDeduction>? receiptDeductions { get; set; }
        public bool IsChargeWiseDeductionEnabled { get; set; } = false;


    }

    [ObjectInfo(@"db-object: tbl_receipt_deduction; row-id-seqname: seq_receipt_deduction;")]
    public class ReceiptDeduction : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; } = -1;

        [DBColumn("receipt_deduction2receipt_head")]
        public int ParentRowId { get; set; } = -1;

        [DBColumn("receipt_deduction2bill_reference")]
        public int BillRowId { get; set; }

        [DBColumn("receipt_deduction2chrg_head")]
        public int ChargeHeadRowId { get; set; }

        [DBColumn("amount")]
        public double Amount { get; set; }

        [DBColumn("remarks")]
        public string? Remarks { get; set; }

        [DBColumn("createddate")]
        public DateTime? CreatedDate { get; set; }

        [DBColumn("updateddate")]
        public DateTime? UpdatedDate { get; set; }

        public string? ChargeHeadText { get; set; }
        public string? BillText { get; set; }
    }
    [ObjectInfo(@"db-object: tbl_receipts_head; row-id-seqname: seq_receipts_head; update-ignore: BillNumber,BillRecForBranch,BusAccount,BusDepartment,BillCreatedBy; insert-ignore:")]
    public class BillReceiptHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("billdate")]
        public DateTime? BillDate { get; set; }

        [DBColumn("entry_date")]
        public DateTime? EntryDate { get; set; }

        [DBColumn("receipt_type")]
        public string? ReceiptType { get; set; }

        [DBColumn("chq_dt")]
        public DateTime? ChequeDate { get; set; }

        [DBColumn("chq_no")]
        public string? ChequeNumber { get; set; }

        [DBColumn("chq_bank")]
        public string? ChequeBank { get; set; }

        [DBColumn("bill_number")]
        public string? BillNumber { get; set; }

        [DBColumn("status")]
        public ObjectReference? Status { get; set; }


        [DBColumn("receipt_type2app_elm")]
        public ObjectReference? ReceiptTypeObj { get; set; }

        [DBColumn("bill_for2bus_cust")]
        public ObjectReference? Customer { get; set; }

        [DBColumn("bill_type2app_elm")]
        public ObjectReference? BillType { get; set; }

        [DBColumn("bill_createdfor2bus_acc")]
        public ObjectReference? BusAccount { get; set; }

        [DBColumn("bill_createdfor2bus_dept")]
        public ObjectReference? BusDepartment { get; set; }

        [DBColumn("bill_createdby2user")]
        public ObjectReference? BillCreatedBy { get; set; }

        [DBColumn("trans_against")]
        public int? TransAgainst { get; set; }

        [DBColumn("trans_nature")]
        public int? TransNature { get; set; }

        [DBColumn("total_inv_rec_amt")]
        public Double? TotalInvoiceReceivedAmount { get; set; } = 0.0;

        [DBColumn("total_inv_est_amt")]
        public Double? TotalInvoiceEstimatedAmount { get; set; } = 0.0;

        [DBColumn("note")]
        public string? Note { get; set; }

        [DBColumn("chq_bank2ledgers")]
        public ObjectReference? ChequeBankLedger { get; set; }

        [DBColumn("is_edit")]
        public bool IsEdit { get; set; }

        [DBColumn("bill_recfor2branch")]
        public ObjectReference? BillRecForBranch { get; set; }

        [DBColumn("_f_row_id")]
        public int FRowId { get; set; }

        [DBColumn("_f_obj_id")]
        public int? FObjId { get; set; }

        [DBColumn("deposit_slip")]
        public string? DepositSlip { get; set; }

        [DBColumn("slip_date")]
        public DateTime? SlipDate { get; set; }

        [DBColumn("payment_advise")]
        public string? PaymentAdvise { get; set; }

        [DBColumn("payment_date")]
        public DateTime? PaymentDate { get; set; }

        [DBColumn("trans_no")]
        public string? TransactionNumber { get; set; }

        [DBColumn("pos_id")]
        public string? POSId { get; set; }

        [DBColumn("chqamount")]
        public Double? ChequeAmount { get; set; } = 0.0;

        [DBColumn("bill_remarks")]
        public string? BillRemarks { get; set; }

        [DBColumn("bankchrgamt")]
        public Double? BankChargeAmount { get; set; } = 0.0;

        [DBColumn("isFinal")]
        public bool IsFinal { get; set; }

        [DBColumn("OnAccount")]
        public bool OnAccount { get; set; }

        [DBColumn("OnAccountAmt")]
        public double OnAccountAmount { get; set; }

        [DBColumn("on_account_settled_amount")]
        public double OnAccountSettledAmt { get; set; }

        [DBColumn("createdDate")]
        public DateTime? CreatedDate { get; set; }

        [DBColumn("updatedDate")]
        public DateTime? UpdatedDate { get; set; }


        [DBColumn("createdBy")]
        public int CreatedBy { get; set; }

        [DBColumn("updatedBy")]
        public int updatedBy { get; set; }

        [DBColumn("createdIp")]
        public string? CreatedIp { get; set; }

        [DBColumn("updatedIp")]
        public string? UpdatedIp { get; set; }

        [DBColumn("createdBranch")]
        public int CreatedBranch { get; set; }


        [DBColumn("updatedBranch")]
        public int UpdatedBranch { get; set; }

    

        [DBColumn("uploadimg_cnt")]
        public int? UploadImgCount { get; set; } = 1;


        [DBColumn("attachment_id")]
        public string? Attachmentid { get; set; }
        public bool IsDisable { get; set; } = false;

        [DBColumn("assignee_person2user")]
        public ObjectReference? AssigneePerson { get; set; } = new ObjectReference();


        [DBColumn("is_super_biling")]
        public int IsSuperBillingParty { get; set; } = 0;


    }

    [ObjectInfo(@"db-object: tbl_receipt_det; row-id-seqname: seq_receipt_det; update-ignore: BillNumber;")]

    public class BillReceiptDetail : BaseDataObject
    {

        [DBColumn("row_id")]
        public int RowId { get; set; } = -1;


        [DBColumn("amount")]
        public double? Amount { get; set; } = 0.0;


        //[DBColumn("total_amount")]
        public double? BillAmount { get; set; } = 0.0;


        [DBColumn("recdet2rec_head")]
        public int ParentRowId { get; set; } = -1;


        [DBColumn("recdet2chalen_head")]
        public ObjectReference? ChallanId { get; set; }
        public string? Branch { get; set; }


        [DBColumn("balance")]
        public double? Balance { get; set; } = 0.0;

        [DBColumn("tds")]
        public double? Tds { get; set; } = 0.0;


        [DBColumn("excess_amt")]
        public double? ExcessAmount { get; set; } = 0.0;


        [DBColumn("recd_amt")]
        public double? ReceivedAmount { get; set; } = 0.0;


        [DBColumn("bill_rec2trip_head")]
        public int BillRec2TripHead { get; set; }


        [DBColumn("bill_rec2trip_close")]
        public int BillRec2TripClose { get; set; }


        [DBColumn("pay_type2app_elm")]
        public ObjectReference? PayType { get; set; }


        [DBColumn("deduction")]
        public double? Deduction { get; set; } = 0.0;

        [DBColumn("deduction_reason")]
        public ObjectReference? DeductionReason { get; set; } = new ObjectReference();
        public double? TAmount { get; set; } = 0.0;
        public double? TTds { get; set; } = 0.0;
        public double? TReceivedAmount { get; set; } = 0.0;
        public double? TDeduction { get; set; } = 0.0;

        public double? TBalanceAmount { get; set; } = 0.0;

        public double? TGrossTotal { get; set; } = 0.0;
        [DBColumn("is_payment")]
        public int? IsEntryFromPayment { get; set; } = 0;


    }

    [ObjectInfo(@"db-object: tbl_deduction_acces_class_maping; row-id-seqname: seq_tbl_deduction_acces_class_maping;")]
    public class DeductionAccessMapping : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("access_class")]
        public string AccessClass { get; set; }

        [DBColumn("amount")]
        public double deductamount { get; set; }
    }

    [ObjectInfo(@"db-object: TBL_RECEIPT_ON_ACCOUNT_DETAILS; row-id-seqname: seq_RECEIPT_ON_ACCOUNT_DETAILS; update-ignore: ParentRowId")]
    public class OnAccountReference : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("on_account_details2receipt_head")]
        public int ParentRowId { get; set; }

        [DBColumn("on_account_id2receipt_head")]
        public ObjectReference? OnaccountReceiptId { get; set; } = new ObjectReference();

        [DBColumn("balance_amount")]
        public double BalanceAmountOnAcc { get; set; } = 0.0;

        [DBColumn("settled_amount")]
        public double settledAmount { get; set; }



        public double OnAccountAmount { get; set; }
        public string? BillReceiptDate { get; set; }

        public string? RateDate { get; set; }


        public double? TotalOnAccAmount { get; set; } = 0.0;

        [DBColumn("is_payment")]
        public int? IsEntryFromPayment { get; set; } = 0;

    }
    public class BillReceiptList
    {
        public int RowId { get; set; }
        public DateTime? BillDate { get; set; }
        public string? ReceiptType { get; set; }
    }


    [ObjectInfo(@"db-object: TBL_RECEIPT_ATTACHMENT; row-id-seqname: seq_RECEIPT_ATTACHMENT;")]
    public class ReceiptAttachment : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("receipt_attachment2receipt_head")]
        public int ParentRowId { get; set; }
        [DBColumn("linked_dt")]
        public DateTime? LinkedDate { get; set; }
        [DBColumn("img_name")]
        public string? ImageName { get; set; }
        [DBColumn("attachmentid")]
        public string? Attachmentid { get; set; }


        [DBColumn("img_extension")]
        public string? ImageExtension { get; set; }


    }
}
