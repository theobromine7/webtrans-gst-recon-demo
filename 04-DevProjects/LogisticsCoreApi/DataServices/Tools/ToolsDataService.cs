using Microsoft.AspNetCore.Http;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.BaseDataServices;
using RafaiWFCore.CoreDesign;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataServices.Tools
{
    internal class ToolsDataService : BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();

            try
            {
                Console.WriteLine(String.Format("Reached landing point of tools data service with context '{0}'", oPostData.FlowContext));

                switch (oPostData.FlowContext)
                {
                    case "getEntryPageData":
                        oApiOutputWrap.DataOutPackets = ToolsDataAccess.getEntryPageData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "GetStoredProcedureData":
                        oApiOutputWrap = ToolsDataAccess.GetStoredProcedureData(oPostData.DataInPackets!["Parms"], oPostData.CoreSessionData!);
                        break;

                    case "executesp":

                        oApiOutputWrap = ToolsDataAccess.ExecuteProcedure(oPostData.DataInPackets!["ProcedureName"], oPostData.DataInPackets!["Parms"], oPostData.CoreSessionData!, bool.Parse(oPostData.DataInPackets!["SendSessionData"]));
                        break;
                    case "executesp_status":

                        oApiOutputWrap = ToolsDataAccess.ExecuteProcedureWithStatus(
                            oPostData.DataInPackets!["ProcedureName"],
                            oPostData.DataInPackets!["Parms"],
                            oPostData.CoreSessionData!,
                            bool.Parse(oPostData.DataInPackets!["SendSessionData"])
                        );

                        break;

                    case "StockUpload":
                        oApiOutputWrap = ToolsDataAccess.StockImport(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;

                    case "VehicleUpload":
                        oApiOutputWrap = ToolsDataAccess.VehicleImport(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;

                    case "BranchUpload":
                        oApiOutputWrap = ToolsDataAccess.BranchUpload(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;

                    case "PartyUpload":
                        oApiOutputWrap = ToolsDataAccess.PartyUpload(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "uploadPOD":
                        oApiOutputWrap = ToolsDataAccess.UploadPOD(oPostData.DataInPackets!, oPostData.LogisticSessionData!).GetAwaiter().GetResult();
                        break;
                    case "GetuploadPOD":
                        oApiOutputWrap = ToolsDataAccess.GetUploadPOD(oPostData.DataInPackets!, oPostData.LogisticSessionData!).GetAwaiter().GetResult();
                        break;
                    case "DeleteUploadPOD":
                        oApiOutputWrap = ToolsDataAccess.DeleteUploadPOD(oPostData.DataInPackets!, oPostData.LogisticSessionData!).GetAwaiter().GetResult();
                        break;
                    case "UploadOTHER":
                        oApiOutputWrap = ToolsDataAccess.UploadOTHER(oPostData.DataInPackets!, oPostData.LogisticSessionData!).GetAwaiter().GetResult();
                        break;
                    case "GetUploadOTHER":
                        oApiOutputWrap = ToolsDataAccess.GetUploadOTHER(oPostData.DataInPackets!, oPostData.LogisticSessionData!).GetAwaiter().GetResult();
                        break;
                    case "DeleteUploadOTHER":
                        oApiOutputWrap = ToolsDataAccess.DeleteUploadOTHER(oPostData.DataInPackets!, oPostData.LogisticSessionData!).GetAwaiter().GetResult();
                        break;

                    default:
                        break;
                }
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in Tools API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add(oPostData.FlowContext!, oException.InnerException.ToString());
            }

            return oApiOutputWrap;
        }
    }
}

