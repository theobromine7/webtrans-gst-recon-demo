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


namespace LogisticsCoreApi.DataServices.Transactions.BranchVasuli
{
    public class BranchVasuliDataService : BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            try
            {
                Console.WriteLine(String.Format("Reached landing point of Lhs data service with context '{0}'", oPostData.FlowContext));

                switch (oPostData.FlowContext)

                {
                    //case "cloneEntityGraph":
                    //    oApiOutputWrap.DataOutPackets = BranchVasuliDataAccess.getCloneEntityGraph(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                    //    break;
                    //case "getLhsList":
                    //    oApiOutputWrap.DataOutPackets = BranchVasuliDataAccess.getLhsList(oPostData.DataInPackets["LhsViewListSearchParms"], oPostData.CoreSessionData!);
                    //    break;

                    case "getEntryPageData":
                        oApiOutputWrap.DataOutPackets = BranchVasuliDataAccess.getEntryPageData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;

                    //case "getGstCalculationData":
                    //    oApiOutputWrap = BranchVasuliDataAccess.getGstCalculationData(oPostData.DataInPackets["getGstCalculationData"]!);
                    //    break;

                    case "getEntityGraph":
                        oApiOutputWrap = BranchVasuliDataAccess.getEntityGraph(oPostData.DataInPackets["EntityRowId"],oPostData.CoreSessionData!);
                        break;

                    //case "getNewLhsEntryRouteData":
                    //    oApiOutputWrap = BranchVasuliDataAccess.getNewLhsEntryRouteData(oPostData.DataInPackets["NewLhsEntryRouteParms"], oPostData.CoreSessionData!);
                    //    break;

                    //case "applyLhsPurchaseContract":
                    //    oApiOutputWrap.DataOutPackets = BranchVasuliDataAccess.applyLhsPurchaseContract(oPostData.DataInPackets["applyContractParms"], oPostData.CoreSessionData!);
                    //    break;

                    case "saveEntityGraph":
                       oApiOutputWrap = BranchVasuliDataAccess.saveEntityGraphMain(oPostData.DataInPackets["DataEntity"], oPostData.CoreSessionData!);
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
