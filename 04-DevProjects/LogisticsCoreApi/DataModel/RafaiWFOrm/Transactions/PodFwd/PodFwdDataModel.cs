using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.PodFwd
{
    public class PodForwardedEntity:BaseDataObject
    {
        public PodForwardedHead? PodForwardedHead { get; set; }
        public List<PodForwardedDetail>? PodForwardedDetails { get; set; }
    }

    [ObjectInfo(@"db-object: TBL_POD_FORWARDED_HEAD; row-id-seqname: seq_POD_FORWARDED_HEAD;update-ignore: CreatedBranch,CreatedDate,PodByUser;")]
    public class PodForwardedHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("podfwd_no")]
        public string? PodFwdNumber { get; set; }

        [DBColumn("st_date")]
        public DateTime? StartDate { get; set; }

        [DBColumn("ut_date")]
        public DateTime? UpdateDate { get; set; }
        [DBColumn("forwarded")]
        public Boolean Forwarded { get; set; }

        [DBColumn("received")]
        public Boolean IsFinal { get; set; } 

        [DBColumn("recvd_entrydate")]
        public DateTime? ReceivedEntryDate { get; set; }

        [DBColumn("remarks")]
        public string? Remarks { get; set; }

        [DBColumn("pod_frm2branch")]
        public ObjectReference? PodFromBranch { get; set; }

        [DBColumn("pod_to2branch")]
        public ObjectReference? PodToBranch { get; set; }

        [DBColumn("courier_name")]
        public string? CourierName { get; set; }

        [DBColumn("courier_id")]
        public string? CourierId { get; set; }
        [DBColumn("sender2contact")]
        public ObjectReference? SenderContact { get; set; }

        [DBColumn("receiver2contact")]
        public ObjectReference? ReceiverContact { get; set; }

        [DBColumn("created_branch")]
        public ObjectReference? CreatedBranch { get; set; }

        [DBColumn("updated_branch")]
        public ObjectReference? UpdatedBranch { get; set; }

        [DBColumn("pod_fwd2user")]
        public ObjectReference? PodByUser { get; set; }
        [DBColumn("fwd_date")]
        public DateTime? ForwardedDate { get; set; }

        [DBColumn("recvd_date")]
        public DateTime? ReceivedDate { get; set; }

        [DBColumn("mode2app_list_elm")]
        public ObjectReference? TransportMode { get; set; }
        [DBColumn("flight_no")]
        public string? FlightNo { get; set; }


    }

        // Navigation property to detail records
       
    
    [ObjectInfo(@"db-object: TBL_POD_FORWARDED_DETAIL; row-id-seqname: seq_POD_FORWARDED_DETAIL;")]
    public class PodForwardedDetail : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }   

        [DBColumn("remarks")]
        public string? Remarks { get; set; }

        [DBColumn("detailid2pod_forwarded")]
        public int? ParentRowId { get; set; } = -1;

        [DBColumn("pod2lr_head")]
        public ObjectReference? PodToLrHead { get; set; } // Link to LR (docket) this POD detail is for

       // public DateTime? LrCreationDate { get; set; }

        [DBColumn("status2app_elm")]
        public ObjectReference? Status2AppElement { get; set; } // App-defined status element

      
        [DBColumn("lr_to2branch")]
        public ObjectReference? LrToBranch { get; set; }

        [DBColumn("lr_frm2branch")]
        public ObjectReference? LrFromBranch { get; set; }

        [DBColumn("received")]
        public Boolean Received { get; set; } = false;

        [DBColumn("received_date")]
        public DateTime? ReceivedDate { get; set; }

        [DBColumn("Forwardeddet2ds_head")]
        public ObjectReference? ForwardedDetailToDsHead { get; set; } // Link to Delivery Sheet
        [DBColumn("lr_date")]
        public DateTime? LrDate { get; set; }
        [DBColumn("billingparty2bc_cust")]
        public ObjectReference? BillingParty { get; set; }
        [DBColumn("cor2bc_cust")]
        public ObjectReference? Consignor { get; set; }
        [DBColumn("con2bc_cust")]
        public ObjectReference? Consignee { get; set; }
    }
    }
