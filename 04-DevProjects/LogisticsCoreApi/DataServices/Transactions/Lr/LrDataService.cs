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
using Newtonsoft.Json;
using LogisticsCoreApi.DataServices.Tools;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Lr;
using SIM_TRACKING_API_INTEGRATION;
using LogisticsCoreApi.ExternalDataServices;

using LogisticsCoreApi.DomainDesign;
namespace LogisticsCoreApi.DataServices.Transactions.Lr
{
    public class LrDataService : BaseUiDataServicesHandler

    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();

            try
            {
                Console.WriteLine(String.Format("Reached landing point of LR data service with context '{0}'", oPostData.FlowContext));

                switch (oPostData.FlowContext)
                {
                    case "getEntryPageData":
                        oApiOutputWrap.DataOutPackets = LrDataAccess.getEntryPageData(oPostData.DataInPackets!, oPostData.LogisticSessionData!);
                        break;
                    case "getEntityGraph":
                        oApiOutputWrap = LrDataAccess.getEntityGraph(oPostData.DataInPackets["EntityRowId"], oPostData.CoreSessionData!);
                        break;
                    case "saveEntityGraph":
                        oApiOutputWrap = LrDataAccess.saveEntityGraphMain(oPostData.DataInPackets["DataEntity"], oPostData.CoreSessionData!);
                        break;
                    case "getEntityGraph_indent_for_lr":
                        oApiOutputWrap = LrDataAccess.getEntityGraph_indent_for_lr(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    //case "GetViewList":
                    //    oApiOutputWrap = ToolsDataAccess.GetStoredProcedureData(oPostData.DataInPackets["Parms"], oPostData.CoreSessionData!, true);
                    //    break;
                    case "GetList":
                        oApiOutputWrap = ToolsDataAccess.ExecuteProcedure(oPostData.DataInPackets!["ProcedureName"], oPostData.DataInPackets!["Parms"], oPostData.CoreSessionData!, bool.Parse(oPostData.DataInPackets!["SendSessionData"]));
                        break;
                    //    break;
                    case "uploadPOD":
                        oApiOutputWrap = LrDataAccess.UploadPOD(oPostData.DataInPackets!, oPostData.CoreSessionData!).GetAwaiter().GetResult();
                        break;
                    case "GetuploadPOD":
                        oApiOutputWrap = LrDataAccess.GetUploadPOD(oPostData.DataInPackets!, oPostData.CoreSessionData!).GetAwaiter().GetResult();
                        break;
                    case "DeletePOD":
                        oApiOutputWrap = LrDataAccess.DeleteUploadPOD(oPostData.DataInPackets!, oPostData.CoreSessionData!).GetAwaiter().GetResult();
                        break;

                    case "Get_EWaybill":
                        //oApiOutputWrap = EwayBill.Get_EWaybillAsync(oPostData).GetAwaiter().GetResult();
                        break;
                    /* Pulls one E-Way Bill and returns it already resolved to
                       Code/Text references. Serves both the header field and the
                       item-detail sheet; DataInPackets["Target"] says which. */
                    case "Get_EwayBillData":
                        oApiOutputWrap = EwayBillLookup.Get_EwayBillData(oPostData, oHttpContext);
                        break;
                    /* AI Scan-to-Create CN: a document image (and the on-device decoded
                       EWB number, if any) in -> a pre-filled, confidence-tagged CN out.
                       Never saves; the phone confirms, then saves via "saveEntityGraph". */
                    case "extractCnFromImage":
                        oApiOutputWrap = CnScanExtractionService.Extract(oPostData, oHttpContext);
                        break;
                    /* AI scan review banner: "Create party" for a consignor/consignee the
                       scan read but could not add on its own (no / invalid GSTIN). Same
                       resolver SP and sequences as the E-Way Bill path. */
                    case "createPartyFromScan":
                        oApiOutputWrap = CnScanExtractionService.CreateParty(oPostData);
                        break;
                    default:
                        break;
                }
            }
            catch (Exception oException)
            {
                oApiOutputWrap = ApiResult.Failed(oException, "Error in lr API Service Handler", new Dictionary<string, string>());
                oApiOutputWrap.DataOutPackets[oPostData.FlowContext!] = oApiOutputWrap.ErrorMsg;
            }

            return oApiOutputWrap;
        }
    }
}
