using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.PodFwd;
using RafaiWFOrm.RafaiWFOrm.Design;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.ComponentMaster
{

    public class ComponentMasterEntity : BaseDataObject
    {
        public ComponentMasterDataModel? componentmaster { get; set; }       
    }

    [ObjectInfo(@"db-object: TBL_COMPONENT_MASTER; row-id-seqname: seq_COMPONENT_MASTER;")]
    public class ComponentMasterDataModel : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("name")]
        public string? ComponentName { get; set; }
        [DBColumn("description")]
        public string? Description { get; set; }
        [DBColumn("NavManuHead")]
        public ObjectReference? NavManuHead { get; set; }
        [DBColumn("IsActive")]
        public bool IsActive { get; set; }
        [DBColumn("position")]
        public int? Position { get; set; }
        public bool IsNavManuHead { get; set; }
    }
}
