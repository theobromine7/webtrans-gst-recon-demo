using Microsoft.AspNetCore.Http;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.BaseDataServices;
using RafaiWFCore.CoreDesign;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataServices.Masters.DocketTAT
{
    public class DocketTATDataService : BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();

            try
            {
                Console.WriteLine(String.Format("Reached landing point of Docket data service with context '{0}'", oPostData.FlowContext));

                switch (oPostData.FlowContext)
                {
                    case "getDocketEntryPageData":
                        oApiOutputWrap.DataOutPackets = DocketTATDataAccess.getEntryPageData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "getDocketEntityGraph":
                        oApiOutputWrap = DocketTATDataAccess.getEntityGraph(oPostData.DataInPackets["EntityRowId"], oPostData.CoreSessionData!);
                        break;
                    case "saveDocketEntityGraph":
                        oApiOutputWrap = DocketTATDataAccess.saveEntityGraphMain(oPostData.DataInPackets["DataEntity"], oPostData.LogisticSessionData!);
                        break;

                    /*   case "GetDocketViewList":
                           oApiOutputWrap = DocketTATDataAccess.GetViewList(oPostData.DataInPackets["Parms"], oPostData.CoreSessionData!);
                           break;*/

                    default:
                        break;
                }
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in Docket TAT API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add(oPostData.FlowContext!, sExceptionMsg);
            }
            return oApiOutputWrap;
        }
    }
}
