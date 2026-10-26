using System;
using System.Collections.Generic;
using System.Data.Common;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.AdditionalCharges;
using RafaiWFOrm.RafaiWFOrm.Design;


namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.AdditionalCharges
{

    public class SubmissionImages
    {
        public List<UploadImage>? UploadImage { get; set; }
    }

    public class UploadImage
    {
        public string? title { get; set; }
        public string? ImageData { get; set; }
        public string? ImgType { get; set; }
        public string? FolderID { get; set; }
        public string? RootFolderName { get; set; }
    }
    public class AdditionalEntity
    {
        public AdditionalHead? additionalhead { get; set; }

        public List<AdditionalDetail>? additionalDetail { get; set; }

        public List<AdditionalChargesAttachment>? additionalChargesAttachment { get; set; }

    }

    [ObjectInfo(@"db-object: tbl_additional_charge_head; row-id-seqname: seq_additional_charge_head;")]

    public class AdditionalHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("additionalcharge_status2app_elm")]
        public ObjectReference? Status { get; set; }
        [DBColumn("doc_no")]
        public string DocNo { get; set; }
        [DBColumn("doc_date")]
        public DateTime? DocDate { get; set; }
        [DBColumn("vendor2bus_cust")]
        public ObjectReference? Vendor { get; set; }
        [DBColumn("trip_id2trip_head")]
        public ObjectReference? TripHead { get; set; }
        [DBColumn("tds_nature2tds_nature")]
        public ObjectReference? TDSNature { get; set; }
        [DBColumn("payment_mode2app_elm")]
        public ObjectReference? PaymentMode { get; set; }
        [DBColumn("bank2ledgers")]
        public ObjectReference? BankName { get; set; }
        [DBColumn("transaction_no")]
        public string? Transactionref { get; set; }
        [DBColumn("transaction_date")]
        public DateTime? TransactionDate { get; set; }
        [DBColumn("remark")]
        public string? Remark { get; set; }
        [DBColumn("charge_amount")]
        public Double? HeadAmount { get; set; } = 0.0; 
        [DBColumn("total_amount")]
        public Double? Total { get; set; } = 0.0;
        [DBColumn("tds_amount")]
        public Double? TDSAmount { get; set; } = 0.0;
        [DBColumn("rounding_amount")]
        public Double RoundingAmount { get; set; } = 0.0;
        [DBColumn("grand_total")]
        public Double? Grandtotal { get; set; } = 0.0;
        [DBColumn("branch2branch")]
        public ObjectReference? CreatedByBranch { get; set; }
        [DBColumn("dept2bus_dept")]
        public ObjectReference? CreatedByDept { get; set; }
        [DBColumn("busacc2bus_acc")]
        public ObjectReference? CreatedForAccount { get; set; }
        [DBColumn("fin_year2fin_year")]
        public ObjectReference? CreatedForYear { get; set; }
        [DBColumn("create_date")]
        public DateTime? CreateDate { get; set; }
        [DBColumn("update_date")]
        public DateTime? UpdateDate { get; set; }
        [DBColumn("create_user")]
        public ObjectReference? CreatedByUser { get; set; }
        [DBColumn("update_user")]
        public ObjectReference? UpdatedByUser { get; set; }

        [DBColumn("uploadimg_cnt")]
        public int? UploadImgCount { get; set; } = 1;


        [DBColumn("attachment_id")]
        public string? Attachmentid { get; set; }


        [DBColumn("IsFinal")]
        public Boolean IsFinal { get; set; }


        public bool IsDisable { get; set; } = false;

        [DBColumn("tdspercent")]
        public Double? TdsPercentage { get; set; } = 0.0;


    }

    [ObjectInfo(@"db-object: tbl_additional_charge_detail; row-id-seqname: seq_additional_charge_detail;")]

    public class AdditionalDetail : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("parent2additional_charge_head")]
        public int ParentRowId { get; set; }
        [DBColumn("doc_type2doc_type")]
        public ObjectReference? DocType { get; set; }
        [DBColumn("doc_row_id")]
        public ObjectReference? DocNo { get; set; }
        [DBColumn("lr_row_ids")]
        public ObjectReference? CN { get; set; }
        [DBColumn("charge_head2chrg_head")]
        public ObjectReference? ChargeHead { get; set; }
        [DBColumn("amount")]
        public Double DetailAmount { get; set; }
        [DBColumn("is_billable")]
        public bool AddtoBill { get; set; }
        [DBColumn("billable_amount")]
        public Double? Addtocustbill { get; set; }
        [DBColumn("IsExcluded")]
        public bool Exclude { get; set; }
        [DBColumn("cost_center2cost_centres")]
        public ObjectReference? CostCenter { get; set; }
        public string? Consignor { get; set; }
        public string? Consignee { get; set; }
    }


    [ObjectInfo(@"db-object: TBL_ADDITIONALCHARGES_ATTACHMENT; row-id-seqname: seq_ADDITIONALCHARGES_ATTACHMENT;")]
    public class AdditionalChargesAttachment : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("additonalchr_attachment2additionalchr_head")]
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
