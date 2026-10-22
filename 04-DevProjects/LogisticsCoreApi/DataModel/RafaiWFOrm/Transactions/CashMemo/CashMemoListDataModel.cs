using RafaiWFOrm.RafaiWFOrm.Design;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.CashMemo
{
    internal class CashMemoList
    {      
        public int RowId { get; set; }
        public string? InvoiceNo { get; set; }
        public string? CustomerName { get; set; }
        public string? ModeofReceipt { get; set; }
        public string? Remark { get; set; }
        public string? CreateDate { get; set; }
        public string? Status { get; set; }
        public string? StatusRef { get; set; }
        public string? DrsNo { get; set; }

    }
}
