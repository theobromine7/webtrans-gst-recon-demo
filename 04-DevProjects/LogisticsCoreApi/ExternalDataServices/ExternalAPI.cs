using System;
using System.Collections.Generic;
using System.Data;
using Microsoft.Data.SqlClient;
using System.Linq;
using System.Text;
using System.Text.Json;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.ManageUser;
using LogisticsCoreApi.DomainDesign;
using LogisticsCoreApi.ExternalDataModel;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.Configuration;
using Microsoft.IdentityModel.Tokens;
using RafaiWFCore.ApiLogger;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Implementation;
using Newtonsoft.Json.Linq;
using RafaiWFCore.CoreDesign;
using RestSharp;
using RafaiWFOrm.RafaiWFOrm.Design;
using Newtonsoft.Json;
using JsonNet = Newtonsoft.Json;
using EwayBillUtility.Core.Abstractions;
using EwayBillUtility.Core.Models;


namespace LogisticsCoreApi.ExternalDataServices
{
    public class ExternalAPI : Controller
    {
        private readonly IConfiguration _configuration;
        private readonly IEwayBillService _ewayBillService;

        public ExternalAPI(IConfiguration configuration, IEwayBillService ewayBillService)
        {
            _configuration = configuration;
            _ewayBillService = ewayBillService;
        }

        [ActionName("common")]
        [HttpPost]
        public ExternalApiResponse CommonApi(ExternalApiWrap oExternalApiWrap)
        {
            SqlDataReader? oSqlReader = null;
            SqlConnection? oSqlConn = null;
            string jsonRequest = System.Text.Json.JsonSerializer.Serialize(oExternalApiWrap);
            string jsonResponse = "";
            string? exceptionMessage = null;
            ExternalApiResponse oResponse = new ExternalApiResponse();

            string sExternalAPIKey = _configuration["ExternalAPIKey"];
            if (Request.Headers.TryGetValue("AccessKey", out var tokenValues))
            {
                oExternalApiWrap.authToken = tokenValues.FirstOrDefault();
            }
            if (string.IsNullOrEmpty(oExternalApiWrap.authToken) || oExternalApiWrap.authToken != sExternalAPIKey)
            {
                oResponse.Status = "404";
                oResponse.Message = "Invalid Access Key, Access Denied.";
                return oResponse;
            }

            try
            {
                oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn);
                using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_genericInputData", oSqlConn))
                {
                    oSqlCmd.CommandType = CommandType.StoredProcedure;

                    string jsonData = System.Text.Json.JsonSerializer.Serialize(oExternalApiWrap);

                    oSqlCmd.Parameters.AddWithValue("@Context", oExternalApiWrap.Context ?? "");
                    oSqlCmd.Parameters.AddWithValue("@Data", jsonData);

                    oSqlConn.Open();
                    oSqlReader = oSqlCmd.ExecuteReader();
                }

                oResponse.Status = "1";
                oResponse.Message = "Order Processed Succefully";
                oResponse.Data = new Dictionary<string, object>();
                oResponse.Data.Add("OrderId", "I0000" + new Random().Next().ToString());

            }
            catch (Exception oException)
            {
                oResponse.Status = "-1";
                oResponse.Message = "Internal API Exception.";
                ApiLogService.writeExceptionApiLog("Exception in GenericInput()", oException);
                return oResponse;

            }
            finally
            {
                oSqlReader?.Close();
                oSqlConn?.Close();
            }

            return oResponse;
        }

