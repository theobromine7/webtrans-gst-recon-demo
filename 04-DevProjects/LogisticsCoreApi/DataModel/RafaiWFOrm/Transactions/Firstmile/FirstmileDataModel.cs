using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Firstmile
{

    public class FirstmileDataEntity
    {
        public FirstmileHead? firstmileHead { get; set; }       
        public List<FirstmileDetail>? firstmileDetails { get; set; }
        // public List<FirstmilePurchaseCharge>? firstmilePurchaseCharges { get; set; }
        public List<FirstmileCharge>? firstmileCharges { get; set; }
        public List<ChargeDetail>? chargesDetails { get; set; }
        public List<ChargeDetail>? chargePurchaseDetails { get; set; }
    }


    [ObjectInfo(@"db-object: TBL_FIRSTMILE_HEAD; row-id-seqname: seq_FIRSTMILE_HEAD; update-ignore: firstmile_no,create_dt,fmtime,fmdate;")]
    public class FirstmileHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; } = -1;      // -1 = new entity as simple identification for UI and API code
       
        [DBColumn("firstmile_no")]
        public string? FirstmileNo { get; set; }

        [DBColumn("drivername")]
        public string? drivername { get; set; }

        [DBColumn("createdatetime")]
        public DateTime EntryDate { get; set; }

        [DBColumn("fmdate")]
        public DateTime FMdate { get; set; }

        [DBColumn("fmtime")]
        public DateTime FMtime { get; set; }

        [DBColumn("remarks")]
        public string? Remark { get; set; }

        [DBColumn("contactno")]
        public string? DriverNumber { get; set; }

        [DBColumn("vendor2bus_Cust")]
        public ObjectReference? VehicleVendor { get; set; }

        [DBColumn("fm_vehicle2vehicle")]
        public ObjectReference? VehicleRtoNo { get; set; }

        [DBColumn("fm_from2branch")]
        public ObjectReference? CreatedByBranch { get; set; }


        [DBColumn("fm_create2user")]
        public ObjectReference? CreatedByUser { get; set; }


        [DBColumn("fm_status2app_elm")]
        public ObjectReference? FirstmileStatus { get; set; }

        [DBColumn("fm_superviser2contact")]
        public ObjectReference? Supervisor { get; set; }

        [DBColumn("fm_loader2contact")]
        public ObjectReference? Loader { get; set; }

        [DBColumn("ConsolidateEwayBills")]
        public string ConsolidateEwayBill { get; set; }

        //[DBColumn("bank_name")]
        //public ObjectReference? BankName { get; set; }
        [DBColumn("fm_from2area")]
        public ObjectReference FromLocation { get; set; }

        [DBColumn("is_final")]
        public Boolean IsFinal { get; set; } = false;

    }

    //  [ObjectInfo(@"db-object: TBL_FM_PURCHASE_CHARGES; row-id-seqname: seq_FM_PURCHASE_CHARGES; ")]
    [ObjectInfo(@"db-object: TBL_FIRSTMILE_CHARGES; row-id-seqname: seq_FIRSTMILE_CHARGES; ")]
    public class FirstmileCharge : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; } = -1;      // -1 = new entity as simple identification for UI and API code
        [DBColumn("amount")]
        public Double? Amount { get; set; } = 0;

        public ObjectReference? DocType { get; set; }

        public ObjectReference ? DocNo { get; set; }

        [DBColumn("fm_purchase_chrg2fm_head")]
        public int? ParentRowId { get; set; } = -1;

        [DBColumn("fm_purchase_chrg2chrg_head")]
        public int? ChargeHead { get; set; }

        [DBColumn("IsExcluded")]
        public bool Exclude { get; set; }

    }

    [ObjectInfo(@"db-object: TBL_FIRSTMILE_DET; row-id-seqname: seq_FIRSTMILE_DET; update-ignore: linked_dt;")]
    public class FirstmileDetail : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; } = -1;      // -1 = new entity as simple identification for UI and API code
        [DBColumn("fm_det2fm_head")]
        public int? ParentRowId { get; set; } = -1;

        [DBColumn("fm_det2lr_head")]
        public int? DocumentID { get; set; }

        [DBColumn("linked_dt")]
        public DateTime EntryDate { get; set; }
        [DBColumn("walkin_partyname")]
        public string? Receiver { get; set; }

        [DBColumn("fm_challen2challen_head")]
        public int? ChallenHeadID { get; set; }

        [DBColumn("LR_OPS_STATUS2APP_ELM")]
        public ObjectReference? DocumentStatus { get; set; } = new ObjectReference();

        public ObjectReference? LRBillingStatus { get; set; } = new ObjectReference();
        public List<FirstmileSalesCharge>? firstmileSalesCharge { get; set; }

        public int? last_lr_ops_status2app_elm { get; set; }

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
    public class FirstmileSalesCharge : BaseDataObject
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
        public int f_obj_id { get; set; } = 99;

        [DBColumn("chal_chrg_bp2app_elm")]
        public int? ChargesHeadID { get; set; } = 0;


        [DBColumn("chal_for2challr_head")]
        public int? LrID { get; set; }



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

    public class FirstmileBookingChargesEntity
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

    public class FirstmileLRSTATUS : BaseDataObject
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
