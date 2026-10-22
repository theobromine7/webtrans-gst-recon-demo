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
using System.Text.Json;
using LogisticsCoreApi.DataServices.Transactions.Gdm;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Gdm;

namespace LogisticsCoreApi.DataServices.Domain
{
    public class AppDataService : BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();

            try
            {
                Console.WriteLine(String.Format("Reached landing point of App data service with context '{0}'", oPostData.FlowContext));
                //GdmDataAccess.populateGdmDetailPocoList(new GdmEntity(),new Dictionary<string, string>());
                switch (oPostData.FlowContext)
                {
                    case "getLegacyLoginSessionData":
                        oApiOutputWrap.DataOutPackets.Add("LegacySessionData", AppDataAccess.getLegacyLoginSessionData(oPostData.DataInPackets["LegacySessionId"]));
                        break;

                    default:
                        break;                                                                                                                                                                                                                                                                                                      
                }
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in App Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add(oPostData.FlowContext!, sExceptionMsg);
            }

            return oApiOutputWrap;
        }
    }
}
