
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.ReportManager;
using LogisticsCoreApi.DataServices.Domain;
using Microsoft.Data.SqlClient;
using Newtonsoft.Json;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.CoreDesign;
using RafaiWFCore.DataModel.Utility;
using RafaiWFCore.Utility;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Design;
using RafaiWFOrm.RafaiWFOrm.Implementation;
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataServices.Masters.ReportManager
{
    public class ReportManagerDataAccess
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = int.Parse(oPageDataSpec["EntityRowId"]);
            //  Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            // Custom dropdown from SP
            oDropdownListData.Add("ReportDashboardList", getReportDashboardDropdown());

            ReportManagerEntity oEntity = new ReportManagerEntity();
            oEntity = getEntityGraph(nEntityRowId);

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
            oRetValue.Add("LogicalSqlConfigDetailRecord", JsonConvert.SerializeObject(getLogicalSqlConfigDetailRecord()));
            oRetValue.Add("ReportColumnConfigDetailRecord", JsonConvert.SerializeObject(getReportColumnConfigDetailRecord()));
            return oRetValue;
        }

        private static LogicalSqlConfig getLogicalSqlConfigDetailRecord()
        {
            LogicalSqlConfig oRetValue = new LogicalSqlConfig();
            oRetValue = (LogicalSqlConfig)RafaiWFOrmImplementation.getNewDataObject(typeof(LogicalSqlConfig));
            ApiLogService.writeApiLog(LogType.Debug, "getDetailEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        private static List<AppDropdownListElement> getReportDashboardDropdown()
        {
            List<AppDropdownListElement> oList = new List<AppDropdownListElement>();

            try
            {
                using (SqlConnection con = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                using (SqlCommand cmd = new SqlCommand("lgt_sp_GetReportType", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;

                    con.Open();

                    using (SqlDataReader dr = cmd.ExecuteReader())
                    {
                        while (dr.Read())
                        {
                            oList.Add(new AppDropdownListElement
                            {
                                Code = dr["Code"].ToString(),
                                Text = dr["Text"].ToString()
                            });
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ApiLogService.writeExceptionApiLog("getReportDashboardDropdown()", ex);
            }

            return oList;
        }
        private static ReportColumnConfig getReportColumnConfigDetailRecord()
        {
            ReportColumnConfig oRetValue = new ReportColumnConfig();
            oRetValue = (ReportColumnConfig)RafaiWFOrmImplementation.getNewDataObject(typeof(ReportColumnConfig));
            ApiLogService.writeApiLog(LogType.Debug, "getDetailEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }
        private static ReportManagerEntity getEntityGraph(int nEntityRowId)
        {
            ReportManagerEntity oEntity = new ReportManagerEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;

            try
            {
                if (nEntityRowId < 0)
                {
                    oEntity.reportConfig = (ReportConfig)RafaiWFOrmImplementation.getNewDataObject(typeof(ReportConfig));
                    oEntity.reportConfig.DataState.DBAction = DBActionState.Create;
                    oEntity.logicalSqlConfigs = new List<LogicalSqlConfig>();
                    oEntity.reportColumnConfigs = new List<ReportColumnConfig>();

                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getEntityGraphReport_Manager", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();

                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(ReportConfig), typeof(ReportConfig).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                oEntity.reportConfig = (ReportConfig)aDataObjects[0];
                                oEntity.reportConfig.DataState.DBAction = DBActionState.Update;

                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LogicalSqlConfig), typeof(LogicalSqlConfig).GetProperties(), oSqlReader);
                                oEntity.logicalSqlConfigs = aDataObjects.Cast<LogicalSqlConfig>().ToList();
                                oEntity.logicalSqlConfigs.ForEach(detail => detail.DataState.DBAction = DBActionState.Update);

                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(ReportColumnConfig), typeof(ReportColumnConfig).GetProperties(), oSqlReader);
                                oEntity.reportColumnConfigs = aDataObjects.Cast<ReportColumnConfig>().ToList();
                                oEntity.reportColumnConfigs.ForEach(detail => detail.DataState.DBAction = DBActionState.Update);
                            }
                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getEntityGraph()", oException);
            }
            return oEntity;
        }


        public static ApiOutputWrap getEntityGraph(string sEntityRowId, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            int nEntityRowId;

            try
            {
                int.TryParse(sEntityRowId, out nEntityRowId);

                ReportManagerEntity oEntity = getEntityGraph(nEntityRowId);
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }

            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** Report Manager saveEntityGraphMain() Exception Info **", oException.Message);
                oRetData.Add("StatusMsg", string.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("Report Manager saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }


        public static ApiOutputWrap saveEntityGraphMain(string sUserEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();

            ReportManagerEntity? oUserEntryEntity = null;
            ReportManagerEntity? oSavedEntity = null;
            string sStatusMsg = "";
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            bool lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<ReportManagerEntity>(sUserEntryEntityGraph);
                lIsNewEntry = oUserEntryEntity.reportConfig.DataState.DBAction == DBActionState.Create ? true : false;

                ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphMain() 01", JsonConvert.SerializeObject(oUserEntryEntity));

                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (oUserEntryEntity.reportConfig.DataState.DBAction == DBActionState.Create) ?

                   "New Main Report Manager Entry created successfully with Title. as '{0}'." : "Existing Report Manager with Title Name. '{0}' updated successfully.";

                    oPreSaveData = managePreSaveData(oUserEntryEntity!, lIsNewEntry, oLogisticSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);

                    oRetData.Add("DocRowId", string.Format("{0}", oSavedEntity.reportConfig.RowId));
                    oRetData.Add("StatusMsg", string.Format(sStatusMsg, oSavedEntity.reportConfig.Title!));
                    oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedEntity));
                    oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
                }
            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", string.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }

        private static ApiOutputWrap managePreSaveValidations(ReportManagerEntity oUserEntryEntity, bool lIsNewEntity, LogisticSessionData oLogisticSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() };
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            try
            {
                string jsonString = JsonConvert.SerializeObject(oUserEntryEntity);

                using (SqlConnection con = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))

                using (SqlCommand cmd = new SqlCommand("lgt_sp_PreSave_Validation_ReasonMaster", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.Add("@JsonData", SqlDbType.NVarChar).Value = jsonString;

                    con.Open();

                    using (SqlDataReader dr = cmd.ExecuteReader())
                    {
                        if (dr.Read())
                        {
                            int isValid = Convert.ToInt32(dr["IsValid"]);
                            string message = Convert.ToString(dr["Message"]);

                            if (isValid == 0)
                            {
                                // Validation failed
                                oRetResponse.Result = -1;
                                oRetResponse.ErrorMsg = message;
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                string sErrorMsg = ex.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** managePreSaveValidations() Exception Info **", ex.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", ex.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("managePreSaveValidations()", ex);
            }

            return oRetResponse;
        }

        private static Dictionary<string, string> managePreSaveData(ReportManagerEntity oUserEntryEntity, bool lIsNewEntry, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            string sAddedRowIds = ""; string sDeletedRowIds = "";
            List<string> aAddedRowIds = new List<string>(); List<string> aDeletedRowIds = new List<string>();

            foreach (LogicalSqlConfig oDetail in oUserEntryEntity.logicalSqlConfigs)
            {
                if (oDetail.DataState.DBAction == DBActionState.Create)
                {
                    aAddedRowIds.Add(oDetail.RowId.ToString());
                }
                else if (oDetail.DataState.DBAction == DBActionState.Delete)
                {
                    aDeletedRowIds.Add(oDetail.RowId.ToString());
                }
            }

            sAddedRowIds = string.Join(",", aAddedRowIds.ToArray());
            sDeletedRowIds = string.Join(",", aDeletedRowIds.ToArray());

            oRetValues.Add("AddedRowIds", sAddedRowIds);
            oRetValues.Add("DeletedRowIds", sDeletedRowIds);

            return oRetValues;

        }

        private static ReportManagerEntity saveEntityGraphByOrm(ReportManagerEntity oPreProcessedEntity, Dictionary<string, string> oPreSaveData, LogisticSessionData oLogisticSessionData)
        {
            ReportManagerEntity oSavedEntity = new ReportManagerEntity();
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            bool lIsNewEntry = oPreProcessedEntity.reportConfig.DataState.DBAction == DBActionState.Create ? true : false;
            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);

            Dictionary<string, string> oBigParmValues = new Dictionary<string, string>();
            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "Report Manager Save Block");

            object[] aTableObjects = { };

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 01", string.Format("Saved Begin. Report Manager Entry mode is '{0}'", oPreProcessedEntity.reportConfig.DataState.DBAction));

            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "Report Manager Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            aTableObjects = new List<ReportConfig>() { oPreProcessedEntity.reportConfig }.ToArray();
            oSaveSqls.Add("reportConfig",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(ReportConfig)),
                        aTableObjects,
                        typeof(ReportConfig).GetProperties(), -1)
                    );

            aTableObjects = oPreProcessedEntity.logicalSqlConfigs.ToArray();
            oSaveSqls.Add("logicalSqlConfigs",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(LogicalSqlConfig)),
                        aTableObjects,
                        typeof(LogicalSqlConfig).GetProperties(), -1)
                    );

            aTableObjects = oPreProcessedEntity.reportColumnConfigs.ToArray();
            oSaveSqls.Add("reportColumnConfigs",
                    RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(ReportColumnConfig)),
                    aTableObjects,
                    typeof(ReportColumnConfig).GetProperties(),
                    oPreProcessedEntity.reportConfig.RowId)
                );

            sSaveSql = sSaveSql + oSaveSqls["reportConfig"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["reportConfig"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["reportConfig"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["logicalSqlConfigs"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["logicalSqlConfigs"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["logicalSqlConfigs"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["reportColumnConfigs"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["reportColumnConfigs"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["reportColumnConfigs"].UpdateSql;

            sPostSaveSql = @"
                    exec lgt_sp_postSaveReport_Manager
                        @nRowId = {0},
                        @lIsNewEntry = {1},
                        @nLoginBranchRowId = {2},
	                    @sFinancialYear = '{3}',   
                        @sAddedRowIds = '{4}', 
                        @sDeletedRowIds = '{5}',
                        @sJsonEntity = '{6}' ";

            sPostSaveSql = string.Format(sPostSaveSql,
                    oPreProcessedEntity.reportConfig.RowId, @lIsNewEntry ? "1" : "0",
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    oPreSaveData["AddedRowIds"], oPreSaveData["DeletedRowIds"],
                    JsonConvert.SerializeObject(oPreProcessedEntity)
                );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            oBigParmValues.Add("@sJsonEntity", JsonConvert.SerializeObject(oPreProcessedEntity));
            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 02",
                string.Format("About to exec SQL generated block: \n{0}\n{1}", oBigParmValues["@sJsonEntity"].Length, sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock, oBigParmValues);
            oSavedEntity = getEntityGraph(oPreProcessedEntity.reportConfig.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 03",
                string.Format("Save Done. Row Id, Report Manager No are {0} ", oSavedEntity.reportConfig.RowId));
            return oSavedEntity;
        }
    }
}

