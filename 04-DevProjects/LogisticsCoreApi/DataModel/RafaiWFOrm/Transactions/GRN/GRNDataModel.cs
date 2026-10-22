using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.GRN;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Lhs;
using RafaiWFOrm.RafaiWFOrm.Design;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;


namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.GRN
{
    public class GRNEntity
    {
        public GRNHead? grnHead { get; set; }
        public List<GRNDetail>? grnDetails { get; set; }

    }
    [ObjectInfo(@"db-object: tbl_grn_head; row-id-seqname: seq_Grn_Head;update-ignore:CreatedBy,CreatedDate,CreatedBranch,CreatedIp")]
    public class GRNHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("grn_no")]
        public string? GRNNumber { get; set; }

        [DBColumn("bill_no")]
        public string? BillNo { get; set; }

        [DBColumn("bill_date")]
        public DateTime BillDate { get; set; }

        [DBColumn("grn_date")]
        public DateTime GRNDate { get; set; }

        [DBColumn("remark")]
        public string? Remark { get; set; }

        [DBColumn("isopening")]
        public Boolean Isopening { get; set; }

        [DBColumn("stock2bus_cust")]
        public ObjectReference? Supplier { get; set; }


        public ObjectReference? SupplierState { get; set; }

        [DBColumn("stock2createdbranch")]
        public ObjectReference? StockBranch { get; set; }

        [DBColumn("Rounding_amount")]
        public Double RoundingAmount { get; set; }

        [DBColumn("tyre_no")]
        public string? TyreNo { get; set; }

        [DBColumn("supplier_contact2partyContact")]
        public ObjectReference Suppliercontactperson { get; set; }

        [DBColumn("ship_from_address")]
        public string ShipFromAddress { get; set; }

        [DBColumn("po_number")]
        public string? po_number { get; set; }

        [DBColumn("row_id2po_head")]
        public ObjectReference? PoNumber { get; set; }

        [DBColumn("stock_status2app_list_elm")]
        public ObjectReference? Stockstatus { get; set; }

        [DBColumn("IsFinal")]
        public Boolean IsFinal { get; set; }

        [DBColumn("tdsnature2party_tdscat")]
        public ObjectReference? TDSNature { get; set; }

        [DBColumn("total_amount")]
        public Double? TotalAmount { get; set; }

        [DBColumn("createdDate")]
        public DateTime? CreatedDate { get; set; }

        [DBColumn("updatedDate")]
        public DateTime? UpdatedDate { get; set; }


        [DBColumn("createdBy")]
        public int CreatedBy { get; set; }

        [DBColumn("updatedBy")]
        public int updatedBy { get; set; }

        [DBColumn("createdIp")]
        public string? CreatedIp { get; set; }

        [DBColumn("updatedIp")]
        public string? UpdatedIp { get; set; }

        [DBColumn("createdBranch")]
        public ObjectReference? CreatedBranch { get; set; }


        [DBColumn("updatedBranch")]
        public int UpdatedBranch { get; set; }

        [DBColumn("state2state")]
        public ObjectReference? State { get; set; }

        [DBColumn("total_discount")]
        public Double? TotalDiscount { get; set; }

        [DBColumn("total_cgst")]
        public Double? TotalCGST { get; set; }

        [DBColumn("total_sgst")]
        public Double? TotalSGST { get; set; }

        [DBColumn("total_igst")]
        public Double? TotalIGST { get; set; }

        [DBColumn("total_ugst")]
        public Double? TotalUGST { get; set; }

        [DBColumn("grand_amount")]
        public Double? GrandAmount { get; set; }

        [DBColumn("total_tds")]
        public Double? TotalTDS { get; set; }


        public Double? Total { get; set; }
        public DateTime? PoDate { get; set; }


        [DBColumn("item_nature2app_elm")]
        public ObjectReference? ItemNature { get; set; }


        [DBColumn("gst_type2app_elm")]
        public ObjectReference? GSTType { get; set; }

        public bool IsDisable { get; set; } = false;

        [DBColumn("total_tcs")]
        public Double? TotalTcs { get; set; }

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

        [DBColumn("tdspercent")]
        public Double? TdsPercentage { get; set; }

        [DBColumn("createdFinyr")]
        public int FinYr { get; set; }


        [DBColumn("createdAccount")]
        public int Account { get; set; }


        [DBColumn("createdDept")]
        public int Department { get; set; }
    }


    [ObjectInfo(@"db-object: tbl_grn_detail; row-id-seqname: seq_Grn_Detail;")]
    public class GRNDetail : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("stock_det2stock_head")]
        public int ParentRowId { get; set; } = -1;

        [DBColumn("quantity")]
        public Double? Quantity { get; set; }
        public string ItemNature { get; set; }


        [DBColumn("amount")]
        public Double Amount { get; set; }

        [DBColumn("rate")]
        public Double Rate { get; set; }

        [DBColumn("cgst")]
        public Double CGST { get; set; }


        [DBColumn("sgst")]
        public Double SGST { get; set; }

        [DBColumn("igst")]
        public Double IGST { get; set; }



        [DBColumn("ugst")]
        public Double UGST { get; set; }

        [DBColumn("discount")]
        public Double Discount { get; set; }


        [DBColumn("stock_det2item_master")]
        public ObjectReference? StockDetailsItem { get; set; }

        //[DBColumn("stock_det2stock_head")]
        //public ObjectReference? StockDetailsHead { get; set; }

        [DBColumn("stock_det2unitapp_list")]
        public ObjectReference? StockUnitDetails { get; set; }


        [DBColumn("tyre_no")]
        public string? TyreNo { get; set; }

        [DBColumn("tcs")]
        public Double Tcs { get; set; }

        [DBColumn("cost_center2cost_centres")]
        public ObjectReference? CostCenter { get; set; }

        [DBColumn("serial_no")]
        public int SerialNo { get; set; }

        [DBColumn("perSGST")]
        public Double PerSGST { get; set; }

        [DBColumn("perCGST")]
        public Double? PerCGST { get; set; }

        [DBColumn("perIGST")]
        public Double? PerIGST { get; set; }

        [DBColumn("perUGST")]
        public Double PerUGST { get; set; }


        [DBColumn("hsn")]
        public string HSN { get; set; }


        [DBColumn("taxable_Amount")]
        public double TaxableAmount { get; set; }

        [DBColumn("net_Amount")]
        public Double NetAmount { get; set; }
        public Double? GrandTotal { get; set; }


        ///PO Details
        public int PoHeadRowId { get; set; }
        public int PODetailRowId { get; set; }


        [DBColumn("row_id2po_details")]
        public int Po_det2Grn_det { get; set; }
        public int? Poqty { get; set; }
        public double? RecQuantity { get; set; }
        public double? BalancePoqty { get; set; }
        public double? PORate { get; set; }
        public double? POAmount { get; set; }
        public double? PODiscount { get; set; }
        public double? POTaxableAmount { get; set; }

        public double? POCGST { get; set; }
        public double? POSGST { get; set; }
        public double? POIGST { get; set; }
        public double? POUGST { get; set; }

        public double? PONetAmount { get; set; }

        public double? POPerCGST { get; set; }
        public double? POPerSGST { get; set; }
        public double? POPerIGST { get; set; }
        public double? POPerUGST { get; set; }

        public string? POHSN { get; set; }

        public double? POTax { get; set; }


        public int ItemId_Code { get; set; }
        public string? ItemId_Text { get; set; }

        public int UnitId_Code { get; set; }
        public string? UnitId_Text { get; set; }

        public int? CostCenterId_Code { get; set; }
        public string? CostCenterId_Text { get; set; }




    }
}