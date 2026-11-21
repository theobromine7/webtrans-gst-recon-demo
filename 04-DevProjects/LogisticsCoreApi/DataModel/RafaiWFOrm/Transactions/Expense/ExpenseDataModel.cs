using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Expense
{

    public class ExpenseEntity
    {
        public ExpenseHead expenseHead { get; set; }
        public List<ExpenseHead> ExpenseBatchRows { get; set; } = new();
        public bool PostTripExpenseOnSave { get; set; } = true;
    }

    [ObjectInfo(@"db-object: TBL_TRIP_EXPENSE_DETAILS; row-id-seqname: seq_TRIP_EXPENSE_DETAILS;  update-ignore: CreatedDate, CreatedBy, CreatedIP")]
    public class ExpenseHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("expense_id")]
        public string? TripExpenseNumber { get; set; }
        [DBColumn("vehicle2vehicle_master")]
        public ObjectReference? Vehicle { get; set; }   

        [DBColumn("lhs_id2lhs_head")]
        public ObjectReference? LhsHead { get; set; }   

        [DBColumn("Doc_Type2app_list")]
        public ObjectReference? DocType { get; set; }

        [DBColumn("Doc_Id")]
        public ObjectReference? DocNo { get; set; }

        [DBColumn("trip_id2trip_head")]
        public ObjectReference? TripHead { get; set; } 

        [DBColumn("charge2charge_head")]
        public ObjectReference? ChargeHead { get; set; }    

        [DBColumn("description")]
        public string? Description { get; set; }        

        [DBColumn("amount")]
        public double Amount { get; set; }              

        [DBColumn("payment_mode2app_elm")]
        public ObjectReference? PaymentMode { get; set; }

        [DBColumn("bankledger2ledger")]
        public ObjectReference? BankName { get; set; }

        [DBColumn("transaction_date")]
        public DateTime? TransactionDate { get; set; }   

        [DBColumn("transaction_id")]
        public string? TransactionId { get; set; }      

        [DBColumn("approval_status2app_elm")]
        public ObjectReference? ApprovalStatus { get; set; } 

        [DBColumn("status2app_elm")]
        public ObjectReference? OpsStatus { get; set; }    

        [DBColumn("remark")]
        public string? Remark { get; set; }             

        [DBColumn("create_branch2branch")]
        public ObjectReference? CreateBranch { get; set; } 

        [DBColumn("dept2dept")]
        public ObjectReference? Dept { get; set; }      

        [DBColumn("bus_acc2acc")]
        public ObjectReference? BusAccount { get; set; } 

        [DBColumn("fin_year2fin_year")]
        public ObjectReference? FinancialYear { get; set; }   

        [DBColumn("create_date")]
        public DateTime? CreatedDate { get; set; }      

        [DBColumn("create_user")]
        public ObjectReference? CreatedBy { get; set; }
        [DBColumn("createdIp")]
        public string? CreatedIP { get; set; }

        [DBColumn("modify_date")]
        public DateTime? ModifiedDate { get; set; }     

        [DBColumn("modify_user")]
        public ObjectReference? ModifiedBy { get; set; }
        [DBColumn("updatedIp")]
        public string? UpdatedIP { get; set; }

        [DBColumn("IsExcluded")]
        public bool Exclude { get; set; }
    }

}
