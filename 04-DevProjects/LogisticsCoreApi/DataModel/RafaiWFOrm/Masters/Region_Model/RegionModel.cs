using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.CityZone;
using Microsoft.Identity.Client;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.Region_Model
{
    public class RegionModelEntity
    {
        public RegionHead? RegionHead { get; set; }

        public List<RegionDetail>? RegionDetail { get; set; }
    }
    [ObjectInfo(@"db-object: tbl_region_head; row-id-seqname: seq_tbl_region_head; update-ignore:CreatedByUser,CreatedDate; insert-ignore:UpdatedDate,UpdatedByUser;")]
    public class RegionHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("Title")]
        public string Title { get; set; }

        [DBColumn("customer2bus_cust")]
        public ObjectReference? Customer { get; set; }
        [DBColumn("create_date")]
        public DateTime? CreatedDate { get; set; }
        [DBColumn("modify_date")]
        public DateTime? UpdatedDate { get; set; }
        [DBColumn("create_user")]
        public ObjectReference? CreatedByUser { get; set; }
        [DBColumn("modify_user")]
        public ObjectReference? UpdatedByUser { get; set; }

    }
    [ObjectInfo(@"db-object: tbl_region_details; row-id-seqname: seq_tbl_region_details;")]
    public class RegionDetail : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("state2State")]
        public ObjectReference? State { get; set; }

        [DBColumn("region_id2region_head")]
        public int ParentRowId { get; set; }
    }
}
