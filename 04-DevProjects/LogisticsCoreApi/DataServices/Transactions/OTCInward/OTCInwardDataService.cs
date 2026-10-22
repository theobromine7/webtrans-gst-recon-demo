using LogisticsCoreApi.DataModel.RafaiWFOrm.Lr;
using LogisticsCoreApi.DataServices.Tools;
using LogisticsCoreApi.DataServices.Transactions.Lr;
using LogisticsCoreApi.DataServices.Transactions.OTCInward;
using LogisticsCoreApi.ExternalDataServices;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Http.Extensions;
using Microsoft.AspNetCore.Mvc;
using Newtonsoft.Json;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.BaseDataServices;
using RafaiWFCore.CoreDesign;
using RafaiWFCore.Utility;
using RafaiWFOrm;
using SIM_TRACKING_API_INTEGRATION;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Linq.Expressions;
using System.Text;
using System.Text.Json;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataServices.Transactions.OTCInward
{
    public class OTCInwardDataService : BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();

            try
            {
                Console.WriteLine(String.Format("Reached landing point of OtcInward data service with context '{0}'", oPostData.FlowContext));

                switch (oPostData.FlowContext)
                {
                    case "getEntryPageData":
                        oApiOutputWrap.DataOutPackets = OTCInwardDataAccess.getEntryPageData(oPostData.DataInPackets!, oPostData.LogisticSessionData!);
                        break;
                    case "getEntityGraph":
                        oApiOutputWrap = OTCInwardDataAccess.getEntityGraph(oPostData.DataInPackets["EntityRowId"], oPostData.CoreSessionData!);
                        break;
                    case "saveEntityGraph":
                        oApiOutputWrap = OTCInwardDataAccess.saveEntityGraphMain(oPostData.DataInPackets["DataEntity"], oPostData.CoreSessionData!);
                        break;
                    case "Get_EWaybill":
                        oApiOutputWrap = EwayBill.Get_EWaybillAsync(oPostData).GetAwaiter().GetResult();
                        break;

                    case "saveEntityGraph_forLR":
                        oApiOutputWrap = LrDataAccess.saveEntityGraphMain(oPostData.DataInPackets["DataEntity"], oPostData.CoreSessionData!);
                        break;
                    case "getOTCLRList":
                        oApiOutputWrap = OTCInwardDataAccess.getOTCLRList(oPostData.DataInPackets["sInputData"],oPostData.CoreSessionData!);
                        break;

                    case "getEntityGraph_lr":
                        oApiOutputWrap = LrDataAccess.getEntityGraph(oPostData.DataInPackets["EntityRowId"], oPostData.CoreSessionData!);
                        break;

                    default:
                        break;
                }
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in OTCInward API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add(oPostData.FlowContext!, sExceptionMsg);
            }

            return oApiOutputWrap;
        }
    }
}
