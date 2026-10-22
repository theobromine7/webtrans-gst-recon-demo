using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataServices.Tools;
using LogisticsCoreApi.DataServices.Transactions.Lr;
using LogisticsCoreApi.DataServices.Transactions.JobCard;
using Microsoft.AspNetCore.Http;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.BaseDataServices;
using RafaiWFCore.CoreDesign;

namespace LogisticsCoreApi.DataServices.Transactions.JobCard
{

    public class JobCardDataService : BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();

            try
            {
                Console.WriteLine($"Reached JobCard service with context '{oPostData.FlowContext}'");

                switch (oPostData.FlowContext)
                {
                    case "getEntryPageData":
                        oApiOutputWrap.DataOutPackets = JobCardDataAccess.getEntryPageData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "getEntityGraph":
                        oApiOutputWrap = JobCardDataAccess.getEntityGraph(oPostData.DataInPackets["EntityRowId"], oPostData.CoreSessionData!);
                        break;
                    case "saveEntityGraph":
                        oApiOutputWrap = JobCardDataAccess.saveEntityGraphMain(oPostData.DataInPackets["DataEntity"], oPostData.CoreSessionData!);
                        break;
                    case "getEntityGraph_workorder_for_service":
                        oApiOutputWrap = JobCardDataAccess.getEntityGraph_workorder_for_service(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;

                    default:
                        Console.WriteLine($"Unknown FlowContext: {oPostData.FlowContext}");
                        break;
                }
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in JobCard API Service Handler";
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
