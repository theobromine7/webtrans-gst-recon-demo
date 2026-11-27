using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RafaiWFOrm.RafaiWFOrm.Design;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Expense;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.LHSFTL
{
    /* Section 1 - All classes for CRUD save and other base operations */
    public class LhsWithGdmEntity
    {
        public LhsHead? lhsHead { get; set; }
        public GdmHead? gdmHead { get; set; }
        public List<LhsDetail>? lhsDetails { get; set; }
        public List<GdmDetail>? gdmDetails { get; set; }
        public List<LhsCharge>? lhsCharges { get; set; }
        public List<LhsRoute>? lhsRoutes { get; set; }
        public List<LhsAdvance>? lhsAdvances { get; set; }
        // LHS and Trip Closing intentionally share the same expense rows.
        public List<ExpenseHead>? lhsAddExp { get; set; }

    }

    [ObjectInfo(@"db-object: tbl_lhs_head; row-id-seqname: seq_lhs_head;update-ignore: LhsNo,CreatedDate,EntryDate;")]
    public class LhsHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("lhs_no")]
        public string? LhsNo { get; set; }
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
        public DateTime? CreateDate { get; set; }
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
        [DBColumn("driver2drivermaster")]
        public ObjectReference? Driver { get; set; }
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

        [DBColumn("remaining_distance")]
        public string? RemainingDistance { get; set; }
        [DBColumn("earliestETA")]
        public string? EarliestETA { get; set; }
        [DBColumn("latestETA")]
        public DateTime? Latesteta { get; set; }
        //
        [DBColumn("bill_no")]
        public string? BillNo { get; set; }
        [DBColumn("bill_date")]
        public DateTime? Billdate { get; set; }

        [DBColumn("weight")]
        public Double? Weight { get; set; }
        [DBColumn("lhs_rate")]
        public Double? Lhsrate { get; set; } = 0;
        [DBColumn("unit2applist")]
        public ObjectReference? LhsUnit { get; set; }
        // Calculated field returned by Trip Closing; not a tbl_lhs_head column.
        public string? TouchingBranches { get; set; }
    }
    [ObjectInfo(@"db-object: tbl_lhs_additional_exp; row-id-seqname: seq_lhs_additional_exp;")]
    public class LhsAdditionalExp : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("lhs_addexp2lhs_head")]
        public int ParentRowId { get; set; }
        [DBColumn("linked_dt")]
        public DateTime? LinkedDate { get; set; }
        [DBColumn("perticulars")]
        public string? Perticulars { get; set; }
        [DBColumn("remark")]
        public string? Remark { get; set; }
        [DBColumn("currency2currency")]
        public ObjectReference? Curency { get; set; } = new ObjectReference();
        [DBColumn("exp2chrghead")]
        public ObjectReference? ChargeExp { get; set; } = new ObjectReference();


        [DBColumn("amount")]
        public Double? Amount { get; set; }

        [DBColumn("rate")]
        public Double? Rate { get; set; }


    }



    [ObjectInfo(@"db-object: tbl_gdm_head; row-id-seqname: seq_gdm_head; update-ignore: GdmId,EntryDate,ReportingDate,CreatedDate,GdmStatus,GdmState;")]
    public class GdmHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; } = -1;
        [DBColumn("gdm_id")]
        public string? GdmId { get; set; }
        [DBColumn("gdm_head2fleet_lhs_head")]

        public int FleetLhsHeadRowId { get; set; }
        //
        [DBColumn("gdm2lhs_headftl")]
        public int? ParentRowId { get; set; }
        //
        [DBColumn("load_type2app_list_elm")]
        public ObjectReference? GdmType { get; set; }
        [DBColumn("gdm_vm_type2app_elm")]
        public ObjectReference? VmType { get; set; }
        [DBColumn("gdm_status2app_elm")]
        public ObjectReference? GdmStatus { get; set; }
        [DBColumn("gdm_state2app_elm")]
        public ObjectReference? GdmState { get; set; }
        [DBColumn("entry_date")]
        public DateTime EntryDate { get; set; }
        [DBColumn("reporting_date")]
        public string? ReportingDate { get; set; }
        [DBColumn("note")]
        public string? Note { get; set; }
        [DBColumn("gdm_weight")]
        public Double? GdmWeight { get; set; }
        [DBColumn("gdm_create2branch")]
        public ObjectReference? CreatedByBranch { get; set; }
        [DBColumn("gdm_created2bus_acc")]
        public ObjectReference? CreatedForAccount { get; set; }
        [DBColumn("gdm_created2bus_dept")]
        public ObjectReference? CreatedByDept { get; set; }
        [DBColumn("gdm_from_br2branch")]
        public ObjectReference? FromBranch { get; set; }
        [DBColumn("gdm_to_br2branch")]
        public ObjectReference? ToBranch { get; set; }
        [DBColumn("gdm_city2city")]
        public ObjectReference? ToCity { get; set; }
        [DBColumn("remarks")]
        public string? Remarks { get; set; }
        [DBColumn("loader2contact")]
        public ObjectReference? Loader { get; set; }
        [DBColumn("gdm_loader2bus_cust")]
        public ObjectReference? Supervisor { get; set; } // gdm_loader2bus_cust=LoaderVendor=person name  
        [DBColumn("gdm_veh2bus_cust")]
        public ObjectReference? VehicleVendor { get; set; }
        [DBColumn("vehile_no")]
        public string? VehicleNo { get; set; }
        [DBColumn("gdm_vehicle2vehicle")]
        public ObjectReference? VehicleRtoNo { get; set; }
        [DBColumn("gdm_vehicletype2vehicle_type")]
        public ObjectReference? VehicleType { get; set; }
        [DBColumn("gdm_veh_own2app_elm")]
        public ObjectReference? VehicleNature { get; set; }  // Vehicle owner type?
        [DBColumn("veh_cell_no")]
        public string? VehicleCellNo { get; set; }
        [DBColumn("user_weight")]
        public Double? UserWeight { get; set; }
        [DBColumn("driver_name")]
        public string? DriverName { get; set; }
        [DBColumn("driver_amount")]
        public Double? DriverAmount { get; set; }
        //[DBColumn("cons_eway_bill_no")]
        [DBColumn("consolidateewaybills")]
        public string? ConsolidatedEwayBillNo { get; set; }
        public Boolean IsDisableModify { get; set; } = false;
        public Boolean IsDisableCancel { get; set; } = false;
        public ObjectReference? SingleGcNoToAdd { get; set; } = new ObjectReference();
        public ObjectReference? LhsNoToLink { get; set; } = new ObjectReference() { Code = "-1", Text = "Please Select" };
        [DBColumn("gdm_create2user")]
        public ObjectReference? CreatedByUser { get; set; }
        [DBColumn("create_date")]
        public string? CreatedDate { get; set; }
        public string? PriviousRtoNo { get; set; }
    }

    [ObjectInfo(@"db-object: tbl_gdm_details; row-id-seqname: seq_gdm_details;")]
    public class GdmDetail : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("lr_itm_qty")]
        public Double? LrItemQty { get; set; }
        [DBColumn("gdm_det2gdm_head")]
        public int ParentRowId { get; set; }
        [DBColumn("lr_dispatched2lr_head")]
        public ObjectReference? LrHeadRowId { get; set; } = new ObjectReference();
        [DBColumn("gdm_ref2lr_details")]
        public int LrDetailsRowId { get; set; }
        [DBColumn("consolidateewaybillresult")]
        public int? ConsolidateEwayBillResult { get; set; } = -1;
        [DBColumn("new_data")]
        public Boolean NewData { get; set; } = true;
        public int DbAction { get; set; }

        public string? LrDate { get; set; }
        public Double? LrInvoiceValue { get; set; } = 0.0;
        public Double? LrAmount { get; set; } = 0.0;
        public Double? LrQuantity { get; set; } = 0.0;
        public Double? LrWeight { get; set; } = 0.0;
        public Double? LrChargedWeight { get; set; } = 0.0;
        public Double? LrActualWeight { get; set; } = 0.0;
        public string? LrConsignor { get; set; } = "";
        public string? LrConsignee { get; set; } = "";
        public string LrDeliveryArea { get; set; } = "";
        public string LrToBranch { get; set; } = "";
        public string LrDeliveryType { get; set; } = "";
        public Double? LrOrginalQuantity { get; set; } = 0.0;
        public Boolean DirectDelivery { get; set; } = true;
        public ObjectReference? LrPaymentType { get; set; } = new ObjectReference();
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
        [DBColumn("lhs_advance2lhs_head")]
        public int ParentRowId { get; set; }
        [DBColumn("amount")]
        public Double? Amount { get; set; }
        [DBColumn("charge2charge_head")]
        public ObjectReference? ChargeHead { get; set; }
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
        public string? LrIds { get; set; }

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
    public class ConsolidateEwaybillRequest
    {

        public string DocRowId { get; set; }
        public string LoginBranchRowId { get; set; }
        public string DocType { get; set; }
        public string CompanyRowId { get; set; }
        public string DepartmentRowId { get; set; }

    }

    /* Section 4 - LHS Approval. Carries the approval gate's own data; the LHS entity itself travels
       as serialized LhsWithGdmEntity so the existing save path is reused unchanged. */

    /* What the entry screen submits. Amounts are recomputed server side - the client's totals are
       display only and are never used to decide whether approval is needed. */
    public class LhsApprovalRequest
    {
        public string? EntityJson { get; set; } = "";
        /* Snapshot of the per-head contract amounts captured when Apply Contract ran. Needed because
           TBL_LHS_CHARGES.contractual_amount is not written by the existing save path. */
        public string? ContractJson { get; set; } = "[]";
        public bool PayOnAccountOnly { get; set; } = false;
        public string? GcNo { get; set; } = "";
        public int GcLrHeadRowId { get; set; } = -1;
        public string? VehicleNo { get; set; } = "";
        public int VehicleRowId { get; set; } = -1;
        public string? ToCity { get; set; } = "";
        public int ToCityRowId { get; set; } = -1;
        public string? MobileNo { get; set; } = "";
        public string? BillingParty { get; set; } = "";
        public string? Consignor { get; set; } = "";
        public string? DriverName { get; set; } = "";
        public int DriverRowId { get; set; } = -1;
    }

    public class LhsApprovalContractCharge
    {
        public string? ChargeCode { get; set; } = "";
        public double ContractualAmount { get; set; } = 0;
    }

    public class LhsApprovalDecision
    {
        public int ApprovalRowId { get; set; } = -1;
        public string? Decision { get; set; } = "";
        public string? Reason { get; set; } = "";
        /* The approver may have changed amounts before approving. */
        public string? EntityJson { get; set; } = "";
    }

    /* Property names match the column aliases of lgt_sp_getLhsApprovalList. */
    public class LhsApprovalViewList
    {
        public int RowId { get; set; }
        public string? RequestNo { get; set; } = "";
        public string? ApprovalStatus { get; set; } = "";
        public string? EntryType { get; set; } = "";
        public bool PayOnAccountOnly { get; set; }
        public string? GcNo { get; set; } = "";
        public string? VehicleNo { get; set; } = "";
        public string? ToCity { get; set; } = "";
        public string? MobileNo { get; set; } = "";
        public string? BillingParty { get; set; } = "";
        public string? Consignor { get; set; } = "";
        public string? DriverName { get; set; } = "";
        public Double ContractAmount { get; set; }
        public Double RequestedAmount { get; set; }
        public string? RequestedAt { get; set; } = "";
        public string? DecisionAt { get; set; } = "";
        public string? RejectionReason { get; set; } = "";
        public int CreatedLhsRowId { get; set; } = -1;
        public string? LhsNo { get; set; } = "";
        public string? RequestedByUser { get; set; } = "";
        public string? RequestedByBranch { get; set; } = "";
        public string? DecidedByUser { get; set; } = "";
    }

    /* Property names match the column aliases of lgt_sp_getLhsApproval. */
    public class LhsApprovalRecord
    {
        public int RowId { get; set; } = -1;
        public string? RequestNo { get; set; } = "";
        public string? ApprovalStatus { get; set; } = "";
        public string? EntryType { get; set; } = "";
        public bool PayOnAccountOnly { get; set; }
        public string? GcNo { get; set; } = "";
        public int GcLrHeadRowId { get; set; } = -1;
        public string? VehicleNo { get; set; } = "";
        public int VehicleRowId { get; set; } = -1;
        public string? ToCity { get; set; } = "";
        public int ToCityRowId { get; set; } = -1;
        public string? MobileNo { get; set; } = "";
        public string? BillingParty { get; set; } = "";
        public string? Consignor { get; set; } = "";
        public string? DriverName { get; set; } = "";
        public int DriverRowId { get; set; } = -1;
        public Double ContractAmount { get; set; }
        public Double RequestedAmount { get; set; }
        public string? RequestJson { get; set; } = "";
        public string? ContractJson { get; set; } = "[]";
        public string? RequestedSessionJson { get; set; } = "";
        public string? ApprovedEntityJson { get; set; } = "";
        public int RequestedBranchRowId { get; set; } = -1;
        public int RequestedUserRowId { get; set; } = -1;
        public string? RequestedAt { get; set; } = "";
        public string? DecisionAt { get; set; } = "";
        public string? RejectionReason { get; set; } = "";
        public int CreatedLhsRowId { get; set; } = -1;
        public string? LhsNo { get; set; } = "";
        public string? RequestedByUser { get; set; } = "";
        public string? RequestedByLoginId { get; set; } = "";
        public string? RequestedByBranch { get; set; } = "";
        /* Empty for an AUTO row - nobody approved it, the contract check did. */
        public string? DecidedByUser { get; set; } = "";
    }

}
