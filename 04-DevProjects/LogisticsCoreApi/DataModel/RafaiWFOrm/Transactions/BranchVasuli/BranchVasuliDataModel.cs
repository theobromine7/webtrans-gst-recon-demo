using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataServices.Transactions.BranchVasuli;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.BranchVasuli
{
    public class BranchVasuliEntity:BaseDataObject
    {
        public BranchVasuliHead? branchVasuliHead { get; set; }
        public List<BranchVasuliDetail>? branchVasuliDetails { get; set; }
        public List<BranchVasuliCharges>? branchVasuliCharges { get; set; }

        public List<BranchVasuliAdvance>? branchVasuliAdvances { get; set; }
        public List<BranchVasuliScreenDetail>? branchVasuliScreenDetails { get; set; }
    }

    [ObjectInfo(@"db-object: tbl_branch_vasuli; row-id-seqname: seq_branch_vasuli;")]
    public class BranchVasuliHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        //[DBColumn("vasuli_no")]
        //public string? VasuliNo { get; set; }
        [DBColumn("vehicle_type")]
         public string? VehicleType { get; set; }

        [DBColumn("vasuli_no")]
        public string? VasuliNo { get; set; }

        [DBColumn("vasulidate")]
        public DateTime? VasuliDate { get; set; }

        [DBColumn("vasulitime")]
        public DateTime? VasuliTime { get; set; }

        [DBColumn("branchvas2driver_hd")]
        public ObjectReference? DriverName { get; set; }

        [DBColumn("remarks")]
        public string? Remarks { get; set; }

        [DBColumn("partyagent2bus_cust")]

        public ObjectReference? Agent { get; set; }

        [DBColumn("createdatetime")]
        public DateTime? CreatedDateTime { get; set; }

        [DBColumn("branchvas_vehicle2vehicle")]
        public ObjectReference? Vehicle { get; set; }

        [DBColumn("branchvas_from2branch")]
        public ObjectReference? FromBranch { get; set; }

        [DBColumn("branchvas_create2user")]
        public ObjectReference? CreatedBy { get; set; }

        [DBColumn("branchvas_status2app_elm")]
        public ObjectReference? Status { get; set; }

        [DBColumn("branchvas_tobr2branch")]
        public ObjectReference? ToBranch { get; set; }

        [DBColumn("branchvas_Eway_Bill_No")]
        public string? EwayBillNo { get; set; }

        [DBColumn("branchvas_Driver_Mob_No")]
        public string? DriverMobileNo { get; set; }

        [DBColumn("branchvas_Veh_Arrived")]
        public string? VehicleArrived { get; set; }

        [DBColumn("branchvas_Veh_Not_Arrived")]
        public string? VehicleNotArrived { get; set; }

        [DBColumn("branchvas_Expc_Del_Date")]
        public DateTime? ExpectedDeliveryDate { get; set; }

        [DBColumn("delfrom2Area")]
        public ObjectReference? FromArea { get; set; }

        [DBColumn("delto2Area")]
        public ObjectReference? ToArea { get; set; }

        [DBColumn("ConsolidateEwayBills")]
        public string? ConsolidateEwayBills { get; set; }
        
    }

    [ObjectInfo(@"db-object: tbl_branchvasuli_det; row-id-seqname: seq_branchvasuli_det;")]
    public class BranchVasuliDetail : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("prev_lrops_status")]
        public ObjectReference? PrevOpsStat {get;set;}

        [DBColumn("linked_dt")]
        public DateTime? LinkedDate { get; set; }

        [DBColumn("walkin_partyname")]
        public string? WalkinPartyName { get; set; }

        [DBColumn("branchvas_det2branchvasuli")]
        public int? ParentRowId { get; set; }

        [DBColumn("branchvas_det2lr_head")]
        public ObjectReference? LrHead { get; set; }

        [DBColumn("branchvas_walkinparty2lr_head")]
        public ObjectReference? WalkinPartyLrHead { get; set; }

        [DBColumn("branchvap_det2cust_head")]
        public ObjectReference? CustomerHead { get; set; }

        [DBColumn("party_Name")]
        public string? PartyName { get; set; }

        public int? Amount { get; set; }
    }

    [ObjectInfo(@"db-object: tbl_branchvasuli_purchase_charges; row-id-seqname: seq_branchvasuli_purchase_charges;")]
    public class BranchVasuliCharges : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("amount")]
        public double? Amount { get; set; }

        [DBColumn("remark")]
        public string? Remark { get; set; }

        [DBColumn("branchvas_purchase_chrg2branchvas_head")]
        public int? ParentRowId { get; set; }

        [DBColumn("branchvas_purchase_chrg2chrg_head")]
        public ObjectReference? ChargeHead { get; set; }

        [DBColumn("branchvas_purchase_chrg2challen_head")]
        public ObjectReference? ChallanHead { get; set; }
    }
    [ObjectInfo(@"db-object: tbl_branchvasuli_advance; row-id-seqname: seq_branchvasuli_advance;")]
    public class BranchVasuliAdvance : BaseDataObject
    {
        public int AdvanceIndexNo { get; set; }
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("branchvasuli_advance2branchvasuli_head")]
        public int ParentRowId { get; set; }
        [DBColumn("amount")]
        public Double? Amount { get; set; }
        [DBColumn("pay_mode2app_list_elm")]
        public ObjectReference? PayMode { get; set; }
        [DBColumn("pay_date")]
        public ObjectDate? PayDate { get; set; }
        [DBColumn("payable_at2branch")]
        public ObjectReference? PayableAtBranch { get; set; }
        [DBColumn("cheque_or_trans_id")]
        public string? ChequeOrTransactionId { get; set; }
        [DBColumn("cheque_or_trans_date")]
        public ObjectDate? ChequeOrTransactionDate { get; set; }
        [DBColumn("bank_name2ledger")]
        public ObjectReference? BankName { get; set; }
        [DBColumn("remark")]
        public string? Remark { get; set; }
    }
    public class BranchVasuliScreenDetail:BaseDataObject
    {
        public ObjectReference? LrHead { get; set; }
        public int? RowId { get; set; }
        public string? Text { get; set; }                 // LR No
        public string? LrDate { get; set; }               // dd-MM-yyyy formatted date

        public string? ConsignorName { get; set; }
        public string? ConsigneeName { get; set; }

        public string?PartyName { get; set; }

        public string? LrFromBranch_Text { get; set; }
        public string? LrToBranch_Text { get; set; }

        public double? LrQuantity { get; set; }
        public double? LrWeight { get; set; }

        public string? PayType { get; set; }
        public string? LrStatus { get; set; }
        public string? Amount { get; set; }
        public double? GrandTotal { get; set; }
    }


}