        [ActionName("DocTracking")]
        [HttpPost]
        public Dictionary<string, object> DocTracking(Dictionary<string, string> oPageDataSpec)
        {
            SqlDataReader? oSqlReader = null;
            SqlConnection? oSqlConn = null;

            Dictionary<string, object> oResponse = new Dictionary<string, object>();

            try
            {
                // Validate DocID
                if (!oPageDataSpec.ContainsKey("LrId") || string.IsNullOrWhiteSpace(oPageDataSpec["LrId"]))
                {
                    oResponse["IsSuccess"] = "FALSE";
                    oResponse["Message"] = "'LrId' is Null.";
                    return oResponse;
                }

                string docId = oPageDataSpec["LrId"];
                List<Dictionary<string, object>> trackingList = new List<Dictionary<string, object>>();

                oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn);
                using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_DocTracking", oSqlConn))
                {
                    oSqlCmd.CommandType = CommandType.StoredProcedure;
                    oSqlCmd.Parameters.AddWithValue("@DocID", docId);

                    oSqlConn.Open();
                    oSqlReader = oSqlCmd.ExecuteReader();

                    while (oSqlReader.Read())
                    {
                        Dictionary<string, object> row = new Dictionary<string, object>();

                        for (int i = 0; i < oSqlReader.FieldCount; i++)
                        {
                            string columnName = oSqlReader.GetName(i);
                            object value = oSqlReader.GetValue(i);

                            row[columnName] = value;
                        }

                        trackingList.Add(row);
                    }
                }

                oResponse["IsSuccess"] = "TRUE";
                oResponse["Message"] = "Success";
                oResponse["TrackingList"] = trackingList;
            }
            catch (Exception ex)
            {
                oResponse["IsSuccess"] = "FALSE";
                oResponse["Message"] = "Internal Server Error";
                oResponse["Error"] = ex.Message;
                ApiLogService.writeExceptionApiLog("Exception in DocTracking()", ex);
            }
            finally
            {
                oSqlReader?.Close();
                oSqlConn?.Close();
            }

