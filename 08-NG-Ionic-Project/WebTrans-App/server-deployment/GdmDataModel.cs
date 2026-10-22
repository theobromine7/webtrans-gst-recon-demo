using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Poc;
using RafaiWFOrm.RafaiWFOrm.Design;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Gdm
{

    public class GdmEntity
    {
        public GdmHead? gdmHead { get; set; }
        public List<GdmScreenDetail>? gdmScreenDetail { get; set; }
        public List<GdmDetail>? gdmDetail { get; set; }        
    }

    [ObjectInfo(@"db-object: tbl_gdm_head; row-id-seqname: seq_gdm_head; update-ignore: GdmId,EntryDate,ReportingDate,CreatedDate,GdmStatus,GdmState;")]
    public class GdmHead : BaseDataObject
    {
        [DBColumn("Scanned_Total_QTY")]
        public int ScannedTotalQty { get; set; } = 0;

        [DBColumn("row_id")]
        public int RowId { get; set; } = -1;      // -1 = new entity as simple identification for UI and API code
        [DBColumn("gdm_id")]
        public string? GdmId { get; set; }
        [DBColumn("gdm_head2fleet_lhs_head")]
        public int FleetLhsHeadRowId { get; set; }        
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
        public DateTime? CreatedDate { get; set; }
        public string? PriviousRtoNo { get; set; }

        [DBColumn("drivermaster2contact")]
        public ObjectReference? DriverMaster { get; set; }

        [DBColumn("is_driver_master")]
        public Boolean IsDriverMaster { get; set; }

        [DBColumn("IsFromApp")]
        public Boolean IsFromApp { get; set; }


    }
    

    public class GdmScreenDetail : BaseDataObject
    {
        [DBColumn("Scanned_QTY")]
        public int ScannedQty { get; set; } = 0;

        [DBColumn("row_id")]
        public int RowId { get; set; } = -1;
        [DBColumn("gdm_det2gdm_head")]
        public int ParentRowId { get; set; } = -1;
        [DBColumn("lr_dispatched2lr_head")]
        public ObjectReference? DispatchedLr { get; set; } = new ObjectReference();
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

    [ObjectInfo(@"db-object: tbl_gdm_details; row-id-seqname: seq_gdm_details;")]
    public class GdmDetail : BaseDataObject
    {
        [DBColumn("Scanned_QTY")]
        public int ScannedQty { get; set; } = 0;

        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("lr_itm_qty")]        
        public Double? LrItemQty { get; set; }
        [DBColumn("gdm_det2gdm_head")]
        public int ParentRowId { get; set; }
        [DBColumn("lr_dispatched2lr_head")]
        public int LrHeadRowId { get; set; }
        [DBColumn("gdm_ref2lr_details")]
        public int LrDetailsRowId { get; set; }
        [DBColumn("consolidateewaybillresult")]
        public int? ConsolidateEwayBillResult { get; set; } = -1;
        [DBColumn("new_data")]
        public Boolean NewData { get; set; } = true;
        public int DbAction { get; set; }
    }
}
