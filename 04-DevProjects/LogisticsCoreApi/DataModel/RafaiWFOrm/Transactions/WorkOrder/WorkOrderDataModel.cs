using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.WorkOrder
{
    public class WorkOrderEntity
    {
        public WorkOrderHead WorkOrderHead { get; set; }
       public List<WorkOrderDetail>? WorkOrderDetails { get; set; }
       // public List<WorkOrderHeadReminder>? WorkOrderHeadReminders { get; set; }
    }
    [ObjectInfo(@"db-object: tbl_workorder_head;  row-id-seqname: seq_workorder_head; update-ignore:DriverName;")]
    public class WorkOrderHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("workorder_id")]
        public string? WorkOrderId { get; set; }

        [DBColumn("vehicle2vehicle")]
        public ObjectReference? VehicleNo { get; set; }

        [DBColumn("service_reminder")]
       // public List<ObjectReference>?  ServiceReminder { get; set; }
        public ObjectReference? ServiceReminder { get; set; }

        [DBColumn("driver_to2driver_master")]
        public ObjectReference? DriverName { get; set; }

        [DBColumn("assigned_to2user")]
        public ObjectReference? AssignedTo { get; set; }

        [DBColumn("start_date")]
        public DateTime? StartDate { get; set; }

        [DBColumn("due_date")]
        public DateTime? DueDate { get; set; }

        [DBColumn("work_location")]
        public ObjectReference? WorkLocation { get; set; }
        [DBColumn("created_br2branch")]
        public ObjectReference? CreatedBranch { get; set; }

        [DBColumn("odometer")]
        public int Odometer { get; set; }

        [DBColumn("priority")]
        public ObjectReference? Priority { get; set; }

        [DBColumn("initial_notes")]
        public string? InitialNotes { get; set; }
        [DBColumn("createdIp")]
        public string? CreatedIP { get; set; }

        [DBColumn("created_by2user")]
        public ObjectReference CreatedBy { get; set; }
        [DBColumn("created_for2account")]
        public ObjectReference? CreatedForAccount { get; set; }
        [DBColumn("created2bus_dept")]
        public ObjectReference? CreatedForBusDept { get; set; }
        [DBColumn("created_date")]
        public DateTime? CreatedDate { get; set; }

        [DBColumn("updated_by2user")]
        public ObjectReference? UpdatedBy { get; set; }

        [DBColumn("updated_date")]
        public DateTime? UpdatedDate { get; set; }
        // Navigation properties
        public List<WorkOrderDetail>? WorkOrderDetails { get; set; }
       // public List<WorkOrderHeadReminder>? WorkOrderHeadReminders { get; set; }
    }
    
    //[ObjectInfo(@"db-object: TBL_WORKORDER_HEAD_REMINDER; row-id-seqname: workorder_head_reminder;")]
    //public class WorkOrderHeadReminder : BaseDataObject
    //{
    //    [DBColumn("row_id")]
    //    public int RowId { get; set; }

    //    [DBColumn("workorder_head2head")]
    //    public int ParentRowId { get; set; }

    //    [DBColumn("service_reminder2reminder")]
    //    public ObjectReference? ServiceReminder { get; set; }

    //    [DBColumn("created_date")]
    //    public DateTime CreatedDate { get; set; } = DateTime.Now;

    //    // Navigation property
    //   // public WorkOrderHead? WorkOrderHeadRef { get; set; }
    //}

    [ObjectInfo(@"db-object: tbl_workorder_details; row-id-seqname: workorder_details;")]
    public class WorkOrderDetail : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("workorder2head")]
        public int ParentRowId { get; set; }

        [DBColumn("job_type")]
        public ObjectReference JobType { get; set; }

        [DBColumn("job_subtype")]
        public string? JobSubType { get; set; }
        [DBColumn("service_job_type")]
        public ObjectReference ServiceJobType { get; set; }

        [DBColumn("service_subjobs")]
        public string? ServiceSubJobs { get; set; }

        [DBColumn("remarks")]
        public string? Remarks { get; set; }
        [DBColumn("servicedetails2head")]
        public int servicedetailsRowId { get; set; }
        // Navigation properties
        // public List<JobSubType>? DetailSubJobs { get; set; }
    }

    
    //public class JobSubType : BaseDataObject
    //{
    //    [DBColumn("row_id")]
    //    public int RowId { get; set; }

    //    [DBColumn("workorder_detail2detail")]
    //    public int WorkOrderDetailId { get; set; }

    //    [DBColumn("service_subjob2subjob")]
    //    public int ServiceSubJob { get; set; }
    //    [DBColumn("job_subtpe2subtype")]
    //    public int Job_SubType { get; set; }

    //    [DBColumn("created_date")]
    //    public DateTime CreatedDate { get; set; } = DateTime.Now;

    //    // Navigation property
    //    //public WorkOrderDetail? WorkOrderDetailRef { get; set; }
    //}

   
  

}
