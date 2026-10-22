using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.JobCard
{

    public class JobCardEntity
    {
        public JobCardHead JobCardHead { get; set; }
        public List<JobCardDetail>? JobCardDetails { get; set; }
        public RequisitionHead? Requisition { get; set; }
        public List<RequisitionDetail>? RequisitionDetails { get; set; }
        // public List<JobCardHeadReminder>? JobCardHeadReminders { get; set; }

        public List<ServiceRepairOrder>? ServiceRepairOrders { get; set; }

        public List<RequisitionCommonResult>? RequisitionCommonResults { get; set; }

    }
    public class PartRequisionEntity
    {
        public RequisitionHead? Requisition { get; set; }
        public List<RequisitionDetail>? RequisitionDetails { get; set; }

    }

    [ObjectInfo(@"db-object: tbl_JobCard_head;  row-id-seqname: seq_JobCard_head; update-ignore:DriverName;")]

    public class JobCardHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("job_no")]
        public string? JobNumber { get; set; }

        [DBColumn("vehicle2vehicle")]
        public ObjectReference? VehicleNo { get; set; }

        //[DBColumn("vender_to2vender_master")]
        // public ObjectReference? VenderName { get; set; }

        [DBColumn("trailer_no")]
        public ObjectReference? TrailerNo { get; set; }

        [DBColumn("vehicle_model2app_elm")]
        public ObjectReference? VehicleModel { get; set; }

        [DBColumn("vehicle_type2app_elm")]
        public ObjectReference? VehicleType { get; set; }

        [DBColumn("driver_to2driver_master")]
        public ObjectReference? DriverName { get; set; }
        [DBColumn("jobcard_cust2bc_cust")]
        public ObjectReference? Customer { get; set; }

        [DBColumn("assigned_to2user")]
        public ObjectReference? AssignedTo { get; set; }
        [DBColumn("pausetime")]
        public DateTime PauseTime { get; set; }
        [DBColumn("resumetime")]
        public DateTime ResumeTime { get; set; }

        [DBColumn("clocktime")]
        public DateTime ClockTime { get; set; }
        [DBColumn("entry_datetime")]
        public DateTime? EntryDateTime { get; set; }

        [DBColumn("estimated_datetime")]
        public DateTime? EstimatedDateTime { get; set; }

        [DBColumn("out_datetime")]
        public DateTime? OutDateTime { get; set; }

        [DBColumn("start_datetime")]
        public DateTime? StartDateTime { get; set; }

        [DBColumn("ops_status2app_elm")]
        public ObjectReference? OperationalStatus { get; set; }

        [DBColumn("paid_date")]
        public DateTime? PaidDate { get; set; }

        [DBColumn("transactionid")]
        public string? TransactionId { get; set; }

        [DBColumn("created_br2branch")]
        public ObjectReference? CreatedBranch { get; set; }

        [DBColumn("odometer")]
        public int Odometer { get; set; }
        [DBColumn("next_service_due")]
        public int NextServiceDue { get; set; }
        [DBColumn("next_service_datetime")]
        public DateTime? NextServiceDateTime { get; set; }

        [DBColumn("workorderid2WorkOrder_Head")]
        public int WorkOrderRowId { get; set; }

        [DBColumn("initial_notes")]
        public string? InitialNotes { get; set; }

        [DBColumn("service_job_type")]
        public ObjectReference? ServiceJobTypes { get; set; }

        [DBColumn("labour_charges")]
        public Double LabourCharges { get; set; }

        [DBColumn("parts_charges")]
        public Double PartsCharges { get; set; }

        [DBColumn("sro_charges")]
        public Double SROCharges { get; set; }

        [DBColumn("total_charges")]
        public Double TotalCharges { get; set; }

        [DBColumn("currency")]
        public ObjectReference? Currency { get; set; }

        [DBColumn("is_waiting_for_part")]
        public bool? IsWaitingForPart { get; set; }

        [DBColumn("waiting_for_part_datetime")]
        public DateTime? WaitingForPartDateTime { get; set; }

        [DBColumn("is_approved")]
        public bool IsApproved { get; set; } = false;

        [DBColumn("approved_by2user")]
        public ObjectReference? ApprovedBy { get; set; }

        [DBColumn("approved_date")]
        public DateTime? ApprovedDate { get; set; }

        [DBColumn("created_for2account")]
        public ObjectReference? CreatedForAccount { get; set; }

        [DBColumn("created2bus_dept")]
        public ObjectReference? CreatedForBusDept { get; set; }
        [DBColumn("remarks")]
        public string? Remarks { get; set; }
        [DBColumn("parkslot_to2app_elm")]
        public ObjectReference? ParkSlotType { get; set; }
        [DBColumn("createdIp")]
        public string? CreatedIP { get; set; }

        [DBColumn("created_by2user")]
        public ObjectReference CreatedBy { get; set; }

        [DBColumn("created_date")]
        public DateTime? CreatedDate { get; set; }

        [DBColumn("updated_by2user")]
        public ObjectReference? UpdatedBy { get; set; }

        [DBColumn("updated_date")]
        public DateTime? UpdatedDate { get; set; }
        //[DBColumn("priority")]
        //public ObjectReference? Priority { get; set; }

        // Navigation properties
        public List<JobCardDetail>? JobCardDetails { get; set; }
        // public List<JobCardHeadReminder>? JobCardHeadReminders { get; set; }
    }

    [ObjectInfo(@"db-object: tbl_JobCard_details; row-id-seqname: JobCard_details;")]
    public class JobCardDetail : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("jobcard2head")]
        public int ParentRowId { get; set; }

        [DBColumn("service_job_type")]
        public ObjectReference ServiceJobType { get; set; }

        [DBColumn("service_subjobs")]
        public string? ServiceSubJobs { get; set; }

        [DBColumn("remarks")]
        public string? Remarks { get; set; }

        [DBColumn("Hours")]
        public Double Hours { get; set; }

        [DBColumn("LabourCharge")]
        public Double LabourCharge { get; set; }

        [DBColumn("mechanic")]
        public string? Mechanic { get; set; }

        [DBColumn("IsBillable")]
        public bool IsBillable { get; set; }

        // Navigation property
        public JobCardHead? JobCardHead { get; set; }
    }

    [ObjectInfo(@"db-object: tbl_requisition_head; row-id-seqname: seq_tbl_requisition_head; update-ignore: CreatedDate,CreatedByUser,CreatedByBranch;")]
    public class RequisitionHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }


        [DBColumn("jobcard2head")]
        public int ParentRowId { get; set; }

        //  [DBColumn("req2jobcardinv")]
        //public int ParentRowId { get; set; }

        public ObjectReference? JobCardNo { get; set; }
        [DBColumn("req_no")]
        public string? RequisitionNo { get; set; }
        [DBColumn("requisition_date")]
        public DateTime? RequisitionDate { get; set; }

        [DBColumn("req2created_branch")]
        public ObjectReference? CreatedBranch { get; set; }


        [DBColumn("req_status2app_list_elm")]
        public ObjectReference? ReqStatusId { get; set; }

        [DBColumn("req_statusid")]
        public ObjectReference? RequisionStatus { get; set; }

        [DBColumn("vehicle2vehicle")]
        public ObjectReference? VehicleNo { get; set; }
        //[DBColumn("po_number")]
        //public ObjectReference? PoNumber { get; set; }
        //[DBColumn("po_status2app_list_elm")]
        //public ObjectReference? POStatusId { get; set; }

        [DBColumn("create_date")]
        public DateTime? CreatedDate { get; set; }

        [DBColumn("update_date")]
        public DateTime? UpdatedDate { get; set; }
        [DBColumn("createdby_user")]
        public ObjectReference? CreatedByUser { get; set; }

        [DBColumn("updatedby_user")]
        public ObjectReference? UpdatedByUser { get; set; }
        [DBColumn("approved_date")]
        public DateTime? ApprovedDate { get; set; }
        [DBColumn("approvedby_user")]
        public ObjectReference? ApprovedByUser { get; set; }

        //[DBColumn("createdIP")]
        //public string? CreatedIP { get; set; }

        //[DBColumn("updatedIP")]
        //public string? UpdatedIP { get; set; }



        //[DBColumn("updatedby_branch")]
        //public ObjectReference? UpdatedByBranch { get; set; }


        //[DBColumn("remarks")]
        //public string? Remarks { get; set; }

        [DBColumn("requisition2jobcard")]
        public ObjectReference? JobCard { get; set; }
        public List<RequisitionDetail>? RequisitionDetails { get; set; }

    }

    [ObjectInfo(@"db-object: tbl_requisition_details; row-id-seqname: seq_tbl_requisition_details;")]
    public class RequisitionDetail : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("req_det2jobcard_head")]
        public int JobCardRowId { get; set; } = -1;

        [DBColumn("req_det2req_head")]
        public int ParentRowId { get; set; } = -1;
        [DBColumn("IsBillable")]
        public bool IsBillable { get; set; }

        [DBColumn("item_desc")]
        public string? ItemDescription { get; set; }
        [DBColumn("req_det2partno")]
        public ObjectReference? PartNo { get; set; }

        [DBColumn("remarks")]
        public string? Remarks { get; set; }

        [DBColumn("quantity")]
        public double? Quantity { get; set; }
        [DBColumn("issue_quantity")]
        public double? IssueQuantity { get; set; }
        public double? AvailableQty { get; set; }

        [DBColumn("rate")]
        public double? Rate { get; set; }

        [DBColumn("amount")]
        public double? Amount { get; set; }

        [DBColumn("reqdet_status2app_list_elm")]
        public ObjectReference? ReqDetailStatus { get; set; }
        [DBColumn("reqdetstock_status2app_list_elm")]
        public ObjectReference? ReqDetailStockStatus { get; set; }
        public ObjectReference? ItemNature { get; set; }
        public ObjectReference? UnitId { get; set; }
        public string ImagePath { get; set; }
        [DBColumn("po_number")]
        public ObjectReference? PoNumber { get; set; }
        [DBColumn("specifications")]
        public string? Specifications { get; set; }
        [DBColumn("po_status2app_list_elm")]
        public ObjectReference? POStatusId { get; set; }
        public ObjectReference? SupplierId { get; set; }
        [DBColumn("attachment_id")]
        public string? Attachmentid { get; set; }
        [DBColumn("inventory_item_row_ids")]
        public string? AssignedItems { get; set; }


        public string? ReqNo { get; set; }

        public ObjectReference? ReqStatusId { get; set; }




    }
    //[ObjectInfo(@"db-object: TBL_JobCard_HEAD_REMINDER; row-id-seqname: seq_JobCard_head_reminder;")]
    //public class JobCardHeadReminder : BaseDataObject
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




    [ObjectInfo(@"db-object: TBL_REPAIR_ISSUE_DETAIL;")]
    public class ServiceRepairOrder : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("repair_issue_no")]
        public string? RepairIssueNo { get; set; }

        [DBColumn("repair_issue_dt")]
        public DateTime? RepairIssueDate { get; set; }

        public ObjectReference? Status { get; set; }

        [DBColumn("RepairDetailRowId")]
        public int RepairDetailRowId { get; set; }

        public ObjectReference? PartNo { get; set; }

        [DBColumn("ItemDescription")]
        public string? ItemDescription { get; set; }

        [DBColumn("quantity")]
        public double? Quantity { get; set; }


        [DBColumn("rate")]
        public double? UnitPrice { get; set; }

        [DBColumn("taxable_amount")]
        public double? TaxableAmount { get; set; }

        [DBColumn("discount")]
        public double? Discount { get; set; }

        [DBColumn("amount")]
        public double? Amount { get; set; }

        [DBColumn("grand_amount")]
        public double? TotalAmount { get; set; }

    }



    [ObjectInfo(@"db-object: TBL_REQUISITION_HEAD;")]
    public class RequisitionCommonResult : BaseDataObject
    {
        // ============================================
        // REQUISITION HEAD
        // ============================================


        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("RequisitionHeadRowId")]
        public int RequisitionHeadRowId { get; set; }

        [DBColumn("JobCard2Head")]
        public int? JobCard2Head { get; set; }

        [DBColumn("ReqNo")]
        public string? ReqNo { get; set; }

        [DBColumn("RequisitionDate")]
        public DateTime? RequisitionDate { get; set; }


        // Created Branch
        public ObjectReference? CreatedBranch { get; set; }


        // Requisition Status
        public ObjectReference? ReqStatusId { get; set; }


        [DBColumn("CreatedIP")]
        public string? CreatedIP { get; set; }

        [DBColumn("UpdatedIP")]
        public string? UpdatedIP { get; set; }


        // Created By
        public ObjectReference? CreatedByUser { get; set; }


        [DBColumn("CreateDate")]
        public DateTime? CreateDate { get; set; }


        // Updated By
        public ObjectReference? UpdatedByUser { get; set; }


        [DBColumn("UpdateDate")]
        public DateTime? UpdateDate { get; set; }


        [DBColumn("Remarks")]
        public string? Remarks { get; set; }


        // Updated Branch
        public ObjectReference? UpdatedByBranch { get; set; }


        // Vehicle
        public ObjectReference? VehicleNo { get; set; }


        // Purchase Order
        public ObjectReference? PoNumber { get; set; }


        // PO Status
        public ObjectReference? POStatusId { get; set; }


        // ============================================
        // REQUISITION DETAIL
        // ============================================

        [DBColumn("RequisitionDetailRowId")]
        public int RequisitionDetailRowId { get; set; }


        [DBColumn("ReqDet2JobCardHead")]
        public int? ReqDet2JobCardHead { get; set; }


        [DBColumn("ReqDet2ReqHead")]
        public int? ReqDet2ReqHead { get; set; }


        [DBColumn("IsBillable")]
        public bool? IsBillable { get; set; }


        //[DBColumn("item_desc")]
        //public string? ItemDesc { get; set; }

        [DBColumn("ItemDescription")]
        public string? ItemDescription { get; set; }


        // Part Number
        public ObjectReference? PartNo { get; set; }


        [DBColumn("DetailRemarks")]
        public string? DetailRemarks { get; set; }




        [DBColumn("Quantity")]
        public double? Quantity { get; set; }


        [DBColumn("IssueQuantity")]
        public double? IssueQuantity { get; set; }


        [DBColumn("Rate")]
        public double? Rate { get; set; }


        [DBColumn("DetailAmount")]
        public double? DetailAmount { get; set; }


        // Detail Status
        public ObjectReference? ReqDetailStatus { get; set; }


        // Detail Stock Status
        public ObjectReference? ReqDetailStockStatus { get; set; }


        // Unit
        public ObjectReference? UnitId { get; set; }


        // Item Nature
        public ObjectReference? ItemNature { get; set; }




        // Attachment
        [DBColumn("AttachmentId")]
        public string? AttachmentId { get; set; }

        public string ImagePath { get; set; }

    }
}
