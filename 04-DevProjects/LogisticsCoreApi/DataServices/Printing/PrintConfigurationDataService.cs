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
                const string sMessage = "Error in print configuration API service.";
                ApiLogService.writeExceptionApiLog(sMessage, oException);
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
