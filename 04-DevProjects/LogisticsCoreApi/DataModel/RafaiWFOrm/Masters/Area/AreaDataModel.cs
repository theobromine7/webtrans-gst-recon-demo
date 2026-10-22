
using RafaiWFOrm.RafaiWFOrm.Design;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.Area
{
    public class AreaDataEntity : BaseDataObject
    {
        public AreaDataMaster AreaDataMaster { get; set; }
    }
    [ObjectInfo("db-object: TBL_area; row-id-seqname: seq_TBL_area; update-ignore:CreateDate,CreatedBy,CreatedIP;insert-ignore:UpdateDate,UpdatedBy,UpdatedIP;")]
    public class AreaDataMaster : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; } = -1;
        [DBColumn("name")]
        public string? name { get; set; }
        [DBColumn("pincode")]
        public string? pincode { get; set; }
        [DBColumn("area_belongs2district")]
        public ObjectReference? District { get; set; }
        [DBColumn("area_belongs2city")]
        public ObjectReference? City { get; set; }

    }
    }
