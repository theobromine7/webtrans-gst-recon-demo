using RafaiWFOrm.RafaiWFOrm.Design;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.DotNetCoreOrm.Transactions.LhsRate
{
    /*
       LHS purchase rate sheet: From Branch + To City + Vehicle Type, with one amount per charge
       head. It shares the Route Master tables - tbl_route_master for the head and
       tbl_route_charges for the lines - and is told apart from an ordinary route by
       record_type = 'LHS_RATE'. The route detail table is not used.
    */
    public class LhsRateEntity : BaseDataObject
    {
        public LhsRateMaster lhsRateMaster { get; set; }
        public List<LhsRateCharges> lhsRateCharges { get; set; }
    }

    [ObjectInfo(@"db-object: tbl_route_master; row-id-seqname: seq_route_master;")]
    public class LhsRateMaster : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; } = -1;

        [DBColumn("route_id")]
        public string? RouteId { get; set; }

        /* Auto-built as "<From Branch> - <To City> - <Vehicle Type>" when the user leaves it blank. */
        [DBColumn("route_name")]
        public string? RouteName { get; set; }

        [DBColumn("frombr2site")]
        public ObjectReference FromBranch { get; set; }

        [DBColumn("to_city2city")]
        public ObjectReference? ToCity { get; set; }

        /* Header level: every charge line on the sheet is rated for this vehicle type. Left unset
           the sheet applies to any vehicle, and an exact match is preferred over it at lookup. */
        [DBColumn("vehicle_type2vehicle_type")]
        public ObjectReference? VehicleType { get; set; }

        /* Always 'LHS_RATE' - the discriminator that keeps these rows out of Route Master. */
        [DBColumn("record_type")]
        public string? RecordType { get; set; } = "LHS_RATE";
    }

    [ObjectInfo(@"db-object: tbl_route_charges; row-id-seqname: seq_route_charges; update-ignore: ParentRowId,RowId")]
    public class LhsRateCharges : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("route_charg2route_head")]
        public int ParentRowId { get; set; } = -1;

        [DBColumn("route_charg2charg_head")]
        public ObjectReference? RouteChargToChargHead { get; set; }

        /* The single Amount column of the sheet. amount_2 (Two Way) is a route concept and stays
           unused here. */
        [DBColumn("amount_1")]
        public double? Amount1 { get; set; }
    }
}
