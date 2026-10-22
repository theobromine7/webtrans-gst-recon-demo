using System;
using System.Collections.Generic;
using System.Data.Common;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.PartyMaster;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.PartMaster
{
    public class partEntity
    {
        public partMaster partMaster { get; set; }
  
    }
    [ObjectInfo(@"db-object: TBL_ITEM_MASTER; row-id-seqname: seq_item_master;")]
    public class partMaster : BaseDataObject
    {

        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("itemname")]
        public string? Item_name { get; set; }

        [DBColumn("shortname")]
        public string? shortname { get; set; }

        [DBColumn("remarks")]
        public string? remarks { get; set; }

        [DBColumn("item2hsn_head")]
        public ObjectReference? hsn { get; set; }

        [DBColumn("item2category")]
        public ObjectReference? ItemCategory { get; set; }

        [DBColumn("model_no")]
        public string? model_number { get; set; }


        [DBColumn("item_nature")]
        public ObjectReference? ItemNature { get; set; }

        [DBColumn("is_gst_exempted")]
        public bool is_gst_exempted { get; set; }

        [DBColumn("Make")]
        public string? Make { get; set; }
        [DBColumn("status2app_elm")]
        public ObjectReference? Status { get; set; }
    }
}
