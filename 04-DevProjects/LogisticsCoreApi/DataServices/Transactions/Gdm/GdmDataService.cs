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

namespace LogisticsCoreApi.DataServices.Transactions.Gdm
{
    public class GdmDataService : BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();

            try
            {
                Console.WriteLine(String.Format("Reached landing point of Gdm data service with context '{0}'", oPostData.FlowContext));

                switch (oPostData.FlowContext)
                {
                    case "getGdmEntryPageData":
                        oApiOutputWrap.DataOutPackets = GdmDataAccess.getGdmEntryPageData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;

                    case "getExtendedInfoForScannedGcs":
                        oApiOutputWrap = GdmDataAccess.getExtendedInfoForScannedGcs(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;

                    case "getReportingBranchesForSelectingGcs":
                        oApiOutputWrap = GdmDataAccess.getReportingBranchesForSelectingGcs(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;

                    case "getNewGdmEntityGraph":
                        oApiOutputWrap = GdmDataAccess.getNewGdmEntityGraph(oPostData.CoreSessionData!);
                        break;

                    case "getLhsNoToLinkGdm":
                        oApiOutputWrap = GdmDataAccess.getLhsNoToLinkGdm(oPostData.DataInPackets["LhsNoParms"]);
                        break;

                    case "isGdmRoutesConfigured":
                        oApiOutputWrap = GdmDataAccess.isGdmRoutesConfigured(oPostData.DataInPackets["GdmRoutesParms"]);
                        break;

                    case "saveGdmEntityGraph":
                        oApiOutputWrap = GdmDataAccess.saveGdmEntityGraphMain(oPostData.DataInPackets["saveGdmEntityGraph"], oPostData.CoreSessionData!);
                        break;
                        
                    case "GetGDMList":
                        oApiOutputWrap = GDMListDataAccess.GetGDMList(oPostData.DataInPackets["GdmViewListSearchParms"], oPostData.CoreSessionData!);
                        break;                        

                    default:
                        break;
                }
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in Gdm API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add(oPostData.FlowContext!, sExceptionMsg);
            }

            return oApiOutputWrap;
        }
    }
}
