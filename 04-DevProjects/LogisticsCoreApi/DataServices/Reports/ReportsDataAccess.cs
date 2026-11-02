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

namespace LogisticsCoreApi.DataServices.Reports
{
    public class ReportsDataAccess
    {		 
        public static ApiOutputWrap getCommonReportWrapperResult(Dictionary<string, string> oReportParms, CoreSessionData oCoreSessionData)
        {
            string sRetValue = "";
            Dictionary<string, string> oRetPackets = new Dictionary<string, string>();
            List<Dictionary<string, string>> aExportColumnInfo = null;
            ApiOutputWrap oRetResult = new ApiOutputWrap() { 
					Result = 1, DataOutPackets = new Dictionary<string, string>(), oDataOutPackets = new Dictionary<string, object>(),  ErrorMsg = ""
            };

            GridReportApiContext nGridReportApiContext = (GridReportApiContext)Int32.Parse(oReportParms["ReportApiContext"]);
            ApiLogService.writeApiLog(LogType.Debug, "getCommonReportWrapperResult() 01", String.Format("Got Report API context as '{0}' '{1}'", 
                        nGridReportApiContext, String.Join(",", oReportParms.Keys) ));

            switch (nGridReportApiContext)
            {
                case GridReportApiContext.RunReportOnly:
                    oRetResult = ToolsDataAccess.ExecuteProcedureByLogicalSqlName(oReportParms["ReportLogicalSqlId"], oReportParms["ReportSqlParameters"],
                            oCoreSessionData, false);
                    break;

                case GridReportApiContext.RunReportAndExportCsv:
                    oRetResult = ToolsDataAccess.ExecuteProcedureByLogicalSqlName(oReportParms["ReportLogicalSqlId"], oReportParms["ReportSqlParameters"],
                            oCoreSessionData, false);

                    /* UI has send empty ReportResultData, now fill it with locally retrieved report data */
                    aExportColumnInfo = JsonConvert.DeserializeObject<List<Dictionary<string, string>>>(oReportParms["ReportDisplayColumns"])!.ToList();
                    List<Dictionary<string, object>> aReportResult = (List<Dictionary<string, object>>)oRetResult.oDataOutPackets["Result1"];
                    sRetValue = ToolsDataAccess.exportGridReportDataToCsv(
                        oReportParms["ReportName"], oReportParms["ReportUniqueField"],
                        aReportResult, aExportColumnInfo);
                    oRetPackets.Add("RetValue", sRetValue);

                    /* Consumed original out wrap with huge result data now oveerwrite it and send only donwload file name with status to UI */
                    oRetResult = new ApiOutputWrap() { 
                        Result = 1, DataOutPackets = oRetPackets, oDataOutPackets = new Dictionary<string, object>(), ErrorMsg = ""
                    };
                    break;

                case GridReportApiContext.ExportCsvFromClientData:
                    break;

                default:
                    break;

            }
            return oRetResult;
        }

        public static ApiOutputWrap getCommonChangedReportModeConfiguration(Dictionary<string, string> oReportParms, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResult = new ApiOutputWrap() {
                Result = 1, DataOutPackets = new Dictionary<string, string>(), oDataOutPackets = new Dictionary<string, object>(),  ErrorMsg = ""
            };
            string sChangedReportName = oReportParms["ReportName"];
            ReportDashboardDataConfig oReportConfig = ReportDashboardDataAccess.getActiveReportConfiguration(oReportParms["ReportName"], ReportType.GridReport);
            string sApiRetResult = JsonConvert.SerializeObject(oReportConfig);

            ApiLogService.writeApiLog(LogType.Debug, "getCommonChangedReportModeConfiguration() 01",
                    String.Format("Got Report Configuration as \n'{0}'", sApiRetResult));            

            oRetResult.DataOutPackets.Add("ReportConfigMetaData", JsonConvert.SerializeObject(oReportConfig));

            return oRetResult;
        }

