using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using Microsoft.AspNetCore.Http;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.BaseDataServices;
using RafaiWFCore.CoreDesign;

namespace LogisticsCoreApi.DataServices.Masters.TDS
{
  
    public class TDSDataService : BaseUiDataServicesHandler    {

        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            try
            {
                Console.WriteLine(String.Format("Reached landing point of TDSEntry data service with context '{0}'", oPostData.FlowContext));

                switch (oPostData.FlowContext)
                {
                    case "getTDSEntryPageData":
                        oApiOutputWrap.DataOutPackets = TDSDataAccess.getTDSEntryPageData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "getTDSEntityGraph":
                        oApiOutputWrap = TDSDataAccess.getTDSEntityGraph(oPostData.DataInPackets["EntityRowId"], oPostData.CoreSessionData!);
                        break;
                    case "saveTDSEntityGraph":
                        oApiOutputWrap = TDSDataAccess.saveTDSEntityGraphMain(oPostData.DataInPackets["DataEntity"], oPostData.CoreSessionData!);
                        break;

                }
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in TDS API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add(oPostData.FlowContext!, oException.InnerException.ToString());
            }
            return oApiOutputWrap;
        }

    }
}
