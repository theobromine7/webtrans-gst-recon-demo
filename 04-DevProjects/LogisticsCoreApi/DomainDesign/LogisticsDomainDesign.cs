using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading.Tasks;
using RafaiWFCore.CoreDesign;
using RafaiWFOrm.RafaiWFOrm.Design;

namespace LogisticsCoreApi.DomainDesign
{
    public enum GridReportApiContext { RunReportOnly, RunReportAndExportCsv, ExportCsvFromClientData }

    public class LogisticSessionData1 : CoreSessionData
    {
        public ObjectReference LoginBranch { get; set; } = new ObjectReference();
        public ObjectReference LoginAccount { get; set; } = new ObjectReference();
        public ObjectReference LoginDept { get; set; } = new ObjectReference();
        public ObjectReference LoginUser { get; set; } = new ObjectReference();
        public ObjectReference LoginUserAccessClass { get; set; } = new ObjectReference();
        public ObjectReference LoginGodown { get; set; } = new ObjectReference();
        public ObjectReference FinancialYearObj { get; set; } = new ObjectReference();

        public string? FinancialYear { get; set; } = "";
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

    public class BaseBranch
    {
        public string? Code { get; set; }
        public string? Text { get; set; }
        public string? BranchId { get; set; }
        public int ActiveStatus { get; set; }
    }

    public class SiteBranch : BaseBranch
    {
        public string? BranchType { get; set; }
        public string? ControllingBranchCode { get; set; }
        public string? ControllingBranchText { get; set; }
        public int IsLoginUserAssigned { get; set; }
    }

    public class MigrationDataModelStatus
    {
        public string UserAssignedBranches { get; set; } = "0";
        public string Other { get; set; } = "0";
    }

    public class ExternalApiWrap
    {
        public string? authToken { get; set; }
        public string? Context { get; set; }
        public string? ClientCode { get; set; }

        public Dictionary<string, object> Data { get; set; } = new Dictionary<string, object>();

    }

    public class ExternalApiResponse
    {
        public string? Status { get; set; }
        public string? Message { get; set; }
        public Dictionary<string, object> Data { get; set; } = new Dictionary<string, object>();

    }
}