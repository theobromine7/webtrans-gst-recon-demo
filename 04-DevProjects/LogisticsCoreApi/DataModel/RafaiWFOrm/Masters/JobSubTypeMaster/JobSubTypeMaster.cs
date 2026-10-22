using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.JobSubTypeMaster;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.JobSubTypeMaster
{
    public class JobSubtypeEntity
    {
        public JobSubtype? jobSubtypeEntity { get; set; }

    }
    [ObjectInfo(@"db-object: TBL_JOB_SUBTYPE; row-id-seqname: JobSubType;")]
    public class JobSubtype : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("job_type")]
        public ObjectReference JobType { get; set; }
        [DBColumn("subtype_name")]
        public string SubtypeName { get; set; }
        [DBColumn("is_active")]
        public bool IsActive { get; set; } = true;
        [DBColumn("created_date")]
        public DateTime CreatedDate { get; set; } = DateTime.Now;
    }
}
