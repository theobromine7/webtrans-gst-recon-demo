using Microsoft.AspNetCore.Http;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.BaseDataServices;
using RafaiWFCore.CoreDesign;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

using LogisticsCoreApi.DomainDesign;
namespace LogisticsCoreApi.DataServices.Masters.VehicleTAT
{
    public class VehiclemasterDataService : BaseUiDataServicesHandler
    {

        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();

            try
            {
                Console.WriteLine(String.Format("Reached landing point of Vehicle data service with context '{0}'", oPostData.FlowContext));

                switch (oPostData.FlowContext)
                {
                    case "getVehicleEntryPageData":
                        oApiOutputWrap.DataOutPackets = VehiclemasterDataAccess.getEntryPageData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "getVehicleEntityGraph":
                        oApiOutputWrap = VehiclemasterDataAccess.getEntityGraph(oPostData.DataInPackets["EntityRowId"], oPostData.CoreSessionData!);
                        break;
                    case "saveVehicleEntityGraph":
                        oApiOutputWrap = VehiclemasterDataAccess.saveEntityGraphMain(oPostData.DataInPackets["DataEntity"], oPostData.CoreSessionData!);
                        break;

                    /*   case "GetViewList":
                           oApiOutputWrap = VehiclemasterDataAccess.GetViewList(oPostData.DataInPackets["Parms"], oPostData.CoreSessionData!);
                           break;*/

                    default:
                        break;
                }
            }
            catch (Exception oException)
            {
                oApiOutputWrap = ApiResult.Failed(oException, "Error in Vehicle API Service Handler", new Dictionary<string, string>());
                oApiOutputWrap.DataOutPackets[oPostData.FlowContext!] = oApiOutputWrap.ErrorMsg;
            }
            return oApiOutputWrap;
        }
    }
}
