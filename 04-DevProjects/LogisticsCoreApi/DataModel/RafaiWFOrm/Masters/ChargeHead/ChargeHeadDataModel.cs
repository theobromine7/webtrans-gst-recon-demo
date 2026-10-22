using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.ChargeHead
{
    public class ChargeHeadEntity
    {
        public ChargeHeadModel chargeHead { get; set; } 

    }

    [ObjectInfo(@"db-object: TBL_CHRG_HEAD; row-id-seqname: seq_CHRG_HEAD;")]
    public class ChargeHeadModel : BaseDataObject
    {
        [DBColumn("row_id")]
        public int RowId { get; set; }
        [DBColumn("title")]
        public string? Title { get; set; }
        [DBColumn("chrg_code")]
        public string? ChargeCode { get; set; }      
        [DBColumn("chrg_income2ledger")]
        public ObjectReference? ChargeIncomeLedger { get; set; }
        [DBColumn("chrg_expenses2ledger")]
        public ObjectReference? ChargeExpensesLedger { get; set; }
        [DBColumn("chrg_diff_active")]
        public bool ChargeDiffActive { get; set; }
        [DBColumn("IsDedChrg")]
        public bool IsDedCharge { get; set; }              

    }
}
