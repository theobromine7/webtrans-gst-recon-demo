using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Voucher
{
    public class VoucherEntity
    {
        public VoucherMaster? voucherMaster { get; set; }
        public List<VoucherDetail>? voucherDetail { get; set; }
        public List<VoucherRefrence>? voucherRefrence { get; set; }
        

    }

    [ObjectInfo(@"db-object: tbl_vmaster; row-id-seqname: seq_vmaster;update-ignore: DocumentNumber,Branch,BusinessDepartment,BusinessAccount,CreatedByUser,FinancialYear,CreatedDate;")]

    public class VoucherMaster : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("doc_num")]
        public string? DocumentNumber { get; set; }

        [DBColumn("vch_date")]
        public DateTime? VoucherDate { get; set; }

        [DBColumn("vch_remarks")]
        public string? Remarks { get; set; }

        [DBColumn("rdate")]
        public DateTime? ReceiptDate { get; set; }

        [DBColumn("infavour")]
        public string? InFavour { get; set; }

        [DBColumn("chqno")]
        public string? ChequeNumber { get; set; }

        [DBColumn("create_date")]
        public DateTime? CreatedDate { get; set; }

        [DBColumn("chqdate")]
        public DateTime? ChequeDate { get; set; }

        


        // *********** Object References instead of INT *********** //

        [DBColumn("vmaster2vouchertype")]
        public ObjectReference? VoucherType { get; set; }

        [DBColumn("vmaster2branch")]
        public ObjectReference? Branch { get; set; }

        [DBColumn("vmaster2busdept")]
        public ObjectReference? BusinessDepartment { get; set; }

        [DBColumn("vch_createdfor2bus_acc")]
        public ObjectReference? BusinessAccount { get; set; }

        [DBColumn("vch_createdby2user")]
        public ObjectReference? CreatedByUser { get; set; }

        [DBColumn("vch_belongs2fin_year")]
        public ObjectReference? FinancialYear { get; set; }

        [DBColumn("vch_status2app_elm")]
        public ObjectReference? Status { get; set; }

        [DBColumn("vch_doc_type2app_elm")]
        public ObjectReference? DocumentType { get; set; }

        [DBColumn("vmaster2reason_master")]
        public ObjectReference? ReasonMaster { get; set; }

        [DBColumn("contra_to_branch")]
        public ObjectReference? ContraToBranch { get; set; }

        [DBColumn("APIEntry")]
        public int? ApiEntry { get; set; }

        [DBColumn("IsFundSettlement")]
        public int? FundSettlement { get; set; }



        [DBColumn("series_id")]
        public string? SeriesId { get; set; }

        [DBColumn("voucher_no")]
        public string? VoucherNumber { get; set; }

        [DBColumn("bank_passing_no")]
        public string? BankPassingNumber { get; set; }

        [DBColumn("upload_directory")]
        public string? UploadDirectory { get; set; }



        [DBColumn("is_edit")]
        public int? IsEdit { get; set; }

        [DBColumn("_f_row_id")]
        public int? FRowId { get; set; }

        [DBColumn("_f_obj_id")]
        public int? FObjectId { get; set; }
    }

    [ObjectInfo(@"db-object: TBL_VOUCHER_DETAIL; row-id-seqname: seq_VOUCHER_DETAIL;update-ignore: LhsNo,CreatedDate,EntryDate;")]

    public class VoucherDetail : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("amount")]
        public double? Amount { get; set; }

        [DBColumn("voucherdetail2vmaster")]
        public int? ParentRowId { get; set; }

        [DBColumn("voucherdetail2ledgers")]
        public ObjectReference? Ledger { get; set; } = new ObjectReference();

        [DBColumn("vch_amt_type2app_elm")]
        public ObjectReference? AmountType { get; set; } = new ObjectReference();

        [DBColumn("narration")]
        public string? Narration { get; set; }
        public string? IsBillWise { get; set; }
        [DBColumn("unique_code")]
        public int? UniqueId { get; set; }
    }

    [ObjectInfo(@"db-object: TBL_REFERENCE; row-id-seqname: seq_REFERENCE;update-ignore: LhsNo,CreatedDate,EntryDate;")]

    public class VoucherRefrence : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("referenceid")]
        public string ReferenceId { get; set; }

        [DBColumn("amount")]
        public double? Amount { get; set; }

        [DBColumn("referencedate")]
        public DateTime? ReferenceDate { get; set; }

        [DBColumn("amount_type")]
        public string AmountType { get; set; }

        [DBColumn("ref_vch_no2voucherdetail")]
        public int? RefVchNo2VoucherDetail { get; set; }

        [DBColumn("ref_branch2branch")]
        public ObjectReference? RefBranch2Branch { get; set; } = new ObjectReference();

        [DBColumn("ref_type2app_elm")]
        public ObjectReference? RefType2AppElm { get; set; } = new ObjectReference();

        [DBColumn("amt_type2app_elm")]
        public ObjectReference? AmtType2AppElm { get; set; } = new ObjectReference();

        [DBColumn("party2Buscust")]
        public ObjectReference? Party2Buscust { get; set; } = new ObjectReference();

        [DBColumn("parent_ref2Reference")]
        public int? ParentRef2Reference { get; set; }

        [DBColumn("Total_Received_Amount")]
        public double? TotalReceivedAmount { get; set; }

        [DBColumn("_f_row_id")]
        public int? FRowId { get; set; }

        [DBColumn("_f_obj_id")]
        public int? FObjId { get; set; }

        [DBColumn("DocumentType")]
        public string DocumentType { get; set; }

        [DBColumn("Ref_FromDocument")]
        public string RefFromDocument { get; set; }
        [DBColumn("unique_code")]
        public int? UniqueId { get; set; }

        [DBColumn("ref_vch_no2vmaster")]
        public int? ParentRowId { get; set; }
    }

}
