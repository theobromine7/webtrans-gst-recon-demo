using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataServices.Transactions.CreditRecovery;
using Microsoft.AspNetCore.Http;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.BaseDataServices;
using RafaiWFCore.CoreDesign;


namespace LogisticsCoreApi.DataServices.Transactions.LoadingSheet
{
    public class LoadingSheetDataService : BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();

            try
            {
                Console.WriteLine(String.Format("Reached landing point of CashMemo data service with context '{0}'", oPostData.FlowContext));

                switch (oPostData.FlowContext)
                {

                    case "getEntryPageData":
                        oApiOutputWrap.DataOutPackets = LoadingSheetDataAccess.getEntryPageData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "getEntityGraph":
                        oApiOutputWrap = LoadingSheetDataAccess.getEntityGraph(oPostData.DataInPackets["EntityRowId"], oPostData.CoreSessionData!);
                        break;
                    case "saveEntityGraph":
                        oApiOutputWrap = LoadingSheetDataAccess.saveEntityGraphMain(oPostData.DataInPackets["DataEntity"], oPostData.CoreSessionData!);
                        break;
                    case "GetViewList":
                        oApiOutputWrap = LoadingSheetDataAccess.GetViewList(oPostData.DataInPackets["CreditInvoiceViewListSearchParms"], oPostData.CoreSessionData!);
                        break;
                    //case "GetViewList":
                    //    oApiOutputWrap = RouteDataAccess.GetViewList(oPostData.DataInPackets["Parms"], oPostData.CoreSessionData!);
                    //    break;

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
