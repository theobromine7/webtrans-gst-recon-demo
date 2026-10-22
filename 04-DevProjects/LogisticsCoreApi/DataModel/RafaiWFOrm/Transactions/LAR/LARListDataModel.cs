using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.LAR
{
    public class LARList
    {
        public int RowId { get; set; }
        public string? LARNo { get; set; }
        public string? GDMNo { get; set; }
        public string? Unloader { get; set; }
        public string? Supervisor { get; set; }
        public string? CreateDate { get; set; }
        public string? LhsNo { get; set; }
        public string? VehicleNo { get; set; }

    }
}
