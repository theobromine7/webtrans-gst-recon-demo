using RafaiWFOrm.RafaiWFOrm.Design;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.DotNetCoreOrm.Transactions.Route
{

    public class RouteEntity : BaseDataObject
    {
        public RouteMaster routeMaster { get; set; }
        public List<RouteDetail> routeDetail { get; set; }
        public List<RouteCharges> routeCharges { get; set; }

    }

    // row_id	route_id	route_name	length_route	frombr2site	tobr2site	frombr2area	tobr2area	chkwtlose	wtlose_per	arrival_time	departure_time
    [ObjectInfo(@"db-object: tbl_route_master; row-id-seqname: seq_route_master;")]
    public class RouteMaster : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; } = -1;

        [DBColumn("route_id")]
        public string RouteId { get; set; }

        [DBColumn("route_name")]
        public string RouteName { get; set; }

        [DBColumn("length_route")]
        public double LengthRoute { get; set; }

        [DBColumn("frombr2site")]
        public ObjectReference FromBranch { get; set; }

        [DBColumn("tobr2site")]
        public ObjectReference ToBranch { get; set; }

        [DBColumn("frombr2area")]
        public ObjectReference? FromBranchArea { get; set; }

        [DBColumn("tobr2area")]
        public ObjectReference? ToBranchArea { get; set; }

        [DBColumn("chkwtlose")]
        public int? ChkWtLose { get; set; }

        [DBColumn("wtlose_per")]
        public double? WtLosePercent { get; set; }
        [DBColumn("arrival_time")]
        public string? ArrivalTime { get; set; }
        [DBColumn("departure_time")]
        public string? DepartureTime { get; set; }
        [DBColumn("distance")]
        public Double? TotalDistance { get; set; }
        [DBColumn("tatdays")]
        public Double? TatDays { get; set; }
        [DBColumn("late_penalty_amount")]
        public Double? LatePenaltyAmount { get; set; }
        [DBColumn("driver_penalty_per_km")]
        public Double? DriverPenaltyPerKm { get; set; }
    }
    [ObjectInfo(@"db-object: tbl_route_details; row-id-seqname: seq_route_details; update-ignore: ParentRowId,RowId")]
    //row_id	sequenceid	dist_km	visitingbr2site	visitingbr2area	routedetails2routehead
    public class RouteDetail : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("sequenceid")]
        public int? SequenceId { get; set; }
        [DBColumn("dist_km")]
        public Double? Distance { get; set; }
        [DBColumn("visitingbr2site")]
        public ObjectReference? VisitingBranchToSite { get; set; }
        [DBColumn("visitingbr2area")]
        public ObjectReference? VisitingBranchToArea { get; set; }
        [DBColumn("routedetails2routehead")]
        public int ParentRowId { get; set; } = -1;

    }

    [ObjectInfo(@"db-object: tbl_route_charges; row-id-seqname: seq_route_charges; update-ignore: ParentRowId,RowId")]
    public class RouteCharges : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("route_charg2route_head")]
        public int ParentRowId { get; set; } = -1;
        [DBColumn("route_charg2charg_head")]
        public ObjectReference? RouteChargToChargHead { get; set; }
        [DBColumn("amount_1")]
        public double? Amount1 { get; set; }
        [DBColumn("amount_2")]
        public double? Amount2 { get; set; }

    }

}
