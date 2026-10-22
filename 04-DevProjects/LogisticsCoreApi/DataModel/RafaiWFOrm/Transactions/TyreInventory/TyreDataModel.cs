using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.PurchaseOrder;
using RafaiWFOrm.RafaiWFOrm.Design;


namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.TyreInventory
{
    internal class TyreInventoryEntity
    {
        public TyreInventoryHead tyreInventoryHead { get; set; }

        public List<TyreInventoryDetail> tyreInventoryDetail { get; set; }

    }

    [ObjectInfo(@"db-object: TBL_Tyre_Inventory_Head; row-id-seqname: seq_Tyre_Inventory_Head; update-ignore: CreateDate,CreateUser,CreatedIP,CreatedByBranch;")]

    public class TyreInventoryHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("tyre_inv_number")]
        public string? TyreInventoryNumber { get; set; }

        //[DBColumn("status")]
        //public ObjectReference? Status { get; set; }

        [DBColumn("warehouse_location")]
        public ObjectReference? WarehouseLocation { get; set; }
        [DBColumn("IsFinal")]
        public Boolean IsFinal { get; set; }

        [DBColumn("currency2app_list")]
        public ObjectReference? Currency { get; set; }

        [DBColumn("vendor")]
        public ObjectReference? Vendor { get; set; }

        [DBColumn("invoice_no")]
        public string? InvoiceNo { get; set; }

        [DBColumn("invoice_date")]
        public DateTime? InvoiceDate { get; set; }

        [DBColumn("invoice_amt")]
        public string? InvoiceAmount { get; set; }

        [DBColumn("payment_mode2app_elm")]
        public ObjectReference? PaymentMode { get; set; }

        [DBColumn("cash_trans_no")]
        public string? CashTransactionNo { get; set; }

        [DBColumn("cash_trans_date")]
        public DateTime? TransactionDate { get; set; }

        [DBColumn("manual_indent_no")]
        public string? ManualIndentNo { get; set; }

        [DBColumn("total_quantity")]
        public int? TotalQuantity { get; set; }

        [DBColumn("unit_cost")]
        public Double? UnitCost { get; set; }

        [DBColumn("amount")]
        public Double? Amount { get; set; }
        [DBColumn("discount")]
        public Double? Discount { get; set; }

        [DBColumn("taxable_Amount")]
        public double? TaxableAmount { get; set; }

        [DBColumn("cgst")]
        public Double? CGST { get; set; }

        [DBColumn("sgst")]
        public Double? SGST { get; set; }

        [DBColumn("igst")]
        public Double? IGST { get; set; }

        [DBColumn("ugst")]
        public Double? UGST { get; set; }

        [DBColumn("net_Amount")]
        public double? NetAmount { get; set; }

        [DBColumn("rounding_amount")]
        public Double RoundingAmount { get; set; }

        [DBColumn("grand_total")]
        public Double? GrandTotal { get; set; }

        [DBColumn("create_date")]
        public DateTime? CreateDate { get; set; }

        [DBColumn("modify_date")]
        public DateTime? ModifyDate { get; set; }

        [DBColumn("create_user")]
        public ObjectReference? CreateUser { get; set; }

        [DBColumn("modify_user")]
        public ObjectReference? ModifyUser { get; set; }

        [DBColumn("createdIP")]
        public string? CreatedIP { get; set; }

        [DBColumn("updatedIP")]
        public string? UpdatedIP { get; set; }

        [DBColumn("createdby_branch")]
        public ObjectReference? CreatedByBranch { get; set; }

        [DBColumn("updatedby_branch")]
        public ObjectReference? UpdatedByBranch { get; set; }

        //[DBColumn("created2bus_dept")]
        //public ObjectReference? CreatedByDept { get; set; }

        [DBColumn("tyre2ledgers")]
        public ObjectReference? TyreLedger { get; set; }

        [DBColumn("createdFinyr")]
        public int FinYr { get; set; }

        [DBColumn("createdAccount")]
        public int Account { get; set; }

        [DBColumn("created2bus_dept")]
        public int Department { get; set; }

    }
    [ObjectInfo(@"db-object: TBL_Tyre_Inventory_Detail; row-id-seqname: seq_Tyre_Inventory_Detail;")]
    public class TyreInventoryDetail : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("tyre_det2tyre_head")]
        public int ParentRowId { get; set; } = -1;
        [DBColumn("tyre_id")]
        public string? TyreId { get; set; }
        [DBColumn("tyre_no")]
        public string? TyreNo { get; set; }
        [DBColumn("tyre_size")]
        public string? TyreSize { get; set; }

        [DBColumn("tyre_expence")]
        public Double? TyreExpence { get; set; }

        [DBColumn("tyre_expence_date")]
        public DateTime? TyreExpenceDate { get; set; }

        //[DBColumn("tyre_det2item_master")]
        //public ObjectReference? TyreDetailsItem { get; set; }
        [DBColumn("model_no")]
        public string? Model { get; set; }

        [DBColumn("brand_name")]
        public string? BrandName { get; set; }

        [DBColumn("serial_no")]
        public string? SerialNo { get; set; }


        [DBColumn("quantity")]
        public Double Quantity { get; set; } = 1.0;

        [DBColumn("status")]
        public ObjectReference? Status { get; set; }

        //[DBColumn("amount")]
        //public Double Amount { get; set; }

        //[DBColumn("rate")]
        //public Double Rate { get; set; }

        //[DBColumn("cgst")]
        //public Double CGST { get; set; }

        //[DBColumn("sgst")]
        //public Double SGST { get; set; }

        //[DBColumn("igst")]
        //public Double IGST { get; set; }

        //[DBColumn("ugst")]
        //public Double UGST { get; set; }

        //[DBColumn("discount")]
        //public Double? Discount { get; set; }

        //[DBColumn("tyre_det2unitapp_list")]
        // public ObjectReference? StockUnitDetails { get; set; }     


        //[DBColumn("tcs")]
        //public string? TCS { get; set; }

        //[DBColumn("cost_center2cost_centres")]
        //public ObjectReference? CostCenter { get; set; }



        //[DBColumn("perSGST")]
        //public Double PerSGST { get; set; }

        //[DBColumn("perCGST")]
        //public Double? PerCGST { get; set; }

        //[DBColumn("perIGST")]
        //public Double? PerIGST { get; set; }

        //[DBColumn("perUGST")]
        //public Double PerUGST { get; set; }

        //[DBColumn("hsn")]
        //public string HSN { get; set; }

        //[DBColumn("taxable_Amount")]
        //public double TaxableAmount { get; set; }

        //[DBColumn("net_Amount")]
        //public double? NetAmount { get; set; }
        //public Double? GrandTotal { get; set; }

    }


}
