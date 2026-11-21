using LogisticsCoreApi.DataServices.Masters.PartyMaster;
using Microsoft.AspNetCore.Http;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.BaseDataServices;
using RafaiWFCore.CoreDesign;

using LogisticsCoreApi.DomainDesign;
namespace LogisticsCoreApi.DataServices.Masters.VendorMaster
{
    public class VendorDataService : BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();

            try
            {
                Console.WriteLine(String.Format("Reached landing point of Party Master data service with context '{0}'", oPostData.FlowContext));

                switch (oPostData.FlowContext)
                {

                    case "getEntryPageData":
                        oApiOutputWrap.DataOutPackets = VendorMasterDataAccess.getEntryPageData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "getEntityGraph":
                        oApiOutputWrap = VendorMasterDataAccess.getEntityGraph(oPostData.DataInPackets["EntityRowId"], oPostData.CoreSessionData!);
                        break;
                    case "saveEntityGraph":
                        oApiOutputWrap = VendorMasterDataAccess.saveEntityGraphMain(oPostData.DataInPackets["DataEntity"], oPostData.CoreSessionData!);
                        break;
                    case "GetVendorSeriesNumber":
                        oApiOutputWrap = VendorMasterDataAccess.GetVendorSeriesNumber(oPostData, oPostData.CoreSessionData!);
                        break;

                    default:
                        break;
                }
            }
            catch (Exception pException)
            {
                oApiOutputWrap = ApiResult.Failed(pException, "Error in Party Master API Service Handler", new Dictionary<string, string>());
                oApiOutputWrap.DataOutPackets[oPostData.FlowContext!] = oApiOutputWrap.ErrorMsg;
            }
            return oApiOutputWrap;
        }
    }
}
