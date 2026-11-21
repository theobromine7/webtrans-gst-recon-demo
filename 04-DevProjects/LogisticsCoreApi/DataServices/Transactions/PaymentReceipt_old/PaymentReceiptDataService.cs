using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RafaiWFCore.BaseDataServices;
using RafaiWFCore.CoreDesign;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Http.Extensions;
using Microsoft.AspNetCore.Mvc;
using RafaiWFOrm;
using System.Linq.Expressions;
using RafaiWFCore.ApiLogger;
using LogisticsCoreApi.DataServices.Transactions.Poc;
using System.Text.Json;
using RafaiWFCore.Utility;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Gdm;
using Newtonsoft.Json;

namespace LogisticsCoreApi.DataServices.Transactions.PaymentReceipt_old
{
    public class PaymentReceiptDataService : BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();

            try
            {
                Console.WriteLine(String.Format("Reached landing point of Bill receipt data service with context '{0}'", oPostData.FlowContext));

                switch (oPostData.FlowContext)
                {
                    case "getEntryPageData":
                        oApiOutputWrap.DataOutPackets = PaymentReceiptDataAccess.getEntryPageData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;

                    case "saveEntityGraphpayment":
                        oApiOutputWrap = PaymentReceiptDataAccess.saveEntityGraphMain(oPostData.DataInPackets["DataEntity"], oPostData.CoreSessionData!);
                        break;

                    case "GetViewList":
                        oApiOutputWrap = PaymentReceiptDataAccess.GetViewList(oPostData.DataInPackets["ViewListSearchParms"], oPostData.CoreSessionData!);
                        break;
                    case "getReceiptList":
                        oApiOutputWrap.DataOutPackets = PaymentReceiptDataAccess.getReceiptList(oPostData.DataInPackets["Parms"], oPostData.CoreSessionData!);
                        break;

                    default:
                        break;
                }
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in BillReceipt API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add(oPostData.FlowContext!, sExceptionMsg);
            }

            return oApiOutputWrap;
        }
    }
}