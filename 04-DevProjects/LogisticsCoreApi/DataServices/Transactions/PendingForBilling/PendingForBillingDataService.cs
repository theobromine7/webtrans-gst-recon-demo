using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.PendingForBilling;
using LogisticsCoreApi.DataServices.Transactions.PendingForBilling;
using Microsoft.AspNetCore.Http;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.BaseDataServices;
using RafaiWFCore.CoreDesign;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataServices.Transactions.PendingForBilling
{
    public class PendingForBillingDataService : BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            try
            {
                Console.WriteLine(String.Format("Reached landing point of PendingForBilling data service with context '{0}'", oPostData.FlowContext));

                switch (oPostData.FlowContext)
                {

                    case "getEntryPageData":
                        oApiOutputWrap.DataOutPackets = PendingForBillingDataAccess.getEntryPageData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "CalulateGST":
                        oApiOutputWrap.DataOutPackets = PendingForBillingDataAccess.CalulateGST(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "getPendingBillList":
                        oApiOutputWrap.DataOutPackets = PendingForBillingDataAccess.getPendingBillList(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "getBookingChargestLRWise":
                        oApiOutputWrap.DataOutPackets = PendingForBillingDataAccess.getBookingChargestLRWise(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "SaveBookingChargestLRWise":
                        oApiOutputWrap = PendingForBillingDataAccess.SaveBookingChargestLRWise(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "GenerateBulkBill":
                        oApiOutputWrap = PendingForBillingDataAccess.GenerateBulkBill(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;

                    default:
                        break;
                }
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in PendingForBilling API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add(oPostData.FlowContext!, sExceptionMsg);
            }
            return oApiOutputWrap;
        }
    }
}
