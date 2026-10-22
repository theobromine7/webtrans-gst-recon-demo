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
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Gdm;
using Newtonsoft.Json;
using LogisticsCoreApi.DataServices.Masters.DistanceMaster;
using LogisticsCoreApi.DataServices.Transactions.User;

namespace LogisticsCoreApi.DataServices.Masters.DistanceMaster
{
    public class DistanceMasterDataService : BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();

            try
            {

                switch (oPostData.FlowContext)
                {
                    case "getEntryPageData":
                        oApiOutputWrap.DataOutPackets = DistanceMasterDataAccess.getEntryPageData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;

                    case "getEntityGraph":
                        oApiOutputWrap = DistanceMasterDataAccess.getEntityGraph(oPostData.DataInPackets["EntityRowId"], oPostData.DataInPackets["flag"], oPostData.CoreSessionData!);
                        break;

                    case "saveEntityGraphMain":
                        oApiOutputWrap = DistanceMasterDataAccess.saveEntityGraphMain(oPostData.DataInPackets["DataEntity"], oPostData.CoreSessionData!, oPostData.DataInPackets["flag"]);
                        break;

                    //case "GetDistanceList":
                    //    oApiOutputWrap = DistanceMasterDataAccess.GetViewList(oPostData.DataInPackets["DistanceViewListSearchParms"], oPostData.CoreSessionData!);
                    //    break;

                    default:
                        break;
                }
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in Distance API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add(oPostData.FlowContext!, sExceptionMsg);
            }

            return oApiOutputWrap;
        }
    }
}
