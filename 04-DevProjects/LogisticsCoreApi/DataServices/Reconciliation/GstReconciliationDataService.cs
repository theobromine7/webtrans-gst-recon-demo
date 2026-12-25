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
                    case "previewGstReconImport":
                        oApiOutputWrap = GstReconciliationDataAccess.previewGstReconImport(oPackets, oPostData.CoreSessionData!);
                        break;
                    case "importGstReconFile":
                        oApiOutputWrap = GstReconciliationDataAccess.importGstReconFile(oPackets, oPostData.CoreSessionData!);
                        break;
                    case "fetchGstReconApiStatement":
                        oApiOutputWrap = GstReconciliationDataAccess.fetchGstReconApiStatement(oPackets, oPostData.CoreSessionData!);
                        break;
                    case "previewGstReconPurchaseRegister":
                        oApiOutputWrap = GstReconciliationDataAccess.previewGstReconPurchaseRegister(oPackets, oPostData.CoreSessionData!);
                        break;
                    case "importGstReconPurchaseRegister":
                        oApiOutputWrap = GstReconciliationDataAccess.importGstReconPurchaseRegister(oPackets, oPostData.CoreSessionData!);
                        break;
                    case "deleteGstReconImport":
                        oApiOutputWrap = GstReconciliationDataAccess.deleteGstReconImport(oPackets, oPostData.CoreSessionData!);
                        break;
                    case "getGstReconImportErrors":
                        oApiOutputWrap = GstReconciliationDataAccess.getGstReconImportErrors(oPackets, oPostData.CoreSessionData!);
                        break;
                    case "getGstReconPeriodStatus":
                        oApiOutputWrap = GstReconciliationDataAccess.getGstReconPeriodStatus(oPackets, oPostData.CoreSessionData!);
                        break;
                    case "saveGstReconPeriodStatus":
                        oApiOutputWrap = GstReconciliationDataAccess.saveGstReconPeriodStatus(oPackets, oPostData.CoreSessionData!);
                        break;
                    case "saveGstReconGstr3BManual":
                        oApiOutputWrap = GstReconciliationDataAccess.saveGstReconGstr3BManual(oPackets, oPostData.CoreSessionData!);
                        break;
                    case "exportGstReconWorkbench":
                        oApiOutputWrap = GstReconciliationDataAccess.exportGstReconWorkbench(oPackets, oPostData.CoreSessionData!);
                        break;
                    case "getGstReconMatchCandidates":
                        oApiOutputWrap = GstReconciliationDataAccess.getGstReconMatchCandidates(oPackets, oPostData.CoreSessionData!);
                        break;
                    case "saveGstReconManualMatch":
                        oApiOutputWrap = GstReconciliationDataAccess.saveGstReconManualMatch(oPackets, oPostData.CoreSessionData!);
                        break;
                    case "removeGstReconManualMatch":
                        oApiOutputWrap = GstReconciliationDataAccess.removeGstReconManualMatch(oPackets, oPostData.CoreSessionData!);
                        break;
                    case "getGstReconMatchHistory":
                        oApiOutputWrap = GstReconciliationDataAccess.getGstReconMatchHistory(oPackets, oPostData.CoreSessionData!);
                        break;
                    case "getGstReconVendorSummary":
                        oApiOutputWrap = GstReconciliationDataAccess.getGstReconVendorSummary(oPackets, oPostData.CoreSessionData!);
                        break;
                    case "saveGstReconGstin":
                        oApiOutputWrap = GstReconciliationDataAccess.saveGstReconGstin(oPackets, oPostData.CoreSessionData!);
                        break;
                    case "saveGstReconVendorContact":
                        oApiOutputWrap = GstReconciliationDataAccess.saveGstReconVendorContact(oPackets, oPostData.CoreSessionData!);
                        break;
                    case "getGstReconEmailProviderStatus":
                        oApiOutputWrap = GstReconciliationDataAccess.getGstReconEmailProviderStatus(oPackets, oPostData.CoreSessionData!);
                        break;
                    case "previewGstReconMissing2BEmail":
                        oApiOutputWrap = GstReconciliationDataAccess.previewGstReconMissing2BEmail(oPackets, oPostData.CoreSessionData!);
                        break;
                    case "sendGstReconMissing2BEmail":
                        oApiOutputWrap = GstReconciliationDataAccess.sendGstReconMissing2BEmail(oPackets, oPostData.CoreSessionData!);
                        break;
                    case "saveGstReconVendorFollowup":
                        oApiOutputWrap = GstReconciliationDataAccess.saveGstReconVendorFollowup(oPackets, oPostData.CoreSessionData!);
                        break;
                    case "runGstReconMatch":
                    case "runGstReconGstr3BControl":
                        oApiOutputWrap = GstReconciliationDataAccess.runGstReconMatch(oPackets, oPostData.CoreSessionData!);
                        break;
                    case "runGstReconExceptionAgent":
                        oApiOutputWrap = GstReconciliationDataAccess.runGstReconExceptionAgent(oPackets, oPostData.CoreSessionData!);
                        break;
                    case "getGstReconExceptionQueue":
                        oApiOutputWrap = GstReconciliationDataAccess.getGstReconExceptionQueue(oPackets, oPostData.CoreSessionData!);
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
