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
using LogisticsCoreApi.DataServices.Transactions.Poc;
using System.Text.Json;
using RafaiWFCore.Utility;



namespace LogisticsCoreApi.DataServices.Transactions.Settlement
{
    public class SettlementDataService: BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();

            try
            {
                Console.WriteLine(String.Format("Reached landing point of Settlement data service with context '{0}'", oPostData.FlowContext));

                switch (oPostData.FlowContext)
                {
                    case "getSettlementEntryPageData":
                        oApiOutputWrap.DataOutPackets = SettlementDataAccess.getSettlementEntryPageData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;

                    case "getTemposheetChallenData":
                        oApiOutputWrap.DataOutPackets = SettlementDataAccess.GetTemposheetChallenData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;

                    case "getGCChallenData":
                        oApiOutputWrap.DataOutPackets = SettlementDataAccess.getGCChallenData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;

                    case "saveSettlementEntityGraph":
                        oApiOutputWrap = SettlementDataAccess.saveSettlementEntityGraphMain(oPostData.DataInPackets["saveSettlementEntityGraph"], oPostData.CoreSessionData!);
                        break;

                    case "GetSettlementList":
                        oApiOutputWrap = SettlementListDataAccess.GetSettlementList(oPostData.DataInPackets["SettlementViewListSearchParms"], oPostData.CoreSessionData!);
                        break;

                    default:
                        break;
                }
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in Settlement API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add(oPostData.FlowContext!, sExceptionMsg);
            }

            return oApiOutputWrap;
        }
    }
}
