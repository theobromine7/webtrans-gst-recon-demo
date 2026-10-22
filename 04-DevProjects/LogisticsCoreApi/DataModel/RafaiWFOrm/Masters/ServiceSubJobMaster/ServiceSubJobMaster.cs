using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.JobSubTypeMaster;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.ServiceSubJobMaster
{
    public class ServiceSubJobEntity
    {
        public ServiceSubJob? serviceSubJobEntity { get; set; }

    }
    [ObjectInfo(@"db-object: TBL_SERVICE_SUBJOB; row-id-seqname: servicesubjob;")]
    public class ServiceSubJob : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("subjob_name")]
        public string SubJobName { get; set; }
        [DBColumn("job_type")]
        public ObjectReference JobType { get; set; }
        [DBColumn("is_active")]
        public bool IsActive { get; set; } = true;
        [DBColumn("created_date")]
        public DateTime CreatedDate { get; set; } = DateTime.Now;
    }

}
