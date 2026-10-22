using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.LAR;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.AssetAllocation
{
    public class IssueEntity
    {
        public IssueHead issueHead { get; set; }
        public List<IssueDeatils> issueDeatils { get; set; }
    }
    [ObjectInfo(@"db-object: TBL_ISSUE_HEAD; row-id-seqname: seq_ISSUE_HEAD;")]
    public class IssueHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("issue_no")]
        public string? IssueNo { get; set; }
        [DBColumn("issue_dt")]
        public DateTime? IssueDate { get; set; }
        [DBColumn("issue_2branch")]
        public ObjectReference? IssueBranch { get; set; }
        [DBColumn("issue_2contact")]
        public ObjectReference? IssueContact { get; set; }
        [DBColumn("issue_created2branch")]
        public ObjectReference? IssueCreatedBranch { get; set; }
        [DBColumn("CreatedBy")]
        public ObjectReference? CreatedBy { get; set; }
        [DBColumn("assigneeType")]
        public ObjectReference? IssueDetToAppList { get; set; }
        [DBColumn("assignee")]
        public ObjectReference? AssignTo { get; set; }

        [DBColumn("remark")]
        public string? Remark { get; set; }
    }

    [ObjectInfo(@"db-object: TBL_ISSUE_DETAIL; row-id-seqname: seq_ISSUE_DETAIL;")]
    public class IssueDeatils : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("issue_det2issue_head")]
        public int ParentRowId { get; set; }
        [DBColumn("category")]
        public string? Category { get; set; }
        [DBColumn("item_name")]
        public string? ItemName { get; set; }
        [DBColumn("unit")]
        public Double? Unit { get; set; }
        [DBColumn("qty")]
        public Double? Quantity { get; set; }
        [DBColumn("issue_det2item_master")]
        public ObjectReference? IssueDetToItemMaster { get; set; }
        [DBColumn("iisue_det2challen_head")]
        public ObjectReference? ChallenId { get; set; }
        [DBColumn("iissue_det2category_head")]
        public ObjectReference? CategoryName { get; set; }
        [DBColumn("issue_start")]
        public Double? IssueStart { get; set; }
        [DBColumn("issu_end")]
        public Double? IssueEnd { get; set; }
        [DBColumn("km")]
        public Double? KM { get; set; }
        [DBColumn("amount")]
        public Double? Amount { get; set; }
        [DBColumn("issue_det2issue_vehiclemaster")]
        public ObjectReference? IssueDetailToVehicleMaster { get; set; }
        [DBColumn("issue_det2issue_contact")]
        public ObjectReference? IssueContact { get; set; }
        [DBColumn("issue_det2issue_branch")]
        public ObjectReference? IssueBranch { get; set; }
        [DBColumn("issue_det2stock_detail")]
        public ObjectReference? StockDetails { get; set; }
        [DBColumn("issue_det2cost_centers")]
        public ObjectReference? CostCentersRowId { get; set; }
       
        [DBColumn("serialNo")]
        public string? SerialNo { get; set; }
    }
}

