using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.AssetRepair
{
    public class RepairIssueEntity
    {
        public RepairIssueHead repairIssueHead { get; set; }
        public List<RepairIssueDeatils> repairIssueDeatils { get; set; }
    }
    [ObjectInfo(@"db-object: TBL_REPAIR_ISSUE_HEAD; row-id-seqname: seq_REPAIR_ISSUE_HEAD;update-ignore: CreateDate,CreatedBy,CreatedIP,CreatedByBranch;")]
    public class RepairIssueHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("repair_issue_no")]
        public string? RepairIssueNo { get; set; }

        [DBColumn("repair_issue_dt")]
        public DateTime? RepairIssueDate { get; set; }

        [DBColumn("repair_iss_vendor2bus_cust")]
        public ObjectReference? RepairIssVendor2BusCust { get; set; }

        [DBColumn("remarks")]
        public string? Remarks { get; set; }

        [DBColumn("create_date")]
        public DateTime? CreateDate { get; set; }

        [DBColumn("update_date")]
        public DateTime? UpdateDate { get; set; }

        [DBColumn("createdBy")]
        public ObjectReference? CreatedBy { get; set; }

        [DBColumn("updatedBy")]
        public ObjectReference? UpdatedBy { get; set; }

        [DBColumn("createdIP")]
        public string? CreatedIP { get; set; }

        [DBColumn("updatedIP")]
        public string? UpdatedIP { get; set; }

        [DBColumn("createdByBranch")]
        public string? CreatedByBranch { get; set; }

        [DBColumn("updatedByBranch")]
        public string? UpdatedByBranch { get; set; }

        [DBColumn("IsFinal")]
        public Boolean IsFinal { get; set; }

        [DBColumn("status2_app_list")]
        public ObjectReference? Status { get; set; }

        public bool IsDisable { get; set; } = false;

        [DBColumn("asseterepair2jobcard")]
        public ObjectReference? JobCardNo { get; set; }

    }

    [ObjectInfo(@"db-object: TBL_REPAIR_ISSUE_DETAIL; row-id-seqname: seq_REPAIR_ISSUE_DETAIL;")]
    public class RepairIssueDeatils : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("row_id2repairIssueHead")]
        public int ParentRowId { get; set; } = -1;

        [DBColumn("category")]
        public ObjectReference? Category { get; set; }

        [DBColumn("repair_iss2item_master")]
        public ObjectReference? RepairIss2ItemMaster { get; set; }

        [DBColumn("quantity")]
        public double? Quantity { get; set; }

        [DBColumn("running_km")]
        public double? RunningKM { get; set; }
    }
}

