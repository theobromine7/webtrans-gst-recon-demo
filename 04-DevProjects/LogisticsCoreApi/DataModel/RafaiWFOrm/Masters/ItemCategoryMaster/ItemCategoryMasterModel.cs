using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.Item_Category_Master
{
    public class categoryEntity
    {
        public categoryMaster categoryMaster { get; set; }

    }
    [ObjectInfo(@"db-object: TBL_CATEGORY_MASTER; row-id-seqname: seq_category_master; update-ignore:CreateDate,CreatedBy,CreatedIP;insert-ignore:updatedDate,updatedBy,updatedIP;")]
    public class categoryMaster : BaseDataObject
    {

        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("category_name")]
        public string? category_name { get; set; }

        [DBColumn("category2ledger")]
        public ObjectReference? ledger { get; set; }

        [DBColumn("description")]
        public string? description { get; set; }

        [DBColumn("createdate")]
        public DateTime? CreateDate { get; set; }

        [DBColumn("updatedate")]
        public DateTime? UpdateDate { get; set; }


        [DBColumn("createdBy")]
        public ObjectReference? CreatedBy { get; set; }

        [DBColumn("updatedBy")]
        public ObjectReference? UpdatedBy { get; set; }

        //[DBColumn("category2busproc_app_list_elm")]
        //public ObjectReference? category_busproc{ get; set; }



    }
}
