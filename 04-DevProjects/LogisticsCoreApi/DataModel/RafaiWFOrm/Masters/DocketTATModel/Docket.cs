using RafaiWFOrm.RafaiWFOrm.Design;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.DocketTATModel
{
    [ObjectInfo(@"db-object: tbl_docket_tat; row-id-seqname: seq_docket_tat;")]
    public class Docket : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("from_branch2branch")]
        public ObjectReference FromBranch { get; set; }
        [DBColumn("to_branch2branch")]
        public ObjectReference ToBranch { get; set; }
        [DBColumn("from_city2city")]
        public ObjectReference FromCity { get; set; }
        [DBColumn("to_city2city")]
        public ObjectReference ToCity { get; set; }
        [DBColumn("from_km")]
        public double FromKM { get; set; }
        [DBColumn("to_km")]
        public double ToKM { get; set; }
        [DBColumn("customer2bus_cust")]
        public ObjectReference Customer { get; set; }
        [DBColumn("tatdays_internal")]
        public int TatDaysInternal { get; set; }
        [DBColumn("tatdays_customer")]
        public int TatDaysCustomer { get; set; }
        [DBColumn("cutoff_time")]
        public string CutOffTime { get; set; }
        [DBColumn("dktFlag")]
        public int DktFlag { get; set; }
        [DBColumn("createdDate")]
        public DateTime? CreatedDate { get; set; }
        
    }
}


