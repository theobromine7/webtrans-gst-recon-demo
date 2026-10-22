using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.LoadingSheet
{
    /* Section 1 - All classes for CRUD save and other base operations */
    public class LoadingSheetEntity
    {
        public LoadingSheetHead? loadingSheetHead { get; set; }
        public List<LoadingSheetDetail>? loadingSheetDetail { get; set; }

    }

    [ObjectInfo(@"db-object: TBL_LOADINGSHEET_HEAD; row-id-seqname: seq_LOADINGSHEET_HEAD;update-ignore: RowId,CreateDate;")]

    public class LoadingSheetHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("ls_no")]
        public string? LsNo { get; set; }

        [DBColumn("ls_create_dt_time")]
        public DateTime? LsCreateDateTime { get; set; }

        [DBColumn("ls_remarks")]
        public string? LsRemarks { get; set; }

        [DBColumn("ls_loader2contact")]
        public int? LsLoader2Contact { get; set; }

        [DBColumn("ls_tobranch2branch")]
        public ObjectReference? ToBranchBr2Br { get; set; }

        [DBColumn("ls_vehicleno2vehicle")]
        public ObjectReference? LsVehicleNo2Vehicle { get; set; }

        [DBColumn("ls_executive2contact")]
        public ObjectReference? LsExecutive { get; set; }

        //[DBColumn("lorry_hire")]
        //public double? LorryHire { get; set; }

        //[DBColumn("perkgcost")]
        //public double? PerKgCost { get; set; }

        [DBColumn("ls_frmbr2branch")]
        public ObjectReference? LsFromBr2Branch { get; set; }
        public Boolean IsDisable { get; set; } = false;

    }

    [ObjectInfo(@"db-object: TBL_LOADINGSHEET_DETAILS; row-id-seqname: seq_LOADINGSHEET_DETAILS;")]
    public class LoadingSheetDetail : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("ls_detail2_ls_head")]
        public int? ParentRowId { get; set; }

        [DBColumn("ls_detail2lr_head")]
        public ObjectReference? RouteDet2LrHead { get; set; } = new ObjectReference();
        public string? FromBranch { get; set; } 
        public string? ToBranch { get; set; }
        public string? LrStatus { get; set; }
        [DBColumn("exclude_remmark")]
        public string? LrExcludeRemark { get; set; }
        [DBColumn("is_exclude")]
        public int? IsLrExcludeRemark { get; set; } = 0;
        public string? LrCreateDate { get; set; }
        public string? LrType { get; set; }
        public string? LrDeliveryType { get; set; }

        //


    }


}
