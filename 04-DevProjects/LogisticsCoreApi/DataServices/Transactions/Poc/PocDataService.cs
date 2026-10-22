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
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Poc;
using System.Text.Json;
using RafaiWFCore.Utility;

namespace LogisticsCoreApi.DataServices.Transactions.Poc
{
    public class PocDataService : BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            int nEntityRowId = 0;  string sExceptionMsg = "";
            try {

                Console.WriteLine(String.Format("Reached landing point of POC data service with context '{0}',{1}", oPostData.FlowContext, JsonSerializer.Serialize(oPostData.CoreSessionData)));
                switch (oPostData.FlowContext)
                {
                    case "checkSessionBehavior":
                        oApiOutputWrap.DataOutPackets.Add(oPostData.FlowContext, String.Format("Session Keys = {0}",oHttpContext.Session.Keys.ToArray()));
                        break;
                    case "checkCrudReadPoc":
                        nEntityRowId = Int32.Parse(oPostData.DataInPackets["RowId"]);
                        oApiOutputWrap.DataOutPackets.Add(oPostData.FlowContext, PocDataAccess.example2RafaiWFOrmRead(nEntityRowId));
                        break;
                    case "checkCrudInsertPoc":
                        oApiOutputWrap.DataOutPackets.Add(oPostData.FlowContext, PocDataAccess.example3RafaiWFOrmInsert());
                        break;
                    case "checkCrudEntitySavePoc":
                        nEntityRowId = Int32.Parse(oPostData.DataInPackets["EntityRowId"]);
                        oApiOutputWrap.DataOutPackets.Add(oPostData.FlowContext, PocDataAccess.example4RafaiWFOrmEntityCrud(nEntityRowId));
                        break;
                    case "checkGdmEntityGraph":
                        nEntityRowId = Int32.Parse(oPostData.DataInPackets["nEntityRowId"]);
                        oApiOutputWrap.DataOutPackets.Add(oPostData.FlowContext,
                            JsonSerializer.Serialize(PocDataAccess.getGdmEntityGraph(nEntityRowId)));
                        break;

                    case "getAppDropdownPoc":
                        string sAppListRefNames = oPostData.DataInPackets["AppListRefNames"];
                        oApiOutputWrap.DataOutPackets.Add(oPostData.FlowContext, 
                            JsonSerializer.Serialize(UtilityDataAccess.getPageDropdownLists(sAppListRefNames)));
                        break;

                    default:
                        break;
                }
            } catch (Exception oException) {
                sExceptionMsg = String.Format("Exception Occured {0}\n{1}", oException.Message, oException.StackTrace);
                ApiLogService.writeApiLog(LogType.Exception, "Exception at server", sExceptionMsg);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add(oPostData.FlowContext!, sExceptionMsg);
            }

            return oApiOutputWrap;
        }

        private static string example1DemoSessionBehavior(HttpContext oHttpContext)
        {
            string sSessionValue = ""; string sRetValue = "";
            int nSessionKeys = oHttpContext.Session.Keys.ToArray().Length;
            
            if (nSessionKeys < 1) {
                oHttpContext.Session.SetString("SessionStartTime", DateTime.Now.ToString("yyyy-MM-dd T HH:mm:ss.fffffff"));
            } else {
                sSessionValue = oHttpContext.Session.GetString("SessionStartTime")!;
            }
            sRetValue = string.Format("Time, Session id, Session Keys Count, Session Data '{0}', '{1}', '{2}', '{3}'",
                        DateTime.Now.ToString("yyyy-MM-dd T HH:mm:ss.fffffff"),
                        oHttpContext.Session.Id, nSessionKeys, sSessionValue);
            return sRetValue;
        } 
    }
}
