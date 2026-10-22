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
using LogisticsCoreApi.DataServices.Transactions.AdditionalCharges;
using LogisticsCoreApi.DataServices.Transactions.Lhs;
using LogisticsCoreApi.DataServices.Transactions.Gdm;

namespace LogisticsCoreApi.DataServices.Transactions.AdditionalCharges
{
    public class AdditionalchargesDataService : BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            try
            {
                Console.WriteLine(String.Format("Reached landing point of AdditionalCharges data service with context '{0}'", oPostData.FlowContext));

                switch (oPostData.FlowContext)
                {
                    case "getEntryPageData":
                        oApiOutputWrap.DataOutPackets = AdditionalchargesDataAccess.getEntryPageData(oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "getEntityGraph": 
                        oApiOutputWrap = AdditionalchargesDataAccess.getEntityGraph(oPostData.DataInPackets["EntityRowId"], oPostData.CoreSessionData!);
                        break;
                    case "saveEntityGraph":
                        oApiOutputWrap = AdditionalchargesDataAccess.saveEntityGraphMain(oPostData.DataInPackets["saveEntityGraph"], oPostData.CoreSessionData!);
                        break;
                    case "GetAdditionalChargeList":
                        oApiOutputWrap = ADDITIONALCHARGEListDataAccess.GetAdditionalChargeList(oPostData.DataInPackets["AdditionalChargeViewListSearchParms"], oPostData.CoreSessionData!);
                        break;
                }
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in Tools API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add(oPostData.FlowContext!, oException.InnerException.ToString());
            }

            return oApiOutputWrap;
        }
    }
}
