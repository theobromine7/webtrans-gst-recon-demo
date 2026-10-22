using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.DRS
{
    internal class DRSList
    {
        public int RowId { get; set; }
        public string? TemposheetNumber { get; set; }
        public string? RTONO { get; set; }
        public string? Supervisor { get; set; }
   
        public string CreateDate { get; set; }
        public string? ConsolidateEwayBills { get; set; }
        public string? GodownName { get; set; }


    }
}
