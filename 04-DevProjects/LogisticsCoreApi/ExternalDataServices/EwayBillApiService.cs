using System;
using System.Linq;
using Microsoft.AspNetCore.Http;
using Microsoft.Data.SqlClient;
using Microsoft.Extensions.Configuration;
using RafaiWFCore.ApiLogger;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using LogisticsCoreApi.DomainDesign;
using EwayBillUtility.Core.Models;
using LogisticsCoreApi.ExternalDataModel;

namespace LogisticsCoreApi.ExternalDataServices
{
    /* Helpers for the /api/ExternalAPI E-Way Bill endpoints (EwayBillUtility.Core integration) */
    public static class EwayBillApiService
    {
        /* Common pipeline for every E-Way Bill endpoint except GetEwayBill:
         * access key -> payload check -> GSTIN resolve -> provider call -> raw json strip */
        public static object executeOperation<TData, TResult>(
            HttpRequest oHttpRequest,
            IConfiguration oConfiguration,
            ExternalEwayBillApiRequest<TData> oApiRequest,
            string sOperationName,
            Func<TData?, EwayBillRequestContext, EwayBillResponse<TResult>> fnOperation,
            bool lRequiresData = true) where TData : class
        {
            if (!isValidAccessKey(oHttpRequest, oConfiguration, oApiRequest.authToken))
            {
                return createEwayBillFailure("", "AccessDenied", "Invalid Access Key, Access Denied.", sOperationName);
            }
            if (lRequiresData && oApiRequest.Data == null)
            {
                return createEwayBillFailure("", "ValidationError", "'Data' is required.", sOperationName);
            }

            try
            {
                string sGstin = resolveGstin(oApiRequest.Gstin, oApiRequest.StateRowId);
                if (string.IsNullOrEmpty(sGstin))
                {
                    return createEwayBillFailure("", "ValidationError", "'Gstin' or a valid 'StateRowId' is required.", sOperationName);
                }

                EwayBillRequestContext oContext = createRequestContext(sGstin, oApiRequest.StateRowId, oApiRequest.CompanyCode, oApiRequest.ProviderCode);
                EwayBillResponse<TResult> oResponse = fnOperation(oApiRequest.Data, oContext);
                return stripRawJson(oResponse, oApiRequest.IncludeRawJson);
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog($"Exception in {sOperationName}()", oException);
                return createEwayBillFailure("", "InternalError", "Internal API Exception.", sOperationName);
            }
        }

        public static bool isValidAccessKey(HttpRequest oHttpRequest, IConfiguration oConfiguration, string? sBodyToken)
        {
            string sExternalAPIKey = oConfiguration["ExternalAPIKey"];
            string? sToken = sBodyToken;
            if (oHttpRequest.Headers.TryGetValue("AccessKey", out var tokenValues))
            {
                sToken = tokenValues.FirstOrDefault();
            }
            return !string.IsNullOrEmpty(sToken) && sToken == sExternalAPIKey;
        }

        /* Gstin wins; when only StateRowId is passed the GSTIN comes from TBL_STATEWISEUSERDATA */
        public static string resolveGstin(string? sGstin, long? nStateRowId)
        {
            string sRetGstin = (sGstin ?? "").Trim();
            if (string.IsNullOrEmpty(sRetGstin) && nStateRowId.HasValue)
            {
                sRetGstin = getGstinByStateRowId(nStateRowId.Value);
            }
            return sRetGstin;
        }

        public static EwayBillRequestContext createRequestContext(string sGstin, long? nStateRowId, string? sCompanyCode, string? sProviderCode)
        {
            return new EwayBillRequestContext
            {
                Gstin = sGstin,
                StateRowId = nStateRowId,
                CompanyCode = sCompanyCode ?? "",
                ProviderCode = sProviderCode ?? "",
                RequestedBy = "ExternalAPI"
            };
        }

        /* Authenticate result carries the live provider token / SEK - never hand those out, only status + expiry */
        public static EwayBillResponse<object> toSafeAuthResponse(EwayBillResponse<AuthTokenInfo> oAuthResponse)
        {
            return new EwayBillResponse<object>
            {
                IsSuccess = oAuthResponse.IsSuccess,
                ProviderCode = oAuthResponse.ProviderCode,
                OperationName = oAuthResponse.OperationName,
                StatusCode = oAuthResponse.StatusCode,
                StatusDescription = oAuthResponse.StatusDescription,
                ErrorCode = oAuthResponse.ErrorCode,
                ErrorMessage = oAuthResponse.ErrorMessage,
                RequestDateTime = oAuthResponse.RequestDateTime,
                ResponseDateTime = oAuthResponse.ResponseDateTime,
                DurationMs = oAuthResponse.DurationMs,
                Data = oAuthResponse.Data == null ? null : new
                {
                    oAuthResponse.Data.ProviderCode,
                    oAuthResponse.Data.Gstin,
                    oAuthResponse.Data.ExpiryDate
                }
            };
        }

        public static string getGstinByStateRowId(long nStateRowId)
        {
            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            using (SqlCommand oSqlCmd = new SqlCommand(
                "select top (1) replace(ltrim(rtrim(GSTIN)), nchar(160), '') from TBL_STATEWISEUSERDATA " +
                "where try_convert(bigint, STATEROW_ID) = @StateRowId order by id", oSqlConn))
            {
                oSqlCmd.Parameters.AddWithValue("@StateRowId", nStateRowId);
                oSqlConn.Open();
                return Convert.ToString(oSqlCmd.ExecuteScalar()) ?? "";
            }
        }

        public static EwayBillResponse<T> stripRawJson<T>(EwayBillResponse<T> oResponse, bool lIncludeRawJson)
        {
            if (!lIncludeRawJson)
            {
                oResponse.RawRequestJson = "";
                oResponse.RawResponseJson = "";
            }
            return oResponse;
        }

        public static EwayBillResponse<object> createEwayBillFailure(string sEwayBillNo, string sErrorCode, string sErrorMessage, string sOperationName = "GetEwayBill")
        {
            return new EwayBillResponse<object>
            {
                IsSuccess = false,
                OperationName = sOperationName,
                EwayBillNo = sEwayBillNo,
                StatusCode = sErrorCode,
                StatusDescription = sErrorMessage,
                ErrorCode = sErrorCode,
                ErrorMessage = sErrorMessage,
                RequestDateTime = DateTime.UtcNow,
                ResponseDateTime = DateTime.UtcNow
            };
        }
    }
}
