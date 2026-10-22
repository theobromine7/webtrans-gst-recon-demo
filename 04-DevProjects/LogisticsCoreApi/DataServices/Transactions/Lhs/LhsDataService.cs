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
using LogisticsCoreApi.DataServices.Transactions.Gdm;

namespace LogisticsCoreApi.DataServices.Transactions.Lhs
{
    public class LhsDataService : BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            try
            {
                Console.WriteLine(String.Format("Reached landing point of Lhs data service with context '{0}'", oPostData.FlowContext));

                switch (oPostData.FlowContext)

                {
                    case "cloneEntityGraph":
                        oApiOutputWrap.DataOutPackets = LhsDataAccess.getCloneEntityGraph(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "getLhsList":
                        oApiOutputWrap.DataOutPackets = LhsDataAccess.getLhsList(oPostData.DataInPackets["LhsViewListSearchParms"], oPostData.CoreSessionData!);
                        break;

                    case "getLhsEntryPageData":
                        oApiOutputWrap.DataOutPackets = LhsDataAccess.getLhsEntryPageData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;

                    case "getGstCalculationData":
                        oApiOutputWrap = LhsDataAccess.getGstCalculationData(oPostData.DataInPackets["getGstCalculationData"]!);
                        break;

                    case "getNewLhsEntityGraph":
                        oApiOutputWrap = LhsDataAccess.getNewLhsEntityGraph(oPostData.CoreSessionData!);
                        break;

                    case "getNewLhsEntryRouteData":
                        oApiOutputWrap = LhsDataAccess.getNewLhsEntryRouteData(oPostData.DataInPackets["NewLhsEntryRouteParms"], oPostData.CoreSessionData!);
                        break;

                    case "applyLhsPurchaseContract":
                        oApiOutputWrap.DataOutPackets = LhsDataAccess.applyLhsPurchaseContract(oPostData.DataInPackets["applyContractParms"], oPostData.CoreSessionData!);
                        break;

                    case "saveLhsEntityGraph":
                        oApiOutputWrap = LhsDataAccess.saveLhsEntityGraphMain(oPostData.DataInPackets["saveLhsEntityGraph"], oPostData.CoreSessionData!);
                        break;

                    case "checktraqo":
                        string lhsNo = oPostData.DataInPackets["LhsNo"].ToString();
                        oApiOutputWrap = LhsDataAccess.SaveLhsEntityGraphMain2(lhsNo, oPostData.CoreSessionData!);
                        break;
                    case "getLhsListAdvance":
                        oApiOutputWrap.DataOutPackets = LhsDataAccess.getLhsListAdvance(oPostData.DataInPackets["LhsViewListSearchParms"], oPostData.CoreSessionData!);
                        break;


                    default:
                        break;
                }
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in Lhs API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add(oPostData.FlowContext!, sExceptionMsg);
            }

            return oApiOutputWrap;
        }

    }
}
