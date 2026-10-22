
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.AssetTransfer
{
    public class ExchangeEntity
    {
        public ExchangeHead exchangeHead { get; set; }
    }

    [ObjectInfo(@"db-object: TBL_EXCHANGE_HEAD; row-id-seqname: seq_EXCHANGE_HEAD;  update-ignore: CreatedDate, CreatedBy, CreatedIP, ExchangeNo")]
    public class ExchangeHead : BaseDataObject
    {

        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("exchange_no")]
        public string? ExchangeNo { get; set; }      
        [DBColumn("exchanged_qty")]
        public Double? ExchangeQty { get; set; }
        [DBColumn("frm_km")]
        public string? FromKm { get; set; }
        [DBColumn("to_km")]
        public string? ToKm { get; set; }
        [DBColumn("remarks")]
        public string? Remarks { get; set; }
        [DBColumn("exchange_head2item_master")]
        public ObjectReference? ExchangeHeadToItemMaster { get; set; }
        [DBColumn("exchange_headfrm2vehicle_master")]
        public ObjectReference? FromVehicleMaster { get; set; }
        [DBColumn("exchange_headto2vehicle_master")]
        public ObjectReference? ToVehicleMaster { get; set; }
        [DBColumn("exchange_headfrm2branch")]
        public ObjectReference? FromBranch { get; set; }
        [DBColumn("exchange_headto2branch")]
        public ObjectReference? ToBranch { get; set; }
        [DBColumn("exchange_headfrm2contact")]
        public ObjectReference? FromContact { get; set; }
        [DBColumn("exchange_headto2contact")]
        public ObjectReference? ToContact { get; set; }
        [DBColumn("exchange_head2issue_details")]
        public ObjectReference? IssueDetailsRowId { get; set; }
        [DBColumn("exchange_head2inventory")]
        public int? InventoryRowId { get; set; }
        [DBColumn("assigneeType")]
        public ObjectReference? AssigneeType { get; set; }
        [DBColumn("assignee")]
        public ObjectReference? AssignTo { get; set; }
        [DBColumn("inventoryAssigneeType")]
        public ObjectReference? InventoryAssigneeType { get; set; }
        [DBColumn("inventoryAssignee")]
        public ObjectReference? InventoryAssignee { get; set; }
        [DBColumn("inventorySerial_no")]
        public int? InventorySerialNo { get; set; }
        [DBColumn("ex_created_date")]
        public DateTime? CreatedDate { get; set; }
        [DBColumn("createdBy")]
        public int? CreatedBy { get; set; }
        [DBColumn("createdIp")]
        public string? CreatedIP { get; set; }
        [DBColumn("updatedDate")]
        public DateTime? UpdateDate { get; set; }
        [DBColumn("updatedBy")]
        public int? UpdatedBy { get; set; }
      
        [DBColumn("updatedIp")]
        public string? UpdatedIP { get; set; }
       
    }
}




