using System;
using System.Collections.Generic;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.DRS;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Expense;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Firstmile;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Lhs;
//using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.LHSFTL;
using RafaiWFOrm.RafaiWFOrm.Design;


namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.TripClosing
{
    public class TripEntity
    {
        public TripDetail TripDetail { get; set; }
        public FirstmileHead? firstMileHead { get; set; }
        public List<EmptyRunEntry> EmptyRuns { get; set; } = new List<EmptyRunEntry>();
        public List<AdvanceEntry> Advances { get; set; } = new List<AdvanceEntry>();
        public List<FuelDataModel> Diesels { get; set; } = new List<FuelDataModel>();

        public List<LhsHead>? LhsHeads { get; set; }


        public List<LhsAdvance> LhsAdvances { get; set; } = new List<LhsAdvance>();

        public List<ExpenseHead> ExpenseDetails { get; set; } = new List<ExpenseHead>();

        public List<FirstmileCharge> FirstMileCharges { get; set; } = new List<FirstmileCharge>();




        public List<DRSPurchaseCharge> DrsCharges { get; set; } = new List<DRSPurchaseCharge>();
        public List<TollTaxDetailModel> TollTaxDetails { get; set; } = new List<TollTaxDetailModel>();
        public List<LASIndentEntry> LASIndents { get; set; } = new List<LASIndentEntry>();
        public List<LhsHead> lhsheadList { get; set; } = new List<LhsHead>();
        public List<DRSHead> drsheadList { get; set; } = new List<DRSHead>();
        public TripClosingExclusions? Exclusions { get; set; } = new();

        internal void GetFirstMileHeadByRowId(int v)
        {
            throw new NotImplementedException();
        }
    }

    // ---------- Trip Master ----------
    [ObjectInfo(@"db-object: tbl_trip; row-id-seqname: seq_trip; update-ignore:CreateDate,CreatedBy,CreatedIP; insert-ignore:UpdateDate,UpdatedBy,UpdatedIP;")]
    public class TripDetail : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("vehicle_no")]
        public ObjectReference? VehicleNo { get; set; }

        [DBColumn("driver_name")]
        public string? DriverName { get; set; }

        [DBColumn("empty_run_km")]
        public double? EmptyRunKm { get; set; }

        [DBColumn("gps_km")]
        public double? GpsKm { get; set; }

        [DBColumn("loaded_km")]
        public double? LoadedKm { get; set; }

        [DBColumn("operation_km")]
        public double? OperationKm { get; set; }

        [DBColumn("start_km")]
        public double? StartKm { get; set; }

        [DBColumn("close_km")]
        public double? CloseKm { get; set; }

        [DBColumn("close_date")]
        public DateTime? CloseDate { get; set; }

        [DBColumn("trip_status")]
        public string? Status { get; set; }

        [DBColumn("trip_id")]
        public string? TripId { get; set; }

        [DBColumn("is_final_close")]
        public bool IsFinalClose { get; set; }
        [DBColumn("is_terminated")]
        public bool IsTerminated { get; set; }

        [DBColumn("createDate")]
        public DateTime? CreateDate { get; set; }

        [DBColumn("updateDate")]
        public DateTime? UpdateDate { get; set; }

        [DBColumn("createdBy")]
        public int? CreatedBy { get; set; }

        [DBColumn("updatedBy")]
        public int? UpdatedBy { get; set; }

        [DBColumn("trip_create2user")]
        public int? TripCreateUser { get; set; }

        [DBColumn("trip_create2branch")]
        public ObjectReference? TripCreateBranch { get; set; }

        [DBColumn("trip_update2branch")]
        public ObjectReference? TripUpdateBranch { get; set; }

        [DBColumn("createdIP")]
        public string? CreatedIP { get; set; }

        [DBColumn("updatedIP")]
        public string? UpdatedIP { get; set; }

        [DBColumn("driver2employee")]
        public ObjectReference? Driver { get; set; }

        [DBColumn("paymode2applist")]
        public ObjectReference? PayMode { get; set; }

        [DBColumn("bankledger2ledger")]
        public ObjectReference? BankLedger { get; set; }

        [DBColumn("chq_no")]
        public string? ChqNo { get; set; }

        [DBColumn("chq_date")]
        public DateTime? TransactionDate { get; set; }

        //[DBColumn("empty_run_km")]
        //public double? EmptyRunKm { get; set; }

        [DBColumn("is_now_settle")]
        public int? IsSettleNow { get; set; } = 0;

        public int? IsFinaltrip { get; set; } = 0;

        [DBColumn("document_from_date")]
        public DateTime? DocumentFromDate { get; set; }

        [DBColumn("document_to_date")]
        public DateTime? DocumentToDate { get; set; }

        //
    }

    // ---------- Empty Runs ----------
    [ObjectInfo(@"db-object: tbl_trip_empty_run; row-id-seqname: seq_trip_empty_run;")]
    public class EmptyRunEntry : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("trip2trip")]
        public int? ParentRowId { get; set; } = -1;

        [DBColumn("km")]
        public double Km { get; set; }

        [DBColumn("fromarea2_area")]
        public ObjectReference? FromArea { get; set; }

        [DBColumn("toarea2_area")]

        public ObjectReference? ToArea { get; set; }

        [DBColumn("remarks")]
        public string? Remarks { get; set; }

        [DBColumn("empty_run_type2app_elm")]
        public ObjectReference? EmptyRunType { get; set; }

        [DBColumn("IsExcluded")]
        public bool Exclude { get; set; }
    }


    // ---------- Advance UI DTO ----------
    // Kept only for the Trip Closing client-side empty record shape.
    // Persisted advances are saved through LhsAdvance, FirstmileCharge, and DRSPurchaseCharge.
    public class AdvanceEntry : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("payable_at2branch")]
        public ObjectReference? PayableAtBranch { get; set; }
        [DBColumn("cheque_or_trans_id")]
        public string? ChequeOrTransactionId { get; set; }
        [DBColumn("cheque_or_trans_date")]
        public ObjectDate? ChequeOrTransactionDate { get; set; }
        [DBColumn("bank_name2ledger")]
        public ObjectReference? BankName { get; set; }
        [DBColumn("Doc_Type2app_list")]
        public ObjectReference? DocType { get; set; }

        [DBColumn("trip2trip")]
        public int? ParentRowId { get; set; } = -1;

        [DBColumn("pay_mode2app_list_elm")]
        public ObjectReference? PayMode { get; set; }
        [DBColumn("Doc_Id")]
        public ObjectReference? DocNo { get; set; }

        [DBColumn("amount")]
        public double Amount { get; set; }
        [DBColumn("pay_date")]
        public ObjectDate? PayDate { get; set; }

        [DBColumn("remarks")]
        public string? Remarks { get; set; }

        [DBColumn("IsExcluded")]
        public bool Exclude { get; set; }

    }

    // ---------- Diesels ----------
    [ObjectInfo(@"db-object: tbl_fuel_details; row-id-seqname: seq_fuel_details;update-ignore: FinYear2FinYear,CreateBranch2Branch,Dept2Dept,BusAcc2Acc,CreateDate,CreateUser;")]
    public class FuelDataModel : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("fuel_id")]
        public string? FuelId { get; set; }
        [DBColumn("Doc_Type2app_list")]
        public ObjectReference? DocType { get; set; }
        [DBColumn("Doc_Id")]
        public ObjectReference? DocNo { get; set; }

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
        [DBColumn("IsExcluded")]
        public bool Exclude { get; set; }
    }

    // ---------- Fastags ----------
    [ObjectInfo(@"db-object: tbl_toll_tax_detail; row-id-seqname: seq_toll_tax_detail; update-ignore:CreateDate,CreateUser; insert-ignore:ModifyDate,ModifyUser;")]
    public class TollTaxDetailModel : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("Doc_Type2app_list")]
        public ObjectReference? DocType { get; set; }
        [DBColumn("Doc_Id")]
        public ObjectReference? DocNo { get; set; }// sequence generated
        [DBColumn("trip2trip")]
        public int ParentRowId { get; set; }

        [DBColumn("tax_type2app_elm")]
        public ObjectReference? TaxType2AppElm { get; set; }  // default FASTag

        [DBColumn("reference_no")]
        public string? ReferenceNo { get; set; }

        [DBColumn("vehicle2vehicle_master")]
        public ObjectReference? Vehicle2VehicleMaster { get; set; }

        [DBColumn("lhs_id2lhs_head")]
        public ObjectReference? LhsId2LhsHead { get; set; }

        [DBColumn("trip_id2trip_head")]
        public ObjectReference? TripId2TripHead { get; set; }

        [DBColumn("fastag_date")]
        public DateTime? FastagDate { get; set; }

        [DBColumn("amount")]
        public double? Amount { get; set; }

        [DBColumn("place")]
        public ObjectReference? Place { get; set; }

        [DBColumn("remark")]
        public string? Remark { get; set; }

        [DBColumn("status2app_elm")]
        public ObjectReference? Status2AppElm { get; set; } // initiated

        [DBColumn("create_branch2branch")]
        public int? CreateBranch2Branch { get; set; }

        [DBColumn("dept2dept")]
        public int? Dept2Dept { get; set; }

        [DBColumn("bus_acc2acc")]
        public int? BusAcc2Acc { get; set; }

        [DBColumn("fin_year2fin_year")]
        public int? FinYear2FinYear { get; set; }

        [DBColumn("create_date")]
        public DateTime? CreateDate { get; set; } = DateTime.Now;

        [DBColumn("create_user")]
        public int? CreateUser { get; set; }

        [DBColumn("modify_date")]
        public DateTime? ModifyDate { get; set; } = DateTime.Now;

        [DBColumn("modify_user")]
        public int? ModifyUser { get; set; }

        [DBColumn("IsExcluded")]
        public bool Exclude { get; set; }
        [DBColumn("payment_mode2app_elm")]
        public ObjectReference? PaymentMode { get; set; } = new ObjectReference();



    }

    // ---------- LAS Indents ----------
    //[ObjectInfo(@"db-object: tbl_trip_las_indent; row-id-seqname: seq_trip_las_indent;")]
    public class LASIndentEntry : BaseDataObject
    {

        public int RowId { get; set; }

        public string? doc_id { get; set; }
        public string? FromLocation { get; set; }
        public string? ToLocation { get; set; }

        public string? RunKm { get; set; }


        public bool? Exclude { get; set; }

        public string? DocType { get; set; }

        //[DBColumn("indent_no")]
        //public string? IndentNumber { get; set; }

        //[DBColumn("date")]
        //public DateTime? Date { get; set; }

        //[DBColumn("description")]
        //public string? Description { get; set; }

        //[DBColumn("amount")]
        //public double? Amount { get; set; }
        //[DBColumn("IsExcluded")]
        //public bool Exclude { get; set; }
    }

    public class TripClosingExclusions
    {
        public List<string> LhsHead { get; set; } = new();
        public List<string> DrsHead { get; set; } = new();
        public List<string> AllLhsHead { get; set; } = new();
        public List<string> AllDrsHead { get; set; } = new();
        public List<string> Toll { get; set; } = new();
        public List<string> Fuel { get; set; } = new();
        public List<string> Advance { get; set; } = new();
        public List<string> EmptyRun { get; set; } = new();

        public List<string> TripExpenses { get; set; } = new();
    }



}
