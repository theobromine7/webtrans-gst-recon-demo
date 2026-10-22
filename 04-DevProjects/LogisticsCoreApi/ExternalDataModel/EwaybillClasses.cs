using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.ExternalDataModel
{

    /* Request for /api/ExternalAPI/GetEwayBill
     * Mode: "get" (default) = always fetch from provider and save into tbl_EWAYBILLNOS
     *       "validate"      = check tbl_EWAYBILLNOS first, hit provider only when not found
     * Either Gstin or StateRowId is required; Gstin is resolved from TBL_STATEWISEUSERDATA when only StateRowId is passed */
    public class ExternalEwayBillRequest
    {
        public string? authToken { get; set; }
        public string? EwayBillNo { get; set; }
        public string? Gstin { get; set; }
        public long? StateRowId { get; set; }
        public string? CompanyCode { get; set; }
        public string? ProviderCode { get; set; }
        public string? Mode { get; set; }
        public bool IncludeRawJson { get; set; }
    }

    /* Common request for all other /api/ExternalAPI E-Way Bill endpoints
     * Gstin / StateRowId / CompanyCode / ProviderCode select the provider config (same rules as ExternalEwayBillRequest)
     * Data carries the operation payload - an EwayBillUtility.Core request model (GenerateEwayBillRequest, CancelEwayBillRequest, ...) */
    public class ExternalEwayBillApiRequest<TData> where TData : class
    {
        public string? authToken { get; set; }
        public string? Gstin { get; set; }
        public long? StateRowId { get; set; }
        public string? CompanyCode { get; set; }
        public string? ProviderCode { get; set; }
        public bool IncludeRawJson { get; set; }
        public TData? Data { get; set; }
    }
}
