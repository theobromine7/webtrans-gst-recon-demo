using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Settlement
{
    internal class SettlementList
    {
        public int RowId { get; set; }
        public string? SettlementNo { get; set; }
        public string? SettlementBy{ get; set; }
        public string? CreateDate { get; set; }
        public string? drsno { get; set; }
        public string? Supervisor { get; set; }

        public string? GodownName { get; set; }
        public string? DrsGodownName { get; set; }
        public string? isfinal { get; set; }
        public string? PaymentMode { get; set; }
        public string? PartyOrSupervisor { get; set; }
        public string? TransactionNo { get; set; }
        public int TotalMatched { get; set; }

    }
}
