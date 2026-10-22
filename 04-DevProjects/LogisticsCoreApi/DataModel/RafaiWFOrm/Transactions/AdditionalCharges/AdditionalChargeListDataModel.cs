using System;
using System.Collections.Generic;
using RafaiWFOrm.RafaiWFOrm.Design;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.AdditionalCharges
{
    internal class AdditionalChargeList
    {
        public int RowId { get; set; }

        public string CreateDate { get; set; }

        public string DocNo { get; set; }

        public string Vendor { get; set; }

        public string Remark { get; set; }
    }
}
