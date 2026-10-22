using System;
using System.Collections.Generic;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.BillSubmission
{
    public class BillSubmissionEntity : BaseDataObject
    {
        public BillSubmissionHead? BillSubmissionHead { get; set; }
        public List<BillSubmissionDetail>? BillSubmissionDetails { get; set; }
    }

    [ObjectInfo(@"db-object: TBL_BILL_SUBMISSION_HEAD; row-id-seqname: seq_BILL_SUBMISSION_HEAD;")]
    public class BillSubmissionHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("bill_submission_no")]
        public string? BillSubmissionNo { get; set; }

        [DBColumn("bill_submission_date")]
        public DateTime? BillSubmissionDate { get; set; }

        [DBColumn("party")]
        public ObjectReference? Party { get; set; } // Consigner reference

        [DBColumn("bill_submitted_sender")]
        public ObjectReference? SubmittedSender { get; set; }

        [DBColumn("bill_submitted_receiver")]
        public ObjectReference? SubmittedReceiver { get; set; }

        [DBColumn("remarks")]
        public string? Remarks { get; set; }

        [DBColumn("created_on")]
        public DateTime? CreatedOn { get; set; }

        [DBColumn("is_submitted")]
        public bool? IsSubmitted { get; set; }

        [DBColumn("bill_status2appelm_list")]
        public ObjectReference? Status { get; set; }
    }

    [ObjectInfo(@"db-object: TBL_BILL_SUBMISSION_DETAIL; row-id-seqname: seq_BILL_SUBMISSION_DETAIL;")]
    public class BillSubmissionDetail : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("submissiondet2_submissionhd")]
        public int? ParentRowId { get; set; } // FK to head

        [DBColumn("bill2challan_head_sales")]
        public ObjectReference? BillToChallenHeadSales { get; set; } // Reference to LR

        [DBColumn("received_date")]
        public DateTime? ReceivedDate { get; set; }

        [DBColumn("remarks")]
        public string? Remarks { get; set; }
    }
}
