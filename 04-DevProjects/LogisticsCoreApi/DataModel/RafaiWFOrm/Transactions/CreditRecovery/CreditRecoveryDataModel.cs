using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Gdm;
using RafaiWFOrm.RafaiWFOrm.Design;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.CreditRecovery
{
    /* Section 1 - All classes for CRUD save and other base operations */
    public class CreditRecoveryEntity
    {
        public CreditRecoveryHead? creditRecoveryHead { get; set; }
        public List<CreditRecoveryDetail>? creditRecoveryDetail { get; set; }
      
    }

    [ObjectInfo(@"db-object: tbl_credit_recovery_head; row-id-seqname: seq_credit_recovery_head;update-ignore: RowId,CreateDate;")]
    public class CreditRecoveryHead : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("recovery_id")]
        public string? RecoveryId { get; set; }

        [DBColumn("remarks")]
        public string? Remarks { get; set; }

        [DBColumn("create_dt")]
        public DateTime? CreateDate { get; set; }
        [DBColumn("recovery_date")]
        public DateTime? RecoveryDate { get; set; }

        [DBColumn("assignperson2contact")]
        public ObjectReference? AssignPerson2Contact { get; set; }

        [DBColumn("recovery_org_br2branch")]
        public int? RecoveryOrgBranch2Branch { get; set; }
        public Boolean IsDisable { get; set; } = false;

    }

    [ObjectInfo(@"db-object: tbl_credit_recovery_details; row-id-seqname: seq_credit_recovery_details;")]
    public class CreditRecoveryDetail : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("recovery_det2recovery_head")]
        public int ParentRowId { get; set; }
        [DBColumn("callen2challenheadsale")]
        public ObjectReference? Callen2ChallenHeadSale { get; set; } = new ObjectReference();
        public string? ChallenStatus { get; set; }
       
        public string? Customer { get; set; }
        [DBColumn("paystatus2applist")]
        public ObjectReference? PaymentMode { get; set; } = new ObjectReference();

        [DBColumn("lrid2lr")]
        public ObjectReference? LrNo { get; set; } = new ObjectReference();

        [DBColumn("rec_amt")]
        public Double? RecAmount { get; set; } = 0;

        [DBColumn("discount")]
        public Double? Discount { get; set; } = 0;
        [DBColumn("balance_amt")]
        public Double? BalanceAmount { get; set; } = 0;

        
        public string? ChallenAmount { get; set; }

    }
    internal class CreditRecoveryList
    {

        public int RowId { get; set; }
        public string? InvoiceNo { get; set; }
        public string? assignePerson { get; set; }
        public string? CreateDate { get; set; }
        
      


    }


}
