using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Battery
{

    internal class BatteryEntity
    {
        public BatteryHead batteryHead { get; set; }

        public List<BatteryDetail> batteryDetail { get; set; }

    }

    [ObjectInfo(@"db-object: TBL_Battery_Head; row-id-seqname: seq_Battery_Head; update-ignore: CreateDate,CreateUser,CreatedByBranch;")]

    public class BatteryHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("battery_id")]
        public string? BatteryId { get; set; }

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
        public int? CreateUser { get; set; }

        [DBColumn("modify_user")]
        public int? ModifyUser { get; set; }

        [DBColumn("createdIP")]
        public string? CreatedIP { get; set; }

        [DBColumn("updatedIP")]
        public string? UpdatedIP { get; set; }

        [DBColumn("createdby_branch")]
        public string? CreatedByBranch { get; set; }

        [DBColumn("updatedby_branch")]
        public string? UpdatedByBranch { get; set; }

        //[DBColumn("created2bus_dept")]
        //public ObjectReference? CreatedByDept { get; set; }

        [DBColumn("battery2ledgers")]
        public ObjectReference? BatteryLedger { get; set; }

        [DBColumn("createdFinyr")]
        public int FinYr { get; set; }


        [DBColumn("createdAccount")]
        public int Account { get; set; }


        [DBColumn("created2bus_dept")]
        public int Department { get; set; }
    }
    [ObjectInfo(@"db-object: TBL_Battery_Detail; row-id-seqname: seq_Battery_Detail;")]
    public class BatteryDetail : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("battery_det2battery_head")]
        public int ParentRowId { get; set; } = -1;

        [DBColumn("battery_no")]
        public string? BatteryNo { get; set; }
        [DBColumn("battery_size")]
        public string? BatterySize { get; set; }

        [DBColumn("battery_expence")]
        public double? BatteryExpence { get; set; }

        [DBColumn("battery_expence_date")]
        public DateTime? BatteryExpenceDate { get; set; }

        //[DBColumn("battery_det2item_master")]
        //public ObjectReference? BatteryDetailsItem { get; set; }
        [DBColumn("model_no")]
        public string? Model { get; set; }

        [DBColumn("brand_name")]
        public string? BrandName { get; set; }
        [DBColumn("capacityAh")]
        public double? CapacityAh { get; set; }

        [DBColumn("voltage")]
        public double? voltage { get; set; }

        [DBColumn("manufacture_date")]
        public DateTime? MFGDate { get; set; }

        [DBColumn("expiry_date")]
        public DateTime? EXPDate { get; set; }

        [DBColumn("serial_no")]
        public string? SerialNo { get; set; }

        [DBColumn("quantity")]
        public Double Quantity { get; set; } = 1.0;

        [DBColumn("rate")]
        public double Rate { get; set; }

        [DBColumn("status")]
        public ObjectReference? Status { get; set; }
        //[DBColumn("tyre_det2unitapp_list")]
        // public ObjectReference? StockUnitDetails { get; set; }     


    }

}
