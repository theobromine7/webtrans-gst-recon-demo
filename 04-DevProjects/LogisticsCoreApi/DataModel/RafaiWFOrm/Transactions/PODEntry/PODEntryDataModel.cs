using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.PODEntry
{
    public class PODEntryEntity 
    {
        public PODEntryHead? PodEntryHead { get; set; }
        public List<PODEntryDetail>? PodEntryDetail { get; set; }
    }

    [ObjectInfo(@"db-object: TBL_DS_HEAD; row-id-seqname: seq_DS_HEAD; update-ignore: DsHeadTobranch;")]
    public class PODEntryHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("ds_id")]
        public string? DsId { get; set; }

        [DBColumn("ds_date")]
        public DateTime? DsDate { get; set; }

        [DBColumn("ds_ref")]
        public string? DsRef { get; set; }

        [DBColumn("ds_head2branch")]
        public ObjectReference? DsHeadTobranch { get; set; }

        [DBColumn("ds_head2bus_acc")]
        public ObjectReference? DsHeadToBusAcc { get; set; }

        [DBColumn("ds_head2bus_dept")]
        public ObjectReference? DsHeadToBusdept { get; set; }

        [DBColumn("ds_entry_type2app_elm")]
        public ObjectReference? DsEntryToAppElm { get; set; }

        [DBColumn("ds_head2challan_head")]
        public ObjectReference? DsHeadToChallanHead { get; set; }

        //[DBColumn("_f_row_id")]
        //public ObjectReference? F_row_id { get; set; }

        //[DBColumn("_f_obj_id")]
        //public ObjectReference? F_obj_id { get; set; }

        [DBColumn("Scanned_Total_QTY")]
        public int ScannedTotalQty { get; set; } = 0;

    }

 
    [ObjectInfo(@"db-object: TBL_POD_DETAILS; row-id-seqname: seq_POD_DETAILS;")]
    public class PODEntryDetail : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("pod_details2ds_head")]
        public int? ParentRowId { get; set; }

        [DBColumn("pod_link")]
        public string? PODLink { get; set; }  

        [DBColumn("pod_lr2lr_head")]
        public ObjectReference? PODlrTolrHead { get; set; } 

        [DBColumn("pod_status2app_elm")]
        public ObjectReference? PODStatus { get; set; }

        [DBColumn("arr_date")]
        public DateTime? ArrivalDate { get; set; }

        [DBColumn("del_date")]
        public DateTime? DelDate { get; set; }

        [DBColumn("pod_sender2contact")]
        public ObjectReference? Sender { get; set; }

        [DBColumn("pod_receiver2contact")]
        public ObjectReference? Receiver { get; set; }

        [DBColumn("is_settled")]
        public bool IsAcknoldged { get; set; }

        [DBColumn("acknoldged_date")]
        public DateTime? AcknoldgedDate { get; set; }

        [DBColumn("pod_date")]
        public DateTime? PodDate { get; set; }
       
        [DBColumn("is_clean")]
        public bool IsClean { get; set; }

        [DBColumn("pod_details2user")]
        public ObjectReference? User { get; set; }

        [DBColumn("pod_details2reason_master")]
        public ObjectReference? Reason { get; set; }

        [DBColumn("remarks")]
        public string? Remarks { get; set; }

        [DBColumn("is_pod_upload")]
        public bool IsPODUpload { get; set; }


        //[DBColumn("rcpt_type2app_elm")]
        //public ObjectReference? RcptType { get; set; }

        //[DBColumn("lr_deltype2app_elm")]
        //public ObjectReference? LrDelType { get; set; }

        [DBColumn("pay_type2app_elm")]
        public ObjectReference? PayType { get; set; } // Link to Delivery Sheet

        [DBColumn("cheque")]
        public String? TransactionNo { get; set; }

        [DBColumn("cheque_date")]
        public DateTime ChequeDate { get; set; }

        [DBColumn("chq_bank")]
        public ObjectReference? BankName { get; set; }

        [DBColumn("Scanned_QTY")]
        public int ScannedQty { get; set; } = 0;
    }
}
