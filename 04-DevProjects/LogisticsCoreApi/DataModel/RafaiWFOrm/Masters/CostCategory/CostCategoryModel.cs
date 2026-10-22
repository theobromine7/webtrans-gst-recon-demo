using System;
using System.Collections.Generic;
using System.Linq;
using System;
using System.Collections.Generic;
using System.Data.Common;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.CostCategory;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.CostCategory
{
    public class CostCategoryEntity
    {
        public CostCategorymodel CostCategorymodel { get; set; }
    }
    [ObjectInfo(@"db-object: TBL_COST_CATEGORY; row-id-seqname: seq_cost_category;")]
    public class CostCategorymodel : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }


        [DBColumn("category")]
        public string? Category { get; set; }
    

    }

}
