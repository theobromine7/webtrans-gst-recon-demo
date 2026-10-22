using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.ServiceEntry
{
    
    public class ServiceEntryEntity
    {
        public ServiceEntryHead serviceEntryHead { get; set; }
        public List<ServiceEntryDetail>? serviceEntryDetails { get; set; }
       // public List<ServiceEntryHeadReminder>? serviceEntryHeadReminders { get; set; }
    }

    [ObjectInfo(@"db-object: tbl_serviceentry_head;  row-id-seqname: seq_serviceentry_head; update-ignore:DriverName;")]
    public class ServiceEntryHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("service_id")]
        public string? ServiceId { get; set; }

        [DBColumn("vehicle2vehicle")]
        public ObjectReference? VehicleNo { get; set; }

        [DBColumn("driver_to2driver_master")]
        public ObjectReference? DriverName { get; set; }
        [DBColumn("vender_to2vender_master")]
        public ObjectReference? VenderName { get; set; }
        [DBColumn("invoice_date")]
        public DateTime? InvoiceDate { get; set; }
        [DBColumn("invoice_no")]
        public string? InvoiceNumber { get; set; }

        [DBColumn("assigned_to2user")]
        public ObjectReference? AssignedTo { get; set; }
        
        [DBColumn("payment_mode2app_elm")]
        public ObjectReference? ModeOfPayment { get; set; }
        [DBColumn("paid_date")]
        public DateTime? PaidDate { get; set; }
        [DBColumn("job_no")]
        public string? jobNumber { get; set; }
        [DBColumn("transactionid")]
        public string? TransactionId { get; set; }
        
        [DBColumn("created_br2branch")]
        public ObjectReference? CreatedBranch { get; set; }

        [DBColumn("odometer")]
        public int Odometer { get; set; }

        //[DBColumn("priority")]
        //public ObjectReference? Priority { get; set; }

        [DBColumn("initial_notes")]
        public string? InitialNotes { get; set; }
        [DBColumn("workorderid2WorkOrder_Head")]
        public int WorkOrderRowId { get; set; }
        [DBColumn("workorder_id")]
        public string? WorkOrderId { get; set; }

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
        public List<ServiceEntryDetail>? ServiceEntryDetails { get; set; }
        //public List<ServiceEntryHeadReminder>? ServiceEntryHeadReminders { get; set; }
    }


    [ObjectInfo(@"db-object: tbl_serviceentry_details; row-id-seqname: serviceentry_details;")]
    public class ServiceEntryDetail : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("servicedetails2head")]
        public int ParentRowId { get; set; }

        [DBColumn("job_type")]
        public ObjectReference JobType { get; set; }

      //  [DBColumn("job_subtype")]
      //  public string? JobSubType { get; set; }
       // [DBColumn("job_repairersn_type")]
       // public ObjectReference? RepaireResonType { get; set; }

        [DBColumn("service_job_type")]
        public ObjectReference ServiceJobType { get; set; }

        [DBColumn("service_subjobs")]
        public string? ServiceSubJobs { get; set; }
        [DBColumn("service_repairersn_type")]
        public ObjectReference? ServiceRepaireResonType { get; set; }

        [DBColumn("remarks")]
        public string? Remarks { get; set; }
        
    }

    //[ObjectInfo(@"db-object: TBL_SERVICEENTRY_HEAD_REMINDER; row-id-seqname: seq_serviceentry_head_reminder;")]
    //public class ServiceEntryHeadReminder : BaseDataObject
    //{
    //    [DBColumn("row_id")]
    //    public int RowId { get; set; }

    //    [DBColumn("servicedetails2head")]
    //    public int ParentRowId { get; set; }

    //    [DBColumn("service_reminder2reminder")]
    //    public ObjectReference? ServiceReminder { get; set; }
     

    //    [DBColumn("created_date")]
    //    public DateTime CreatedDate { get; set; } = DateTime.Now;

    //}

}
