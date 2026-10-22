using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.PurchaseOrder;
using RafaiWFOrm.RafaiWFOrm.Design;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.RepairReceive
{

    internal class RepairReceiveEntity
    {
        public RepairReceiveHead repairReceiveHead { get; set; }
        public List<RepairReceiveDetail> repairReceiveDetail { get; set; }

        public List<RepairReceiveAttachment>? repairReceiveAttachment { get; set; }


    }

    [ObjectInfo(@"db-object: TBL_REPAIR_RECEIVE_HEAD; row-id-seqname: seq_REPAIR_RECEIVE_HEAD; update-ignore: CreatedDate,CreatedByUser,CreatedIP,CreatedByBranch;")]
    public class RepairReceiveHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("reprec_id")]
        public string? RepairReceiveId { get; set; }

        [DBColumn("reprec_date")]
        public DateTime? RepairReceiveDate { get; set; }

        [DBColumn("repair_rec_head2bus_cust")]
        public ObjectReference? Party { get; set; }
        public ObjectReference? PartyState { get; set; }

        [DBColumn("reprcv_2state")]
        public ObjectReference? State { get; set; }

        [DBColumn("total_amount")]
        public double? TotalAmount { get; set; }

        [DBColumn("total_discount")]
        public double? TotalDiscount { get; set; }

        [DBColumn("net_amount")]
        public double? NetAmount { get; set; }

        [DBColumn("remarks")]
        public string? Remarks { get; set; }

        [DBColumn("cgst")]
        public double? TotalCGST { get; set; }

        [DBColumn("sgst")]
        public double? TotalSGST { get; set; }

        [DBColumn("igst")]
        public double? TotalIGST { get; set; }

        [DBColumn("ugst")]
        public double? TotalUGST { get; set; }

        [DBColumn("extra_amount")]
        public double? ExtraAmount { get; set; }

        //[DBColumn("item_type")]
        //public string? ItemType { get; set; }

        [DBColumn("tds_per_row_id")]
        public int? TDSPercentageRowId { get; set; }

        [DBColumn("total_tds")]
        public double? TotalTDS { get; set; }

        [DBColumn("tds_per")]
        public double? TDSPercent { get; set; }

        [DBColumn("tdsnature2tds_detail")]
        public ObjectReference? TDSNature { get; set; }

        [DBColumn("final_grand_amount")]
        public double? FinalGrandAmount { get; set; }

        [DBColumn("total_taxable")]
        public double? TotalTaxable { get; set; }

        [DBColumn("created_date")]
        public DateTime? CreatedDate { get; set; }

        [DBColumn("updated_date")]
        public DateTime? UpdatedDate { get; set; }

        [DBColumn("createdByUser")]
        public ObjectReference? CreatedByUser { get; set; }

        [DBColumn("updatedByUser")]
        public ObjectReference? UpdatedByUser { get; set; }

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

        [DBColumn("currency2cur")]
        public ObjectReference? Currency { get; set; }

        [DBColumn("payment_mode2app_elm")]
        public ObjectReference? PaymentMode { get; set; }

        [DBColumn("chq_dt")]
        public DateTime? ChequeDate { get; set; }


        [DBColumn("trans_no")]
        public string? TransactionNumber { get; set; }

        [DBColumn("chq_bank2ledgers")]
        public ObjectReference? ChequeBankLedger { get; set; }

        [DBColumn("row_id2repair_issue_head")]
        public ObjectReference? AssetRepairNo { get; set; }
        public bool IsDisable { get; set; } = false;

        [DBColumn("uploadimg_cnt")]
        public int? UploadImgCount { get; set; } = 1;


        [DBColumn("attachment_id")]
        public string? Attachmentid { get; set; }

        public string? PymentStatus { get; set; }

        [DBColumn("createdFinyr")]
        public int FinYr { get; set; }


        [DBColumn("createdAccount")]
        public int Account { get; set; }


        [DBColumn("createdDept")]
        public int Department { get; set; }

    }

    [ObjectInfo(@"db-object: TBL_REPAIR_RECEIVE_Detail; row-id-seqname: seq_REPAIR_RECEIVE_Detail;")]
    public class RepairReceiveDetail : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("row_id2rpr_rcv_head")]
        public int ParentRowId { get; set; } = -1;

        [DBColumn("row_id2item_master")]
        public ObjectReference? ItemMasterRowId { get; set; }

        [DBColumn("hsn")]
        public string HSN { get; set; }

        [DBColumn("unit2app_list_elm")]
        public ObjectReference? UnitId { get; set; }

        [DBColumn("quantity")]
        public double? Quantity { get; set; }

        [DBColumn("rate")]
        public double? Rate { get; set; }

        [DBColumn("amount")]
        public double? Amount { get; set; }

        [DBColumn("discount")]
        public double? Discount { get; set; }

        [DBColumn("taxable_Amount")]
        public double? TaxableAmount { get; set; }

        [DBColumn("cgst")]
        public double? CGST { get; set; }

        [DBColumn("sgst")]
        public double? SGST { get; set; }

        [DBColumn("igst")]
        public double? IGST { get; set; }

        [DBColumn("ugst")]
        public double? UGST { get; set; }

        [DBColumn("PerCGST")]
        public double? PerCGST { get; set; }

        [DBColumn("PerSGST")]
        public double? PerSGST { get; set; }

        [DBColumn("PerIGST")]
        public double? PerIGST { get; set; }

        [DBColumn("PerUGST")]
        public double? PerUGST { get; set; }

        [DBColumn("cost_center")]
        public ObjectReference? CostCenter { get; set; }

        [DBColumn("extra_Amount")]
        public double? ExtraAmount { get; set; }

        [DBColumn("grand_amount")]
        public double? GrandAmount { get; set; }


        //Asset Repair details
        public int ARHeadRowId { get; set; }
        public int ARDetailRowId { get; set; }


        [DBColumn("row_id2repair_issue_details")]
        public int AR_det2RR_det { get; set; }

        public int ItemId_Code { get; set; }
        public string? ItemId_Text { get; set; }
        public Double? ARQty { get; set; }


    }




    [ObjectInfo(@"db-object: TBL_REPAIR_RECEIVE_ATTACHMENT; row-id-seqname: seq_REPAIR_RECEIVE_ATTACHMENT;")]
    public class RepairReceiveAttachment : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("rr_attachment2rr_head")]
        public int ParentRowId { get; set; }
        [DBColumn("linked_dt")]
        public DateTime? LinkedDate { get; set; }
        [DBColumn("img_name")]
        public string? ImageName { get; set; }
        [DBColumn("attachmentid")]
        public string? Attachmentid { get; set; }


        [DBColumn("img_extension")]
        public string? ImageExtension { get; set; }


    }
}
