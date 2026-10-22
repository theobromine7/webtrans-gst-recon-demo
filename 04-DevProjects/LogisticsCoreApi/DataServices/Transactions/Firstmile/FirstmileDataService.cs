using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataServices.Transactions.DRS;
using Microsoft.AspNetCore.Http;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.BaseDataServices;
using RafaiWFCore.CoreDesign;

namespace LogisticsCoreApi.DataServices.Transactions.Firstmile
{
    public class FirstmileDataService : BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();

            try
            {
                Console.WriteLine(String.Format("Reached landing point of CashMemo data service with context '{0}'", oPostData.FlowContext));

                switch (oPostData.FlowContext)
                {
                    case "getFirstmileEntryPageData":
                        oApiOutputWrap.DataOutPackets = FirstmileDataAccess.getEntryPageData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;

                    case "getBookingChargesByLR":
                        oApiOutputWrap.DataOutPackets = FirstmileDataAccess.getBookingChargesByLR(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "GetLRData":
                        oApiOutputWrap.DataOutPackets = FirstmileDataAccess.GetLRData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;

                    case "getExtendedInfoForScannedGcs":
                        oApiOutputWrap = FirstmileDataAccess.getExtendedInfoForScannedGcs(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;

                    case "saveFirstmileEntityGraphMain":
                        oApiOutputWrap = FirstmileDataAccess.saveEntityGraphMain(oPostData.DataInPackets["saveFirstmileEntityGraphMain"], oPostData.CoreSessionData!);
                        break;

                    case "GetFirstmileList":
                        oApiOutputWrap = FirstmileListDataAccess.GetList(oPostData.DataInPackets["ViewListSearchParms"], oPostData.CoreSessionData!);
                        break;

                    default:
                        break;
                }
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in Firstmile API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add(oPostData.FlowContext!, sExceptionMsg);
            }

            return oApiOutputWrap;
        }

    }
}
