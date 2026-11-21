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
using LogisticsCoreApi.DataServices.Transactions.Lhs;
using Microsoft.AspNetCore.Mvc.Routing;
using System.Net.Http;
using Azure.Core;
using LogisticsCoreApi.DomainDesign;
using System.Reflection;
using RafaiWFCore.DataModel.ReportDashboard;
using RafaiWFCore.DataServices.ReportDashboard;
using LogisticsCoreApi.DataServices.Dashboards;
using Newtonsoft.Json.Linq;

namespace LogisticsCoreApi.DataServices.Dashboards {

    public class DashboardsCommonDataService : BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiDashboardResultWrap = new ApiOutputWrap();
            try
            {
                string sDashboardContext = oPostData.FlowContext!, sDashboardId = oPostData.DataInPackets["DashboardId"];
                
                Console.WriteLine(String.Format("Reached landing point of Dashboards data service with context '{0}' '{1}'", sDashboardId, sDashboardContext));

                if (sDashboardContext == "getDashboardPageData") {
                    oApiDashboardResultWrap = DashboardsCommonDataAccess.getDashboardPageData(oPostData.DataInPackets, oPostData.CoreSessionData);
                } else if (sDashboardContext == "getDashboardPorletsData") {
                    oApiDashboardResultWrap = DashboardsCommonDataAccess.getDashboardPorletsData(oPostData.DataInPackets, oPostData.CoreSessionData);
                } else {
                    ApiLogService.writeApiLog(LogType.Debug, "Dashboard Central Data Service", "unrecognized Dashboard context");
                }
            }
            catch (Exception oException)
            {
                oApiDashboardResultWrap = ApiResult.Failed(oException, "Error in Dashboard API Service Handler", new Dictionary<string, string>());
                oApiDashboardResultWrap.DataOutPackets[oPostData.FlowContext!] = oApiDashboardResultWrap.ErrorMsg;
            }
            return oApiDashboardResultWrap;
        }
    }
}