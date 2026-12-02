using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Gdm;
using RafaiWFOrm.RafaiWFOrm.Design;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Lhs
{
    /* Section 1 - All classes for CRUD save and other base operations */
    public class LhsEntity
    {
        public LhsHead? lhsHead { get; set; }
        public List<LhsDetail>? lhsDetails { get; set; }
        public List<LhsCharge>? lhsCharges { get; set; }
        public List<LhsRoute>? lhsRoutes { get; set; }
        public List<LhsAdvance>? lhsAdvances { get; set; }
    }

    [ObjectInfo(@"db-object: tbl_lhs_head; row-id-seqname: seq_lhs_head;update-ignore: LhsNo,CreatedDate,EntryDate;")]
    public class LhsHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }



        [DBColumn("IsExcluded")]
        public bool Exclude { get; set; } = false;

        [DBColumn("lhs_no")]
        public string? LhsNo { get; set; }
        [DBColumn("lhs_cloned_from")]
        public int? LhsCloneNo { get; set; }
        [DBColumn("lhs_state2app_elm")]
        public ObjectReference? State { get; set; }
        [DBColumn("lhs_status2app_elm")]
        public ObjectReference? Status { get; set; }
        [DBColumn("load_type2app_list_elm")]
        public ObjectReference? LoadType { get; set; }
        public Boolean IsDisableModify { get; set; } = false;
        public Boolean IsDisableModifyPayment { get; set; } = false;
        [DBColumn("applied_contract2cntr_head")]
        public ObjectReference? AppliedContract { get; set; }
        [DBColumn("applied_contract_id")]
        public string? AppliedContractId { get; set; }
        [DBColumn("applied_contract_count")]
        public int AppliedContractCount { get; set; } = 0;
        [DBColumn("veh_no")]
        public string? VehicleNo { get; set; }
        [DBColumn("create_dt")]
        public DateTime? CreatedDate { get; set; }
        [DBColumn("entry_date")]
        public DateTime? EntryDate { get; set; }
        [DBColumn("lhs_weight")]
        public Double? LhsWeight { get; set; }
        [DBColumn("petrol_pump_vendor2bus_cust")]
        public ObjectReference? PetrolPumpVendor { get; set; }
        [DBColumn("lhs_org_br2branch")]
        public ObjectReference? OriginalBranch { get; set; }
        [DBColumn("lhs_final_br2branch")]
        public ObjectReference? FinalBranch { get; set; }

        [DBColumn("is_round_trip")]
        public Boolean IsRoundTrip { get; set; } = false;
        //[DBColumn("lhs_head2touching_branch")]
        //public ObjectReference? TouchingBranch { get; set; }
        [DBColumn("lhs_curr_br2branch")]
        public ObjectReference? CurrentBranch { get; set; }
        [DBColumn("from_city2city")]
        public ObjectReference? FromCity { get; set; }
        [DBColumn("lhs_city2city")]
        public ObjectReference? DestinationCity { get; set; }
        [DBColumn("lhs_create2user")]
        public ObjectReference? CreatedByUser { get; set; }
        [DBColumn("lhs_created2bus_acc")]
        public ObjectReference? CreatedForAccount { get; set; }
        [DBColumn("lhs_created2bus_dept")]
        public ObjectReference? CreatedByDept { get; set; }
        [DBColumn("veh_no2vehicle_master")]
        public ObjectReference? VehicleRtoNo { get; set; }
        [DBColumn("lhs_veh_owner_type2app_elm")]
        public ObjectReference? VehicleNature { get; set; }
        [DBColumn("lhs_veh_vendor2bus_cust")]
        public ObjectReference? VehicleVendor { get; set; }
        [DBColumn("lhs_veh_type2vehicle_type")]
        public ObjectReference? VehicleType { get; set; }
        public Boolean IsAttachedVehicle { get; set; } = false;
        [DBColumn("tds_percentage")]
        public Double? TdsPercentage { get; set; }
        [DBColumn("driver_name")]
        public string? DriverName { get; set; }
        [DBColumn("driver_contact")]
        public string? DriverCellNo { get; set; }
        [DBColumn("vehicle_contact")]
        public string? VehicleCellNo { get; set; }
        [DBColumn("bal_payableat2branch")]
        public ObjectReference? BalancePayableAtBranch { get; set; }
        [DBColumn("adv_payableat2branch")]
        public ObjectReference? AdvancePayableAtBranch { get; set; }
        public Double? BaseExpense { get; set; } = 0.0;
        public Double? TotalAdvance { get; set; } = 0.0;
        [DBColumn("tds_amount")]

        public Double? TdsAmount { get; set; } = 0.0;
        public Double? TotalExpense { get; set; } = 0.0;
        public Double? AdditionalExp { get; set; } = 0.0;

        public Double? BalanceAmount { get; set; } = 0.0;
        public string? AdvanceVendarName { get; set; }
        [DBColumn("std_freight")]
        public Double? StdFreight { get; set; }
        [DBColumn("diesel")]
        public Double? Diesel { get; set; }
        [DBColumn("std_diesel")]
        public Double? StdDiesel { get; set; }
        [DBColumn("demand_amount")]
        public Double? DemandAmount { get; set; }
        [DBColumn("demand_approved_amount")]
        public Double? ApprovedDemandAmount { get; set; }
        [DBColumn("demand_status2app_list_elm")]
        public ObjectReference? DemandStatus { get; set; }
        [DBColumn("demand_approved_date")]
        public string? DemandApprovedDate { get; set; }
        [DBColumn("demand_approved_user2user")]
        public ObjectReference? DemandApprovedBy { get; set; }
        [DBColumn("eway_bill_no")]
        public string? EwayBillNo { get; set; }
        [DBColumn("remarks")]
        public string? Remarks { get; set; }
        public string? PriviousRtoNo { get; set; }
        public Boolean IsLhsEditable { get; set; } = true;

        [DBColumn("drivermaster2contact")]
        public ObjectReference? DriverMaster { get; set; }

        [DBColumn("is_driver_master")]
        public Boolean IsDriverMaster { get; set; }

        [DBColumn("trip_id")]
        public string? TripId { get; set; }
        public int? IsCreateTripId { get; set; }

        //

        [DBColumn("gps_longitude")]
        public string? Longitude { get; set; }
        [DBColumn("gps_latitude")]
        public string? Latitude { get; set; }

        [DBColumn("First_Location")]
        public string? FirstLocation { get; set; }
        [DBColumn("First_Location_Date")]
        public DateTime? FirstLocationDate { get; set; }
        [DBColumn("Last_Location_Date")]
        public DateTime? LastLocationDate { get; set; }
        // Calculated field returned by Trip Closing; not a tbl_lhs_head column.
        public string? TouchingBranches { get; set; }

        [DBColumn("remaining_distance")]
        public string? RemainingDistance { get; set; }
        [DBColumn("earliestETA")]
        public string? EarliestETA { get; set; }
        [DBColumn("latestETA")]
        public DateTime? Latesteta { get; set; }
        //

    }

    [ObjectInfo(@"db-object: tbl_lhs_det; row-id-seqname: seq_lhs_det;")]
    public class LhsDetail : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("lhs_det2lhs_head")]
        public int ParentRowId { get; set; }
        [DBColumn("lhs_gdm2gdm_head")]
        public ObjectReference? LinkedGdmId { get; set; }
        [DBColumn("linked_dt")]
        public DateTime? LinkedDate { get; set; }
        [DBColumn("lhs_linking_br2branch")]
        public ObjectReference? LinkingBranch { get; set; }
        [DBColumn("lhs_linked_usr2user")]
        public ObjectReference? LinkingUser { get; set; }
        [DBColumn("gdm_eta")]
        public DateTime? GdmEta { get; set; }
        //[DBColumn("driver_amount")]
        //public Double? DriverAmount { get; set; }
        public ObjectReference? GdmFromBranch { get; set; }
        public ObjectReference? GdmToBranch { get; set; }
        public Double? GdmWeight { get; set; } = 0.0;
        public Double? GdmQuantity { get; set; } = 0.0;
        [DBColumn("new_data")]
        public Boolean NewData { get; set; } = true;
    }

    [ObjectInfo(@"db-object: tbl_lhs_charges; row-id-seqname: seq_lhs_charges;")]
    public class LhsCharge : BaseDataObject
    {
        public int ChargeIndexNo { get; set; }
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("lhs_chrg_det2lhs_head")]
        public int ParentRowId { get; set; }
        [DBColumn("amount")]
        public Double? Amount { get; set; }
        [DBColumn("applied_charge2cntr_charge_scope")]
        public int AppliedChargeScopeRowId { get; set; }        
        [DBColumn("contractual_amount")]
        public Double? ContractualAmount { get; set; }
        [DBColumn("lhs_chrg_hd2chrg_hd")]
        public ObjectReference? ChargeHead { get; set; }
        public string? ChargeCode { get; set; }
        [DBColumn("lhs_chrg_to_be_paidby2acc")]
        public ObjectReference? ChargeToPaidByAcc { get; set; }
        [DBColumn("lhs_chrg_bp_owner2branch")]
        public ObjectReference? BusProcessOwnerBranch { get; set; }
        [DBColumn("lhs_chrg_bp2app_elm")]
        public ObjectReference? BusProcessName { get; set; }
        [DBColumn("lhs_chrg2challan_head")]
        public ObjectReference? ChallanId { get; set; }
    }

    [ObjectInfo(@"db-object: tbl_lhs_route_seq; row-id-seqname: seq_lhs_route_seq;")]
    public class LhsRoute : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("lhs_route2lhs_head")]
        public int ParentRowId { get; set; }
        [DBColumn("linked_dt")]
        public DateTime? LinkedDate { get; set; }
        public int RouteIndexNo { get; set; }
        [DBColumn("seq_no")]
        public int RouteSequenceNo { get; set; } = 1;
        [DBColumn("eta")]
        public DateTime? Eta { get; set; }
        [DBColumn("eta_hours_mins")]
        public string? EtaHoursMins { get; set; }
        [DBColumn("lhs_route_add2branch")]
        public ObjectReference? RouteAddressBranch { get; set; }
        [DBColumn("lhs_via_br_2branches")]
        public ObjectReference? RouteViaBranch { get; set; }
        [DBColumn("lhs_route_status2app_list_elm")]
        public ObjectReference? RouteStatus { get; set; }
        [DBColumn("parked_datetime")]
        public DateTime? ParkedDateTime { get; set; }
        [DBColumn("dispatched_datetime")]
        public DateTime? DispatchedDateTime { get; set; }
        [DBColumn("distance")]
        public Double? Distance { get; set; }
        [DBColumn("actual_distance_traveled")]
        public Double? ActualDistanceTraveled { get; set; }
        [DBColumn("isfinalbr")]
        public Boolean IsFinalBranch { get; set; }
    }

    [ObjectInfo(@"db-object: tbl_lhs_advance; row-id-seqname: seq_lhs_advance;")]
    public class LhsAdvance : BaseDataObject
    {
        public int AdvanceIndexNo { get; set; }
        [DBColumn("row_id")]

    
        public int RowId { get; set; }
        public ObjectReference? DocType { get; set; }

        public ObjectReference? DocNo { get; set; }
        [DBColumn("lhs_advance2lhs_head")]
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
        [DBColumn("triprow_id")]
        public int? TripId { get; set; }
        [DBColumn("IsExcluded")]
        public bool Exclude { get; set; }
    }

    /* Section 2 - LHS View list structure */
    public class LhsViewList
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("lhs_no")]
        public string? LhsNo { get; set; }
        [DBColumn("lhs_type2app_list_elm")]
        public ObjectReference? LhsType { get; set; }
        [DBColumn("create_dt")]
        public string? LhsDate { get; set; }
        [DBColumn("lhs_curr_br2branch")]
        public ObjectReference? CurrentBranch { get; set; }
        [DBColumn("lhs_org_br2branch")]
        public ObjectReference? OriginalBranch { get; set; }
        [DBColumn("lhs_final_br2branch")]
        public ObjectReference? FinalBranch { get; set; }
        [DBColumn("lhs_status2app_elm")]
        public ObjectReference? Status { get; set; }
        [DBColumn("load_type2app_list_elm")]
        public ObjectReference? LoadType { get; set; }
        [DBColumn("veh_no2vehicle_master")]
        public ObjectReference? VehicleRtoNo { get; set; }
        [DBColumn("lhs_veh_type2vehicle_type")]
        public ObjectReference? VehicleType { get; set; }
        [DBColumn("lhs_veh_vendor2bus_cust")]
        public ObjectReference? VehicleVendor { get; set; }

        [DBColumn("trip_id")]
        public string? TripId { get; set; }

        //

        [DBColumn("Tracking_Source")]
        public string? TrackingSource { get; set; }
        [DBColumn("gps_longitude")]
        public string? Longitude { get; set; }
        [DBColumn("gps_latitude")]
        public string? Latitude { get; set; }
    }

    /* Section 3 - All classes for LHS contract apply purpose */
    public class LhsApplyContract
    {
        [DBColumn("cntr_row_id")]
        public ObjectReference? AppliedContract { get; set; }
        [DBColumn("self_contract")]        
        public Boolean IsSelfContract { get; set; }
    }

    public class LhsApplyContractCharge : BaseDataObject 
    {
        [DBColumn("row_id")]
        public int ChargeScopeRowId { get; set; }
        [DBColumn("geo_scope_row_id")]
        public int GeoScopeRowId { get; set; }
        [DBColumn("chrg_code")]
        public string? ChargeCode { get; set; }
        [DBColumn("chrge_scope2app_elm")]
        public ObjectReference? ChargeHead { get; set; }
        public string? ChargeScopeTypeAsText { get; set; }
        public int ChargeScopeTypeAsInt { get; set; }
        [DBColumn("input1")]
        public int FromRange { get; set; }
        [DBColumn("input2")]
        public int ToRange { get; set; }
        [DBColumn("chrge_unit2app_elm")]
        public ObjectReference? GeneralUnits { get; set; }
        [DBColumn("applychrge_unit2app_elm")]
        public ObjectReference? ApplyChargeUnits { get; set; }
        [DBColumn("amount")]
        public Double? AmountRate { get; set; }
        [DBColumn("chrg_apply2app_elm")]
        public ObjectReference? ChargesUnits { get; set; }
        [DBColumn("extra_amount")]
        public Double? ExtraAmountRate { get; set; }
        [DBColumn("extra_chrg_units2app_elm")]
        public ObjectReference? ExtraChargesUnits { get; set; }
    }

    /* Below class used for just information for application logging */
    public class ApplyContractInfo
    {
        public int HowManyContracts { get; set; } = 0;
        public int FromBranchRowId { get; set; }
        public string? FromBranchName { get; set; }
        public string? WhichGeoScope { get; set; }
        public int HowManyGeoScopes { get; set; }
        public int ToBranchRowId { get; set; }
        public string? ToBranchName { get; set; }
        public int FromRegionRowId { get; set; }
        public string? FromRegionName { get; set; }
        public int FromAreaRowId { get; set; }
        public string? FromAreaName { get; set; }
    }

    public class LhsApplyContractResult
    {
        public LhsApplyContract? lhsAppliedContract { get; set; }
        public List<LhsApplyContractCharge>? lhsApplyContractCharges { get; set; }
        public ApplyContractInfo? lhsAppliedContractInfo { get; set; }
    }

}
