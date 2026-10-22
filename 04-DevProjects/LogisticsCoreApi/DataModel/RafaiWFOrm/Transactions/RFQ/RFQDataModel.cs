using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.RFQ
{
    public class rfqEntity
    {
        public Rfq_Head rfqHead { get; set; }
        public List<Rfq_Entry> rfqEntry { get; set; }

    }

    [ObjectInfo(@"db-object: TBL_RFQ_HEAD; row-id-seqname: seq_rfq_head;")]
    public class Rfq_Head : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("rfq_id")]
        public string rfq_Id { get; set; }

        [DBColumn("rfq_date")]
        public string rfqdate { get; set; }

        [DBColumn("row_id2indent_head")]
        public ObjectReference? IndentHead { get; set; } = new ObjectReference();

        [DBColumn("from_city_id2city")]
        public ObjectReference? FromCity { get; set; } = new ObjectReference();

        [DBColumn("to_city_id2city")]
        public ObjectReference? ToCity { get; set; } = new ObjectReference();

        [DBColumn("row_id2veh_type")]
        public ObjectReference? VehicleType { get; set; } = new ObjectReference();

        [DBColumn("service_type2app_list_elm")]
        public ObjectReference? ServiceType { get; set; } = new ObjectReference();

        [DBColumn("cargo_diamention")]
        public Double? cargodiamention { get; set; }

        [DBColumn("cargo_weight")]
        public Double? cargoweight { get; set; }

        [DBColumn("row_id2branch")]
        public int row_Id2branch { get; set; }

        [DBColumn("row_id2bus_dept")]
        public ObjectReference? BusDept { get; set; } = new ObjectReference();

        [DBColumn("row_id2bus_acc")]
        public ObjectReference? BusAcc { get; set; } = new ObjectReference();

        [DBColumn("create_user2user")]
        public int createuser2user { get; set; }

        [DBColumn("create_date")]
        public DateTime? createdate { get; set; }

        [DBColumn("update_user2user")]
        public int updateuser2user { get; set; }

        [DBColumn("update_date")]
        public DateTime? updatedate { get; set; }

        [DBColumn("rfq_status")]
        public ObjectReference? RfqStatus { get; set; } = new ObjectReference();

        [DBColumn("rfq_round")]
        public int rfqround { get; set; } = 1;

        [DBColumn("approve_user")]
        public int approveuser { get; set; }

        [DBColumn("approve_date")]
        public DateTime? approvedate { get; set; }

        [DBColumn("Rfq_Cancel_By")]
        public int RfqCancelBy { get; set; }

        [DBColumn("Rfq_Cancel_At")]
        public DateTime? RfqCancelAt { get; set; }

        [DBColumn("Rfq_Cancel_Reason")]
        public string RfqCancelReason { get; set; }
        public Double? CustomerBillingBaseFreight { get; set; }
        public Double? FuelSurcharges { get; set; }
        public Double? VendorPaymentCharges { get; set; }
        public Double? ProfitInINR { get; set; }
        public Double? ProfitPercentage { get; set; }
        public int IsSaveAndMail { get; set; } = 0;


    }

    [ObjectInfo(@"db-object: TBL_RFQ_ENTRY; row-id-seqname: seq_rfq_entry;")]
    public class Rfq_Entry : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }

        [DBColumn("row_id2rfq_head")]
        public int ParentRowId { get; set; }

        [DBColumn("row_id2bus_cust")]
        public ObjectReference? BusCust { get; set; } = new ObjectReference();

        [DBColumn("round")]
        public int round { get; set; }

        [DBColumn("create_date")]
        public DateTime? createdate { get; set; } = DateTime.Now;

        [DBColumn("approve_status")]
        public int? ApproveStatus { get; set; } = 0;

        [DBColumn("row_id2rfq_vendor_email")]
        public int row_id2rfq_vendor_email { get; set; }

        [DBColumn("submit_status")]
        public ObjectReference? SubmitStatus { get; set; }

        [DBColumn("Remark")]
        public string? TransRemark { get; set; }
        [DBColumn("vendor_email")]
        public String VendorEmail { get; set; }
        [DBColumn("OpsStatus")]
        public ObjectReference? OpsStatus { get; set; } = new ObjectReference();

        [DBColumn("approve_user")]
        public ObjectReference? approveuser { get; set; }

        [DBColumn("approve_date")]
        public DateTime? approvedate { get; set; }
        public Double? BaseFreight { get; set; }
        public Double? LRCharges { get; set; }
        public Double? StopoverCharges { get; set; }
        public Double? VehicleDeviationCharges { get; set; }
        public Double? ExpediteCharges { get; set; }
        public Double? UnionAreaCharges { get; set; }
        public Double? DetentionCharges { get; set; }
        public Double? MathadiCharges { get; set; }
        public Double? WaraiCharges { get; set; }
        public Double? CrossdockCharges { get; set; }
        public Double? Others { get; set; }
        public Double? TotalAmount { get; set; }



    }

}
