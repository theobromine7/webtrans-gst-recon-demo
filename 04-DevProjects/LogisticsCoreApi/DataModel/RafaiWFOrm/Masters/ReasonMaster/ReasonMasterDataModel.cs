using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.ReasonMaster
{

    public class ReasonEntity
    {
        public ReasonHead reasonHead { get; set; }
        public List<ReasonDetails> reasonDetails { get; set; }
    }
    [ObjectInfo(@"db-object: tbl_reason_head; row-id-seqname: seq_reason_head;")]
    public class ReasonHead : BaseDataObject
    {

        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("title")]
        public string? Title { get; set; }
        [DBColumn("description")]
        public string? Description { get; set; }
        [DBColumn("status")]
        public bool Status { get; set; }           			

    }
    [ObjectInfo(@"db-object: tbl_reason_detail; row-id-seqname: seq_reason_detail;")]
    public class ReasonDetails : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("reason")]
        public string? Reason { get; set; }
        [DBColumn("reason2reason_head")]
        public int ParentRowId { get; set; }
        [DBColumn("status")]
        public bool Status { get; set; }              

    }
}
