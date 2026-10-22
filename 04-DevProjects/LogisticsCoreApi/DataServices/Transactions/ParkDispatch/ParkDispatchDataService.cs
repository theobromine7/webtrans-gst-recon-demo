
using LogisticsCoreApi.DataServices.Transactions.LAR;
using Microsoft.AspNetCore.Http;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.BaseDataServices;
using RafaiWFCore.CoreDesign;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataServices.Transactions.ParkDispatch
{
    public class ParkDispatchDataService : BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();

            try
            {
                Console.WriteLine(String.Format("Reached landing point of ParkDispatch data service with context '{0}'", oPostData.FlowContext));

                switch (oPostData.FlowContext)
                {
                    case "GetPArkDispatchList":
                         oApiOutputWrap.DataOutPackets = ParkDispatchDataAccess.GetPArkDispatchList(oPostData.DataInPackets!,oPostData.CoreSessionData!);
                        break;
                    case "UpdateParkLHSGraphMain":
                        oApiOutputWrap = ParkDispatchDataAccess.UpdateParkLHSGraphMain(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;

                    case "UpdateDISPATCHEDLHSGraphMain":
                        oApiOutputWrap = ParkDispatchDataAccess.UpdateDISPATCHEDLHSGraphMain(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;

                    case "CheckSequesnceLHSPARK":
                        oApiOutputWrap = ParkDispatchDataAccess.CheckSequesnce_LHS_PARK(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;

                    case "CheckLHSGDMClosed":
                        oApiOutputWrap = ParkDispatchDataAccess.CheckLHSGDMClosed(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;


                    default:
                        break;
                }
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in ParkDispatch API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add(oPostData.FlowContext!, sExceptionMsg);
            }

            return oApiOutputWrap;
        }
    }
}
