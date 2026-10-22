using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.LocalRoute
{

    public class LocalRouteEntity : BaseDataObject
    {
        public LocalRouteHead? localRoute { get; set; }
    }

    [ObjectInfo(@"db-object: TBL_LOCAL_ROUTE; row-id-seqname: seq_LOCAL_ROUTE; update-ignore: RowId")]
    public class LocalRouteHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("local_route_name")]
        public string? RouteName { get; set; }
        [DBColumn("branch2branch")]
        public ObjectReference? Branch { get; set; }
    }
}
