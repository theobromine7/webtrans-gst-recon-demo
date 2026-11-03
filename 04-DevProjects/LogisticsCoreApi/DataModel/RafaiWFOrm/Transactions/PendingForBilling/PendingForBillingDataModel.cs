
using RafaiWFOrm.RafaiWFOrm.Design;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.PendingForBilling
{
    public class PendingBillEntity
    {
        public PendingBillChallenHeadSales? creditinvoicechallenHead { get; set; }
        public List<PendingBillChallenDetailSales>? creditinvoicechallendetailSales { get; set; }
        public List<PendingBillChallenCharges>? creditinvoicechallenCharges { get; set; }

    }

    [ObjectInfo(@"db-object: TBL_CHALLEN_HEAD_SALES; row-id-seqname: seq_CHALLEN_CHARGES_SALES; update-ignore: challen_id,create_dt,IRNNo;")]
    public class PendingBillChallenHeadSales : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; } = -1;      // -1 = new entity as simple identification for UI and API code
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

        [DBColumn("chal_for2billingState")]
        public ObjectReference? BillingState { get; set; }
        public string? IRNNo { get; set; }

        [DBColumn("remark")]
        public string? Remaek { get; set; }
        [DBColumn("party2adress")]
        public ObjectReference? c { get; set; }
        [DBColumn("assigne2contact")]
        public ObjectReference? AssignePerson { get; set; }
        [DBColumn("invoicetype2applist")]
        public ObjectReference? Invoicetype { get; set; }
        [DBColumn("party2adress")]
        public ObjectReference? PartyAdress { get; set; }

        [DBColumn("part2state")]
        public ObjectReference? PartyState { get; set; }
        [DBColumn("partygstno")]
        public string? PartGstNo { get; set; }
    }

    [ObjectInfo(@"db-object: TBL_CHALLEN_DETAILS_SALES; row-id-seqname: seq_CHALLEN_DETAILS_SALES;")]
    public class PendingBillChallenDetailSales : BaseDataObject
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
        public Double? AdditionalCharges { get; set; }
        [DBColumn("CSAmount")]
        public Double? CSAmount { get; set; } = 0.0;
        [DBColumn("grand_Total")]
        public Double? RecievedAmount { get; set; }
        [DBColumn("BookingAmount")]
        public Double? BookingAmount { get; set; } = 0.0;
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
        public string LrFromBranch { get; set; } = "";
        public string LrToCity { get; set; } = "";
        public string LrFromCity { get; set; } = "";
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
        public int? LastLrOpsStatus2AppElm { get; set; } = 0;
    }


    [ObjectInfo(@"db-object: tbl_CHALLEN_CHARGES_SALES; row-id-seqname: seq_CHALLEN_CHARGES_SALES;")]
    public class PendingBillChallenCharges : BaseDataObject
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

    }

    public class PendingForBillingEntity
    {
        public PendingForBillingHead? pendingforbillinghead { get; set; }
        public List<PendingForBillingDetail>? pendingforbillingdetail { get; set; }
    }

    public class GstCalulateDataEntity
    {
        public List<BillingGstData>? oBillingGstData { get; set; }
    }
    public class PendingBillListDataEntity
    {
        public List<LRData>? oLRData { get; set; }
    }

    public class PendingBillChargesDataEntity
    {
        public List<PendingBillCharges>? oPendingBillCharges { get; set; }
    }

    public class BillingGstData
    {
        public int lrID { get; set; }
        public Double? CGST { get; set; }
        public Double? SGST { get; set; }
        public Double? IGST { get; set; }
        public Double? UGST { get; set; }
    }

    public class PendingForBillingHead
    {
        public DateTime? FromDate { get; set; }
        public DateTime? ToDate { get; set; }
        public ObjectReference? Party { get; set; }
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



    }

    public class PendingForBillingDetail
    {
        public DateTime? FromDate { get; set; }
        public DateTime? ToDate { get; set; }
        public ObjectReference? Party { get; set; }
        public Double? TotalAmount { get; set; } = 0;
        [DBColumn("CGST")]
        public Double? CGST { get; set; } = 0;
        [DBColumn("SGST")]
        public Double? SGST { get; set; } = 0;
        [DBColumn("IGST")]
        public Double? IGST { get; set; } = 0;
        [DBColumn("UGST")]
        public Double? UGST { get; set; } = 0;
    }


    public class PendingBillCharges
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
    }

    public class PendingBillChargesLR
    {
        public int? LrRowId { get; set; }
        public Double? Amount { get; set; }
        public int? ChargeHeadRowID { get; set; }
        public int? ChargeBpElmID { get; set; }
    }

    public class LRData
    {
        public int LRRowID { get; set; }
        public string LrId { get; set; }
        public string? IndentId { get; set; }
        public string? LrCreatedDate { get; set; }
        public string? LrToBranch { get; set; }
        public string LrToCity { get; set; } = "";
        public string LrFromCity { get; set; } = "";
        public string? LrConsinor { get; set; }
        public string? LrConsignee { get; set; }
        public string? LrFromBranch { get; set; }
        public Double? LrTotalQuantity { get; set; }
        public Double? LrTotalWeight { get; set; }
        public string? BillingParty { get; set; }
        public Double? TotalAmount { get; set; }
        public Boolean? shodetails { get; set; }
        public Boolean? TickCheck { get; set; }
        public Double CSAmount { get; set; } = 0;
        public Double RecievedAmount { get; set; } = 0;
        public Double CGST { get; set; } = 0;
        public Double SGST { get; set; } = 0;
        public Double IGST { get; set; } = 0;
        public int LastLrOpsStatus2AppElm { get; set; } = 0;
        public int BillingPartyID { get; set; } = 0;
        public int? IndentHeadId { get; set; } = null;
        public int TransportModeID { get; set; } = 0;
        public string TransportMode { get; set; } = "";

    }

}

