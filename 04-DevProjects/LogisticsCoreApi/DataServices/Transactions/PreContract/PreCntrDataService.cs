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
using RafaiWFCore.Utility;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.PerContract;

using Newtonsoft.Json;

namespace LogisticsCoreApi.DataServices.Transactions.PreContract
{
    public class PreCntrDataService : BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();

            try
            {
                Console.WriteLine(String.Format("Reached landing point of Pre Cntr data service with context '{0}'", oPostData.FlowContext));

                switch (oPostData.FlowContext)
                {
                    case "getPreCntrEntryPageData":
                        oApiOutputWrap.DataOutPackets = PreCntrDataAccess.getPreContractEntryPageData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;

                    case "savePreCntrEntityGraph":
                        oApiOutputWrap = PreCntrDataAccess.savePreCntrEntityGraphMain(oPostData.DataInPackets["savePreCntrEntityGraph"], oPostData.CoreSessionData!);
                        break;

                    case "GetPreCntrList":
                        oApiOutputWrap = PreCntrListDataAccess.GetPreCntrList(oPostData.DataInPackets["PreCntrViewListSearchParms"], oPostData.CoreSessionData!);
                        break;

                    case "GetPartyHistoryList":
                        oApiOutputWrap = PreCntrDataAccess.GetPartyHistoryList(oPostData.DataInPackets["PreCntrPartyHistorySearchParms"], oPostData.CoreSessionData!);
                        break;

                    default:
                        break;
                }
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in Pre Cntr API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add(oPostData.FlowContext!, sExceptionMsg);
            }

            return oApiOutputWrap;
        }
    }
}
