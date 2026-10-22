
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RafaiWFOrm.RafaiWFOrm.Design;


namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.TranshipmentRoute
{
    public class TranshipmentRouteEntity : BaseDataObject
    {
        public TranshipmentRouteHead head { get; set; }
        public List<TranshipmentRouteDetails> details { get; set; }
    
    }

    [ObjectInfo(@"db-object: tbl_route_file_gdm_master; row-id-seqname: seq_route_file_gdm_master;")]
    public class TranshipmentRouteHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("gdm_from_branch_id")]
        public ObjectReference? GdmFromBranch { get; set; }
        [DBColumn("gdm_to_branch_id")]
        public ObjectReference? GdmToBranch { get; set; }

    }

    [ObjectInfo(@"db-object: tbl_route_file_detail; row-id-seqname: seq_route_file_detail;")]
    public class TranshipmentRouteDetails : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("route_file_gdm_master_id")]
        public int ParentRowId { get; set; }
        [DBColumn("to_allowed_station_branch_id")]
        public ObjectReference? ToAllowedStationBranchId { get; set; }
        [DBColumn("create_date")]
        public DateTime? CreatedDate { get; set; }
        [DBColumn("created_by")]
        public ObjectReference? CreatedBy { get; set; }                     
    }
}
