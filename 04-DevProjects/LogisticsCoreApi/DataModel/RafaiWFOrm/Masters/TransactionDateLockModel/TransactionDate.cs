using RafaiWFOrm.RafaiWFOrm.Design;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.TransactionDateLockModel
{
    [ObjectInfo(@"db-object: tbl_transaction_date_lock; row-id-seqname: seq_transaction_date_lock;")]
    public class TransactionDate : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId {  get; set; }
        [DBColumn("role2access_class")]
        public ObjectReference Role { get; set; }
        [DBColumn("branch2branch")]
        public ObjectReference Branch { get; set; }
        [DBColumn("lock_date")]
        public string LockDate { get; set; }
        [DBColumn("document_type2document_types")]
        public ObjectReference DocumentType { get; set; }

    }
}




