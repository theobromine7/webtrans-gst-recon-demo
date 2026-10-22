 using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.CreditInvoice
{
    internal class CreditInvoiceList
    {

        public int RowId { get; set; }
        public string? InvoiceNo { get; set; }
        public string? CustomerName { get; set; }
        public string? Status { get; set; }
        public string? StatusRef { get; set; }
        public string? CreateDate { get; set; }
        public string? TaxableAmount { get; set; }
        public string? GstCalculation { get; set; }
        public string? TotalAmount { get; set; }
        public string? TransportMode { get; set; }
        public string? LRIds { get; set; }
        public string ? PrintPath { get; set; }
        public string ? PartyGstNo { get; set; }
        public string ? RecoveryPerson { get; set; }


    }
}
