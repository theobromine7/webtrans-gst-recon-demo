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
using Newtonsoft.Json;
using RafaiWFCore.Utility;
using LogisticsCoreApi.DataServices.Transactions.Lhs;

namespace LogisticsCoreApi.DataServices.Transactions.FleetLhs
{
    public class FleetLhsDataService : BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            ApiLogService.writeApiLog(LogType.Debug, "FleetLhsDataService 01", JsonConvert.SerializeObject(oPostData));

            try
            {
                switch (oPostData.FlowContext)
                {
                    //case "getFleetLhsList":
                    //    break;
                    case "getFleetLhsList":
                        oApiOutputWrap.DataOutPackets = FleetLhsDataAccess.getFleetLhsList(oPostData.DataInPackets["LhsViewListSearchParms"], oPostData.CoreSessionData!);
                        break;

                    case "getFleetLhsEntryPageData":
                        oApiOutputWrap.DataOutPackets = FleetLhsDataAccess.getFleetLhsEntryPageData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;

                    case "saveFleetLhsEntityGraph":
                        oApiOutputWrap = FleetLhsDataAccess.saveFleetLhsEntityGraphMain(oPostData.DataInPackets["saveFleetLhsEntity"], oPostData.CoreSessionData!);
                        break;

                    default:
                        break;
                }
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in Fleet Lhs API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add(oPostData.FlowContext!, sExceptionMsg);
            }

            return oApiOutputWrap;
        }

    }
}
