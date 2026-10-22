using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataServices.Transactions.Lhs;
using Microsoft.AspNetCore.Http;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.BaseDataServices;
using RafaiWFCore.CoreDesign;

namespace LogisticsCoreApi.DataServices.Transactions.LHSFTL
{
    public class LHSFTLDataService : BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            try
            {
                Console.WriteLine(String.Format("Reached landing point of Lhs data service with context '{0}'", oPostData.FlowContext));

                switch (oPostData.FlowContext)
                {
                    case "getLhsList":
                        oApiOutputWrap.DataOutPackets = LHSFTLDataAcces.getLhsList(oPostData.DataInPackets["LhsViewListSearchParms"], oPostData.CoreSessionData!);
                        break;

                    case "getLhsEntryPageData":
                        oApiOutputWrap.DataOutPackets = LHSFTLDataAcces.getLhsEntryPageData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;

                    case "getGstCalculationData":
                        oApiOutputWrap = LHSFTLDataAcces.getGstCalculationData(oPostData.DataInPackets["getGstCalculationData"]!);
                        break;

                    case "getNewLhsEntityGraph":
                        oApiOutputWrap = LHSFTLDataAcces.getNewLhsEntityGraph(oPostData.CoreSessionData!);
                        break;

                    case "getNewLhsEntryRouteData":
                        oApiOutputWrap = LHSFTLDataAcces.getNewLhsEntryRouteData(oPostData.DataInPackets["NewLhsEntryRouteParms"], oPostData.CoreSessionData!);
                        break;

                    case "applyLhsPurchaseContract":
                        oApiOutputWrap.DataOutPackets = LHSFTLDataAcces.applyLhsPurchaseContract(oPostData.DataInPackets["applyContractParms"], oPostData.CoreSessionData!);
                        break;

                    case "saveLhsEntityGraph":
                        oApiOutputWrap = LHSFTLDataAcces.saveLhsEntityGraphMain(oPostData.DataInPackets["saveLhsEntityGraph"], oPostData.CoreSessionData!);
                        break;

                    /* LHS Approval - approval gate in front of the save path above */
                    case "submitLhsApproval":
                        oApiOutputWrap = LHSFTLDataAcces.submitLhsApproval(oPostData.DataInPackets["LhsApprovalRequest"], oPostData.CoreSessionData!);
                        break;

                    case "getLhsApprovalList":
                        oApiOutputWrap = LHSFTLDataAcces.getLhsApprovalList(oPostData.DataInPackets["LhsApprovalSearch"], oPostData.CoreSessionData!);
                        break;

                    case "getLhsApproval":
                        oApiOutputWrap = LHSFTLDataAcces.getLhsApproval(oPostData.DataInPackets["ApprovalRowId"], oPostData.CoreSessionData!);
                        break;

                    case "decideLhsApproval":
                        oApiOutputWrap = LHSFTLDataAcces.decideLhsApproval(oPostData.DataInPackets["LhsApprovalDecision"], oPostData.CoreSessionData!);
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
