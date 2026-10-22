using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.CashMemo;
using RafaiWFOrm.RafaiWFOrm.Design;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.LAR
{

    public class CaseEntity
    {
        public int Code { get; set; }

        public string? Text { get; set; }

        public string? RefText { get; set; }

    }
    public class LARUploadedImages
    {
        public List<LARImagesList>? LARImagesList { get; set; }
    }

    public class LARImagesList
    {
        public string? Name { get; set; }
        public string? URL { get; set; }

    }
    public class LARImages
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
    public class LARDataEntity
    {
        public LarHead? larhead { get; set; }
        public List<LarDetail>? lardetails { get; set; }
        public List<LarExtraDetail>? larextradetails { get; set; }

    }

    public class GDMData
    {
        public int? GDMDt_rowId { get; set; }
        public string? lr_id { get; set; }
        public int? LD_rowId { get; set; }
        public Double? item_qty { get; set; }
        public Double? item_act_wt { get; set; }
        public Double? item_charged_wt { get; set; }
        public string? invoice_no { get; set; }
        public string? consinee_route { get; set; }
        public string? consinee { get; set; }
        public ObjectReference? PackageType { get; set; }
        public ObjectReference? Item { get; set; }
        public DateTime? reporting_date { get; set; }
        public DateTime? create_date { get; set; }
    }

    public class GDMDtData
    {
        public int? GDMDt_rowId { get; set; }
        public string? lr_id { get; set; }
        public int? LD_rowId { get; set; }
        public Double? item_qty { get; set; }
        public Double? item_act_wt { get; set; }
        public Double? item_charged_wt { get; set; }
        public string? invoice_no { get; set; }
        public string? consinee_route { get; set; }
        public string? consinee { get; set; }
        public ObjectReference? PackageType { get; set; }
        public ObjectReference? Item { get; set; }
        public DateTime? reporting_date { get; set; }
        public DateTime? create_date { get; set; }

        public int? is_pod_upload { get; set; }
    }


    public class LRData
    {
        
        public string? lr_id { get; set; }
        public int? LD_rowId { get; set; }
        public string? invoice_no { get; set; }
        public string? consinee_route { get; set; }
        public string? consinee { get; set; }
        public int isExists { get; set; }
   
    }

    [ObjectInfo(@"db-object: TBL_LAR_HEAD; row-id-seqname: seq_LAR_HEAD; update-ignore: lar_numer,create_dt;")]
    public class LarHead : BaseDataObject
    {
        [DBColumn("Scanned_Total_QTY")]
        public int ScannedTotalQty { get; set; } = 0;

        [DBColumn("row_id")]
        public int RowId { get; set; } = -1;      // -1 = new entity as simple identification for UI and API code
        [DBColumn("lar_numer")]
        public string? LARNo { get; set; }

        [DBColumn("gdm_eta")]
        public DateTime? gdm_eta { get; set; }

        //[DBColumn("actual_eta")]
        //public DateTime actual_eta { get; set; }

        [DBColumn("create_dt")]
        public DateTime CreateDate { get; set; }

        [DBColumn("PlannedTransitDays")]
        public int? PlannedTransitDays { get; set; }

        [DBColumn("unloaddate")]
        public DateTime UnloadDate { get; set; }

        [DBColumn("UnloadingComplete")]
        public DateTime UnloadingComplete { get; set; }

        [DBColumn("lar_gdm2gdm")]
        public ObjectReference? Lar_gdm2gdm { get; set; } = new ObjectReference();

        //[DBColumn("lar_state2app_elm")]
        //public ObjectReference? lar_state2app_elm { get; set; }

        [DBColumn("lar_status2app_elm")]
        public ObjectReference? lar_status2app_elm { get; set; }

        [DBColumn("TransitDelay")]
        public int? TransitDelay { get; set; }

        [DBColumn("lar_unloaded2branch")]
        public ObjectReference? lar_unloaded2branch { get; set; }
        [DBColumn("lar_created2branch")]
        public ObjectReference? CreatedByBranch { get; set; }
        [DBColumn("lar_created2user")]
        public ObjectReference? CreatedByUser { get; set; }

        [DBColumn("lar_created2bus_dept")]
        public ObjectReference? CreatedByDept { get; set; }

        [DBColumn("lar_created2bus_acc")]
        public ObjectReference? CreatedForAccount { get; set; }

        [DBColumn("lar_lhs2lhs_head")]
        public int? lar_lhs2lhs_head { get; set; }

        [DBColumn("transit_days")]
        public int? transit_days { get; set; }

        [DBColumn("is_edit")]
        public int? is_edit { get; set; }

        [DBColumn("remarks")]
        public string? remarks { get; set; }



        [DBColumn("lar_unloader2bus_cust")]
        public ObjectReference? Supervisor { get; set; } = new ObjectReference();

        [DBColumn("lar_unloader2contact")]
        public ObjectReference? Unloader { get; set; } = new ObjectReference();

        [DBColumn("lar_godown2branch")]
        public ObjectReference? lar_godown2branch { get; set; }=new ObjectReference();


        [DBColumn("lr_with_error")]
        public int? LarNotOk { get; set; }


        [DBColumn("PenalityAmt")]
        public Double? PenalityAmt { get; set; }


        public DateTime? GDMCreate { get; set; }

    }

    [ObjectInfo(@"db-object: TBL_LAR_DETAILS; row-id-seqname: seq_LAR_DETAILS;")]
    public class LarDetail : BaseDataObject
    {
        [DBColumn("Scanned_QTY")]
        public int ScannedQty { get; set; } = 0;

        [DBColumn("row_id")]
        public int RowId { get; set; } = -1;     // -1 = new entity as simple identification for UI and API code
        [DBColumn("qty_disp")]
        public Double? qty_disp { get; set; }

        //[DBColumn("wt_disp")]
        //public Double? wt_disp { get; set; }

        [DBColumn("good_qty_rec")]
        public Double? good_qty_rec { get; set; } = 0;

        //[DBColumn("good_wt_rec")]
        //public Double? good_wt_rec { get; set; } = 0;

        [DBColumn("bad_qty_rec")]
        public Double? bad_qty_rec { get; set; } = 0;

        //[DBColumn("bad_wt_rec")]
        //public Double? bad_wt_rec { get; set; } = 0;

        //[DBColumn("create_dt")]
        //public DateTime CreateDate { get; set; }

        //[DBColumn("diff_eta")]
        //public Double? diff_eta { get; set; } = 0;

        [DBColumn("lar_details2gdm_head")]
        public int? lar_details2gdm_head { get; set; }

        [DBColumn("lar_details2gdm_details")]
        public int? lar_details2gdm_details { get; set; }

        [DBColumn("lar_item_status2app_elm")]
        public ObjectReference? lar_item_status2app_elm { get; set; } = new ObjectReference();

        [DBColumn("lar_details2lar_head")]
        public int? ParentRowId { get; set; } = -1;

        //[DBColumn("lar_details_col_type2app_elm")]
        //public ObjectReference? lar_details_col_type2app_elm { get; set; }

        [DBColumn("lar_details_del_type2app_elm")]
        public ObjectReference? lar_details_del_type2app_elm { get; set; } = new ObjectReference();

        //[DBColumn("lar_gowdownbranch2branch")]
        //public ObjectReference? lar_gowdownbranch2branch { get; set; } = new ObjectReference();

        //[DBColumn("remarks")]
        //public string? remarks { get; set; }

        [DBColumn("upload_path")]
        public string? upload_path { get; set; }
        [DBColumn("remark")]
        public string? Remark { get; set; }
        [DBColumn("isdeliverd")]
        public Boolean IsDelivered { get; set; } = false;


        //[DBColumn("claim_res_type")]
        //public int? claim_res_type { get; set; } = 0;

        //[DBColumn("rpkupload_path")]
        //public string? rpkupload_path { get; set; }

        public string? LRNO { get; set; }
        public string? InvoiceNo { get; set; }
        public string? LrConsinee_Route { get; set; }
        public string? LrConsinee { get; set; }
        public ObjectReference? PackageType { get; set; } = new ObjectReference();
        public ObjectReference? Item { get; set; } = new ObjectReference();
        public string? GDMNO { get; set; }
        [DBColumn("ShortQuantity")]
        public Double? ShortQuantity { get; set; } = 0;

        [DBColumn("IsImageUpload")]
        public int? IsImageUpload { get; set; }

        [DBColumn("IsPodUpload")]
        public int? IsPodUpload { get; set; }

    }



    [ObjectInfo(@"db-object: TBL_LAR_EXTRA_DETAILS; row-id-seqname: seq_LAR_EXTRA_DETAILS;")]
    public class LarExtraDetail : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; } = -1;     // -1 = new entity as simple identification for UI and API code
        [DBColumn("invoice_no")]
        public string? invoice_no { get; set; } = "0";

        [DBColumn("lar_extra2lr_head")]
        public int? lar_extra2lr_head { get; set; }

        [DBColumn("lar_extra2lar_head")]
        public int? ParentRowId { get; set; } = -1;


        [DBColumn("extra_damqty")]
        public Double? extra_damqty { get; set; }

        [DBColumn("extra_qty")]
        public Double? extra_qty { get; set; }
        [DBColumn("lar_extra2gdm_head")]
        public int? lar_extra2gdm_head { get; set; }
        [DBColumn("lar_extraitem2app_elm")]
        public ObjectReference? lar_extraitem2app_elm { get; set; } = new ObjectReference();
        [DBColumn("lar_extrapkgtype2app_elm")]
        public ObjectReference? lar_extrapkgtype2app_elm { get; set; }=new ObjectReference();
        [DBColumn("remarks")]
        public string? remarks { get; set; }

        [DBColumn("upload_path")]
        public string? upload_path { get; set; }

        public string? LRNO { get; set; }
        public string? consinee_route { get; set; }
        public string? consinee { get; set; }

        public string? GDMNO { get; set; }

        [DBColumn("lar_extraitem_status2app_elm")]
        public ObjectReference? lar_extraitem_status2app_elm { get; set; } = new ObjectReference();

        
            [DBColumn("IsImageUpload")]
        public int? IsImageUpload { get; set; }
        //[DBColumn("rpkupload_path")]
        //public string? rpkupload_path { get; set; }



    }
}
