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
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.CashMemo;
using LogisticsCoreApi.DataServices.Transactions.CashMemo;
using LogisticsCoreApi.DataServices.Tools;
using Newtonsoft.Json;
using LogisticsCoreApi.DataServices.Transactions.Lhs;


namespace LogisticsCoreApi.DataServices.Transactions.CashMemo
{
    public class CashMemoDataService: BaseUiDataServicesHandler
    {
         public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();

            try
            {
                Console.WriteLine(String.Format("Reached landing point of CashMemo data service with context '{0}'", oPostData.FlowContext));

                switch (oPostData.FlowContext)
                {
                    case "getCashEntryPageData":
                        oApiOutputWrap.DataOutPackets = CashMemoDataAccess.getCashEntryPageData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                       break;

                    case "getBookingChargesByLR":
                        oApiOutputWrap.DataOutPackets = CashMemoDataAccess.getBookingChargesByLR(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                            break;

                    case "CalulateGST":
                        oApiOutputWrap.DataOutPackets = CashMemoDataAccess.CalulateGST(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "GetLRData":
                        oApiOutputWrap.DataOutPackets = CashMemoDataAccess.GetLRData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;

                    case "saveCashEntityGraph":
                        oApiOutputWrap = CashMemoDataAccess.saveCashEntityGraphMain(oPostData.DataInPackets["saveCashEntityGraphMain"], oPostData.CoreSessionData!);
                        break;

                    case "GetCashMemoList":
                        oApiOutputWrap = CashMemoListDataAccess.GetCashMemoList(oPostData.DataInPackets["CashMemoViewListSearchParms"], oPostData.CoreSessionData!);
                        break;
                    case "DeleteCashMemo":
                        oApiOutputWrap = CashMemoDataAccess.DeleteCashMemo(oPostData.DataInPackets["Parms"], oPostData.CoreSessionData!);
                        break;

                    case "CancelCashInvoiceData":
                        oApiOutputWrap = CashMemoDataAccess.CancelCashInvoiceData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "postsavecsapprove":
                        var selectedIds = JsonConvert.DeserializeObject<List<int>>(oPostData.DataInPackets!["SelectedIds"]);
                        oApiOutputWrap = CashMemoDataAccess.PostSaveCsApprove(selectedIds, oPostData.CoreSessionData!);
                        break;
                    case "checkCsApprovalEligibility":
                        var selectedIdsForValidation = JsonConvert.DeserializeObject<List<int>>(oPostData.DataInPackets!["SelectedIds"]);
                        oApiOutputWrap = CashMemoDataAccess.CheckCsApprovalEligibility(selectedIdsForValidation, oPostData.CoreSessionData!);
                        break;
                    case "checkStatus":
                        //string TransactionId = oPostData.DataInPackets["TransactionId"].ToString();
                        oApiOutputWrap = CashMemoDataAccess.CheckPaymentStatus(oPostData.DataInPackets["SearchParms"], oPostData.CoreSessionData!);
                        break;

                    case "updateCsApprovalReceiptDetails":
                        oApiOutputWrap = CashMemoDataAccess.UpdateCsApprovalReceiptDetails(oPostData.DataInPackets!["UpdateParms"], oPostData.CoreSessionData!);
                        break;

                    case "getQRStringData":
                        oApiOutputWrap.DataOutPackets = CashMemoDataAccess.getQRStringData(
                            oPostData.DataInPackets["SearchParms"],
                            oPostData.CoreSessionData!
                        );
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
