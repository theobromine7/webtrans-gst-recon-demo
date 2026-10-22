using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.CreditInvoice;
using RafaiWFOrm.RafaiWFOrm.Design;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.AuxiliaryBill
{
    public class AuxiliaryBillEntity
    {
        public AuxiliaryBillHead? auxiliaryBillHead { get; set; }
        public List<AuxiliaryBillDetails>? auxiliaryBillDetails { get; set; }
       // public CreditInvoiceGstDetails? creditinvoicegstDetails { get; set; }
       // public List<CreditInvoiceChargesDetails>? creditinvoicechargesDetails { get; set; }
    }

    [ObjectInfo(@"db-object: TBL_CHALLEN_HEAD_SALES; row-id-seqname: seq_CHALLEN_CHARGES_SALES; update-ignore: challen_id,create_dt,IRNNo;")]
    public class AuxiliaryBillHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; } = -1;      // -1 = new entity as simple identification for UI and API code
        [DBColumn("challen_id")]
        public string? InvoiceNo { get; set; }
        [DBColumn("create_dt")]
        public DateTime EntryDate { get; set; }
        [DBColumn("total_amount")]
        public Double? TotalAmount { get; set; } = 0;
        [DBColumn("gst2gst_tax_dtls")]
        public ObjectReference? GST { get; set; }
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
        //public string? IRNNo { get; set; }
        //public string? PrintPath { get; set; }
        public int? isAdmin { get; set; } = 0;
        public ObjectReference? ChalStatus { get; set; } 
        public int? isSubmitted { get; set; } = 0;
       
        [DBColumn("updated_by2user")]
        public ObjectReference? UpdatedBy { get; set; }

        [DBColumn("updated_date")]
        public DateTime? UpdatedDate { get; set; }

        [DBColumn("cgstPEr")]
        public Double? CGST_Percent { get; set; } = 0;
        [DBColumn("SgstPEr")]
        public Double? SGST_Percent { get; set; } = 0;
        
        [DBColumn("IgstPEr")]
        public Double? IGST_Percent { get; set; } = 0;

        [DBColumn("UgstPEr")]
        public decimal? UGST_Percent { get; set; } = 0;

        public bool IsDisable { get; set; } = false;

    }

    [ObjectInfo(@"db-object: TBL_CHALLEN_DETAILS_SALES; row-id-seqname: seq_CHALLEN_DETAILS_SALES;")]
    public class AuxiliaryBillDetails : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; } = -1;
        [DBColumn("chal_for2chal_head")]
        public int ParentRowId { get; set; } = -1;
        [DBColumn("chal_for2challr_head")]
        public ObjectReference? LrNo { get; set; }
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
       
        //public Double? LrQuantity { get; set; } = 0;
        //public Double? LrWeight { get; set; } = 0;
        //public Double? LrChargedWeight { get; set; } = 0;
        //public Double? LrActualWeight { get; set; } = 0;
        //public string? LrConsignee { get; set; } = "";
        //public string? LrConsignor { get; set; } = "";
        //public string LrDeliveryArea { get; set; } = "";
        //public string LrToBranch { get; set; } = "";
        //public string LrRowId { get; set; } = "";
        //public string LrFromBranch { get; set; } = "";
        //public string LrDeliveryType { get; set; } = "";
        //public Double? LrOrginalQuantity { get; set; } = 0;
        public Boolean DirectDelivery { get; set; } = true;
        public ObjectReference? LrPaymentType { get; set; } = new ObjectReference();
        //public string LrText { get; set; } = "";
        //public string? LrDate { get; set; }
        //public int? ToBranchStateID { get; set; } = 0;
        //public int? FromBranchStateID { get; set; } = 0;
        //public int? BillingPartyStateID { get; set; } = 0;

        [DBColumn("CGST")]
        public Double? CGST { get; set; } = 0;
        [DBColumn("SGST")]
        public Double? SGST { get; set; } = 0;

        [DBColumn("IGST")]
        public Double? IGST { get; set; } = 0;
        [DBColumn("UGST")]
        public Double? UGST { get; set; } = 0;

        [DBColumn("last_lr_ops_status2app_elm")]
        public int? LastLrOpsStatus2AppElm { get; set; } = 0;

        [DBColumn("Lr_Id")]
        public string? Lr_Id { get; set; }

        [DBColumn("Unit")]
        public ObjectReference? UnitId { get; set; } = new ObjectReference();

        [DBColumn("Quantity")]
        public Double? Quantity { get; set; }
        [DBColumn("Rate")]
        public Double? Rate { get; set; }

        [DBColumn("Description")]
        public string? Description { get; set; }

        //[DBColumn("IsGstApplicable")]
        //public bool? IsGstApplicable { get; set; }

        [DBColumn("ReportingDate")]
        public DateTime? ReportingDate { get; set; }

        [DBColumn("UnloadDate")]
        public DateTime? UnloadDate { get; set; }

        [DBColumn("TruckNo")]
        public string? TruckNo { get; set; }

        [DBColumn("Days")]
        public int? Days { get; set; }
        [DBColumn("cha_det2chrg_hd")]
        public ObjectReference? LrChargeHeadId { get; set; }
    }

    public class GSTCalulationEntity
    {
        public List<AuxiliaryBillGSTDATA>? oAuxiliaryBillGSTDATA { get; set; }
    }
    public class AuxiliaryBillLRSTATUS : BaseDataObject
    {
        public int? LrRowId { get; set; }
        public int? StatusRowId { get; set; }
        public string? DbAction { get; set; }
    }

    public class AuxiliaryBillGSTDATA
    {
        public int lrID { get; set; }
        public Double? CGST { get; set; }
        public Double? SGST { get; set; }
        public Double? IGST { get; set; }
        public Double? UGST { get; set; }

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

    internal class AuxiliaryBillList
    {

        public int RowId { get; set; }
        public string? InvoiceNo { get; set; }
        public string? CustomerName { get; set; }
        public string? Status { get; set; }
        public string? StatusRef { get; set; }
        public string? CreateDate { get; set; }
        public string? TaxableAmount { get; set; }
        public string? GstCalculation { get; set; }
        public string? TotalAmount { get; set; }
        public string? TransportMode { get; set; }
        public string? LRIds { get; set; }
        public string? PrintPath { get; set; }
        public string? PartyGstNo { get; set; }


    }
}
