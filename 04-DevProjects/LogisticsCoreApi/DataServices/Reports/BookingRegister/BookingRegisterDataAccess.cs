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

namespace LogisticsCoreApi.DataServices.Reports.BookingRegister
{
    public class BookingRegisterDataAccess
    {
        public static Dictionary<string, string> getBookingRegisterPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames, oLogisticSessionData.LoginUserAccessClass.Code!));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));
            oRetValue.Add("UserAssignedBranches", JsonConvert.SerializeObject(getFromOrToBranches(oCoreSessionData, "FROM")));
            oRetValue.Add("AllBranches", JsonConvert.SerializeObject(getFromOrToBranches(oCoreSessionData, "TO")));

            return oRetValue;
        }

        public static List<Dictionary<string, string>> getFromOrToBranches(CoreSessionData oCoreSessionData, string sWhichBranches)
        {
            List<Dictionary<string, string>>? aResultDataRows = new List<Dictionary<string, string>>();
            List<QueryParameter> aQueryParameter = new List<QueryParameter>();
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsFromBranches = (sWhichBranches == "FROM") ? true : false;
            string sSpName = (lIsFromBranches) ? "lgt_sp_login_user_branches" : "lgt_sp_all_branches";

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                using (SqlConnection oConnection = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand(sSpName, oConnection))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@nTopRows", Int32.MaxValue);
                        oSqlCmd.Parameters.AddWithValue("@sUserSearchText", "%");
                        oSqlCmd.Parameters.AddWithValue("@sExcludeRowIds", "");
                        oSqlCmd.Parameters.AddWithValue("@sUmbrellaSearchText", "");
                        if (lIsFromBranches)
                        {
                            oSqlCmd.Parameters.AddWithValue("@sLoginUserRowId", oLogisticSessionData.LoginUser.Code);
                        }

                        oConnection.Open();
                        SqlDataReader oSqlReader = oSqlCmd.ExecuteReader();
                        string[] aSqlColumns = Enumerable.Range(0, oSqlReader.FieldCount).Select(i => oSqlReader.GetName(i)).ToArray();

                        while (oSqlReader.Read())
                        {
                            Dictionary<string, string> oResultRow = new Dictionary<string, string>();
                            for (int i = 0; i < oSqlReader.FieldCount; i++)
                            {
                                oResultRow.Add(aSqlColumns[i], String.Format("{0}", oSqlReader.GetValue(i)));
                            }
                            aResultDataRows.Add(oResultRow);
                        }
                        oConnection.Close();
                    }
                }

            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("retrieveLegacyLoginSessionData()", oException);
            }
            //ApiLogService.writeApiLog(LogType.Debug, "getBranchesAssignedToLoginUser()", JsonConvert.SerializeObject(aResultDataRows));
            return aResultDataRows;
        }

        public static ApiOutputWrap getGridReportWrapperResult(Dictionary<string, string> oReportParms, CoreSessionData oCoreSessionData) 
        {

            string sRetValue = ""; 
            Dictionary<string, string> oRetPackets = new Dictionary<string, string>();
            ApiOutputWrap oRetResult = new ApiOutputWrap() { Result = 1, 
                DataOutPackets = new Dictionary<string, string>(), oDataOutPackets = new Dictionary<string, object>(),
                ErrorMsg = ""
            };
            
            GridReportApiContext nGridReportApiContext = (GridReportApiContext)Int32.Parse(oReportParms["ReportApiContext"]);
            ApiLogService.writeApiLog(LogType.Debug, "getGridReportWrapperResult() 01", String.Format("Got Report API context as '{0}' ",nGridReportApiContext));

            switch (nGridReportApiContext) {
                case GridReportApiContext.RunReportOnly:
                    oRetResult = ToolsDataAccess.ExecuteProcedureByLogicalSqlName("booking_register_report",  oReportParms["ReportSqlParameters"],
                            oCoreSessionData, false);
                    break;

                case GridReportApiContext.RunReportAndExportCsv:
                    oRetResult = ToolsDataAccess.ExecuteProcedureByLogicalSqlName("booking_register_report", oReportParms["ReportSqlParameters"],
                            oCoreSessionData, false);

                    /* UI has send empty ReportResultData, now fill it with locally retrieved report data */
                    oReportParms["ReportResultData"] = JsonConvert.SerializeObject(oRetResult.oDataOutPackets["Result1"]);
                    sRetValue = exportBookingRegisterDataToCsv(oReportParms, oCoreSessionData);                    

                    oRetPackets.Add("RetValue", sRetValue);

                    /* Consumed original out wrap with huge result data now oveerwrite it and send only donwload file name with status to UI */
                    oRetResult = new ApiOutputWrap()
                    {
                        Result = 1,
                        DataOutPackets = oRetPackets,
                        oDataOutPackets = new Dictionary<string, object>(),
                        ErrorMsg = ""
                    };
                    break;

                case GridReportApiContext.ExportCsvFromClientData:
                    break;

                default:
                    break;

            }
            return oRetResult;
        }

        public static string exportBookingRegisterDataToCsv(Dictionary<string, string> oPostData, CoreSessionData oCoreSessionData)
        {
            string sReportName = "", sReportUniqueField = "", sRetValue = "";

            List <Dictionary<string, object>> aReportData = null;
            List<Dictionary<string, string>> aExportColumnInfo = null;

            try
            {
                sReportName = oPostData["ReportName"];
                sReportUniqueField = oPostData["ReportUniqueField"];
                aReportData = JsonConvert.DeserializeObject<List<Dictionary<string, object>>>(oPostData["ReportResultData"])!.ToList();
                aExportColumnInfo = JsonConvert.DeserializeObject<List<Dictionary<string, string>>>(oPostData["ReportDisplayColumns"])!.ToList();

                sRetValue = ToolsDataAccess.exportGridReportDataToCsv(oPostData["ReportName"], oPostData["ReportUniqueField"], aReportData, aExportColumnInfo);
            }
            catch (Exception oException) {
                ApiLogService.writeExceptionApiLog(oException.Message, oException);
                sRetValue = String.Format("{0},{1}", -1, oException.Message);
            }
            return sRetValue;
        }

        public static string exportGridReportDataToCsv1(string sReportName, string sReportUniqueField, 
                List<Dictionary<string, object>> aReportData, List<Dictionary<string, string>> aExportColumnInfo) {
            string sDownloadFileName = "", sTimeStamp = "", sFullDownloadFileName = "";
            DateTime oCurrentTimeStamp = DateTime.Now;
            int nStatus = 1; string sRetValue = "";

            List<string> aDataFieldKeys = new List<string>();
            Dictionary<string, object> oHeaderTitles = new Dictionary<string, object>();
            int nDataErrorCount = 0;

            try
            {
                sTimeStamp = String.Format("{0:yyyy}{1:MM}{2:dd}_{3:hh}{4:mm}{5:ss}{6:fff}",
                        oCurrentTimeStamp, oCurrentTimeStamp, oCurrentTimeStamp, oCurrentTimeStamp, oCurrentTimeStamp, oCurrentTimeStamp, oCurrentTimeStamp);
                sDownloadFileName = String.Format("{0}_{1}.csv", sReportName, sTimeStamp);
                sFullDownloadFileName = String.Format("{0}\\{1}", AppGlobalConfigData.DOWNLOAD_FILES_FOLDER, sDownloadFileName);						  
						  
                ApiLogService.writeApiLog(LogType.Debug, "exportGridReportDataToCsv() 01",
                    String.Format("Begin writting '{0}' report result #records '{1}' to CSV file '{2}'", sReportName, aReportData.Count, sDownloadFileName));						  

                foreach (Dictionary<string, string> oColumnInfo in aExportColumnInfo) {
                    aDataFieldKeys.Add(oColumnInfo["field"]);
                    oHeaderTitles.Add(oColumnInfo["headerName"], oColumnInfo["headerName"]);
                }

                using (var oStreamWriter = new StreamWriter(sFullDownloadFileName))
                using (var oCsvWriter = new CsvWriter(oStreamWriter, CultureInfo.InvariantCulture))
                {
                    oCsvWriter.WriteRecord(oHeaderTitles);
                    oCsvWriter.NextRecord();
                    Dictionary<string, object> oCsvDataRecord = new Dictionary<string, object>();

                    foreach (Dictionary<string, object> oFullData in aReportData) {
                        oCsvDataRecord = new Dictionary<string, object>();
                        foreach (string sField in aDataFieldKeys) {
                            oCsvDataRecord.Add(sField, oFullData[sField]);
                        }
                        try {
                            oCsvWriter.WriteRecord(oCsvDataRecord);
                            oCsvWriter.NextRecord();
                        }
                        catch (Exception oException) {
                            nDataErrorCount++;
                            ApiLogService.writeApiLog(LogType.Debug,
                                "exportReportDataToCsv() 99", String.Format("Error for Unique Field '{0}' = '{1}' '{2}'", 
                                    sReportUniqueField, oFullData[sReportUniqueField], oException.Message));
                        }
                    }
                }
                sRetValue = String.Format("{0},{1}/DownloadFiles/{2}", nStatus, AppGlobalConfigData.BASE_URL, sDownloadFileName);
                ApiLogService.writeApiLog(LogType.Debug, "exportGridReportDataToCsv() 02",
                    String.Format("Completed writting '{0}' report result #records '{1}' to CSV file '{2}' data errors = {3}",
                        sReportName, aReportData.Count, sDownloadFileName, nDataErrorCount));
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog(oException.Message, oException);
                sRetValue = String.Format("{0},{1}", -1, oException.Message);
            }
            return sRetValue;
        }
    }
}
