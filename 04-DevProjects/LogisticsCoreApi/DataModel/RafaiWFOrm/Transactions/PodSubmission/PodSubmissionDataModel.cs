using System;
using System.Collections.Generic;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.PodSubmission
{
    public class PodSubmissionEntity : BaseDataObject
    {
        public PodSubmissionHead? PodSubmissionHead { get; set; }
        public List<PodSubmissionDetail>? PodSubmissionDetails { get; set; }
    }

    [ObjectInfo(@"db-object: TBL_POD_SUBMISSION_HEAD; row-id-seqname: seq_POD_SUBMISSION_HEAD;")]
    public class PodSubmissionHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("pod_submission_no")]
        public string? PodSubmissionNo { get; set; }

        [DBColumn("pod_submission_date")]
        public DateTime? PodSubmissionDate { get; set; }

        [DBColumn("party")]
        public ObjectReference? Party { get; set; } // Consigner reference

        [DBColumn("pod_submitted_sender")]
        public ObjectReference? SubmittedSender { get; set; }

        [DBColumn("pod_submitted_receiver")]
        public ObjectReference? SubmittedReceiver { get; set; }

        [DBColumn("remarks")]
        public string? Remarks { get; set; }

        [DBColumn("created_on")]
        public DateTime? CreatedOn { get; set; }

        [DBColumn("is_submitted")]
        public Boolean IsSubmitted { get; set; }

        [DBColumn("pod_status2appelm_list")]
        public ObjectReference? Status { get; set; }
    }

    [ObjectInfo(@"db-object: TBL_POD_SUBMISSION_DETAIL; row-id-seqname: seq_POD_SUBMISSION_DETAIL;")]
    public class PodSubmissionDetail : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("submissiondet2_submissionhd")]
        public int? ParentRowId { get; set; } // FK to head

        [DBColumn("pod2lr_head")]
        public ObjectReference? PodToLrHead { get; set; } // Reference to LR
       
        [DBColumn("received_date")]
        public DateTime? ReceivedDate { get; set; }

        [DBColumn("remarks")]
        public string? Remarks { get; set; }
    }
}
