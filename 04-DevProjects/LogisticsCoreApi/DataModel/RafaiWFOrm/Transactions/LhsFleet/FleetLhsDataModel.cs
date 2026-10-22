using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Gdm;
using RafaiWFOrm.RafaiWFOrm.Design;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Lhs;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Lr;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.LhsFleet
{
    /* Section 1 - All classes for CRUD save and other base operations */
    public class FleetLhsEntity
    {
        public FleetLhsHead? lhsFleetHead { get; set; }     // Except fleet LHS head rest Fleet LHS objects same as standard LHS
        public List<LhsDetail>? lhsDetails { get; set; }
        public List<LhsCharge>? lhsCharges { get; set; }
        public List<LhsAdvance>? lhsAdvances { get; set; }
        public List<FleetDieselEntry>? fleetDieselEntries { get; set; }
        public LrHead? lrHead { get; set; }
        public List<LrDetail>? lrDetails { get; set; }
        public List<LrCharge>? lrCharges { get; set; }
        public GdmHead? gdmHead { get; set; }
        public List<GdmDetail>? gdmDetails { get; set; }
    }

    [ObjectInfo(@"db-object: tbl_lhs_head; row-id-seqname: seq_lhs_head; update-ignore: LhsNo,CreatedDate,EntryDate;")]
    public class FleetLhsHead : LhsHead
    {
        [DBColumn("lhs_type2app_list_elm")]
        public ObjectReference? LhsType { get; set; }
        [DBColumn("lhs_from_area2area")]
        public ObjectReference? FromArea { get; set; }
        [DBColumn("lhs_to_area2area")]
        public ObjectReference? ToArea { get; set; }
        [DBColumn("to_area_city_distance")]
        public string? ToAreaCityDistance { get; set; }
        [DBColumn("billing_party2bus_cust")]
        public ObjectReference? BillingParty { get; set; }
        [DBColumn("consignor_name")]
        public string? ConsignorName { get; set; }
        [DBColumn("consignee_name")]
        public string? ConsigneeName { get; set; }
        [DBColumn("pay_type2app_list_elm")]
        public ObjectReference? PayType { get; set; }
        [DBColumn("vendor_contact_name")]
        public string? VendorContactName { get; set; }
        [DBColumn("vendor_contact_phone")]
        public string? VendorContactPhone { get; set; }
        [DBColumn("customer_contact_name")]
        public string? CustomerContactName { get; set; }
        [DBColumn("customer_contact_phone")]
        public string? CustomerContactPhone { get; set; }
        [DBColumn("supervisor_name")]
        public string? SupvervisorName { get; set; }
        [DBColumn("item_description")]
        public string? ItemDescription { get; set; }
        [DBColumn("invoice_no")]
        public string? InvoiceNo { get; set; }
        [DBColumn("invoice_date")]
        public ObjectDate? InvoiceDate { get; set; }
        [DBColumn("invoice_amount")]
        public Double? InvoiceAmount { get; set; }
        [DBColumn("reference_no")]
        public string? ReferenceNo { get; set; }
        [DBColumn("quantity")]
        public Double? Quantity { get; set; }
        [DBColumn("meter_reading")]
        public int MeterReading { get; set; }
        [DBColumn("advance_paid")]
        public Double? AdvancePaid { get; set; }
        [DBColumn("advance_received")]
        public Double? AdvanceReceived { get; set; }
    }

    /*
    [ObjectInfo(@"db-object: tbl_fleet_ftl_lhs_lr_links; row-id-seqname: seq_fleet_ftl_lhs_lr_links;")]
    public class FleetFtlLhsLrLink : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("ftl_lr_links2lhs_head")]
        public ObjectReference? ParentRowId { get; set; }
        [DBColumn("ftl_lr_links2lr_head")]
        public ObjectReference? LrHeadRowId { get; set; }    
    }
    */

    [ObjectInfo(@"db-object: tbl_fleet_diesel_entry; row-id-seqname: seq_fleet_diesel_entry;")]
    public class FleetDieselEntry : BaseDataObject
    {
        public int DieselIndexNo { get; set; }
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("diesel2lhs_head")]
        public int ParentRowId { get; set; }
        [DBColumn("rto_no2vehicle_master")]
        public ObjectReference? VehicleRtoNo { get; set; }
        [DBColumn("quantity")]
        public Double? Quantity { get; set; }
        [DBColumn("amount")]
        public Double? Amount { get; set; }
        [DBColumn("pay_date")]
        public ObjectDate? PayDate { get; set; }
        [DBColumn("driver_name")]
        public string? DriverName { get; set; }
        [DBColumn("remarks")]
        public string? Remarks { get; set; }
    }
}