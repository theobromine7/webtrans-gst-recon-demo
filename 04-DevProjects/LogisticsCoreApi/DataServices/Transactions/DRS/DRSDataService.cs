
using LogisticsCoreApi.DataServices.Transactions.Gdm;
using Microsoft.AspNetCore.Http;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.BaseDataServices;
using RafaiWFCore.CoreDesign;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataServices.Transactions.DRS
{
    public class DRSDataService : BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();

            try
            {
                Console.WriteLine(String.Format("Reached landing point of CashMemo data service with context '{0}'", oPostData.FlowContext));

                switch (oPostData.FlowContext)
                {
                    case "getDRSEntryPageData":
                        oApiOutputWrap.DataOutPackets = DRSDataAccess.getDRSEntryPageData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                       break;

                    case "getBookingChargesByLR":
                        oApiOutputWrap.DataOutPackets = DRSDataAccess.getBookingChargesByLR(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "GetLRData":
                        oApiOutputWrap.DataOutPackets = DRSDataAccess.GetLRData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;

                    case "getExtendedInfoForScannedGcs":
                        oApiOutputWrap = DRSDataAccess.getExtendedInfoForScannedGcs(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;

                    case "saveDRSEntityGraphMain":
                        oApiOutputWrap = DRSDataAccess.saveDRSEntityGraphMain(oPostData.DataInPackets["saveDRSEntityGraphMain"], oPostData.CoreSessionData!);
                        break;

                    case "GetDRSList":
                        oApiOutputWrap = DRSListDataAccess.GetDRSList(oPostData.DataInPackets["DRSViewListSearchParms"], oPostData.CoreSessionData!);
                        break;

                    default:
                        break;
                }
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in CashMemo API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add(oPostData.FlowContext!, sExceptionMsg);
            }

            return oApiOutputWrap;
        }
    }
}
