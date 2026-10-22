using LogisticsCoreApi.DataServices.Transactions.GRN;
using LogisticsCoreApi.DataServices.Transactions.RepairReceive;
using Microsoft.AspNetCore.Http;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.BaseDataServices;
using RafaiWFCore.CoreDesign;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataServices.Transactions.RepairReceive
{
    public class RepairReceiveDataService : BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            try
            {
                Console.WriteLine(String.Format("Reached landing point of Lhs data service with context '{0}'", oPostData.FlowContext));

                switch (oPostData.FlowContext)
                {
                    case "getEntryPageData":
                        oApiOutputWrap.DataOutPackets = RepairReceiveDataAccess.getEntryPageData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "getrEntityGraph":
                        oApiOutputWrap = RepairReceiveDataAccess.getEntityGraph(oPostData.DataInPackets["EntityRowId"], oPostData.CoreSessionData!);
                        break;
                    case "saveEntity":
                        oApiOutputWrap = RepairReceiveDataAccess.saveEntityGraphMain(oPostData.DataInPackets["DataEntity"], oPostData.CoreSessionData!);
                        break;
                    //case "getPurchaseList":
                    //        oApiOutputWrap.DataOutPackets = RepairReceiveDataAccess.getPurchaseOrderList(oPostData.DataInPackets["ViewListSearchParms"], oPostData.CoreSessionData!);
                    //    break;                 

                    //case "getGstCalculationData":
                    //    oApiOutputWrap = RepairReceiveDataAccess.getGstCalculationData(oPostData.DataInPackets["getGstCalculationData"]!);
                    //    break;

                    case "getRADetailsForRepairReceive":
                        oApiOutputWrap = RepairReceiveDataAccess.getRADetailsForRepairReceive(oPostData.DataInPackets["sInputData"], oPostData.CoreSessionData!);
                        break;

                    default:
                        break;
                }
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in  API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add(oPostData.FlowContext!, sExceptionMsg);
            }

            return oApiOutputWrap;
        }


    }
}
