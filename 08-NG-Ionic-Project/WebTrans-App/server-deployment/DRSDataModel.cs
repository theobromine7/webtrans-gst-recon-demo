using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Poc;
using RafaiWFOrm.RafaiWFOrm.Design;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.DRS
{

    public class DRSDataEntity
    {
        public DRSHead? drsHead { get; set; }
        public List<DRSPurchaseCharge>? drsPurchaseCharges { get; set; }
        public List<DRSDetail>? drsDetails { get; set; }
        public List<ChargeDetail>? chargesDetails { get; set; }
        public List<ChargeDetail>? chargePurchaseDetails { get; set; }
        public List<DRSRoute>? drsRoutes { get; set; }

    }


    [ObjectInfo(@"db-object: TBL_TEMPOSHEET_HEAD; row-id-seqname: seq_TEMPOSHEET_HEAD; update-ignore: temposheet_no,create_dt,ttime,tdate,tempo2godown;")]
    public class DRSHead : BaseDataObject
    {
        [DBColumn("Scanned_Total_QTY")]
        public int ScannedTotalQty { get; set; } = 0;

        [DBColumn("row_id")]
        public int RowId { get; set; } = -1;      // -1 = new entity as simple identification for UI and API code
        [DBColumn("temposheet_no")]
        public string? DRSNo { get; set; }

        [DBColumn("drivername")]
        public string? DriverName { get; set; }

        [DBColumn("createdatetime")]
        public DateTime EntryDate { get; set; }

        [DBColumn("tdate")]
        public DateTime TDate { get; set; }

        [DBColumn("ttime")]
        public DateTime TTime { get; set; }

        [DBColumn("remarks")]
        public string? Remark { get; set; }
        [DBColumn("route2localroute")]
        public ObjectReference? LocalRouteName { get; set; } 

        [DBColumn("contactno")]
        public string? DriverNumber { get; set; }

        [DBColumn("vendor2bus_Cust")]
        public ObjectReference? VehicleVendor { get; set; }

        [DBColumn("ts_vehicle2vehicle")]
        public ObjectReference? VehicleRtoNo { get; set; }

        [DBColumn("ts_from2branch")]
        public ObjectReference? CreatedByBranch { get; set; }


        [DBColumn("ts_create2user")]
        public ObjectReference? CreatedByUser { get; set; }


        [DBColumn("ts_status2app_elm")]
        public ObjectReference? DRSStatus { get; set; }

        [DBColumn("temposheet_superviser2contact")]
        public ObjectReference? Supervisor { get; set; }

        [DBColumn("temposheet_loader2contact")]
        public ObjectReference? Loader { get; set; }

        [DBColumn("ConsolidateEwayBills")]
        public string ConsolidateEwayBill { get; set; }
        public Boolean IsDisable { get; set; } = false;


        [DBColumn("temp2dept")]
        public ObjectReference? CreatedByDepart { get; set; }

        [DBColumn("tempo2buisness_acc")]
        public ObjectReference? CreatedByBuisnessAcc { get; set; }
        [DBColumn("temofrom2area")]
        public ObjectReference FromLocation { get; set; }
        [DBColumn("tempoto2area")]
        public ObjectReference ToLocation { get; set; }
        [DBColumn("tempo2godown")]
        public ObjectReference? GodownName { get; set; }

        [DBColumn("IsExcluded")]
        public bool Exclude { get; set; }

        

    }

    [ObjectInfo(@"db-object: TBL_TS_PURCHASE_CHARGES; row-id-seqname: seq_TS_PURCHASE_CHARGES; ")]
    public class DRSPurchaseCharge : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; } = -1;      // -1 = new entity as simple identification for UI and API code
        [DBColumn("amount")]
        public Double? Amount { get; set; } = 0;

        [DBColumn("ts_purchase_chrg2ts_head")]
        public int? ParentRowId { get; set; } = -1;

        [DBColumn("ts_purchase_chrg2chrg_head")]
        public int? ChargeHead { get; set; }

       
        public ObjectReference? DocNo { get; set; }
        public ObjectReference? PayableAtBranch { get; set; }
        public ObjectReference? PayMode { get; set; }

        public ObjectReference? BankName { get; set; }

        public ObjectDate? ChequeOrTransactionDate { get; set; }

        public string? ChequeOrTransactionId { get; set; }
        public ObjectReference? DocType { get; set; }

        [DBColumn("IsExcluded")]
        public bool Exclude { get; set; }

        
    }

    [ObjectInfo(@"db-object: TBL_TEMPOSHEET_DET; row-id-seqname: seq_TEMPOSHEET_DET; update-ignore: linked_dt;")]
    public class DRSDetail : BaseDataObject
    {
        [DBColumn("Scanned_QTY")]
        public int ScannedQty { get; set; } = 0;

        [DBColumn("row_id")]
        public int RowId { get; set; } = -1;      // -1 = new entity as simple identification for UI and API code
        [DBColumn("ts_det2ts_head")]
        public int? ParentRowId { get; set; } = -1;

        [DBColumn("ts_det2lr_head")]
        public int? DocumentID { get; set; }

        [DBColumn("linked_dt")]
        public DateTime EntryDate { get; set; }
        [DBColumn("walkin_partyname")]
        public string? Receiver { get; set; }

        [DBColumn("ts_challen2challen_head")]
        public int? ChallenHeadID { get; set; }

        [DBColumn("LR_OPS_STATUS2APP_ELM")]
        public ObjectReference? DocumentStatus { get; set; } = new ObjectReference();

        public List<DRSSalesCharge>? drsSalesCharge { get; set; }

        public int? last_lr_ops_status2app_elm { get; set; }

        public DateTime? CreateDate { get; set; }
        public DateTime? UpdateDate { get; set; }
        public Double? LrQuantity { get; set; } = 0.0;
        public Double? LrWeight { get; set; } = 0.0;
        public Double? LrChargedWeight { get; set; } = 0.0;
        public Double? LrActualWeight { get; set; } = 0.0;
        public string? LrConsignee { get; set; } = "";
        public string? LrConsignee_Route { get; set; } = "";

        public string? LrConsignor { get; set; } = "";
        public string LrDeliveryArea { get; set; } = "";
        public string LrToBranch { get; set; } = "";
        public string LrFromBranch { get; set; } = "";
        public string LrDeliveryType { get; set; } = "";
        public Double? LrOrginalQuantity { get; set; } = 0.0;
        public Boolean DirectDelivery { get; set; } = true;
        public ObjectReference? LrPaymentType { get; set; } = new ObjectReference();
        public string LrText { get; set; } = "";
        public string? LrDate { get; set; }
        public string? LrAmount { get; set; }
        public int? ToBranchStateID { get; set; } = 0;
        public int? FromBranchStateID { get; set; } = 0;
        public int? BillingPartyStateID { get; set; } = 0;
        public Double? AdditionalCharges { get; set; } = 0.0;
        public Double? CSAmount { get; set; } = 0.0;
        public Double? BookingAmount { get; set; } = 0.0;



    }



    [ObjectInfo(@"db-object: tbl_CHALLEN_CHARGES_SALES; row-id-seqname: seq_CHALLEN_CHARGES_SALES;")]
    public class DRSSalesCharge : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; } = -1;
        [DBColumn("charges_amount")]
        public Double? ChargesAmount { get; set; } = 0.0;

        [DBColumn("chal_charges2charg_head")]
        public int? ChargesType { get; set; }

        [DBColumn("_f_row_id")]
        public int ParentRowId { get; set; } = -1;

        [DBColumn("_f_obj_id")]
        public int f_obj_id { get; set; } = 269;

        [DBColumn("chal_chrg_bp2app_elm")]
        public int? ChargesHeadID { get; set; } = 0;


        [DBColumn("chal_for2challr_head")]
        public int? LrID { get; set; }



    }


    [ObjectInfo(@"db-object: tbl_drs_route; row-id-seqname: seq_drs_route;")]
    public class DRSRoute : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; } = -1;

        [DBColumn("drs_route2ts_head")]
        public int? ParentRowId { get; set; } = -1;

        [DBColumn("drs_route2localroute")]
        public ObjectReference? LocalRouteName { get; set; } = new ObjectReference();
    }


    public class ChargeDetail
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

    }

    public class DRSBookingChargesEntity
    {
        public List<ChargeDetail>? oChargesDetails { get; set; }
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

    public class DRSLRSTATUS : BaseDataObject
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
        public string? LrConsignee_Route { get; set; }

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