            return oResponse;
        }
         [ActionName("ICICICCallbackRequest")]
        [HttpPost]
        public Dictionary<string, object> ICICICCallbackRequest(ICICICCallbackRequest callbackRequest)
        {
            Dictionary<string, object> response = new Dictionary<string, object>();

            try
            {
                string jsonEntity = System.Text.Json.JsonSerializer.Serialize(callbackRequest);

                const string insertSql = @"
             INSERT INTO dbo.Tbl_ICICICCallbackRequest_Log
             (
                 JsonEntity,
                 CreatedOn
             )
             VALUES
             (
                 @JsonEntity,
                 @CreatedOn
             );";

                using (SqlConnection sqlConnection = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                using (SqlCommand sqlCommand = new SqlCommand(insertSql, sqlConnection))
                {
                    sqlCommand.Parameters.Add("@JsonEntity", SqlDbType.NVarChar, -1).Value = jsonEntity;
                    sqlCommand.Parameters.Add("@CreatedOn", SqlDbType.DateTime2).Value = DateTime.Now;

                    sqlConnection.Open();
                    sqlCommand.ExecuteNonQuery();
                }

                response = ICICIUPICallbackService.Process(callbackRequest, _configuration);
            }
            catch (Exception ex)
            {
                response["IsSuccess"] = false;
                response["Message"] = ex is InvalidOperationException
                    ? ex.Message
                    : "Internal server error while processing ICICI callback request.";
                response["RequestId"] = callbackRequest?.requestId ?? string.Empty;
                ApiLogService.writeExceptionApiLog("Exception in ICICICCallbackRequest()", ex);
            }

            return response;
        }
        //[ActionName("ICICICCallbackRequest")]
        //[HttpPost]
        //public Dictionary<string, object> ICICICCallbackRequest(ICICICCallbackRequest callbackRequest)
        //{
        //    Dictionary<string, object> response = new Dictionary<string, object>();

        //    try
        //    {
        //        string jsonEntity = System.Text.Json.JsonSerializer.Serialize(callbackRequest);

        //        const string insertSql = @"
        //     INSERT INTO dbo.Tbl_ICICICCallbackRequest_Log
        //     (
        //         JsonEntity,
        //         CreatedOn
        //     )
        //     VALUES
        //     (
        //         @JsonEntity,
        //         @CreatedOn
        //     );";

        //        using SqlConnection sqlConnection = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn);
        //        using SqlCommand sqlCommand = new SqlCommand(insertSql, sqlConnection);

        //        sqlCommand.Parameters.Add("@JsonEntity", SqlDbType.NVarChar, -1).Value = jsonEntity;
        //        sqlCommand.Parameters.Add("@CreatedOn", SqlDbType.DateTime2).Value = DateTime.Now;

        //        sqlConnection.Open();
        //        int rowsInserted = sqlCommand.ExecuteNonQuery();

        //        response["IsSuccess"] = rowsInserted == 1;
        //        response["Message"] = rowsInserted == 1
        //            ? "ICICI callback request logged successfully."
        //            : "ICICI callback request was not logged.";
        //        response["RequestId"] = callbackRequest.requestId ?? string.Empty;
        //    }
        //    catch (Exception ex)
        //    {
        //        response["IsSuccess"] = false;
        //        response["Message"] = "Internal server error while logging ICICI callback request.";
        //        ApiLogService.writeExceptionApiLog("Exception in ICICICCallbackRequest()", ex);
        //    }

        //    return response;
        //}

        [ActionName("GetEwayBill")]
        [HttpPost]
        public object GetEwayBill(ExternalEwayBillRequest oEwayBillRequest)
        {
            string sMode = string.IsNullOrWhiteSpace(oEwayBillRequest.Mode) ? "get" : oEwayBillRequest.Mode.Trim().ToLower();
            string sEwayBillNo = (oEwayBillRequest.EwayBillNo ?? "").Trim();

            if (!EwayBillApiService.isValidAccessKey(Request, _configuration, oEwayBillRequest.authToken))
            {
                return EwayBillApiService.createEwayBillFailure(sEwayBillNo, "AccessDenied", "Invalid Access Key, Access Denied.");
            }

            if (sMode != "get" && sMode != "validate")
            {
                return EwayBillApiService.createEwayBillFailure(sEwayBillNo, "ValidationError", "Mode must be 'get' or 'validate'.");
            }
            if (string.IsNullOrEmpty(sEwayBillNo))
            {
                return EwayBillApiService.createEwayBillFailure(sEwayBillNo, "ValidationError", "'EwayBillNo' is required.");
            }

            try
            {
                string sGstin = EwayBillApiService.resolveGstin(oEwayBillRequest.Gstin, oEwayBillRequest.StateRowId);
                if (string.IsNullOrEmpty(sGstin))
                {
                    return EwayBillApiService.createEwayBillFailure(sEwayBillNo, "ValidationError", "'Gstin' or a valid 'StateRowId' is required.");
                }

                EwayBillRequestContext oContext = EwayBillApiService.createRequestContext(sGstin, oEwayBillRequest.StateRowId, oEwayBillRequest.CompanyCode, oEwayBillRequest.ProviderCode);
                GetEwayBillRequest oGetRequest = new GetEwayBillRequest { EwayBillNo = sEwayBillNo };

                if (sMode == "validate")
                {
                    EwayBillResponse<EwayBillValidationResult> oValidateResponse = _ewayBillService.ValidateEwayBillNo(oGetRequest, oContext);
                    return EwayBillApiService.stripRawJson(oValidateResponse, oEwayBillRequest.IncludeRawJson);
                }

                EwayBillResponse<EwayBillDetails> oGetResponse = _ewayBillService.GetEwayBill(oGetRequest, oContext);
                return EwayBillApiService.stripRawJson(oGetResponse, oEwayBillRequest.IncludeRawJson);
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in GetEwayBill()", oException);
                return EwayBillApiService.createEwayBillFailure(sEwayBillNo, "InternalError", "Internal API Exception.");
            }
        }

        /* Forces a fresh provider token (saved to tbl_EWB_AuthToken); response carries only status + expiry, never the token */
        [ActionName("Authenticate")]
        [HttpPost]
        public object Authenticate(ExternalEwayBillApiRequest<object> oApiRequest)
        {
            return EwayBillApiService.executeOperation(Request, _configuration, oApiRequest, "Authenticate",
                (oData, oContext) => EwayBillApiService.toSafeAuthResponse(_ewayBillService.Authenticate(oContext)), lRequiresData: false);
        }

        [ActionName("GenerateEwayBill")]
        [HttpPost]
        public object GenerateEwayBill(ExternalEwayBillApiRequest<GenerateEwayBillRequest> oApiRequest)
        {
            return EwayBillApiService.executeOperation(Request, _configuration, oApiRequest, "GenerateEwayBill",
                (oData, oContext) => _ewayBillService.GenerateEwayBill(oData!, oContext));
        }

        [ActionName("CancelEwayBill")]
        [HttpPost]
        public object CancelEwayBill(ExternalEwayBillApiRequest<CancelEwayBillRequest> oApiRequest)
        {
            return EwayBillApiService.executeOperation(Request, _configuration, oApiRequest, "CancelEwayBill",
                (oData, oContext) => _ewayBillService.CancelEwayBill(oData!, oContext));
        }

        [ActionName("ExtendValidity")]
        [HttpPost]
        public object ExtendValidity(ExternalEwayBillApiRequest<ExtendValidityRequest> oApiRequest)
        {
            return EwayBillApiService.executeOperation(Request, _configuration, oApiRequest, "ExtendValidity",
                (oData, oContext) => _ewayBillService.ExtendValidity(oData!, oContext));
        }

        [ActionName("UpdateVehicle")]
        [HttpPost]
        public object UpdateVehicle(ExternalEwayBillApiRequest<UpdateVehicleRequest> oApiRequest)
        {
            return EwayBillApiService.executeOperation(Request, _configuration, oApiRequest, "UpdateVehicle",
                (oData, oContext) => _ewayBillService.UpdateVehicle(oData!, oContext));
        }

        [ActionName("GenerateConsolidatedEwayBill")]
        [HttpPost]
        public object GenerateConsolidatedEwayBill(ExternalEwayBillApiRequest<GenerateConsolidatedEwayBillRequest> oApiRequest)
        {
            return EwayBillApiService.executeOperation(Request, _configuration, oApiRequest, "GenerateConsolidatedEwayBill",
                (oData, oContext) => _ewayBillService.GenerateConsolidatedEwayBill(oData!, oContext));
        }

        [ActionName("GetConsolidatedEwayBill")]
        [HttpPost]
        public object GetConsolidatedEwayBill(ExternalEwayBillApiRequest<GetConsolidatedEwayBillRequest> oApiRequest)
        {
            return EwayBillApiService.executeOperation(Request, _configuration, oApiRequest, "GetConsolidatedEwayBill",
                (oData, oContext) => _ewayBillService.GetConsolidatedEwayBill(oData!, oContext));
        }

        [ActionName("RegenerateConsolidatedEwayBill")]
        [HttpPost]
        public object RegenerateConsolidatedEwayBill(ExternalEwayBillApiRequest<RegenerateConsolidatedEwayBillRequest> oApiRequest)
        {
            return EwayBillApiService.executeOperation(Request, _configuration, oApiRequest, "RegenerateConsolidatedEwayBill",
                (oData, oContext) => _ewayBillService.RegenerateConsolidatedEwayBill(oData!, oContext));
        }

        [ActionName("RejectEwayBill")]
        [HttpPost]
        public object RejectEwayBill(ExternalEwayBillApiRequest<RejectEwayBillRequest> oApiRequest)
        {
            return EwayBillApiService.executeOperation(Request, _configuration, oApiRequest, "RejectEwayBill",
                (oData, oContext) => _ewayBillService.RejectEwayBill(oData!, oContext));
        }

        [ActionName("GetGstinDetails")]
        [HttpPost]
        public object GetGstinDetails(ExternalEwayBillApiRequest<GetGstinDetailsRequest> oApiRequest)
        {
            return EwayBillApiService.executeOperation(Request, _configuration, oApiRequest, "GetGstinDetails",
                (oData, oContext) => _ewayBillService.GetGstinDetails(oData!, oContext));
        }

        [ActionName("GetEwayBillsForTransporter")]
        [HttpPost]
        public object GetEwayBillsForTransporter(ExternalEwayBillApiRequest<GetEwayBillsForTransporterRequest> oApiRequest)
        {
            return EwayBillApiService.executeOperation(Request, _configuration, oApiRequest, "GetEwayBillsForTransporter",
                (oData, oContext) => _ewayBillService.GetEwayBillsForTransporter(oData!, oContext));
        }

        [ActionName("UpdateTransporter")]
        [HttpPost]
        public object UpdateTransporter(ExternalEwayBillApiRequest<UpdateTransporterRequest> oApiRequest)
        {
            return EwayBillApiService.executeOperation(Request, _configuration, oApiRequest, "UpdateTransporter",
                (oData, oContext) => _ewayBillService.UpdateTransporter(oData!, oContext));
        }



    }
}