        /* Godown Stock detail*/
        public static ApiOutputWrap getGodownStockPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResult = new ApiOutputWrap()
            {
                Result = 1,
                DataOutPackets = new Dictionary<string, string>(),
                oDataOutPackets = new Dictionary<string, object>(),
                ErrorMsg = ""
            };

            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            oRetResult.DataOutPackets.Add("ReportConfigMetaData",
                    JsonConvert.SerializeObject(
                        ReportDashboardDataAccess.getActiveReportConfiguration(oPageDataSpec["ReportName"], ReportType.GridReport))
                    );
            oRetResult.DataOutPackets.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetResult.DataOutPackets.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));
            oRetResult.DataOutPackets.Add("AllControllingBranches", JsonConvert.SerializeObject(GlobalDataAccess.getAllControllingBranches()));
            oRetResult.DataOutPackets.Add("AllSiteBranches", JsonConvert.SerializeObject(
                GlobalDataAccess.getAllSiteBranches(oLogisticSessionData.LoginUser.Code!, AppGlobalConfigData.oMigrationDataModelStatus.UserAssignedBranches)
                ));

            return oRetResult;
        }

        /*Trial Balance*/
        public static ApiOutputWrap getTrialBalancePageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResult = new ApiOutputWrap()
            {
                Result = 1,
                DataOutPackets = new Dictionary<string, string>(),
                oDataOutPackets = new Dictionary<string, object>(),
                ErrorMsg = ""
            };

            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            oRetResult.DataOutPackets.Add("ReportConfigMetaData",
                    JsonConvert.SerializeObject(
                        ReportDashboardDataAccess.getActiveReportConfiguration(oPageDataSpec["ReportName"], ReportType.GridReport))
                    );
            oRetResult.DataOutPackets.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetResult.DataOutPackets.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));
            oRetResult.DataOutPackets.Add("AllMainGroup", JsonConvert.SerializeObject(GlobalDataAccess.getAllLedgerMainGroup()));
            oRetResult.DataOutPackets.Add("AllSiteBranches", JsonConvert.SerializeObject(GlobalDataAccess.getAllSiteBranches()));
            



            return oRetResult;
        }


        /*Payable Outstading Details Custom*/
        public static ApiOutputWrap getPayabaleOutstandingCustomPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResult = new ApiOutputWrap()
            {
                Result = 1,
                DataOutPackets = new Dictionary<string, string>(),
                oDataOutPackets = new Dictionary<string, object>(),
                ErrorMsg = ""
            };

            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            oRetResult.DataOutPackets.Add("ReportConfigMetaData",
                    JsonConvert.SerializeObject(
                        ReportDashboardDataAccess.getActiveReportConfiguration(oPageDataSpec["ReportName"], ReportType.GridReport))
                    );
            oRetResult.DataOutPackets.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetResult.DataOutPackets.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));
            oRetResult.DataOutPackets.Add("AllPayableLedgers", JsonConvert.SerializeObject(GlobalDataAccess.getAllLedgers("Payable")));
            oRetResult.DataOutPackets.Add("AllControllingBranches", JsonConvert.SerializeObject(GlobalDataAccess.getAllControllingBranchesCustom()));
            oRetResult.DataOutPackets.Add("AllSiteBranches", JsonConvert.SerializeObject(
                GlobalDataAccess.getAllSiteBranchesCustom(oLogisticSessionData.LoginUser.Code!, AppGlobalConfigData.oMigrationDataModelStatus.UserAssignedBranches)
                ));
            oRetResult.DataOutPackets.Add("AllDivision", JsonConvert.SerializeObject(GlobalDataAccess.getAllDivision()));
            oRetResult.DataOutPackets.Add("AllZone", JsonConvert.SerializeObject(GlobalDataAccess.getAllZone()));



            return oRetResult;
        }
        /*Payable Outstading Details*/
        public static ApiOutputWrap getPayabaleOutstandingPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
       {
           ApiOutputWrap oRetResult = new ApiOutputWrap()
           {
               Result = 1,
               DataOutPackets = new Dictionary<string, string>(),
               oDataOutPackets = new Dictionary<string, object>(),
               ErrorMsg = ""
           };

           Dictionary<string, string> oRetValue = new Dictionary<string, string>();
           LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

           string sAppVariableNames = oPageDataSpec["AppVariableNames"];
           string sAppListRefNames = oPageDataSpec["AppListRefNames"];
           Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

           oRetResult.DataOutPackets.Add("ReportConfigMetaData",
                   JsonConvert.SerializeObject(
                       ReportDashboardDataAccess.getActiveReportConfiguration(oPageDataSpec["ReportName"], ReportType.GridReport))
                   );
           oRetResult.DataOutPackets.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
           oRetResult.DataOutPackets.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));
           oRetResult.DataOutPackets.Add("AllPayableLedgers", JsonConvert.SerializeObject(GlobalDataAccess.getAllLedgers("Payable")));
            oRetResult.DataOutPackets.Add("AllControllingBranches", JsonConvert.SerializeObject(GlobalDataAccess.getAllControllingBranches()));
            oRetResult.DataOutPackets.Add("AllSiteBranches", JsonConvert.SerializeObject(
                GlobalDataAccess.getAllSiteBranches(oLogisticSessionData.LoginUser.Code!, AppGlobalConfigData.oMigrationDataModelStatus.UserAssignedBranches)
                ));

            return oRetResult;
       }

        /*DCS Register */
        public static ApiOutputWrap getDCSRegisterPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResult = new ApiOutputWrap()
            {
                Result = 1,
                DataOutPackets = new Dictionary<string, string>(),
                oDataOutPackets = new Dictionary<string, object>(),
                ErrorMsg = ""
            };

            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            oRetResult.DataOutPackets.Add("ReportConfigMetaData",
                    JsonConvert.SerializeObject(
                        ReportDashboardDataAccess.getActiveReportConfiguration(oPageDataSpec["ReportName"], ReportType.GridReport))
                    );
            oRetResult.DataOutPackets.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetResult.DataOutPackets.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));
            oRetResult.DataOutPackets.Add("AllControllingBranches", JsonConvert.SerializeObject(GlobalDataAccess.getAllControllingBranches()));
            oRetResult.DataOutPackets.Add("AllSiteBranches", JsonConvert.SerializeObject(
                GlobalDataAccess.getAllSiteBranches(oLogisticSessionData.LoginUser.Code!, AppGlobalConfigData.oMigrationDataModelStatus.UserAssignedBranches)
                ));


            return oRetResult;
        }

        /*General Ledger */
        public static ApiOutputWrap getGeneralLedgerPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResult = new ApiOutputWrap()
            {
                Result = 1,
                DataOutPackets = new Dictionary<string, string>(),
                oDataOutPackets = new Dictionary<string, object>(),
                ErrorMsg = ""
            };

            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            oRetResult.DataOutPackets.Add("ReportConfigMetaData",
                    JsonConvert.SerializeObject(
                        ReportDashboardDataAccess.getActiveReportConfiguration(oPageDataSpec["ReportName"], ReportType.GridReport))
                    );
            oRetResult.DataOutPackets.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetResult.DataOutPackets.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));
            oRetResult.DataOutPackets.Add("AllLedgers", JsonConvert.SerializeObject(GlobalDataAccess.getAllLedgers("")));
            oRetResult.DataOutPackets.Add("AllSiteBranches", JsonConvert.SerializeObject(GlobalDataAccess.getAllSiteBranches("", "")));
            




            return oRetResult;
        }

        /* Tracking */
        public static ApiOutputWrap getTrackingPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResult = new ApiOutputWrap()
            {
                Result = 1,
                DataOutPackets = new Dictionary<string, string>(),
                oDataOutPackets = new Dictionary<string, object>(),
                ErrorMsg = ""
            };

            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            oRetResult.DataOutPackets.Add("ReportConfigMetaData",
                    JsonConvert.SerializeObject(
                        ReportDashboardDataAccess.getActiveReportConfiguration(oPageDataSpec["ReportName"], ReportType.GridReport))
                    );
            oRetResult.DataOutPackets.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetResult.DataOutPackets.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));
          





            return oRetResult;
        }

        /*Balance Sheet */
        public static ApiOutputWrap getBalanceSheetPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResult = new ApiOutputWrap()
            {
                Result = 1,
                DataOutPackets = new Dictionary<string, string>(),
                oDataOutPackets = new Dictionary<string, object>(),
                ErrorMsg = ""
            };

            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            oRetResult.DataOutPackets.Add("ReportConfigMetaData",
                    JsonConvert.SerializeObject(
                        ReportDashboardDataAccess.getActiveReportConfiguration(oPageDataSpec["ReportName"], ReportType.GridReport))
                    );
            oRetResult.DataOutPackets.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetResult.DataOutPackets.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));
            oRetResult.DataOutPackets.Add("AllSiteBranches", JsonConvert.SerializeObject(GlobalDataAccess.getAllSiteBranches("", "")));



            return oRetResult;
        }

        /*Profit Loss */
        public static ApiOutputWrap getProfitLossPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResult = new ApiOutputWrap()
            {
                Result = 1,
                DataOutPackets = new Dictionary<string, string>(),
                oDataOutPackets = new Dictionary<string, object>(),
                ErrorMsg = ""
            };

            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            oRetResult.DataOutPackets.Add("ReportConfigMetaData",
                    JsonConvert.SerializeObject(
                        ReportDashboardDataAccess.getActiveReportConfiguration(oPageDataSpec["ReportName"], ReportType.GridReport))
                    );
            oRetResult.DataOutPackets.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetResult.DataOutPackets.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));
            oRetResult.DataOutPackets.Add("AllSiteBranches", JsonConvert.SerializeObject(GlobalDataAccess.getAllSiteBranches("", "")));



            return oRetResult;
        }
        /*DRS Register */
        public static ApiOutputWrap getDRSRegisterPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResult = new ApiOutputWrap()
            {
                Result = 1,
                DataOutPackets = new Dictionary<string, string>(),
                oDataOutPackets = new Dictionary<string, object>(),
                ErrorMsg = ""
            };

            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            oRetResult.DataOutPackets.Add("ReportConfigMetaData",
                    JsonConvert.SerializeObject(
                        ReportDashboardDataAccess.getActiveReportConfiguration(oPageDataSpec["ReportName"], ReportType.GridReport))
                    );
            oRetResult.DataOutPackets.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetResult.DataOutPackets.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));
            oRetResult.DataOutPackets.Add("AllControllingBranches", JsonConvert.SerializeObject(GlobalDataAccess.getAllControllingBranches()));
            oRetResult.DataOutPackets.Add("AllSiteBranches", JsonConvert.SerializeObject(
                GlobalDataAccess.getAllSiteBranches(oLogisticSessionData.LoginUser.Code!, AppGlobalConfigData.oMigrationDataModelStatus.UserAssignedBranches)
                ));


            return oRetResult;
        }

        /*LCM Register */
        public static ApiOutputWrap getLCMRegisterPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResult = new ApiOutputWrap()
            {
                Result = 1,
                DataOutPackets = new Dictionary<string, string>(),
                oDataOutPackets = new Dictionary<string, object>(),
                ErrorMsg = ""
            };

            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            oRetResult.DataOutPackets.Add("ReportConfigMetaData",
                    JsonConvert.SerializeObject(
                        ReportDashboardDataAccess.getActiveReportConfiguration(oPageDataSpec["ReportName"], ReportType.GridReport))
                    );
            oRetResult.DataOutPackets.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetResult.DataOutPackets.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));
            oRetResult.DataOutPackets.Add("AllControllingBranches", JsonConvert.SerializeObject(GlobalDataAccess.getAllControllingBranches()));
            oRetResult.DataOutPackets.Add("AllSiteBranches", JsonConvert.SerializeObject(
                GlobalDataAccess.getAllSiteBranches(oLogisticSessionData.LoginUser.Code!, AppGlobalConfigData.oMigrationDataModelStatus.UserAssignedBranches)
                ));
            return oRetResult;
        }
        /*Cash Statement  */
        public static ApiOutputWrap getCashStatementPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResult = new ApiOutputWrap()
            {
                Result = 1,
                DataOutPackets = new Dictionary<string, string>(),
                oDataOutPackets = new Dictionary<string, object>(),
                ErrorMsg = ""
            };

            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            oRetResult.DataOutPackets.Add("ReportConfigMetaData",
                    JsonConvert.SerializeObject(
                        ReportDashboardDataAccess.getActiveReportConfiguration(oPageDataSpec["ReportName"], ReportType.GridReport))
                    );
            oRetResult.DataOutPackets.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetResult.DataOutPackets.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));
            oRetResult.DataOutPackets.Add("AllControllingBranches", JsonConvert.SerializeObject(GlobalDataAccess.getAllControllingBranches()));
            oRetResult.DataOutPackets.Add("AllSiteBranches", JsonConvert.SerializeObject(
                GlobalDataAccess.getAllSiteBranches(oLogisticSessionData.LoginUser.Code!, AppGlobalConfigData.oMigrationDataModelStatus.UserAssignedBranches)
                ));


            return oRetResult;
        }
        /*Payable Outstading Details Custom*/
        public static ApiOutputWrap getReceivableOutstandingCustomPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResult = new ApiOutputWrap()
            {
                Result = 1,
                DataOutPackets = new Dictionary<string, string>(),
                oDataOutPackets = new Dictionary<string, object>(),
                ErrorMsg = ""
            };

            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            oRetResult.DataOutPackets.Add("ReportConfigMetaData",
                    JsonConvert.SerializeObject(
                        ReportDashboardDataAccess.getActiveReportConfiguration(oPageDataSpec["ReportName"], ReportType.GridReport))
                    );
            oRetResult.DataOutPackets.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetResult.DataOutPackets.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));
            oRetResult.DataOutPackets.Add("AllReceivableLedgers", JsonConvert.SerializeObject(GlobalDataAccess.getAllLedgers("Receivable")));
            oRetResult.DataOutPackets.Add("AllControllingBranches", JsonConvert.SerializeObject(GlobalDataAccess.getAllControllingBranchesCustom()));
            oRetResult.DataOutPackets.Add("AllSiteBranches", JsonConvert.SerializeObject(
                GlobalDataAccess.getAllSiteBranchesCustom(oLogisticSessionData.LoginUser.Code!, AppGlobalConfigData.oMigrationDataModelStatus.UserAssignedBranches)
                ));
            oRetResult.DataOutPackets.Add("AllDivision", JsonConvert.SerializeObject(GlobalDataAccess.getAllDivision()));
            oRetResult.DataOutPackets.Add("AllZone", JsonConvert.SerializeObject(GlobalDataAccess.getAllZone()));



            return oRetResult;
        }

        /*Receivable Outstading Details*/
        public static ApiOutputWrap getReceivableOutstandingPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResult = new ApiOutputWrap()
            {
                Result = 1,
                DataOutPackets = new Dictionary<string, string>(),
                oDataOutPackets = new Dictionary<string, object>(),
                ErrorMsg = ""
            };

            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            oRetResult.DataOutPackets.Add("ReportConfigMetaData",
                    JsonConvert.SerializeObject(
                        ReportDashboardDataAccess.getActiveReportConfiguration(oPageDataSpec["ReportName"], ReportType.GridReport))
                    );
            oRetResult.DataOutPackets.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetResult.DataOutPackets.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));
            oRetResult.DataOutPackets.Add("AllReceivableLedgers", JsonConvert.SerializeObject(GlobalDataAccess.getAllLedgers("Receivable")));


            return oRetResult;
        }
        /* Godown Stock detail*/
        public static ApiOutputWrap getToPayPaidPendingPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResult = new ApiOutputWrap()
            {
                Result = 1,
                DataOutPackets = new Dictionary<string, string>(),
                oDataOutPackets = new Dictionary<string, object>(),
                ErrorMsg = ""
            };

            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            oRetResult.DataOutPackets.Add("ReportConfigMetaData",
                    JsonConvert.SerializeObject(
                        ReportDashboardDataAccess.getActiveReportConfiguration(oPageDataSpec["ReportName"], ReportType.GridReport))
                    );
            oRetResult.DataOutPackets.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetResult.DataOutPackets.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));
            oRetResult.DataOutPackets.Add("AllControllingBranches", JsonConvert.SerializeObject(GlobalDataAccess.getAllControllingBranches()));
            oRetResult.DataOutPackets.Add("AllSiteBranches", JsonConvert.SerializeObject(
                GlobalDataAccess.getAllSiteBranches(oLogisticSessionData.LoginUser.Code!, AppGlobalConfigData.oMigrationDataModelStatus.UserAssignedBranches)
                ));

            return oRetResult;
        }

        public static ApiOutputWrap getMISPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResult = new ApiOutputWrap()
            {
                Result = 1,
                DataOutPackets = new Dictionary<string, string>(),
                oDataOutPackets = new Dictionary<string, object>(),
                ErrorMsg = ""
            };

            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            oRetResult.DataOutPackets.Add("ReportConfigMetaData",
                    JsonConvert.SerializeObject(
                        ReportDashboardDataAccess.getActiveReportConfiguration(oPageDataSpec["ReportName"], ReportType.GridReport))
                    );
            oRetResult.DataOutPackets.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetResult.DataOutPackets.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));
            oRetResult.DataOutPackets.Add("AllControllingBranches", JsonConvert.SerializeObject(GlobalDataAccess.getAllControllingBranches()));
            oRetResult.DataOutPackets.Add("AllSiteBranches", JsonConvert.SerializeObject(
                GlobalDataAccess.getAllSiteBranches(oLogisticSessionData.LoginUser.Code!, AppGlobalConfigData.oMigrationDataModelStatus.UserAssignedBranches)
                ));

            return oRetResult;
        }

        /* Booking Register */
        public static ApiOutputWrap getBookingRegisterPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResult = new ApiOutputWrap()
            {
                Result = 1,
                DataOutPackets = new Dictionary<string, string>(),
                oDataOutPackets = new Dictionary<string, object>(),
                ErrorMsg = ""
            };

            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            oRetResult.DataOutPackets.Add("ReportConfigMetaData", 
                    JsonConvert.SerializeObject(
                        ReportDashboardDataAccess.getActiveReportConfiguration(oPageDataSpec["ReportName"], ReportType.GridReport))
                    );
            oRetResult.DataOutPackets.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetResult.DataOutPackets.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));
            oRetResult.DataOutPackets.Add("AllControllingBranches", JsonConvert.SerializeObject(GlobalDataAccess.getAllControllingBranches()));
            oRetResult.DataOutPackets.Add("AllSiteBranches", JsonConvert.SerializeObject(
                GlobalDataAccess.getAllSiteBranches(oLogisticSessionData.LoginUser.Code!, AppGlobalConfigData.oMigrationDataModelStatus.UserAssignedBranches)
                ));

            return oRetResult;
        }

        /* GdmSummary */
        public static ApiOutputWrap getGdmRegisterPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetValue = new ApiOutputWrap() { Result = 1, ErrorMsg = "", 
                DataOutPackets = new Dictionary<string, string>() };
            string sAppVariableNames = oPageDataSpec["AppVariableNames"];

            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            oRetValue.DataOutPackets.Add("ReportConfigMetaData",
                    JsonConvert.SerializeObject(
                        ReportDashboardDataAccess.getActiveReportConfiguration(oPageDataSpec["ReportName"], ReportType.GridReport))
                    );
            oRetValue.DataOutPackets.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.DataOutPackets.Add("AllControllingBranches", JsonConvert.SerializeObject(GlobalDataAccess.getAllControllingBranches()));
            oRetValue.DataOutPackets.Add("AllSiteBranches", JsonConvert.SerializeObject(
                GlobalDataAccess.getAllSiteBranches(oLogisticSessionData.LoginUser.Code!, AppGlobalConfigData.oMigrationDataModelStatus.UserAssignedBranches)
                ));

            return oRetValue;
        }

        /* LhsRegister */
        public static ApiOutputWrap getLhsRegisterPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetValue = new ApiOutputWrap()
            {
                Result = 1,
                ErrorMsg = "",
                DataOutPackets = new Dictionary<string, string>()
            };
            string sAppVariableNames = oPageDataSpec["AppVariableNames"];            

            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            oRetValue.DataOutPackets.Add("ReportConfigMetaData",
                    JsonConvert.SerializeObject(
                        ReportDashboardDataAccess.getActiveReportConfiguration(oPageDataSpec["ReportName"], ReportType.GridReport))
                    );

            oRetValue.DataOutPackets.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.DataOutPackets.Add("AllVehicleVendors", JsonConvert.SerializeObject(GlobalDataAccess.getAllVehicleVendors()));
            oRetValue.DataOutPackets.Add("AllControllingBranches", JsonConvert.SerializeObject(GlobalDataAccess.getAllControllingBranches()));
            oRetValue.DataOutPackets.Add("AllSiteBranches", JsonConvert.SerializeObject(
                GlobalDataAccess.getAllSiteBranches(oLogisticSessionData.LoginUser.Code!, AppGlobalConfigData.oMigrationDataModelStatus.UserAssignedBranches)
                ));

            ApiLogService.writeApiLog(LogType.Debug, "getLhsRegisterPageData() 01", oRetValue.DataOutPackets.Keys.Count.ToString());
            return oRetValue;
        }

        /* LR Transaction History */
        public static ApiOutputWrap getLrTransactionHistoryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResult = new ApiOutputWrap()
            {
                Result = 1,
                DataOutPackets = new Dictionary<string, string>(),
                oDataOutPackets = new Dictionary<string, object>(),
                ErrorMsg = ""
            };

            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            oRetResult.DataOutPackets.Add("ReportConfigMetaData",
                    JsonConvert.SerializeObject(
                        ReportDashboardDataAccess.getActiveReportConfiguration(oPageDataSpec["ReportName"], ReportType.GridReport))
                    );
            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            oRetResult.DataOutPackets.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetResult.DataOutPackets.Add("AllControllingBranches", JsonConvert.SerializeObject(GlobalDataAccess.getAllControllingBranches()));
            oRetResult.DataOutPackets.Add("AllSiteBranches", JsonConvert.SerializeObject(
                GlobalDataAccess.getAllSiteBranches(oLogisticSessionData.LoginUser.Code!, AppGlobalConfigData.oMigrationDataModelStatus.UserAssignedBranches)
                ));

            return oRetResult;
        }
        //public static ApiOutputWrap getLrDashboardPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        //{
        //    ApiOutputWrap oRetResult = new ApiOutputWrap()
        //    {
        //        Result = 1,
        //        DataOutPackets = new Dictionary<string, string>(),
        //        oDataOutPackets = new Dictionary<string, object>(),
        //        ErrorMsg = ""
        //    };

        //    Dictionary<string, string> oRetValue = new Dictionary<string, string>();
        //    LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

        //    oRetResult.DataOutPackets.Add("ReportConfigMetaData",
        //            JsonConvert.SerializeObject(
        //                ReportDashboardDataAccess.getActiveReportConfiguration(oPageDataSpec["ReportName"], ReportType.GridReport))
        //            );
        //    string sAppVariableNames = oPageDataSpec["AppVariableNames"];
        //    oRetResult.DataOutPackets.Add("DropdownList", AppDataAccess.getAppVariables(sAppVariableNames));

        //    oRetResult.DataOutPackets.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));


        //    return oRetResult;
        //}
        public static ApiOutputWrap getLrDashboardPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResult = new ApiOutputWrap()
            {
                Result = 1,
                DataOutPackets = new Dictionary<string, string>(),
                oDataOutPackets = new Dictionary<string, object>(),
                ErrorMsg = ""
            };

            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            oRetResult.DataOutPackets.Add("ReportConfigMetaData",
                    JsonConvert.SerializeObject(
                        ReportDashboardDataAccess.getActiveReportConfiguration(oPageDataSpec["ReportName"], ReportType.GridReport))
                    );
            oRetResult.DataOutPackets.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetResult.DataOutPackets.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));

            oRetResult.DataOutPackets.Add("AllSiteBranches", JsonConvert.SerializeObject(GlobalDataAccess.getAllSiteBranches("", "")));



            return oRetResult;
        }
        public static ApiOutputWrap get_Data_For_Trip_Report(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResult = new ApiOutputWrap()
            {
                Result = 1,
                DataOutPackets = new Dictionary<string, string>(),
                oDataOutPackets = new Dictionary<string, object>(),
                ErrorMsg = ""
            };

            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            oRetResult.DataOutPackets.Add("ReportConfigMetaData",
                    JsonConvert.SerializeObject(
                        ReportDashboardDataAccess.getActiveReportConfiguration(oPageDataSpec["ReportName"], ReportType.GridReport))
                    );
            oRetResult.DataOutPackets.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetResult.DataOutPackets.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));

            oRetResult.DataOutPackets.Add("AllSiteBranches", JsonConvert.SerializeObject(GlobalDataAccess.getAllSiteBranches("", "")));
            //oRetResult.DataOutPackets.Add("AllSiteArea", JsonConvert.SerializeObject(GlobalDataAccess.getAllArea("", "")));



            return oRetResult;
        }
        public static ApiOutputWrap getGcPendingForLCMPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResult = new ApiOutputWrap()
            {
                Result = 1,
                DataOutPackets = new Dictionary<string, string>(),
                oDataOutPackets = new Dictionary<string, object>(),
                ErrorMsg = ""
            };

            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            oRetResult.DataOutPackets.Add("ReportConfigMetaData",
                    JsonConvert.SerializeObject(
                        ReportDashboardDataAccess.getActiveReportConfiguration(oPageDataSpec["ReportName"], ReportType.GridReport))
                    );
            oRetResult.DataOutPackets.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetResult.DataOutPackets.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));

            oRetResult.DataOutPackets.Add("AllSiteBranches", JsonConvert.SerializeObject(GlobalDataAccess.getAllSiteBranches("", "")));
            oRetResult.DataOutPackets.Add("AllSiteArea", JsonConvert.SerializeObject(GlobalDataAccess.getAllArea("", "")));



            return oRetResult;
        }
        public static ApiOutputWrap get_pending_gdm_ForlhsageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResult = new ApiOutputWrap()
            {
                Result = 1,
                DataOutPackets = new Dictionary<string, string>(),
                oDataOutPackets = new Dictionary<string, object>(),
                ErrorMsg = ""
            };

            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            oRetResult.DataOutPackets.Add("ReportConfigMetaData",
                    JsonConvert.SerializeObject(
                        ReportDashboardDataAccess.getActiveReportConfiguration(oPageDataSpec["ReportName"], ReportType.GridReport))
                    );
            oRetResult.DataOutPackets.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetResult.DataOutPackets.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));

            oRetResult.DataOutPackets.Add("AllSiteBranches", JsonConvert.SerializeObject(GlobalDataAccess.getAllSiteBranches("", "")));
            oRetResult.DataOutPackets.Add("AllSiteArea", JsonConvert.SerializeObject(GlobalDataAccess.getAllArea("", "")));



            return oRetResult;
        }
        public static ApiOutputWrap get_rpt_pendingDrsForSettlement(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResult = new ApiOutputWrap()
            {
                Result = 1,
                DataOutPackets = new Dictionary<string, string>(),
                oDataOutPackets = new Dictionary<string, object>(),
                ErrorMsg = ""
            };

            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            oRetResult.DataOutPackets.Add("ReportConfigMetaData",
                    JsonConvert.SerializeObject(
                        ReportDashboardDataAccess.getActiveReportConfiguration(oPageDataSpec["ReportName"], ReportType.GridReport))
                    );
            oRetResult.DataOutPackets.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetResult.DataOutPackets.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));

            oRetResult.DataOutPackets.Add("AllSiteBranches", JsonConvert.SerializeObject(GlobalDataAccess.getAllSiteBranches("", "")));
            oRetResult.DataOutPackets.Add("AllSiteArea", JsonConvert.SerializeObject(GlobalDataAccess.getAllArea("", "")));



            return oRetResult;
        }
        public static ApiOutputWrap get_rpt_pendingGcforBilling(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResult = new ApiOutputWrap()
            {
                Result = 1,
                DataOutPackets = new Dictionary<string, string>(),
                oDataOutPackets = new Dictionary<string, object>(),
                ErrorMsg = ""
            };

            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            oRetResult.DataOutPackets.Add("ReportConfigMetaData",
                    JsonConvert.SerializeObject(
                        ReportDashboardDataAccess.getActiveReportConfiguration(oPageDataSpec["ReportName"], ReportType.GridReport))
                    );
            oRetResult.DataOutPackets.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetResult.DataOutPackets.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));

            oRetResult.DataOutPackets.Add("AllSiteBranches", JsonConvert.SerializeObject(GlobalDataAccess.getAllSiteBranches("", "")));
            oRetResult.DataOutPackets.Add("AllSiteArea", JsonConvert.SerializeObject(GlobalDataAccess.getAllArea("", "")));



            return oRetResult;
        }

        public static ApiOutputWrap getTdsReportPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResult = new ApiOutputWrap()
            {
                Result = 1,
                DataOutPackets = new Dictionary<string, string>(),
                oDataOutPackets = new Dictionary<string, object>(),
                ErrorMsg = ""
            };

            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            oRetResult.DataOutPackets.Add("ReportConfigMetaData",
                    JsonConvert.SerializeObject(
                        ReportDashboardDataAccess.getActiveReportConfiguration(oPageDataSpec["ReportName"], ReportType.GridReport))
                    );
            oRetResult.DataOutPackets.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetResult.DataOutPackets.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));

            oRetResult.DataOutPackets.Add("AllSiteBranches", JsonConvert.SerializeObject(GlobalDataAccess.getAllSiteBranches("", "")));
            oRetResult.DataOutPackets.Add("AllSiteArea", JsonConvert.SerializeObject(GlobalDataAccess.getAllArea("", "")));



            return oRetResult;
        }

        public static ApiOutputWrap getPayableoutstandingBd(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResult = new ApiOutputWrap()
            {
                Result = 1,
                DataOutPackets = new Dictionary<string, string>(),
                oDataOutPackets = new Dictionary<string, object>(),
                ErrorMsg = ""
            };

            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            oRetResult.DataOutPackets.Add("ReportConfigMetaData",
                    JsonConvert.SerializeObject(
                        ReportDashboardDataAccess.getActiveReportConfiguration(oPageDataSpec["ReportName"], ReportType.GridReport))
                    );
            oRetResult.DataOutPackets.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetResult.DataOutPackets.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));

            oRetResult.DataOutPackets.Add("AllSiteBranches", JsonConvert.SerializeObject(GlobalDataAccess.getAllSiteBranches("", "")));
            oRetResult.DataOutPackets.Add("AllSiteArea", JsonConvert.SerializeObject(GlobalDataAccess.getAllArea("", "")));



            return oRetResult;
        }

        public static ApiOutputWrap getRecieveableOutstandingBd(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResult = new ApiOutputWrap()
            {
                Result = 1,
                DataOutPackets = new Dictionary<string, string>(),
                oDataOutPackets = new Dictionary<string, object>(),
                ErrorMsg = ""
            };

            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            oRetResult.DataOutPackets.Add("ReportConfigMetaData",
                    JsonConvert.SerializeObject(
                        ReportDashboardDataAccess.getActiveReportConfiguration(oPageDataSpec["ReportName"], ReportType.GridReport))
                    );
            oRetResult.DataOutPackets.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetResult.DataOutPackets.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));

            oRetResult.DataOutPackets.Add("AllSiteBranches", JsonConvert.SerializeObject(GlobalDataAccess.getAllSiteBranches("", "")));
            oRetResult.DataOutPackets.Add("AllSiteArea", JsonConvert.SerializeObject(GlobalDataAccess.getAllArea("", "")));



            return oRetResult;
        }

        public static ApiOutputWrap getGstrNccReport(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResult = new ApiOutputWrap()
            {
                Result = 1,
                DataOutPackets = new Dictionary<string, string>(),
                oDataOutPackets = new Dictionary<string, object>(),
                ErrorMsg = ""
            };

            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            oRetResult.DataOutPackets.Add("ReportConfigMetaData",
                    JsonConvert.SerializeObject(
                        ReportDashboardDataAccess.getActiveReportConfiguration(oPageDataSpec["ReportName"], ReportType.GridReport))
                    );
            oRetResult.DataOutPackets.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetResult.DataOutPackets.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));

            oRetResult.DataOutPackets.Add("AllSiteBranches", JsonConvert.SerializeObject(GlobalDataAccess.getAllSiteBranches("", "")));
            oRetResult.DataOutPackets.Add("AllSiteArea", JsonConvert.SerializeObject(GlobalDataAccess.getAllArea("", "")));



            return oRetResult;
        }

    }
}
