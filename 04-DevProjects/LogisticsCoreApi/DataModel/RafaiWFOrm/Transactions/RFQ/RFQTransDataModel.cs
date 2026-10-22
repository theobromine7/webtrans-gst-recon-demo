using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.RFQ
{
    public class rfqTransEntity
    {
        public RfqTrans rfqTrans { get; set; }
        public List<Rfq_Entry> rfqEntry { get; set; }
        public List<Rfq_Charges> rfqCharges { get; set; }


    }

    [ObjectInfo(@"db-object: TBL_RFQ_CHARGES; row-id-seqname: seq_rfq_charges;")]
    public class Rfq_Charges : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("amount")]
        public Double? amount { get; set; }

        [DBColumn("row_id2rfq_entry")]
        public int ParentRowId { get; set; }

        [DBColumn("row_id2chrg_head")]
        public ObjectReference? Chrgead { get; set; } = new ObjectReference();

        [DBColumn("row_id2rfq_head")]
        public int row_Id2rfq_head { get; set; }

        [DBColumn("row_id2bus_cust")]
        public int row_Id2bus_cust { get; set; }

    }
    public class RfqTrans : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("rfq_id")]
        public string RfqId { get; set; }

        [DBColumn("rfq_date")]
        public DateTime RfqDate { get; set; }

        [DBColumn("Indent")]
        public ObjectReference? Indent { get; set; } = new ObjectReference();

        [DBColumn("VehicleType")]
        public ObjectReference? VehicleType { get; set; } = new ObjectReference();

        [DBColumn("FromCity")]
        public ObjectReference? FromCity { get; set; } = new ObjectReference();

        [DBColumn("ToCity")]
        public ObjectReference? ToCity { get; set; } = new ObjectReference();

        [DBColumn("cargo_diamention")]
        public Double? CargoDiamention { get; set; }

        [DBColumn("cargo_weight")]
        public Double? CargoWeight { get; set; }

        [DBColumn("ServiceType")]
        public ObjectReference? ServiceType { get; set; } = new ObjectReference();

        [DBColumn("rfq_round")]
        public int RfqRound { get; set; }

        [DBColumn("Consignor")]
        public string Consignor { get; set; }

        [DBColumn("Consignee")]
        public string Consignee { get; set; }

        [DBColumn("CorAdd")]
        public string CorAdd { get; set; }

        [DBColumn("ConAdd")]
        public string ConAdd { get; set; }

        [DBColumn("TransportMode")]
        public string TransportMode { get; set; }

        [DBColumn("lr_total_qty")]
        public Double? LrTotalQty { get; set; }

        [DBColumn("expected_collection_date")]
        public DateTime? ExpectedCollectionDate { get; set; }

        [DBColumn("DestCity")]
        public string? DestCity { get; set; }

        [DBColumn("OrigCity")]
        public string? OrigCity { get; set; }
        [DBColumn("rfq_status")]
        public ObjectReference? RfqStatus { get; set; } = new ObjectReference();

    }

}
