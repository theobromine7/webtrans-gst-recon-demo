using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataServices.Tools;

using LogisticsCoreApi.DataServices.Transactions.PartRequisition;
using LogisticsCoreApi.DataServices.Transactions.ServiceEntry;
using Microsoft.AspNetCore.Http;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.BaseDataServices;
using RafaiWFCore.CoreDesign;

namespace LogisticsCoreApi.DataServices.Transactions.PartRequisition
{
   
    public class PartRequisitionDataService : BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();

            try
            {
                Console.WriteLine($"Reached PartRequision service with context '{oPostData.FlowContext}'");

                switch (oPostData.FlowContext)
                {
                    case "getEntryPageData":
                        oApiOutputWrap.DataOutPackets = PartRequisionDataAccess.getEntryPageData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "getEntityGraph":
                        oApiOutputWrap = PartRequisionDataAccess.getEntityGraph(oPostData.DataInPackets["EntityRowId"], oPostData.CoreSessionData!);
                        break;
                    case "saveEntityGraph":
                        oApiOutputWrap = PartRequisionDataAccess.saveEntityGraphMain(oPostData.DataInPackets["DataEntity"], oPostData.CoreSessionData!);
                        break;
                    case "getEntityGraph_jobcard_for_requisition":
                        oApiOutputWrap = PartRequisionDataAccess.getEntityGraph_jobcard_for_requisition(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;

                    default:
                        Console.WriteLine($"Unknown FlowContext: {oPostData.FlowContext}");
                        break;
                }
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in WorkOrder API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);

                oApiOutputWrap = new ApiOutputWrap()
                {
                    Result = -1,
                    ErrorMsg = sExceptionMsg,
                    DataOutPackets = new Dictionary<string, string>()
                };
                oApiOutputWrap.DataOutPackets.Add(oPostData.FlowContext!, sExceptionMsg);
            }

            return oApiOutputWrap;
        }
    }

}
