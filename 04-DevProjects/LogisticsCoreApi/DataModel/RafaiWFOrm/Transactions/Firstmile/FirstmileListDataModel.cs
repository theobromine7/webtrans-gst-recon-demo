using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Firstmile
{

    internal class FirstmileList
    {
        public int RowId { get; set; }
        public string? FirstmileNumber { get; set; }
        public string? RTONO { get; set; }
        public string? Supervisor { get; set; }

        public string CreateDate { get; set; }
        public string? ConsolidateEwayBills { get; set; }


    }

}
