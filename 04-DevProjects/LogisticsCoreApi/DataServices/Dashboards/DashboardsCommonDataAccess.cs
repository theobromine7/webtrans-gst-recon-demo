using Microsoft.Data.SqlClient;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Design;
using RafaiWFOrm.RafaiWFOrm.Implementation;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;
using System.Text.Json;
using Newtonsoft.Json;
using System.Threading.Tasks;
using RafaiWFCore.ApiLogger;
using System.Web;
using RafaiWFCore.CoreDesign;
using RafaiWFCore.Utility;
using RafaiWFCore.DataModel.Utility;
using System.Runtime.CompilerServices;
using LogisticsCoreApi.DomainDesign;
using LogisticsCoreApi.DataServices.Domain;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Lhs;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Gdm;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.Accounts;
using System.Reflection;
using Microsoft.AspNetCore.Http;
using Microsoft.SqlServer.Server;
using System.Globalization;
using Microsoft.AspNetCore.Components;
using System.Formats.Asn1;
using CsvHelper;
using System.Net;
using Azure;
using Microsoft.AspNetCore.Hosting.Server;
using LogisticsCoreApi.DataServices.Tools;
using System.Net.NetworkInformation;
using RafaiWFCore.DataModel.ReportDashboard;
using RafaiWFCore.DataServices.ReportDashboard;
using RafaiWFCore.DataServices.SmallClasses;

namespace LogisticsCoreApi.DataServices.Dashboards
{
    public class DashboardsCommonDataAccess
    {
		  public static ApiOutputWrap getDashboardPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
		  {
                ApiOutputWrap oRetResult = new ApiOutputWrap() { Result = 1, 
                    DataOutPackets = new Dictionary<string, string>(), oDataOutPackets = null! };
			
                Dictionary<string, string> oRetValue = new Dictionary<string, string>();
                LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);
                List<DashboardPortletApiParms> aDashboardPortletApiParms = new List<DashboardPortletApiParms>();

                ReportDashboardDataConfig oReportDashboardDataConfig = ReportDashboardDataAccess.getDahboardActivePortletsConfiguration(oPageDataSpec["DashboardId"]);
                oRetResult.DataOutPackets.Add("DashboardConfigMetaData", JsonConvert.SerializeObject(oReportDashboardDataConfig));                
               
                foreach (DashboardPortletConfig oDashboardPortletConfig in oReportDashboardDataConfig.dashboardPortletsConfig) {
                    DashboardPortletApiParms oDashboardPortletApiParms = new DashboardPortletApiParms();
                    
                    oDashboardPortletApiParms.PortletId = oDashboardPortletConfig.PortletId;
                    oDashboardPortletApiParms.LogicalSqlId = oDashboardPortletConfig.LogicalSqlId;

                    oDashboardPortletApiParms.StdSqlParms = oDashboardPortletConfig.StdSqlParms.Replace("{0}", oLogisticSessionData.LoginBranch.Code);
                    oDashboardPortletApiParms.StdSqlParms = oDashboardPortletApiParms.StdSqlParms.Replace("{1}", oLogisticSessionData.LoginUser.Code);

                    aDashboardPortletApiParms.Add(oDashboardPortletApiParms);
                }
                oRetResult.DataOutPackets.Add("DashboardPortletApiParms", JsonConvert.SerializeObject(aDashboardPortletApiParms));

                ApiLogService.writeApiLog(LogType.Debug, "getDashboardPageData() 01 ",
                    String.Format("Dashboard Id = '{0}' No of portlet ids got = '{1}'/'{2}'", 
                        oPageDataSpec["DashboardId"], oReportDashboardDataConfig.dashboardPortletsConfig.Count, aDashboardPortletApiParms.Count));


            return oRetResult;
		  }
		  
		  public static ApiOutputWrap getDashboardPorletsData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
          {
            ApiOutputWrap oRetResult = new ApiOutputWrap() { Result = 1, DataOutPackets = null!, oDataOutPackets = new Dictionary<string, object>() };
            string sStdSqlParms = "{ 'nLoggedInBranchRowId': '0', 'nLoggedInUserRowId': '1'}".Replace("'", "\"");
            LogisticSessionData oLogisticSessionData = null;
            List<DashboardPortletApiParms> aDashboardPortletApiParms = null;
            List<string> aLogicalSqlIds = new List<string>();

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);
                aDashboardPortletApiParms = JsonConvert.DeserializeObject<List<DashboardPortletApiParms>>(oPageDataSpec["DashboardPortletApiParms"])!;

                foreach (DashboardPortletApiParms oDashboardPortletApiParms in aDashboardPortletApiParms)
                {
                    aLogicalSqlIds.Add(oDashboardPortletApiParms.LogicalSqlId!);

                    ApiOutputWrap oPortletResult = ToolsDataAccess.ExecuteProcedureByLogicalSqlName(oDashboardPortletApiParms.LogicalSqlId!,
                       oDashboardPortletApiParms.StdSqlParms!, oCoreSessionData, false);

                    int resultcount = 0;

                    foreach (var ResultData in oPortletResult.oDataOutPackets)
                    {
                        string key = resultcount == 0
                            ? oDashboardPortletApiParms.PortletId!
                            : oDashboardPortletApiParms.PortletId + resultcount;

                        oRetResult.oDataOutPackets.Add(key, ResultData.Value);

                        resultcount++;
                    }
                }

                ApiLogService.writeApiLog(LogType.Debug, "getDashboardPorletsData() 01 ",
                    String.Format("Sending data for portlets = {0} using SQL ids = {1}", 
                        String.Join(',', oRetResult.oDataOutPackets.Keys), String.Join(',',aLogicalSqlIds)));
            } catch (Exception oException) {
                ApiLogService.writeExceptionApiLog(oException.Message, oException);
                oRetResult = new ApiOutputWrap() { Result = -1, 
                    DataOutPackets = null!, oDataOutPackets = new Dictionary<string, object>(), 
                    ErrorMsg = oException.Message
                };
            }
            return oRetResult;
          }
    }
}
