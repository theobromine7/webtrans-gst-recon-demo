using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.PurchaseOrder
{
    internal class PurchaseOrderEntity
    {
        public PurchaseOrderHead purchaseOrderHead { get; set; }
        public List<PurchaseOrderDetail> purchaseOrderDetails { get; set; }

        public List<PurchaseOrderAttachment>? purchaseOrderAttachment { get; set; }


    }

    [ObjectInfo(@"db-object: Tbl_Purchase_Order_Head; row-id-seqname: seq_purchase_Order_Head; update-ignore: CreatedDate,CreatedByUser,CreatedIP,CreatedByBranch;")]
    public class PurchaseOrderHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("po_number")]
        public string? PoNumber { get; set; }

        [DBColumn("row_id2supplier")]
        public ObjectReference? SupplierId { get; set; }
        public ObjectReference? SupplierState { get; set; }

        [DBColumn("supplier_contact2partyContact")]
        public ObjectReference? SupplierContactPerson { get; set; }

        [DBColumn("ship_from_address")]
        public string? ShipFromAddress { get; set; }

        [DBColumn("ref_quot_no")]
        public string? RefQuotationNo { get; set; }

        [DBColumn("req_no")]
        public string? RequisitionNo { get; set; }

        [DBColumn("po2created_branch")]
        public ObjectReference? CreatedBranchId { get; set; }

        [DBColumn("total_amount")]
        public Double TotalAmount { get; set; }

        [DBColumn("total_discount")]
        public Double TotalDiscount { get; set; }

        [DBColumn("total_cgst")]
        public Double TotalCGST { get; set; }

        [DBColumn("total_sgst")]
        public Double TotalSGST { get; set; }

        [DBColumn("total_igst")]
        public Double TotalIGST { get; set; }

        [DBColumn("total_ugst")]
        public Double TotalUGST { get; set; }

        [DBColumn("grand_amount")]
        public Double GrandAmount { get; set; }

        [DBColumn("po_status2app_list_elm")]
        public ObjectReference? POStatusId { get; set; }

        [DBColumn("gst_type2app_elm")]
        public ObjectReference? GSTType { get; set; }

        [DBColumn("item_nature2app_elm")]
        public ObjectReference? ItemNature { get; set; }

        [DBColumn("supply_type")]
        public string? SupplyType { get; set; }

        [DBColumn("item_type")]
        public string? ItemType { get; set; }

        [DBColumn("tds_per_row_id")]
        public int? TDSPercentageRowId { get; set; }

        [DBColumn("total_tds")]
        public Double TotalTDS { get; set; }

        [DBColumn("row_id2challen_head")]
        public ObjectReference? ChallanHeadRowId { get; set; }

        [DBColumn("tds_per")]
        public Double TDSPercent { get; set; }

        [DBColumn("rounding_amount")]
        public Double RoundingAmount { get; set; }

        [DBColumn("final_grand_amount")]
        public Double FinalGrandAmount { get; set; }

        [DBColumn("IsFinal")]
        public Boolean IsFinal { get; set; }

        [DBColumn("create_date")]
        public DateTime? CreatedDate { get; set; }

        [DBColumn("update_date")]
        public DateTime? UpdatedDate { get; set; }
        [DBColumn("createdby_user")]
        public int? CreatedByUser { get; set; }

        [DBColumn("updatedby_user")]
        public int? UpdatedByUser { get; set; }

        [DBColumn("createdIP")]
        public string? CreatedIP { get; set; }

        [DBColumn("updatedIP")]
        public string? UpdatedIP { get; set; }

        [DBColumn("createdby_branch")]
        public string? CreatedByBranch { get; set; }

        [DBColumn("updatedby_branch")]
        public string? UpdatedByBranch { get; set; }

        [DBColumn("po_date")]
        public DateTime? PODate { get; set; }

        [DBColumn("tdsnature2tds_detail")]
        public ObjectReference? TDSNature { get; set; }     
             
        [DBColumn("state_2state")]
        public ObjectReference? State { get; set; }

        [DBColumn("sup_bill_no")]
        public string? SupplierBillNo { get; set; }

        [DBColumn("remarks")]
        public string? Remarks { get; set; }

        [DBColumn("termsandcon")]
        public string? TermsandCondition { get; set; }

        [DBColumn("Sup_bill_date")]
        public DateTime? SuppLierBillDate { get; set; }

        public bool IsDisable { get; set; } = false;

        [DBColumn("uploadimg_cnt")]
        public int? UploadImgCount { get; set; } = 1;


        [DBColumn("attachment_id")]
        public string? Attachmentid { get; set; }

        [DBColumn("tdspercent")]
        public Double? TdsPercentage { get; set; }


    }

    [ObjectInfo(@"db-object: Tbl_Purchase_Order_Details; row-id-seqname: seq_purchase_Order_Det;")]
    public class PurchaseOrderDetail : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("row_id2purchase_order_head")]
        
        public int ParentRowId { get; set; } = -1;

        [DBColumn("row_id2item_master")]
        public ObjectReference? ItemMasterRowId { get; set; }

        [DBColumn("unit2app_list_elm")]
        public ObjectReference? UnitId { get; set; }

        [DBColumn("quantity")]
        public int Quantity { get; set; }

        [DBColumn("rate")]
        public Double Rate { get; set; }

        [DBColumn("amount")]
        public Double Amount { get; set; }

        [DBColumn("discount")]
        //public double? Discount { get; set; }
        public Double Discount { get; set; }

        [DBColumn("cgst")]
        public Double CGST { get; set; }

        [DBColumn("sgst")]
        public Double SGST { get; set; }

        [DBColumn("igst")]
        public Double IGST { get; set; }

        [DBColumn("ugst")]
        public Double UGST { get; set; }

        [DBColumn("grand_amount")]
        public Double GrandAmount { get; set; }

        [DBColumn("PerSGST")]
        public Double PerSGST { get; set; }

        [DBColumn("PerIGST")]
        public Double PerIGST { get; set; }

        [DBColumn("PerCGST")]
        public Double PerCGST { get; set; }

        [DBColumn("PerUGST")]
        public Double PerUGST { get; set; }

        [DBColumn("hsn")]
        public string HSN { get; set; }

        [DBColumn("cost_center")]
        public ObjectReference? CostCenter { get; set; }

        [DBColumn("taxable_Amount")]
        public Double TaxableAmount { get; set; }

        [DBColumn("net_Amount")]
        public Double NetAmount { get; set; }
        [DBColumn("req_detailrow_id2purchase_det")]
        public int? RequisitionDetailRowId { get; set; }


    }

    [ObjectInfo(@"db-object: TBL_PO_ATTACHMENT; row-id-seqname: seq_PO_ATTACHMENT;")]
    public class PurchaseOrderAttachment : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("po_attachment2po_head")]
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
