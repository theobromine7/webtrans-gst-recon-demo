
using RafaiWFOrm.RafaiWFOrm.Design;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Submission
{

    public class SubmissionImages
    {
        public List<UploadImage>? UploadImage { get; set; }
    }

    public class UploadImage
    {
        public string? title { get; set; }
        public string? ImageData { get; set; }
        public string? ImgType { get; set; }
        public string? FolderID { get; set; }
        public string? RootFolderName { get; set; }
    }


    public class SubmissionEntity
    {
        public BillSubmissionHead? billsubmissionHead { get; set; }
        public List<BillSubmRemark>? billsubmissionRemark { get; set; }

    }
 

    
    [ObjectInfo(@"db-object: TBL_BILL_SUBMISSION; row-id-seqname: seq_BILL_SUBMISSION; update-ignore: submissionid,date;")]
    public class BillSubmissionHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("submissionid")]
        public string? SubmissionID { get; set; }
        
        [DBColumn("date")]
        public DateTime? SubmissionDate { get; set; }
       
        [DBColumn("remarks")]
        public string? Remark { get; set; }

        [DBColumn("bill_sub2branch")]
        public ObjectReference? CreatedByBranch { get; set; }
     
        [DBColumn("bill_sub2bus_cust")]
        public ObjectReference? Party { get; set; }
     
        [DBColumn("bill_sub_sender2contact")]
        public ObjectReference? Sender { get; set; }
 
        [DBColumn("bill_sub_senttru2app_elm")]
        public ObjectReference? SentVia { get; set; }

        [DBColumn("upload_dir")]
        public string? Attachment { get; set; }

        [DBColumn("isFinal")]
        public int? isFinal { get; set; } = 0;

        [DBColumn("bill_sub_status2app_elm")]
        public ObjectReference? Status {  get; set; }

        [DBColumn("Bill_sub_ack_Date")]
        public DateTime? AcknowledgementDate { get; set; }
        [DBColumn("AwbNo")]
        public string? AwbNo { get; set; }

        [DBColumn("IsAcknowledgement")]
        public int? IsAcknowledgement { get; set; } = 0;
        [DBColumn("receiverno")]
        public string? ReceiverNo { get; set; }
        [DBColumn("receivername")]
        public string? ReceiverName { get; set; }


    } 

    
    [ObjectInfo(@"db-object: TBL_BILL_SUBM_REMARKS; row-id-seqname: seq_BILL_SUBM_REMARKS; update-ignore: bill_sum_rem2bill_submission,bill_sum_rem2challen;")]
    public class BillSubmRemark : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        
        [DBColumn("remark")]
        public string? Remark { get; set; }
        
        [DBColumn("bill_sum_rem2bill_submission")]
        public int ParentRowId { get; set; } = -1;

        [DBColumn("bill_sum_rem2challen")]
        public ObjectReference? InvoiceNo { get; set; } = new ObjectReference();
        public string? InvoiceDate  { get; set; }
        public Double InvoiceAmount { get; set; }

     
    }

    public class SUBMISSIONLRSTATUS : BaseDataObject
    {
        public int? ChallenRowId { get; set; }
        public int? StatusRowId { get; set; }
        public string? DbAction { get; set; }
    }


}
