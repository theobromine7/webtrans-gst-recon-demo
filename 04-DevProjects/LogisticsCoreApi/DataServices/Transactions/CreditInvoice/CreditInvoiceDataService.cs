using RafaiWFCore.BaseDataServices;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RafaiWFCore.CoreDesign;
using Microsoft.AspNetCore.Http;
using RafaiWFCore.ApiLogger;
using Microsoft.AspNetCore.Http.Extensions;
using Microsoft.AspNetCore.Mvc;
using RafaiWFOrm;
using LogisticsCoreApi.DataServices.Transactions.Poc;
using System.Linq.Expressions;
using System.Linq;
using System.Text.Json;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.CreditInvoice;
using LogisticsCoreApi.DataServices.Transactions.CreditInvoice;
using RafaiWFCore.Utility;
using System.Threading.Tasks;



namespace LogisticsCoreApi.DataServices.Transactions.CreditInvoice
{
   public class CreditInvoiceDataService: BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();

            try
            {
                Console.WriteLine(String.Format("Reached landing point of CreditInvoice data service with context '{0}'", oPostData.FlowContext));

                switch (oPostData.FlowContext)
                {
                    case "getEntryPageData":
                        oApiOutputWrap.DataOutPackets = CreditInvoiceDataAccess.getEntryPageData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "getBookingChargesByLR":
                        oApiOutputWrap.DataOutPackets = CreditInvoiceDataAccess.getBookingChargesByLR(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "CalulateGST":
                        oApiOutputWrap.DataOutPackets = CreditInvoiceDataAccess.CalulateGST(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "GetLRData":
                        oApiOutputWrap.DataOutPackets = CreditInvoiceDataAccess.GetLRData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "saveEntityGraph":
                        oApiOutputWrap = CreditInvoiceDataAccess.saveEntityGraph(oPostData.DataInPackets["saveCreditInvoiceEntityGraphMain"], oPostData.CoreSessionData!);
                        break;
                    case "GetViewList":
                        oApiOutputWrap = CreditInvoiceListDataAccess.GetViewList(oPostData.DataInPackets["CreditInvoiceViewListSearchParms"], oPostData.CoreSessionData!);
                        break;
                    case "CancelCreditInvoiceData":
                        oApiOutputWrap = CreditInvoiceDataAccess.CancelCreditInvoiceData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "RevertCreditInvoiceData":
                        oApiOutputWrap = CreditInvoiceDataAccess.RevertCreditInvoiceData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;

                    
                    default:
                        break;
                }
            }
            catch (Exception oException) 
            {
                string sExceptionMsg = "Error in CreditInvoice API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add(oPostData.FlowContext!, sExceptionMsg);
            }  
            return oApiOutputWrap;
        }

    }
}
