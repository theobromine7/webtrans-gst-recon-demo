using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.VehicleMaster;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.Fuel
{
    public class FuelEntity
    {
        public FuelDataModel? fuelDataModel { get; set; }


    }
    [ObjectInfo(@"db-object: tbl_fuel_details; row-id-seqname: seq_fuel_details;update-ignore: FinYear2FinYear,CreateBranch2Branch,Dept2Dept,BusAcc2Acc,CreateDate,CreateUser;")]
    public class FuelDataModel : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("fuel_id")]
        public string? FuelId { get; set; }

        [DBColumn("vehicle2vehicle")]
        public ObjectReference? Vehicle { get; set; }

        [DBColumn("fuel_date")]
        public DateTime? FuelDate { get; set; }

        [DBColumn("trip_id2trip_head")]
        public int? ParentRowId { get; set; }

        [DBColumn("lhs_id2lhs_head")]
        public ObjectReference? LhsHead { get; set; }

        [DBColumn("fuel_type2app_elm")]
        public ObjectReference? FuelType { get; set; }

        [DBColumn("openodo_meter")]
        public int? OdoMeterOpening { get; set; }

        [DBColumn("closedoldodo_meter")]
        public int? OdoMeterClosing { get; set; }

        [DBColumn("vendor2bus_cust")]
        public ObjectReference? Vendor { get; set; }

        [DBColumn("liter")]
        public Double? Liter { get; set; }

        [DBColumn("rate")]
        public Double? Rate { get; set; }

        [DBColumn("total_amount")]
        public Double? TotalAmount { get; set; }

        [DBColumn("ref_no")]
        public string? RefNo { get; set; }

        [DBColumn("payment_method2app_elm")]
        public ObjectReference? PaymentMethod { get; set; }

        [DBColumn("ledger")]
        public ObjectReference? BankLedger { get; set; }

        [DBColumn("cash_trans_no")]     
        public string? CashTransactionNo { get; set; }

        [DBColumn("cash_trans_date")]
        public DateTime? TransactionDate { get; set; }

        [DBColumn("doc_type2app_elm")]
        public ObjectReference? DocType { get; set; }

        [DBColumn("doc_no")]
        public ObjectReference? DocNo { get; set; }

        [DBColumn("driver2driver")]
        public ObjectReference? Driver { get; set; }

        [DBColumn("status2app_elm")]
        public ObjectReference? Status { get; set; }

        //
        [DBColumn("create_branch2branch")]
        public ObjectReference? CreateBranch2Branch { get; set; }

        [DBColumn("dept2dept")]
        public ObjectReference? Dept2Dept { get; set; }

        [DBColumn("bus_acc2acc")]
        public ObjectReference? BusAcc2Acc { get; set; }

        [DBColumn("fin_year2fin_year")]
        public string FinYear2FinYear { get; set; }

        [DBColumn("create_date")]
        public DateTime? CreateDate { get; set; }

        [DBColumn("create_user")]
        public ObjectReference? CreateUser { get; set; }

        [DBColumn("modify_date")]
        public DateTime? ModifyDate { get; set; }

        [DBColumn("modify_user")]
        public ObjectReference? ModifyUser { get; set; }
    }

}
