using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.PartMaster;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.CostCenter
{

    public class CostCenterEntity
    {
        public CostCentermaster CostCentermaster { get; set; }

    }
    [ObjectInfo(@"db-object: TBL_COST_CENTERS; row-id-seqname: seq_cost_center;")]
    public class CostCentermaster : BaseDataObject
    {

        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("name")]
        public string?  Name { get; set; }

        [DBColumn("center2cost_category")]
        public ObjectReference? CostCategory { get; set; }



    }
}
