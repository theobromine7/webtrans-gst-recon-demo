using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.TollTaxDetail
{
    [ObjectInfo(@"db-object: tbl_toll_tax_detail; row-id-seqname: seq_toll_tax_detail; update-ignore:CreateDate,CreateUser; insert-ignore:ModifyDate,ModifyUser;")]
    public class TollTaxDetailModel : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("Doc_Type2app_list")]
        public ObjectReference? DocType { get; set; }
        [DBColumn("Doc_Id")]
        public ObjectReference? DocNo { get; set; }// sequence generated
        [DBColumn("trip2trip")]
        public int ParentRowId { get; set; }

        [DBColumn("tax_type2app_elm")]
        public ObjectReference? TaxType2AppElm { get; set; }  // default FASTag

        [DBColumn("reference_no")]
        public string? ReferenceNo { get; set; }

        [DBColumn("vehicle2vehicle_master")]
        public ObjectReference? Vehicle2VehicleMaster { get; set; }

        [DBColumn("lhs_id2lhs_head")]
        public ObjectReference? LhsId2LhsHead { get; set; }

        [DBColumn("trip_id2trip_head")]
        public ObjectReference? TripId2TripHead { get; set; }

        [DBColumn("fastag_date")]
        public DateTime? FastagDate { get; set; }

        [DBColumn("amount")]
        public double? Amount { get; set; }

        [DBColumn("place")]
        public ObjectReference? Place { get; set; }

        [DBColumn("remark")]
        public string? Remark { get; set; }

        [DBColumn("status2app_elm")]
        public ObjectReference? Status2AppElm { get; set; } // initiated

        [DBColumn("create_branch2branch")]
        public int? CreateBranch2Branch { get; set; }

        [DBColumn("dept2dept")]
        public int? Dept2Dept { get; set; }

        [DBColumn("bus_acc2acc")]
        public int? BusAcc2Acc { get; set; }

        [DBColumn("fin_year2fin_year")]
        public int? FinYear2FinYear { get; set; }

        [DBColumn("create_date")]
        public DateTime? CreateDate { get; set; } = DateTime.Now;

        [DBColumn("create_user")]
        public int? CreateUser { get; set; }

        [DBColumn("modify_date")]
        public DateTime? ModifyDate { get; set; } = DateTime.Now;

        [DBColumn("modify_user")]
        public int? ModifyUser { get; set; }

        [DBColumn("IsExcluded")]
        public bool Exclude { get; set; }

        [DBColumn("payment_mode2app_elm")]
        public ObjectReference? PaymentMode { get; set; }

        [DBColumn("bankledger2ledger")]
        public ObjectReference? BankName { get; set; }

        [DBColumn("transaction_date")]
        public DateTime? TransactionDate { get; set; }

        [DBColumn("transaction_id")]
        public string? TransactionId { get; set; }
    }
}
