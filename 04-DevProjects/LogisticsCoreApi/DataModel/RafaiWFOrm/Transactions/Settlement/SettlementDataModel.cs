using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.CashMemo;
using RafaiWFOrm.RafaiWFOrm.Design;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Settlement
{
    public class BankEntity
    {
        public int Code { get; set; }

        public string? Text { get; set; }

    }
    public class SettlementEntity
    {
        public SettlementHead? SettlementHead { get; set; }

        public List<SettlementDetail>? SettlementDetail { get; set; }
        public List<ReasonData>? reasondata { get; set; }
        public List<ReasonData>? returnreasondata { get; set; }

    }


    public class TemposheetChallenDATAEntity
    {
        public List<ChallenData>? oChallenData { get; set; }
    }

    public class GCChallenDATAEntity
    {
        public List<GCChallenData>? oGCChallenData { get; set; }
    }

    public class ChallenData
    {
        public int row_id { get; set; }
        public string challen_id { get; set; }
        public Double? TotalAmount { get; set; }
        public Double? total_pending_amount { get; set; }
        public string? LatestSettlementNo { get; set; }
        public string? lr_id { get; set; }
        public int lr_head { get; set; }

        public int ChargeDetailsRowId { get; set; }
        public Double? HamaliAmount { get; set; }
        public Double? DoorDeliveryAmount { get; set; }
        public Double? LrQuantity { get; set; }
        public string? Consignee { get; set; }
        public string? Consignee_Route { get; set; }
        public Double? LrTotalWeight { get; set; }
        public string? LrPayType { get; set; }
        public string? LrDeliveryType { get; set; }

        public Double? WithoutGSTtotal_amount { get; set; }
        public Double? CGST { get; set; }
        public Double? IGST { get; set; }
        public Double? SGST { get; set; }
        public int? IsRec { get; set; }


    }

    public class ReasonData
    {
        public int Code { get; set; }
        public string Text { get; set; }
    }

    public class GCChallenData
    {
        public int Code { get; set; }
        public string Text { get; set; }
        public ObjectReference? ModeOfPayment { get; set; }
        public string? InvoiceNo { get; set; }
        public int? LRRowID { get; set; }
        public string? transaction_id { get; set; }
        public DateTime? transaction_date { get; set; }
        public Double? total_amount { get; set; }

        public Double? LrTotalWeight { get; set; }
        public Double? LrQuantity { get; set; }
        public string? Consignee { get; set; } = "";
        public string? Consignee_Route { get; set; } = "";

        public string? LrDeliveryType { get; set; }

        public Double? WithoutGSTtotal_amount { get; set; }
        public Double? Total_Received_Amount { get; set; }
        public Double? total_pending_amount { get; set; }
        public string? LatestSettlementNo { get; set; }
        public Double? TDS { get; set; }
        public Double? Deduction { get; set; }
        public string? DeductionReason { get; set; }

        public Double? CGST { get; set; }
        public Double? IGST { get; set; }
        public Double? SGST { get; set; }
        public string? LrPayType { get; set; }


    }

    [ObjectInfo(@"db-object: TBL_Settlement_Head; row-id-seqname: seq_Settlement_Head; update-ignore: settlement_no,entry_date,create_dt;")]
    public class SettlementHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; } = -1;      // -1 = new entity as simple identification for UI and API code
        [DBColumn("settlement_no")]
        public string? SettlementNo { get; set; }
        [DBColumn("entry_date")]
        public DateTime? EntryDate { get; set; }
        [DBColumn("create_dt")]
        public DateTime CreateDate { get; set; }

        [DBColumn("financialyer2finyear")]
        public int? financialyer2finyear { get; set; }
        [DBColumn("settlement_by")]
        public int? settlement_by { get; set; }
        [DBColumn("set_createdby2branch")]
        public ObjectReference? CreatedByBranch { get; set; }
        [DBColumn("set_createdfor2bus_acc")]
        public ObjectReference? CreatedForAccount { get; set; }
        [DBColumn("set_createdfor2bus_dept")]
        public ObjectReference? CreatedByDept { get; set; }
        [DBColumn("set_createdby2user")]
        public ObjectReference? CreatedByUser { get; set; }
        //[DBColumn("_f_row_id")]
        //public int? _f_row_id { get; set; }
        [DBColumn("remark")]
        public string? Remarks { get; set; }
        //[DBColumn("_f_obj_id")]
        //public int? _f_obj_id { get; set; }
        [DBColumn("isFinal")]
        public int? isFinal { get; set; }

        [DBColumn("payment_status2app_elm")]
        public ObjectReference? ModeOfPayment { get; set; }
        [DBColumn("transaction_id")]
        public string? transaction_id { get; set; }


        [DBColumn("transaction_date")]
        public DateTime? transaction_date { get; set; }

        [DBColumn("bank2Ledger")]
        public ObjectReference? Bank { get; set; }

        [DBColumn("set_for2bus_cust")]
        public ObjectReference? Customer { get; set; }

        [DBColumn("set_for2ts_head")]
        public ObjectReference? Temposheet { get; set; }
        [DBColumn("assignee_person2user")]
        public ObjectReference? AssigneePerson { get; set; }
        [DBColumn("rto2vehmaster")]
        public ObjectReference? RtoNo { get; set; }
        [DBColumn("supervisor2buscust")]
        public ObjectReference? Suppervisor { get; set; }
        [DBColumn("Scanned_Total_QTY")]
        public int ScannedTotalQty { get; set; } = 0;

    }


    [ObjectInfo(@"db-object: tbl_settlement_detail; row-id-seqname: seq_settlement_detail; update-ignore: challen2challen_head,set_for2st_head,createdate;")]
    public class SettlementDetail : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; } = -1;      // -1 = new entity as simple identification for UI and API code
        [DBColumn("set_for2st_head")]
        public int? ParentRowId { get; set; } = -1;

        [DBColumn("challen2challen_head")]
        public int challen2challen_head { get; set; }

        [DBColumn("lr2lr_head")]
        public int lr2lr_head { get; set; }


        [DBColumn("ops_status2app_elm")]
        public ObjectReference? ops_status2app_elm { get; set; } = new ObjectReference();


        [DBColumn("payment_status2app_elm")]
        public ObjectReference? ModeOfPayment { get; set; } = new ObjectReference();
        public Boolean IsDisableTemposheetForCredit { get; set; } = false;


        [DBColumn("transaction_id")]
        public string? transaction_id { get; set; } = "0";


        [DBColumn("transaction_date")]
        public DateTime? transaction_date { get; set; }

        [DBColumn("bank2Ledger")]
        public ObjectReference? Bank { get; set; } = new ObjectReference();



        [DBColumn("Total_Received_Amount")]
        public Double? Total_Received_Amount { get; set; }
        [DBColumn("total_pending_amount")]

        public Double? total_pending_amount { get; set; }
        public string? LatestSettlementNo { get; set; }


        [DBColumn("createdate")]
        public DateTime? createdate { get; set; }

        [DBColumn("DeductionReason")]
        public ObjectReference? DeductionReason { get; set; } = new ObjectReference();

        [DBColumn("TDS")]
        public Double? TDS { get; set; }
        [DBColumn("additionalcharge")]
        public Double? AdditionalCharge { get; set; }

        [DBColumn("Deduction")]
        public Double? Deduction { get; set; }

        public Double? TotalAmount { get; set; }
        public string? InvoiceNo { get; set; }

        [DBColumn("set_for2ts_head")]
        public int? set_for2ts_head { get; set; }
        public string LRId { get; set; }

        [DBColumn("CSAMOUNT")]
        public Double? CSAMOUNT { get; set; }
        [DBColumn("CGST")]
        public Double? CGST { get; set; }
        [DBColumn("SGST")]
        public Double? SGST { get; set; }
        [DBColumn("IGST")]
        public Double? IGST { get; set; }
        [DBColumn("ReturnReason")]
        public ObjectReference? ReturnReason { get; set; } = new ObjectReference();

        [DBColumn("hamali_amount")]
        public Double? HamaliAmount { get; set; }
        [DBColumn("ddr_amount")]
        public Double? DoorDeliveryAmount { get; set; }
        [DBColumn("chrg_dtls_row_id")]
        public int ChargeDetailsRowId { get; set; }
        [DBColumn("remark")]

        public string? LrRemark { get; set; }
        public Double? LrTotalWeight { get; set; }
        public Double? LrQuantity { get; set; }
        public string Consignee { get; set; }
        public string? Consignee_Route { get; set; }

        public string? LrPayType { get; set; }
        public string? LrDeliveryType { get; set; }




        [DBColumn("is_final")]
        public int? IsFinal { get; set; } = 0;
        [DBColumn("rec_user2user")]
        public ObjectReference? RecUser { get; set; } = new ObjectReference();
        [DBColumn("rec_date")]
        public DateTime? RecdDate { get; set; }
        [DBColumn("rec_branch2branch")]
        public ObjectReference? RecBranch { get; set; } = new ObjectReference();
        [DBColumn("is_rec")]
        public int? IsRec { get; set; } = 1;

        [DBColumn("Scanned_QTY")]
        public int ScannedQty { get; set; } = 0;
    }
}
