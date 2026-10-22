using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.DRS;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Gdm;
using RafaiWFOrm.RafaiWFOrm.Design;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.CashMemo
{
    public class CashBookingChargesEntity
    {
        public List<ChargesDetails>? oChargesDetails { get; set; }
    }

    public class GSTCalulationDATAEntity
    {
        public List<GSTDATA>? oGSTDATA { get; set; }
    }

    public class GSTDATA
    {
        public int lrID { get; set; }
        public Double? CGST { get; set; }
        public Double? SGST { get; set; }
        public Double? IGST { get; set; }

        public Double? UGST { get; set; }

    }

    public class CashMemoEntity
    {
        public CashCallenHeadSales? cashchallenHead { get; set; }
        public List<CashChallenChargeSales>? cashchallenCharges { get; set; }
        public List<CashChallenDetailSales>? cashchallendetails { get; set; }

        public GstDetails? gstDetails { get; set; }
        public List<ChargesDetails>? chargesDetails { get; set; }
    }

    [ObjectInfo(@"db-object: TBL_CHALLEN_HEAD_SALES; row-id-seqname: seq_CHALLEN_HEAD_SALES; update-ignore: challen_id,create_dt,challen_god2godown;")]
    public class CashCallenHeadSales : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; } = -1;      // -1 = new entity as simple identification for UI and API code
        [DBColumn("_f_row_id")]
        public int? FRowId { get; set; } = -1;

        [DBColumn("_f_obj_id")]
        public int? ObjId { get; set; } = 1001;
        [DBColumn("challen_id")]
        public string? InvoiceNo { get; set; }

        [DBColumn("create_dt")]
        public DateTime EntryDate { get; set; }
        [DBColumn("total_amount")]
        public Double? TotalAmount { get; set; } = 0;

        [DBColumn("CGST")]
        public Double? CGST { get; set; } = 0;
        [DBColumn("SGST")]
        public Double? SGST { get; set; } = 0;

        [DBColumn("IGST")]
        public Double? IGST { get; set; } = 0;

        [DBColumn("UGST")]
        public Double? UGST { get; set; } = 0;

        [DBColumn("TDS")]
        public Double? TDS { get; set; } = 0;

        [DBColumn("Deduction")]
        public Double? Deduction { get; set; } = 0;

        [DBColumn("Total_Received_Amount")]
        public Double? Total_Received_Amount { get; set; } = 0;

        [DBColumn("chal_note")]
        public string? Remarks { get; set; }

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

        //[DBColumn("chal_doc_type2app_elm")]
        //public ObjectReference? DoumentType { get; set; }

        [DBColumn("chal_sale_sub_type")]
        public string? SaleType { get; set; } = "CS";

        [DBColumn("receiptmode2AppElm")]
        public ObjectReference? ModeOfPayment { get; set; }

        [DBColumn("transaction_id")]
        public string? TransactionID { get; set; }
        [DBColumn("transaction_date")]
        public DateTime? TransactionDate { get; set; }
        [DBColumn("bank2Ledger")]
        public ObjectReference? Bank { get; set; }


        [DBColumn("isFinal")]
        public int? isFinal { get; set; }

        [DBColumn("webimg")]
        public string? webimg { get; set; }
        public int? IsApplyPhonepayintergration { get; set; }
        [DBColumn("challen_god2godown")]
        public ObjectReference? GodownName { get; set; }
        [DBColumn("attachment_id")]
        public string? AttachmentId { get; set; }

    }

    [ObjectInfo(@"db-object: TBL_CHALLEN_DETAILS_SALES; row-id-seqname: seq_CHALLEN_DETAILS_SALES;")]
    public class CashChallenDetailSales : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; } = -1;
        [DBColumn("chal_for2chal_head")]
        public int ParentRowId { get; set; } = -1;
        [DBColumn("chal_for2challr_head")]
        public int? LrID { get; set; }

        [DBColumn("_f_obj_id")]
        public int? ObjId { get; set; } = 1002;

        [DBColumn("TDS")]
        public Double? TDS { get; set; } = 0.0;
        [DBColumn("Deduction")]
        public Double? Deduction { get; set; } = 0.0;
        [DBColumn("BookingAmount")]
        public Double? BookingAmount { get; set; } = 0.0;
        [DBColumn("AdditionalCharges")]
        public Double? AdditionalCharges { get; set; } = 0.0;
        [DBColumn("CSAmount")]
        public Double? CSAmount { get; set; } = 0;
        [DBColumn("RecievedAmount")]
        public Double? RecievedAmount { get; set; }

        [DBColumn("Receiver")]
        public string? Receiver { get; set; } = "";
        [DBColumn("phn_no")]
        public string? PhoneNo { get; set; } = "";
        public DateTime? CreateDate { get; set; }
        public DateTime? UpdateDate { get; set; }
        public Double? LrQuantity { get; set; } = 0.0;
        public Double? LrWeight { get; set; } = 0.0;
        public Double? LrChargedWeight { get; set; } = 0.0;
        public Double? LrActualWeight { get; set; } = 0.0;
        public string? LrConsignee { get; set; } = "";
        public string? LrConsignor { get; set; } = "";
        public string LrDeliveryArea { get; set; } = "";
        public string LrToBranch { get; set; } = "";
        public string LrDeliveryType { get; set; } = "";
        public Double? LrOrginalQuantity { get; set; } = 0.0;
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
        public int? last_lr_ops_status2app_elm { get; set; } = 0;
    }

    [ObjectInfo(@"db-object: tbl_CHALLEN_CHARGES_SALES; row-id-seqname: seq_CHALLEN_CHARGES_SALES;")]
    public class CashChallenChargeSales : BaseDataObject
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

        [DBColumn("chal_for2challr_charges")]
        public int? LrChargeID { get; set; }



    }

    public class GstDetails
    {
        [DBColumn("row_id")]
        public int RowId { get; set; } = -1;      // -1 = new entity as simple identification for UI and API code
        [DBColumn("cgst_reg")]
        public Double? cgst_reg { get; set; }

        [DBColumn("igst_reg")]
        public Double? igst_reg { get; set; }
        [DBColumn("ugst_reg")]
        public Double? ugst_reg { get; set; }

        [DBColumn("sgst_reg")]
        public Double? sgst_reg { get; set; }
        [DBColumn("cgst_nonreg")]
        public Double? cgst_nonreg { get; set; }

        [DBColumn("igst_nonreg")]
        public Double? igst_nonreg { get; set; }

        [DBColumn("ugst_nonreg")]
        public Double? ugst_nonreg { get; set; }

        [DBColumn("sgst_nonreg")]
        public Double? sgst_nonreg { get; set; }

        [DBColumn("gst_mode")]
        public string? gst_mode { get; set; }

    }

    public class ChargesDetails
    {
        [DBColumn("row_id")]
        public int RowId { get; set; } = -1;      // -1 = new entity as simple identification for UI and API code

        [DBColumn("title")]
        public string? title { get; set; }
        [DBColumn("chrg_code")]
        public string? chrg_code { get; set; }
        //[DBColumn("chal_chrg_bp2app_elm")]
        //public int? chal_chrg_bp2app_elm { get; set; }
        [DBColumn("chrg_value")]
        public double? chrg_value { get; set; } = 0;
        public ObjectReference? Charge_Type { get; set; } = new ObjectReference();

        public int? LrChargeRowId { get; set; } = -1;     



    }
    public class CASHLRSTATUS : BaseDataObject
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
        public Double? LrActualWeight { get; set; }

        public Double? LrOrginalQuantity { get; set; }

        public Double? LrChargedWeight { get; set; }

        public Double? BookingAmount { get; set; }


        public string? AdditionalCharges { get; set; }
        public string? CSAmount { get; set; }

        public Double? Deduction { get; set; }
        public Double? TDS { get; set; }

        public string? RecievedAmount { get; set; }

        public string? Receiver { get; set; }

        public int? ToBranchStateID { get; set; }


        public int? FromBranchStateID { get; set; }
        public int? BillingPartyStateID { get; set; }

        public string? LrFromBranch { get; set; }

    }
}
