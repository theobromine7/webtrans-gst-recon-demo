using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Gdm
{
    public class ConsolidateEwaybillRequest
    {
        
            public string DocRowId { get; set; }
            public string LoginBranchRowId { get; set; }
            public string DocType { get; set; }
            public string CompanyRowId { get; set; }
            public string DepartmentRowId { get; set; }
        
    }
}
