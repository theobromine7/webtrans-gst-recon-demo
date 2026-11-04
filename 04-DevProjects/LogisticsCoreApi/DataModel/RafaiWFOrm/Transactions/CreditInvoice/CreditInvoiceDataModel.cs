using System;
using System.Collections.Generic;
using RafaiWFOrm.RafaiWFOrm.Design;
using System.Linq;
using System.Text;
using System.Threading.Tasks;


namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.CreditInvoice
{

    public class CreditInvoiceBookingChargesEntity
    {
        public List<CreditInvoiceChargesDetails>? oCreditInvoiceChargesDetails { get; set; }
    }

    public class GSTCalulationDATAEntity
    {
        public List<CREDITINVOICEGSTDATA>? oCREDITINVOICEGSTDATA { get; set; }
    }

    public class CREDITINVOICEGSTDATA
    {
        public int lrID { get; set; }
        public Double? CGST { get; set; }
        public Double? SGST { get; set; }
        public Double? IGST { get; set; }
        public Double? UGST { get; set; }

    }
    public class CreditInvoiceEntity
    {
        public CreditInvoiceCallenHeadSales? creditinvoicechallenHead { get; set; }
        public List<CreditInvoiceChallenDetailSales>? creditinvoicechallendetailSales { get; set; }
        public List<CreditInvoiceChallenChargeSales>? creditinvoicechallenCharges { get; set; }
        public List<CreditInvoiceChallenDeductionSales>? creditinvoicechallenDeductions { get; set; }
        public CreditInvoiceGstDetails? creditinvoicegstDetails { get; set; }
        public List<CreditInvoiceChargesDetails>? creditinvoicechargesDetails { get; set; }
        public List<CreditInvoiceAttachment>? creditInvoiceAttachment { get; set; }
    }

    [ObjectInfo(@"db-object: TBL_CHALLEN_HEAD_SALES; row-id-seqname: seq_CHALLEN_CHARGES_SALES; update-ignore: challen_id,create_dt,IRNNo;")]
    public class CreditInvoiceCallenHeadSales : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; } = -1;      // -1 = new entity as simple identification for UI and API code
        [DBColumn("challen_id")]
        public string? InvoiceNo { get; set; }
        public bool IsManualInvoiceNo { get; set; }
        [DBColumn("create_dt")]
        public DateTime CEntryDate { get; set; }
        [DBColumn("total_amount")]
        public Double? TotalAmount { get; set; } = 0;
        [DBColumn("CGST")]
        public Double? CGST { get; set; } = 0;
        [DBColumn("SGST")]
        public Double? SGST { get; set; } = 0;
        [DBColumn("roundup")]
        public Double? RoundUp { get; set; } = 0;

        [DBColumn("IGST")]
        public Double? IGST { get; set; } = 0;

        [DBColumn("UGST")]
        public Double? UGST { get; set; } = 0;

        [DBColumn("Discount")]
        public Double? Discount { get; set; } = 0;

        [DBColumn("grand_Total")]
        public Double? Total_Received_Amount { get; set; } = 0;

        [DBColumn("chal_createdby2branch")]
        public ObjectReference? CreatedByBranch { get; set; }

        [DBColumn("chal_createdfor2bus_acc")]
        public ObjectReference? CreatedForAccount { get; set; }

        [DBColumn("chal_createdfor2bus_dept")]
        public ObjectReference? CreatedByDept { get; set; }

        [DBColumn("chal_createdby2user")]
        public ObjectReference? CreatedByUser { get; set; }

        [DBColumn("chal_type2app_elm")]
        public ObjectReference? CashType { get; set; }

        [DBColumn("chal_for2bus_cust")]
        public ObjectReference? Customer { get; set; }
        [DBColumn("remark")]
        public string? Remark { get; set; }
        [DBColumn("party2adress")]
        public ObjectReference? PartyAdress { get; set; }
        [DBColumn("transport_mode2app_elm")]
        public ObjectReference? TransportMode { get; set; }

        [DBColumn("chal_sale_sub_type")]
        public string? SaleType { get; set; } = "CR";

        [DBColumn("isFinal")]
        public int? isFinal { get; set; }
        [DBColumn("issez")]
        public int? IsSez { get; set; } = 0;

        [DBColumn("chal_for2billingState")]
        public ObjectReference? BillingState { get; set; }
        public string? IRNNo { get; set; }
        public string? PrintPath { get; set; }
        public int? isAdmin { get; set; } = 0;
        public int? ChalStatus { get; set; } = 0;
        public int? isSubmitted { get; set; } = 0;
        //[DBColumn("is_aux")]
        //public int? Aux { get; set; }
        [DBColumn("assigne2contact")]
        public ObjectReference? AssignePerson { get; set; }

        [DBColumn("invoicetype2applist")]
        public ObjectReference? Invoicetype { get; set; }

        [DBColumn("part2state")]
        public ObjectReference? PartyState { get; set; }
        [DBColumn("partygstno")]
        public string? PartGstNo { get; set; }

        [DBColumn("attachment_id")]
        public string? Attachmentid { get; set; }

        [DBColumn("uploading_count")]

        public int? UploadImgCount { get; set; } = 1;



    }

    [ObjectInfo(@"db-object: TBL_CHALLEN_ATTACHMENT; row-id-seqname: seq_CHALLEN_ATTACHMENT;")]
    public class CreditInvoiceAttachment : BaseDataObject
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

    [ObjectInfo(@"db-object: TBL_CHALLEN_DETAILS_SALES; row-id-seqname: seq_CHALLEN_DETAILS_SALES;")]
    public class CreditInvoiceChallenDetailSales : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; } = -1;
        [DBColumn("chal_for2chal_head")]
        public int ParentRowId { get; set; } = -1;
        [DBColumn("chal_for2challr_head")]
        public int? LrID { get; set; }
        [DBColumn("Discount")]
        public Double? Discount { get; set; } = 0;
        [DBColumn("AdditionalCharges")]
        public Double? AdditionalCharges { get; set; } = 0;
        [DBColumn("CSAmount")]
        public Double? CSAmount { get; set; } = 0;
        public string? ChargesDetails { get; set; }
        [DBColumn("grand_Total")]

        public Double? RecievedAmount { get; set; } = 0;
        [DBColumn("BookingAmount")]
        public Double? BookingAmount { get; set; }
        public DateTime? CreateDate { get; set; }
        public DateTime? UpdateDate { get; set; }
        public Double? LrQuantity { get; set; } = 0;
        public Double? LrWeight { get; set; } = 0;
        public Double? LrChargedWeight { get; set; } = 0;
        public Double? LrActualWeight { get; set; } = 0;
        public string? LrConsignee { get; set; } = "";
        public string? LrConsignor { get; set; } = "";
        public string LrDeliveryArea { get; set; } = "";
        public string LrToBranch { get; set; } = "";
        public string LrRowId { get; set; } = "";
        public string LrFromBranch { get; set; } = "";
        public string LrDeliveryType { get; set; } = "";
        public Double? LrOrginalQuantity { get; set; } = 0;
        public Boolean DirectDelivery { get; set; } = true;
        public ObjectReference? LrPaymentType { get; set; } = new ObjectReference();
        public string LrText { get; set; } = "";
        public string? LrDate { get; set; }
        public int? ToBranchStateID { get; set; } = 0;
        public int? FromBranchStateID { get; set; } = 0;
        public int? BillingPartyStateID { get; set; } = 0;

        [DBColumn("CGST")]
        public Double? CGST { get; set; } = 0;
        [DBColumn("SGST")]
        public Double? SGST { get; set; } = 0;

        [DBColumn("IGST")]
        public Double? IGST { get; set; } = 0;

        [DBColumn("last_lr_ops_status2app_elm")]
        public int? LastLrOpsStatus2AppElm { get; set; } = 0;
    }

    [ObjectInfo(@"db-object: tbl_CHALLEN_CHARGES_SALES; row-id-seqname: seq_CHALLEN_CHARGES_SALES;")]
    public class CreditInvoiceChallenChargeSales : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; } = -1;

        [DBColumn("charges_amount")]
        public Double? ChargesAmount { get; set; } = 0.0;

        [DBColumn("chal_charges2charg_head")]
        public int? ChargesType { get; set; }

        [DBColumn("chal_for2chal_head")]
        public int ParentRowId { get; set; } = -1;

        [DBColumn("chal_chrg_bp2app_elm")]
        public int? ChargesHeadID { get; set; } = 0;

        [DBColumn("chal_for2challr_head")]
        public int? LrID { get; set; }
        public string? LrRowId { get; set; }

        public string? ChargeText { get; set; }

        //[DBColumn("is_aux")]
        //public int? Aux { get; set; }
        [DBColumn("is_allow")]
        public int? IsAllow { get; set; } = 1;
        [DBColumn("chal_for2challr_charges")]
        public int? LrChargeID { get; set; }

    }

    [ObjectInfo(@"db-object: TBL_CHALLEN_DEDUCTION_SALES; row-id-seqname: seq_CHALLEN_DEDUCTION_SALES;")]
    public class CreditInvoiceChallenDeductionSales : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; } = -1;

        [DBColumn("chal_deduction2chal_head")]
        public int ParentRowId { get; set; } = -1;

        [DBColumn("chal_deduction2challr_head")]
        public int? LrRowId { get; set; }

        [DBColumn("deduction2chrg_head")]
        public int ChargeHeadRowId { get; set; }

        [DBColumn("deduction_amount")]
        public double DeductionAmount { get; set; }

        [DBColumn("deduction_scope")]
        public string DeductionScope { get; set; } = "LR";

        [DBColumn("remark")]
        public string? Remark { get; set; }

        // Display-only values populated when the entity graph is loaded.
        public string? ChargeHeadText { get; set; }
        public string? LrText { get; set; }
    }

    public class CreditInvoiceGstDetails
    {
        [DBColumn("row_id")]
        public int RowId { get; set; } = -1;      // -1 = new entity as simple identification for UI and API code
        [DBColumn("cgst_reg")]
        public Double? CgstReg { get; set; }

        [DBColumn("igst_reg")]
        public Double? IgstReg { get; set; }
        [DBColumn("ugst_reg")]
        public Double? UgstReg { get; set; }

        [DBColumn("sgst_reg")]
        public Double? SgstReg { get; set; }
        [DBColumn("cgst_nonreg")]
        public Double? CgstNonReg { get; set; }

        [DBColumn("igst_nonreg")]
        public Double? IgstNonNeg { get; set; }

        [DBColumn("ugst_nonreg")]
        public Double? UgstNonReg { get; set; }

        [DBColumn("sgst_nonreg")]
        public Double? SgstNonReg { get; set; }

        [DBColumn("gst_mode")]
        public string? GstMode { get; set; }

    }

    public class CreditInvoiceChargesDetails
    {
        [DBColumn("row_id")]
        public int RowId { get; set; } = -1;      // -1 = new entity as simple identification for UI and API code

        [DBColumn("title")]
        public string? title { get; set; }
        [DBColumn("chrg_code")]
        public string? ChrgCode { get; set; }
        [DBColumn("chrg_value")]
        public double? ChrgValue { get; set; } = 0;
        public ObjectReference? ChargeType { get; set; } = new ObjectReference();
        public int? LrChargeRowId { get; set; } = -1;

    }

    public class CREDITINVOICELRSTATUS : BaseDataObject
    {
        public int? LrRowId { get; set; }
        public int? StatusRowId { get; set; }
        public string? DbAction { get; set; }
    }

    public class LRData
    {
        public int Code { get; set; }
        public string Text { get; set; }
        public string? LrCreatedDate { get; set; }
        public string? LrStatus { get; set; }
        public int? LrStatusID { get; set; }
        public string? LrToBranch { get; set; }
        public string? LrConsinor { get; set; }
        public string? LrConsignee { get; set; }
        public Double? LrInvoiceValue { get; set; }
        public Double? LrAmount { get; set; }
        public Double? LrTotalQuantity { get; set; }
        public Double? LrTotalWeight { get; set; }
        public string? LrDeliveryArea { get; set; }
        public ObjectReference? LrPaymentType { get; set; }
        public string? LrDeliveryType { get; set; }
        public string? ChargesDetails { get; set; }

        public Double? LrActualWeight { get; set; }
        public Double? LrOrginalQuantity { get; set; }
        public Double? LrChargedWeight { get; set; }

        public Double? BookingAmount { get; set; }
        public string? AdditionalCharges { get; set; }
        public string? CSAmount { get; set; }
        public Double? Discount { get; set; }
        public string? RecievedAmount { get; set; }
        public string? Receiver { get; set; }
        public int? ToBranchStateID { get; set; }
        public int? FromBranchStateID { get; set; }
        public int? BillingPartyStateID { get; set; }
        public string? LrFromBranch { get; set; }

    }
}
