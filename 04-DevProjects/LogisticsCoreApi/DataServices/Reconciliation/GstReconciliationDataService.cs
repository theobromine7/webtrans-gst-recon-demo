using System;
using System.Collections.Generic;
using Microsoft.AspNetCore.Http;
using RafaiWFCore.BaseDataServices;
using RafaiWFCore.CoreDesign;
using LogisticsCoreApi.DomainDesign;

namespace LogisticsCoreApi.DataServices.Reconciliation
{
    /// <summary>
    /// GST reconciliation data service. Registered as ComponentId 'LGT_RECON_GST'
    /// in AppGlobalConfigData and reached through api/UiFlowDispatcher/Main.
    /// </summary>
    public class GstReconciliationDataService : BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            var oPackets = oPostData.DataInPackets ?? new Dictionary<string, string>();
            try
            {
                switch (oPostData.FlowContext)
                {
                    case "getGstReconPageData":
                        oApiOutputWrap.DataOutPackets = GstReconciliationDataAccess.getGstReconPageData(oPackets, oPostData.CoreSessionData!);
                        break;
                    case "getGstReconImportList":
                        oApiOutputWrap.DataOutPackets = GstReconciliationDataAccess.getGstReconImportList(oPackets, oPostData.CoreSessionData!);
                        break;
                    case "refreshGstReconBook":
                        oApiOutputWrap = GstReconciliationDataAccess.refreshGstReconBook(oPackets, oPostData.CoreSessionData!);
                        break;
                    case "refreshGstReconPurchase":
                        oApiOutputWrap = GstReconciliationDataAccess.refreshGstReconPurchase(oPackets, oPostData.CoreSessionData!);
                        break;
                    case "importGstReconFile":
                        oApiOutputWrap = GstReconciliationDataAccess.importGstReconFile(oPackets, oPostData.CoreSessionData!);
                        break;
                    case "runGstReconMatch":
                    case "runGstReconGstr3BControl":
                        oApiOutputWrap = GstReconciliationDataAccess.runGstReconMatch(oPackets, oPostData.CoreSessionData!);
                        break;
                    case "getGstReconWorkbench":
                    case "getGstReconGstr1Workbench":
                    case "getGstReconGstr2BWorkbench":
                        oApiOutputWrap = GstReconciliationDataAccess.getGstReconWorkbench(oPackets, oPostData.CoreSessionData!);
                        break;
                    case "getGstReconGstr3BSummary":
                        oApiOutputWrap = GstReconciliationDataAccess.getGstReconGstr3BSummary(oPackets, oPostData.CoreSessionData!);
                        break;
                    case "getGstReconDashboard":
                        oApiOutputWrap = GstReconciliationDataAccess.getGstReconDashboard(oPackets, oPostData.CoreSessionData!);
                        break;
                    case "saveGstReconDecision":
                        oApiOutputWrap = GstReconciliationDataAccess.saveGstReconDecision(oPackets, oPostData.CoreSessionData!);
                        break;
                    default:
                        oApiOutputWrap = new ApiOutputWrap
                        {
                            Result = -1,
                            ErrorMsg = $"Unknown GST reconciliation flow context '{oPostData.FlowContext}'.",
                            DataOutPackets = new Dictionary<string, string>()
                        };
                        break;
                }
            }
            catch (Exception oException)
            {
                oApiOutputWrap = ApiResult.Failed(oException, "Error in GST Reconciliation API Service Handler", new Dictionary<string, string>());
                oApiOutputWrap.DataOutPackets[oPostData.FlowContext!] = oApiOutputWrap.ErrorMsg;
            }
            return oApiOutputWrap;
        }
    }
}
