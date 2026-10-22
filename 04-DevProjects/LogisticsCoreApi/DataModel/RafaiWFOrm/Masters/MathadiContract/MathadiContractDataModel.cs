using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.ReportManager;
using RafaiWFOrm.RafaiWFOrm.Design;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.MathadiContract
{

    public class MathadiContractEntity : BaseDataObject
    {
        public MathadiContractHead mathadiContractHead { get; set; }
        public List<MathadiContractDetails> mathadiContractDetails { get; set; }
 
    }

    [ObjectInfo(@"db-object: TBL_MATHADICNTRHEAD; row-id-seqname: seq_MATHADICNTRHEAD;")]
    public class MathadiContractHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("create_date")]
        public DateTime CreatedDate { get; set; }
        [DBColumn("mathadidelbranch2branch")]
        public ObjectReference Branch { get; set; }
         
    }

    [ObjectInfo(@"db-object: TBL_MATHADICNTRDETAIL; row-id-seqname: seq_MATHADICNTRDETAIL;")]
    public class MathadiContractDetails : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("mathadicntrdtl2mathadihead")]
        public int ParentRowId { get; set; }
        [DBColumn("mathadichrghead2chrg_head")]
        public ObjectReference ChargeHead { get; set; }
        [DBColumn("mathadiunit2app_elm")]
        public ObjectReference Unit { get; set; }
        [DBColumn("amount")]
        public Double? Amount { get; set; }     

    }
}
