using System;
using System.Collections.Generic;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.BillForwarding
{
    public class BillForwardedEntity : BaseDataObject
    {
        public BillForwardedHead? BillForwardedHead { get; set; }
        public List<BillForwardedDetail>? BillForwardedDetails { get; set; }
    }

    [ObjectInfo(@"db-object: TBL_BILL_FORWARDED_HEAD; row-id-seqname: seq_BILL_FORWARDED_HEAD;")]
    public class BillForwardedHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("billfwd_no")]
        public string? BillFwdNumber { get; set; }

        [DBColumn("st_date")]
        public DateTime? StartDate { get; set; }

        [DBColumn("ut_date")]
        public DateTime? UpdateDate { get; set; }

        [DBColumn("forwarded")]
        public bool Forwarded { get; set; } = false;


        [DBColumn("received")]
        public bool Received { get; set; } = false;

        [DBColumn("recvd_entrydate")]
        public DateTime? ReceivedEntryDate { get; set; }

        [DBColumn("remarks")]
        public string? Remarks { get; set; }

        [DBColumn("bill_frm2branch")]
        public ObjectReference? BillFromBranch { get; set; }

        [DBColumn("bill_to2branch")]
        public ObjectReference? BillToBranch { get; set; }

        [DBColumn("courier_name")]
        public string? CourierName { get; set; }

        [DBColumn("courier_id")]
        public string? CourierId { get; set; }

        [DBColumn("sender2contact")]
        public ObjectReference? SenderContact { get; set; }

        //[DBColumn("created_branch")]
        //public ObjectReference? CreatedBranch { get; set; }

        //[DBColumn("updated_branch")]
        //public ObjectReference? UpdatedBranch { get; set; }

        [DBColumn("receiver2contact")]
        public ObjectReference? ReceiverContact { get; set; }

        [DBColumn("bill_fwd2user")]
        public ObjectReference? BillByUser { get; set; }


        [DBColumn("created_branch")]
        public ObjectReference? CreatedBranch { get; set; }

        [DBColumn("updated_branch")]
        public ObjectReference? UpdatedBranch { get; set; }

        [DBColumn("mode2app_list_elm")]
        public ObjectReference? TransportMode { get; set; }
        [DBColumn("flight_no")]
        public string? FlightNo { get; set; }
    }

    [ObjectInfo(@"db-object: TBL_BILL_FORWARDED_DETAIL; row-id-seqname: seq_BILL_FORWARDED_DETAIL;")]
    public class BillForwardedDetail : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("fwd_date")]
        public DateTime? ForwardedDate { get; set; }

        //[DBColumn("recvd_date")]
        //public DateTime? ReceivedDate { get; set; }

        [DBColumn("remarks")]
        public string? Remarks { get; set; }

        [DBColumn("detailid2bill_forwarded")]
        public int? ParentRowId { get; set; }

        [DBColumn("bill2chall_head_sales")]
        public ObjectReference? BillToChallenHeadSales { get; set; } // Link to invoice(s) under this bill

        [DBColumn("status2app_elm")]
        public ObjectReference? Status2AppElement { get; set; }


        [DBColumn("challen_to2branch")]
        public ObjectReference? ChallenToBranch { get; set; }

        [DBColumn("received")]
        public Boolean Received { get; set; } = false;

        [DBColumn("received_date")]
        public DateTime? ReceivedDate { get; set; }

        [DBColumn("challen_from2branch")]
        public ObjectReference? ChallenFromBranch { get; set; }

        [DBColumn("Forwardeddet2ds_head")]
        public ObjectReference? ForwardedDetailToBillHead { get; set; } // Optional: link to bill head for reference
        [DBColumn("invoice_date")]
        public DateTime? InvoiceDate { get; set; }
        [DBColumn("billingparty2bc_cust")]
        public ObjectReference? BillingParty { get; set; }
        [DBColumn("invoice_value")]
        public double? InvoiceValue { get; set; }
    }
}
