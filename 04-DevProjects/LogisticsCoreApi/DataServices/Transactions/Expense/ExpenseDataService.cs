using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataServices.Transactions.AssetTransfer;
using Microsoft.AspNetCore.Http;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.BaseDataServices;
using RafaiWFCore.CoreDesign;

namespace LogisticsCoreApi.DataServices.Transactions.Expense
{
    public class ExpenseDataService : BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();

            try
            {
                Console.WriteLine(String.Format("Reached landing point of Trip Expense data service with context '{0}'", oPostData.FlowContext));

                switch (oPostData.FlowContext)
                {

                    case "getUploadTrip":
                        oApiOutputWrap = ExpenseDataAccess.getUploadTrip(oPostData.DataInPackets!);
                        break;
                    case "getEntryPageData":
                        oApiOutputWrap.DataOutPackets = ExpenseDataAccess.getEntryPageData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "getEntityGraph":
                        oApiOutputWrap = ExpenseDataAccess.getEntityGraph(oPostData.DataInPackets["EntityRowId"], oPostData.CoreSessionData!);
                        break;
                    case "saveEntityGraph":
                        oApiOutputWrap = ExpenseDataAccess.saveEntityGraphMain(oPostData.DataInPackets["DataEntity"], oPostData.CoreSessionData!);
                        break;

                    default:
                        break;
                }
            }
            catch (Exception pException)
            {
                string sExceptionMsg = "Error in Asset Transfer API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, pException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add(oPostData.FlowContext!, sExceptionMsg);
            }
            return oApiOutputWrap;
        }
    }
}
