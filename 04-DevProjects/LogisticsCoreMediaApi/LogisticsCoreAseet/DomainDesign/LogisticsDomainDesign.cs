using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RafaiWFCore.CoreDesign;

namespace LogisticsCoreAseet.DomainDesign
{
    public class LogisticSessionData : CoreSessionData
    {
        public CoreObjectReference LoginBranch { get; set; } = new CoreObjectReference();
        public CoreObjectReference LoginAccount { get; set; } = new CoreObjectReference();
        public CoreObjectReference LoginDept { get; set; } = new CoreObjectReference();
        public CoreObjectReference LoginUser { get; set; } = new CoreObjectReference();
        public CoreObjectReference LoginUserAccessClass { get; set; } = new CoreObjectReference();
        public CoreObjectReference LoginGodown { get; set; } = new CoreObjectReference();
        public CoreObjectReference? FinancialYear { get; set; } = new CoreObjectReference();
        public Dictionary<string, string> CustomData { get; set; } = new Dictionary<string, string>();
    }

    public class DataSaveInfo
    {
        public string? SaveMsg { get; set; } = "";
        public string? DocRowId { get; set; } = "";
        public string? DocEntityId { get; set; } = "";
        public string? SavedDataEntity { get; set; } = "";
        public string? SaveMoreInfo { get; set; } = "";
    }  
}
