using LogisticsCoreApi.DataServices.Masters.NewFolder;
using LogisticsCoreApi.DataServices.Transactions.CashMemo;
using Microsoft.AspNetCore.Http;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.BaseDataServices;
using RafaiWFCore.CoreDesign;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataServices.Transactions.WalletRecharge
{
    public class WalletRechargeDataService: BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            try
            {
                Console.WriteLine(String.Format("Reached landing point of Charge Head data service with context '{0}'", oPostData.FlowContext));

                switch (oPostData.FlowContext)
                {
                    case "getEntryPageData":
                        oApiOutputWrap.DataOutPackets = WalletRechargeDataAccess.getEntryPageData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "getEntityGraph":
                        oApiOutputWrap = WalletRechargeDataAccess.getEntityGraph(oPostData.DataInPackets["EntityRowId"], oPostData.CoreSessionData!);
                        break;
                    case "saveEntityGraph":
                        oApiOutputWrap = WalletRechargeDataAccess.saveEntityGraphMain(oPostData.DataInPackets["DataEntity"], oPostData.CoreSessionData!);
                        break;
                    case "checkStatus":
                        //string TransactionId = oPostData.DataInPackets["TransactionId"].ToString();
                        oApiOutputWrap = WalletRechargeDataAccess.CheckPaymentStatus(oPostData.DataInPackets["SearchParms"], oPostData.CoreSessionData!);
                        break;

                    case "getQRStringData":
                        oApiOutputWrap.DataOutPackets = WalletRechargeDataAccess.getQRStringData(
                            oPostData.DataInPackets["SearchParms"],
                            oPostData.CoreSessionData!
                        );
                        break;
                }
            }

            catch (Exception oException)
            {
                string sExceptionMsg = "Error in Charge Head API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add(oPostData.FlowContext!, oException.InnerException.ToString());
            }
            return oApiOutputWrap;
        }
    }
}
