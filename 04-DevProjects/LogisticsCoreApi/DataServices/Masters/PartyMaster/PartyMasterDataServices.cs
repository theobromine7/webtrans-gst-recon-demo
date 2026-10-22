using LogisticsCoreApi.ExternalDataServices;
using Microsoft.AspNetCore.Http;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.BaseDataServices;
using RafaiWFCore.CoreDesign;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataServices.Masters.PartyMaster
{
    public class PartyMasterDataServices : BaseUiDataServicesHandler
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
                        oApiOutputWrap.DataOutPackets = PartyMasterDataAccess.getEntryPageData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "getEntityGraph":
                        oApiOutputWrap = PartyMasterDataAccess.getEntityGraph(oPostData.DataInPackets["EntityRowId"], oPostData.CoreSessionData!);
                        break;
                    case "saveEntityGraph":
                        oApiOutputWrap = PartyMasterDataAccess.saveEntityGraphMain(oPostData.DataInPackets["DataEntity"], oPostData.CoreSessionData!);
                        break;
                    case "GetCorporateCustomerCode":
                        oApiOutputWrap = PartyMasterDataAccess.GetCorporateCustomerCode(oPostData, oPostData.CoreSessionData!);
                        break;
                    case "Get_PartyDetailsByGstNo":
                        oApiOutputWrap = PartyDetails.Get_PartyDetailsByGstNoAsync(oPostData).GetAwaiter().GetResult();
                        break;
                    case "Get_AreaDetailsByPincode":
                        oApiOutputWrap = PartyDetails.Get_AreaDetailsByPincodeAsync(oPostData).GetAwaiter().GetResult();
                        break;
                    default:
                        break;
                }
            }
            catch (Exception pException)
            {
                string sExceptionMsg = "Error in Party Master API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, pException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add(oPostData.FlowContext!, sExceptionMsg);
            }
            return oApiOutputWrap;
        }
    }
}
