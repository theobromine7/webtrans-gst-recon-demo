using LogisticsCoreApi.DataModel.RafaiWFOrm.Lr;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Gdm;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Poc;
using RafaiWFOrm.RafaiWFOrm.Design;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;


namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.OTCInward
{
    public class OTCInwardEntity
    {
        public OTCInwardHead? OtcinwardHead { get; set; }
        public List<LrHead>? lrHead { get; set; }
        public List<LrDetail>? lrDetails { get; set; }
        public List<LrCharge>? lrCharges { get; set; }
        public List<LRList>? LRList { get; set; }

    }

    [ObjectInfo(@"db-object: OTC_Inward_head;  row-id-seqname: seq_OTC_Inward_head; update-ignore: InwardId, CreatedBy;")]

    public class OTCInwardHead : BaseDataObject

    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("inward_id")]
        public string? InwardId { get; set; }

        [DBColumn("inward_date")]
        public DateTime? InwardDate { get; set; }

        [DBColumn("agency2bus_cust")]
        public ObjectReference? Agency { get; set; }

        [DBColumn("agency_doc_no")]
        public string? AgencyDocNo { get; set; }

        [DBColumn("agency_doc_date")]
        public DateTime? AgencyDocDate { get; set; }

        [DBColumn("vehicle_number")]
        public string? VehicleNo { get; set; }

        [DBColumn("total_docket_count")]
        public int TotalDocketCnt { get; set; }

        [DBColumn("entered_docket_count")]
        public int EnteredDockectCount { get; set; }

        [DBColumn("remark")]
        public string? Remark { get; set; }

        [DBColumn("total_commission")]
        public double TotalCommision { get; set; }

        [DBColumn("advance")]
        public double Advance { get; set; }

        [DBColumn("created_branch2branch")]
        public ObjectReference? CreatedBranch { get; set; }


        [DBColumn("dept2bus_dept")]
        public ObjectReference? Department { get; set; }

        [DBColumn("acc2bus_acc")]
        public ObjectReference? busAccount { get; set; }


        [DBColumn("finance_year2finance_year")]
        public ObjectReference? FinancialYear { get; set; }


        [DBColumn("create_date")]
        public DateTime? CreateDate { get; set; }


        [DBColumn("create_use2user")]
        public ObjectReference? CreatedBy { get; set; }


        [DBColumn("modify_date")]
        public DateTime? UpdatedDate { get; set; }

        [DBColumn("modify_user2user")]
        public ObjectReference? UpdatedBy { get; set; }

        [DBColumn("IsFinal")]
        public Boolean IsFinal { get; set; }

        [DBColumn("driver_name")]
        public string? DriverName { get; set; }

        [DBColumn("pending_docket_cnt")]
        public int PendingDockectCount { get; set; }


        [DBColumn("total_qty")]
        public double TotalQty { get; set; }


        [DBColumn("total_chrgweight")]
        public double TotalChargeWeight { get; set; }

        [DBColumn("total_actualweight")]
        public double TotalActualWeight { get; set; }

        [DBColumn("total_topayamt")]
        public double TotalToPayAmt { get; set; }

        [DBColumn("total_paidamt")]
        public double TotalPaidAmt { get; set; }

        [DBColumn("total_tbbamt")]
        public double TotalTBBAmt { get; set; }

        [DBColumn("total_amt")]
        public double TotalAmount { get; set; }

        public bool IsDisable { get; set; } = false;

    }

    public class LRList
    {
        public int RowId { get; set; }
        public string DocketNo { get; set; }
        public string ReferenceNo { get; set; }
        public DateTime Date { get; set; }
        public string Consignor { get; set; }
        public string Consignee { get; set; }

        public string ToLocation { get; set; }   
        public string PayType { get; set; }      

        public double? Qty { get; set; }
        public double? Weight { get; set; }

        public double? GrandTotal { get; set; }

        public DataState DataState { get; set; }
    }



   
}
