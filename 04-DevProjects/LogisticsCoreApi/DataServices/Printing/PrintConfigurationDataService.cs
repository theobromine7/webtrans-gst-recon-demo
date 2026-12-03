using Microsoft.AspNetCore.Http;
using Newtonsoft.Json;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.BaseDataServices;
using RafaiWFCore.CoreDesign;
using System;
using System.Collections.Generic;

namespace LogisticsCoreApi.DataServices.Printing
{
    public class PrintConfigurationDataService : BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            try
            {
                switch (oPostData.FlowContext)
                {
                    case "getPrintConfigurationList":
                        return PrintConfigurationDataAccess.GetConfigurationList(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                    case "getPrintConfiguration":
                        return PrintConfigurationDataAccess.GetConfiguration(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                    case "savePrintConfiguration":
                        return PrintConfigurationDataAccess.SaveConfiguration(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                    case "getPrintConfigurationVersions":
                        return PrintConfigurationDataAccess.GetConfigurationVersions(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                    case "duplicatePrintConfiguration":
                        return PrintConfigurationDataAccess.DuplicateConfiguration(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                    case "restorePrintConfigurationVersion":
                        return PrintConfigurationDataAccess.RestoreConfigurationVersion(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                    case "publishPrintConfiguration":
                        return PrintConfigurationDataAccess.PublishConfiguration(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                    case "getPrintProcedureMetadata":
                        return PrintConfigurationDataAccess.GetProcedureMetadata(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                    case "inspectPrintProcedure":
                        return PrintConfigurationDataAccess.InspectProcedure(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                    case "getPrintDocument":
                        return PrintConfigurationDataAccess.GetPrintDocument(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                    default:
                        return new ApiOutputWrap
                        {
                            Result = -1,
                            ErrorMsg = "Unsupported print configuration operation.",
                            DataOutPackets = new Dictionary<string, string>()
                        };
                }
            }
            catch (Exception oException)
            {
                const string sLogMessage = "Error in print configuration API service.";
                ApiLogService.writeExceptionApiLog(sLogMessage, oException);
                string sMessage = oException is ArgumentException || oException is InvalidOperationException
                    ? oException.Message
                    : sLogMessage;
                return new ApiOutputWrap
                {
                    Result = -1,
                    ErrorMsg = sMessage,
                    DataOutPackets = new Dictionary<string, string>
                    {
                        [oPostData.FlowContext ?? "PrintConfiguration"] = oException.Message
                    }
                };
            }
        }
    }
}
