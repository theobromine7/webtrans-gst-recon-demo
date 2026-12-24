using System;
using System.Collections.Generic;
using Microsoft.AspNetCore.Http;
using RafaiWFCore.BaseDataServices;
using RafaiWFCore.CoreDesign;
using LogisticsCoreApi.DomainDesign;

namespace LogisticsCoreApi.DataServices.Reconciliation
{
    /// <summary>
    /// TDS reconciliation data service. Registered as ComponentId 'LGT_RECON_TDS'
    /// in AppGlobalConfigData and reached through api/UiFlowDispatcher/Main.
    /// </summary>
    public class TdsReconciliationDataService : BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            var oPackets = oPostData.DataInPackets ?? new Dictionary<string, string>();
            try
            {
                switch (oPostData.FlowContext)
                {
                    case "getTdsReconPageData":
                        oApiOutputWrap.DataOutPackets = TdsReconciliationDataAccess.getTdsReconPageData(oPackets, oPostData.CoreSessionData!);
                        oApiOutputWrap.Result = 1;
                        break;
                    case "getTdsReconImportList":
                        oApiOutputWrap.DataOutPackets = TdsReconciliationDataAccess.getTdsReconImportList(oPackets, oPostData.CoreSessionData!);
                        oApiOutputWrap.Result = 1;
                        break;
                    case "refreshTdsReconBook":
                        oApiOutputWrap = TdsReconciliationDataAccess.refreshTdsReconBook(oPackets, oPostData.CoreSessionData!);
                        break;
                    case "importTdsReconFile":
                        oApiOutputWrap = TdsReconciliationDataAccess.importTdsReconFile(oPackets, oPostData.CoreSessionData!);
                        break;
                    case "runTdsReconMatch":
                        oApiOutputWrap = TdsReconciliationDataAccess.runTdsReconMatch(oPackets, oPostData.CoreSessionData!);
                        break;
                    case "runTdsReconExceptionAgent":
                        oApiOutputWrap = TdsReconciliationDataAccess.runTdsReconExceptionAgent(oPackets, oPostData.CoreSessionData!);
                        break;
                    case "getTdsReconExceptionQueue":
                        oApiOutputWrap = TdsReconciliationDataAccess.getTdsReconExceptionQueue(oPackets, oPostData.CoreSessionData!);
                        break;
                    case "getTdsReconWorkbench":
                        oApiOutputWrap = TdsReconciliationDataAccess.getTdsReconWorkbench(oPackets, oPostData.CoreSessionData!);
                        break;
                    case "getTdsReconDashboard":
                        oApiOutputWrap = TdsReconciliationDataAccess.getTdsReconDashboard(oPackets, oPostData.CoreSessionData!);
                        break;
                    case "saveTdsReconDecision":
                        oApiOutputWrap = TdsReconciliationDataAccess.saveTdsReconDecision(oPackets, oPostData.CoreSessionData!);
                        break;
                    default:
                        oApiOutputWrap = new ApiOutputWrap
                        {
                            Result = -1,
                            ErrorMsg = $"Unknown TDS reconciliation flow context '{oPostData.FlowContext}'.",
                            DataOutPackets = new Dictionary<string, string>()
                        };
                        break;
                }
            }
            catch (Exception oException)
            {
                oApiOutputWrap = ApiResult.Failed(oException, "Error in TDS Reconciliation API Service Handler", new Dictionary<string, string>());
                oApiOutputWrap.DataOutPackets[oPostData.FlowContext!] = oApiOutputWrap.ErrorMsg;
            }
            return oApiOutputWrap;
        }
    }
}
