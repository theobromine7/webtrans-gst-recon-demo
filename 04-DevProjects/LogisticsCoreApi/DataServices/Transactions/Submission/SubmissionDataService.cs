
using Microsoft.AspNetCore.Http;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.BaseDataServices;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Submission;
using RafaiWFCore.CoreDesign;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;



namespace LogisticsCoreApi.DataServices.Transactions.Submission
{
    public class SubmissionDataService: BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();

            try
            {
                Console.WriteLine(String.Format("Reached landing point of Submission data service with  '{0}'", oPostData.FlowContext));

                switch(oPostData.FlowContext)
                {
                    case "getEntryPageData":
                        oApiOutputWrap.DataOutPackets = SubmissionDataAccess.getEntryPageData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;

                    case "saveEntityGraph":
                        oApiOutputWrap = SubmissionDataAccess.saveSubmissionEntityGraphMain(oPostData.DataInPackets["saveEntityGraph"], oPostData.CoreSessionData!);
                        break;

                    case "GetViewList":
                        oApiOutputWrap = SubmissionListDataAccess.GetSubmissionList(oPostData.DataInPackets["SubmissionViewListSearchParms"], oPostData.CoreSessionData!);
                        break;

                    default:
                        break;

                }

            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in Submission Api Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add(oPostData.FlowContext!, sExceptionMsg);
                 
            }
             
            return oApiOutputWrap;

        }
    }
}
