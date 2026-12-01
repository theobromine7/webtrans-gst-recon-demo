using Microsoft.AspNetCore.Http;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.BaseDataServices;
using RafaiWFCore.CoreDesign;

namespace LogisticsCoreApi.DataServices.Masters.UiFieldConfiguration
{
    public class UiFieldConfigurationDataService : BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            try
            {
                switch (oPostData.FlowContext)
                {
                    case "getPageData":
                        return UiFieldConfigurationDataAccess.getPageData();
                    case "saveConfiguration":
                        return UiFieldConfigurationDataAccess.saveConfiguration(
                            oPostData.DataInPackets!["OriginalComponentKey"],
                            oPostData.DataInPackets!["Configuration"]);
                    default:
                        return new ApiOutputWrap
                        {
                            Result = -1,
                            ErrorMsg = "Unsupported UI field configuration operation.",
                            DataOutPackets = new Dictionary<string, string>()
                        };
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("UiFieldConfigurationDataService", oException);
                return new ApiOutputWrap
                {
                    Result = -1,
                    ErrorMsg = oException.Message,
                    DataOutPackets = new Dictionary<string, string>()
                };
            }
        }
    }
}

