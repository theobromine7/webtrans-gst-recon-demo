using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.PartyDivisor;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.HsnMaster
{
    public class HsnMasterEntity
    {
        public HsnMasterDataModel hsnmaster { get; set; }
    }

    [ObjectInfo(@"db-object: TBL_HSN_HEAD; row-id-seqname: seq_HSN_HEAD;")]
    public class HsnMasterDataModel : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("hsn_no")]
        public string? HsnNo { get; set; }
        [DBColumn("creat_date")]
        public DateTime? CreateDate { get; set; }
        [DBColumn("remarks")]
        public string? Remarks { get; set; }
        [DBColumn("cgst")]
        public double? CGST { get; set; }
        [DBColumn("sgst")]
        public double? SGST { get; set; }
        [DBColumn("igst")]
        public double? IGST { get; set; }
        [DBColumn("ugst")]
        public double? UGST { get; set; }
        //[DBColumn("hsn_head2app_elm")]
        //public ObjectReference? HsnHeadToAppElm { get; set; }
        [DBColumn("isactive")]
        public bool IsActive { get; set; }
    }
}
