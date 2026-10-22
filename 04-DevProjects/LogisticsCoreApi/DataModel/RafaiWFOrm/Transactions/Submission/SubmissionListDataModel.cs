using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Submission
{
    internal class SubmissionList
    {
        public int RowId { get; set; } 
        public string? SubmissionID { get; set; } 
        public string? SubmissionDate { get; set; }  
        public string? Party { get; set; } 
        public string? Sender {  get; set; } 
        public string? ReceiverName { get; set; } 
        public string? ReceiverNo { get; set; } 
        public string? Remark { get; set; } 
        public string? AcknowledgementDate { get; set; }
        public string? Status { get; set; } 

       
    }
}
