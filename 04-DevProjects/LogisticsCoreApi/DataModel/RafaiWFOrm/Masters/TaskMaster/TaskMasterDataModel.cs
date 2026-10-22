using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.VendorMaster;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.TaskMaster
{
       public class TaskMasterEntity
    {
        public TaskMasterDataModel taskMasterDataModel { get; set; }
        public List<SubTask> subTask { get; set; }

    }

    [ObjectInfo(@"db-object: TBL_TASK_MASTER; row-id-seqname: seq_TASK_MASTER;update-ignore: CreateDate,CreateUser,CreatedByBranch;")]
    public class TaskMasterDataModel : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; } = -1;

        [DBColumn("title")]
        public string? Title { get; set; }
        [DBColumn("description")]
        public string? Description { get; set; }

        [DBColumn("hours")]
        public double? Hours { get; set; }

        [DBColumn("cost")]
        public double? Cost { get; set; }

        [DBColumn("create_date")]
        public DateTime? CreateDate { get; set; }

        [DBColumn("modify_date")]
        public DateTime? ModifyDate { get; set; }

        [DBColumn("create_user")]
        public ObjectReference? CreateUser { get; set; }

        [DBColumn("modify_user")]
        public ObjectReference? ModifyUser { get; set; }

        [DBColumn("createdIP")]
        public string? CreatedIP { get; set; }

        [DBColumn("updatedIP")]
        public string? UpdatedIP { get; set; }

        [DBColumn("createdby_branch")]
        public ObjectReference? CreatedByBranch { get; set; }

        [DBColumn("updatedby_branch")]
        public ObjectReference? UpdatedByBranch { get; set; }

    }

    [ObjectInfo(@"db-object: TBL_SUB_TASK; row-id-seqname: seq_SUB_TASK; ")]
    public class SubTask : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; } = -1;

        [DBColumn("sub2taskMaster")]
        public int? ParentRowId { get; set; } = -1;

        [DBColumn("title")]
        public string? Title { get; set; }
        [DBColumn("description")]
        public string? Description { get; set; }

        [DBColumn("hours")]
        public double? Hours { get; set; }

        [DBColumn("cost")]
        public double? Cost { get; set; }



    }

}
