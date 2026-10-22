using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.LAR;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.LARC1
{
    public class LARCDataEntity
    {
        public LarCHead? larhead { get; set; }
        public List<LarCDetail>? lardetails { get; set; }
       // public List<LarExtraDetail>? larextradetails { get; set; }

    }
    
    
    [ObjectInfo(@"db-object: TBL_LAR_HEAD; row-id-seqname: seq_LAR_HEAD; update-ignore: LARNo,CreatedByUser,CreatedByDept,CreatedForAccount,CreateDate;")]
        public class LarCHead : BaseDataObject
        {
            [DBColumn("row_id")]
            public int RowId { get; set; } = -1;      // -1 = new entity as simple identification for UI and API code
            [DBColumn("lar_numer")]
            public string? LARNo { get; set; }

            [DBColumn("gdm_eta")]
            public DateTime? gdm_eta { get; set; }

           [DBColumn("arrivaldate")]
           public DateTime? ArrivalDate { get; set; }

        //[DBColumn("actual_eta")]
        //public DateTime actual_eta { get; set; }

        [DBColumn("create_dt")]
            public DateTime CreateDate { get; set; }

            //[DBColumn("PlannedTransitDays")]
            //public int? PlannedTransitDays { get; set; }

            [DBColumn("unloaddate")]
            public DateTime UnloadDate { get; set; }

            //[DBColumn("UnloadingComplete")]
            //public DateTime UnloadingComplete { get; set; }

            [DBColumn("lar_gdm2gdm")]
            public ObjectReference? Lar_gdm2gdm { get; set; } = new ObjectReference();

            //[DBColumn("lar_state2app_elm")]
            //public ObjectReference? lar_state2app_elm { get; set; }

            [DBColumn("lar_status2app_elm")]
            public ObjectReference? lar_status2app_elm { get; set; }
            [DBColumn("isfinal")]
            public Boolean IsFinal { get; set; } = false;
        public Boolean IsDisable { get; set; } = false;

        //[DBColumn("TransitDelay")]
        //public int? TransitDelay { get; set; }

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
            public ObjectReference? LhsNo { get; set; }

            [DBColumn("transit_days")]
            public int? transit_days { get; set; }

            [DBColumn("is_edit")]
            public int? is_edit { get; set; }

            [DBColumn("remarks")]
            public string? remarks { get; set; }

            public string?  AirWayBillNo { get; set; } 

        [DBColumn("lar_unloader2bus_cust")]
            public ObjectReference? Supervisor { get; set; } = new ObjectReference();

            [DBColumn("lar_unloader2contact")]
            public ObjectReference? Unloader { get; set; } = new ObjectReference();

            //[DBColumn("lar_godown2branch")]
            //public ObjectReference? lar_godown2branch { get; set; } = new ObjectReference();


            [DBColumn("lr_with_error")]
            public int? LarNotOk { get; set; }


            //[DBColumn("PenalityAmt")]
            //public Double? PenalityAmt { get; set; }


            public DateTime? GDMCreate { get; set; }

        }

        [ObjectInfo(@"db-object: TBL_LAR_DETAILS; row-id-seqname: seq_LAR_DETAILS;")]
        public class LarCDetail : BaseDataObject
        {
            [DBColumn("row_id")]
            public int RowId { get; set; } = -1;     // -1 = new entity as simple identification for UI and API code
        

            [DBColumn("sequenceno")]
            public int? SequenceNo { get; set; } = 0;
        [DBColumn("qty_disp")]
            public Double? QuantityDisplay { get; set; }
          public ObjectReference? BillingParty { get; set; }

            //[DBColumn("wt_disp")]
            //public Double? wt_disp { get; set; }

            [DBColumn("good_qty_rec")]
            public Double? GoodQtyrec { get; set; } = 0;
            [DBColumn("donumber")]
            public string? DoNumber { get; set; }
        [DBColumn("datetime")]
        public DateTime? DoDateTime { get; set; }
        [DBColumn("receivername")]
        public string? ReceiverName { get; set; }

        //[DBColumn("good_wt_rec")]
        //public Double? good_wt_rec { get; set; } = 0;

        [DBColumn("bad_qty_rec")]
            public Double? BadQty { get; set; } = 0;
        
        [DBColumn("balance_qty")]

        public Double ? BalanceQty { get; set; }
        public string ? BalanceQtyoriginal { get; set; }

        //[DBColumn("bad_wt_rec")]
        //public Double? bad_wt_rec { get; set; } = 0;

        //[DBColumn("create_dt")]
        //public DateTime CreateDate { get; set; }

        //[DBColumn("diff_eta")]
        //public Double? diff_eta { get; set; } = 0;

        [DBColumn("lar_details2gdm_head")]
            public int? GdmHeadRowId { get; set; }

            [DBColumn("lar_details2gdm_details")]
            public int? GdmDetailRowId { get; set; }

            //[DBColumn("lar_item_status2app_elm")]
            //public ObjectReference? LarStatus { get; set; } 

            [DBColumn("lar_details2lar_head")]
            public int? ParentRowId { get; set; } = -1;
        public string? LHSDEPARTUREDATE { get; set; }

            //[DBColumn("lar_details_col_type2app_elm")]
            //public ObjectReference? lar_details_col_type2app_elm { get; set; }

            //[DBColumn("lar_details_del_type2app_elm")]
            //public ObjectReference? LardetailsDelType2App { get; set; }

            //[DBColumn("lar_gowdownbranch2branch")]
            //public ObjectReference? lar_gowdownbranch2branch { get; set; } = new ObjectReference();

            //[DBColumn("remarks")]
            //public string? remarks { get; set; }

            //[DBColumn("upload_path")]
            //public string? UploadPath { get; set; }

            //[DBColumn("claim_res_type")]
            //public int? claim_res_type { get; set; } = 0;

            //[DBColumn("rpkupload_path")]
            //public string? rpkupload_path { get; set; }

            public string? LRNO { get; set; }
        public string? PartNo { get; set; }
        public string? InvoiceNo { get; set; }
            //public ObjectReference? PackageType { get; set; } = new ObjectReference();
            //public ObjectReference? Item { get; set; } = new ObjectReference();
            public string? GDMNO { get; set; }
        [DBColumn("ShortQty")]
        public Double? ShortQuantity { get; set; } = 0;

        //[DBColumn("IsImageUpload")]
        //public int? IsImageUPLOAD { get; set; }

        //[DBColumn("IsPodUpload")]
        //public int? IsPodUPLOAD { get; set; }

    }


}
