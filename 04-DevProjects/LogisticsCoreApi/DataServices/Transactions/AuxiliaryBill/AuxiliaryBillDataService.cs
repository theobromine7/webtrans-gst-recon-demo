
using Microsoft.AspNetCore.Http;
using Newtonsoft.Json;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.BaseDataServices;
using RafaiWFCore.CoreDesign;
using RafaiWFCore.DataModel.Utility;
using RafaiWFCore.Utility;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Design;
using RafaiWFOrm.RafaiWFOrm.Implementation;
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataServices.Transactions.AuxiliaryBill
{
   
   public class AuxiliaryBillDataService : BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();

            try
            {
                Console.WriteLine(String.Format("Reached landing point of AuxiliaryBill data service with context '{0}'", oPostData.FlowContext));

                switch (oPostData.FlowContext)
                {
                    case "getEntryPageData":
                        oApiOutputWrap.DataOutPackets = AuxiliaryBillDataAccess.getEntryPageData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "getBookingChargesByLR":
                       // oApiOutputWrap.DataOutPackets = AuxiliaryBillDataAccess.getBookingChargesByLR(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "CalulateGST":
                        oApiOutputWrap.DataOutPackets = AuxiliaryBillDataAccess.CalulateGST(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "GetLRData":
                        oApiOutputWrap.DataOutPackets = AuxiliaryBillDataAccess.GetLRData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "saveEntityGraph":
                        oApiOutputWrap = AuxiliaryBillDataAccess.saveEntityGraph(oPostData.DataInPackets["saveAuxiliaryBillEntityGraphMain"], oPostData.CoreSessionData!);
                        break;
                    case "GetViewList":
                        oApiOutputWrap = AuxiliaryBillListDataAccess.GetViewList(oPostData.DataInPackets["AuxiliaryBillViewListSearchParms"], oPostData.CoreSessionData!);
                        break;
                    case "CancelAuxiliaryBillData":
                        oApiOutputWrap = AuxiliaryBillDataAccess.CancelAuxiliaryBillData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "RevertAuxiliaryBillData":
                        oApiOutputWrap = AuxiliaryBillDataAccess.RevertAuxiliaryBillData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;


                    default:
                        break;
                }
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in Auxiliary Bill API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add(oPostData.FlowContext!, sExceptionMsg);
            }
            return oApiOutputWrap;
        }

    }
}
