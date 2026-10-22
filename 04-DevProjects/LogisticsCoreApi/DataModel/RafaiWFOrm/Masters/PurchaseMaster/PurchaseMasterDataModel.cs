using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.PartyMaster;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.PurchaseMaster
{

    public class PurchaseEntity
    {
        public PurchaseMasterModel PurchaseMasterModel { get; set; }

    }

    [ObjectInfo(@"db-object: TBL_ITEM_PURCHASE; row-id-seqname: seq_tbl_item_purchase_master; update-ignore:CreateDate,CreatedByUser,CreatedIP;insert-ignore:updatedDate,UpdatedUser,updatedIP;")]
    public class PurchaseMasterModel : BaseDataObject
    {
        [DBColumn("ROW_ID")]
        public int RowId { get; set; }

        [DBColumn("ITEM_NAME")]
        public string? ItemName { get; set; }

        [DBColumn("SHORT_NAME")]
        public string? ShortName { get; set; }

        [DBColumn("REMARK")]
        public string? Remark { get; set; }

        [DBColumn("MAKE")]
        public string? Make { get; set; }

        [DBColumn("HSN_CODE")]
        public ObjectReference? Hsn { get; set; }

        [DBColumn("MODEL")]
        public string? model_number { get; set; }

        [DBColumn("min_qty")]
        public int? MinimumQunatity { get; set; }

        [DBColumn("ITEM_NATURE")]
        public ObjectReference? ItemNature { get; set; }

        [DBColumn("ITEM_CATEGORY_ID")]
        public ObjectReference? ItemCategory { get; set; }

        [DBColumn("IS_GST_EXEMPTED")]
        public bool is_gst_exemted { get; set; }

        [DBColumn("Part_no")]
        public string? Part_Number { get; set; }


        [DBColumn("brand_name")]
        public string? BrandName { get; set; }

        [DBColumn("Unit2unit")]
        public ObjectReference? Unit { get; set; }


        [DBColumn("CREATED_BY")]
        public ObjectReference? CreatedByUser { get; set; }

        [DBColumn("UPDATED_BY")]
        public ObjectReference? UpdatedUser { get; set; }

        [DBColumn("CREATED_DATE")]
        public DateTime? CreateDate { get; set; }

        [DBColumn("status2app_elm")]
        public ObjectReference? Status { get; set; }

    }
}
