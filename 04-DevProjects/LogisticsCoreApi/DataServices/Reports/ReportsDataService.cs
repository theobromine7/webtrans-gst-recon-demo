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
using Newtonsoft.Json.Linq;

namespace LogisticsCoreApi.DataServices.Reports{

    public class ReportsDataService : BaseUiDataServicesHandler
    {
        private static Dictionary<string, MethodInfo> aGridReportPageLoadMethodCatche = new Dictionary<string, MethodInfo>();

        public static class ReportPageloadDispatcher
        {
            public static Type? ReportDataAccessClass { get; set; }
            public static object? ServiceObject { get; set; }
            public static bool IsClassInitiated { get; set; } = false;
        }

        public static void initializeReportClassCache()
        {
            List<ReportDashboardDataConfig> aReportDashboardDataConfig = null;
            string sReportId = "", sPageLoadMethod = "";

            try
            {                
                aReportDashboardDataConfig = ReportDashboardDataAccess.getAllReportTypeWiseConfigurations(ReportType.GridReport);
                initializeGlobalTypeClass();

                foreach (ReportDashboardDataConfig oReportDashboardDataConfig in aReportDashboardDataConfig)
                {
                    sReportId = oReportDashboardDataConfig.ReportId!;
                    sPageLoadMethod = oReportDashboardDataConfig.PageloadMethodName!;

                    if (!string.IsNullOrEmpty(sPageLoadMethod)) {
                        aGridReportPageLoadMethodCatche.Add(sReportId, getReportPageloadMethod(sPageLoadMethod));
                    }
                }
                ApiLogService.writeApiLog(LogType.Debug, "initializeReportClassCache() 01",
                    string.Format("Reports pageload cache loaded for reports ids = '{0}'", String.Join(",", aGridReportPageLoadMethodCatche.Keys)));
            } catch (Exception oException) {
                string sExceptionMsg = String.Format("initializeReportClassCache() 99 Error while building reports pageload method cache {0} {1}", sReportId, sPageLoadMethod);
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
            }
        }

        private static void initializeGlobalTypeClass()
        {
            Type? oType = Type.GetType("LogisticsCoreApi.DataServices.Reports.ReportsDataAccess");
            ConstructorInfo? oConstructor = oType.GetConstructor(Type.EmptyTypes);
            object? oGlobalClassObject = oConstructor.Invoke(new object[] { });

            ReportPageloadDispatcher.ReportDataAccessClass = oType;
            ReportPageloadDispatcher.ServiceObject = oGlobalClassObject;
            ReportPageloadDispatcher.IsClassInitiated = true;
        }

        private static MethodInfo getReportPageloadMethod(string sPageloadMethodName)
        {
            MethodInfo? oRetMethod = null;

            if (ReportPageloadDispatcher.IsClassInitiated) {
                oRetMethod = ReportPageloadDispatcher.ReportDataAccessClass.GetMethod(sPageloadMethodName);
            } else {
                ApiLogService.writeApiLog(LogType.Debug, "getReportPageloadMethod() 99", "Report pageload cache not initialized");
            }
            return oRetMethod!;
        }

        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oApiReportResultWrap = new ApiOutputWrap();
            try
            {
                string sReportName = oPostData.DataInPackets["ReportName"];
                string sReportContext = oPostData.FlowContext!;
                Console.WriteLine(String.Format("Reached landing point of Reports data service with context '{0}' '{1}'", sReportName, sReportContext));

                if (sReportContext == "getGridReportPageData") {         
                    oApiReportResultWrap = (ApiOutputWrap)aGridReportPageLoadMethodCatche[sReportName].Invoke(ReportPageloadDispatcher.ServiceObject, new object[] { oPostData.DataInPackets!, oPostData.CoreSessionData! })!;

                } else if (sReportContext == "getChangedReportModeConfiguration") {
				    oApiReportResultWrap = ReportsDataAccess.getCommonChangedReportModeConfiguration(oPostData.DataInPackets!, oPostData.CoreSessionData!);

                } else if (sReportContext == "getGridReportWrapperResult") {
                    oApiReportResultWrap = ReportsDataAccess.getCommonReportWrapperResult(oPostData.DataInPackets!, oPostData.CoreSessionData!);

                } else {
                    ApiLogService.writeApiLog(LogType.Debug, "Report Central Data Service", "unrecognized report context");
                }
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in Reports API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiReportResultWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiReportResultWrap.DataOutPackets.Add(oPostData.FlowContext!, sExceptionMsg);
            }
            return oApiReportResultWrap;
        }
    }
}