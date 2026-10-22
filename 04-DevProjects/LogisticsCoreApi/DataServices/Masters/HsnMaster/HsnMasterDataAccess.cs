
using System.Data;
using Microsoft.Data.SqlClient;
using LogisticsCoreApi.DataServices.Domain;
using LogisticsCoreApi.DomainDesign;
using Newtonsoft.Json;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.CoreDesign;
using RafaiWFCore.DataModel.Utility;
using RafaiWFCore.Utility;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Design;
using RafaiWFOrm.RafaiWFOrm.Implementation;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.HsnMaster;

namespace LogisticsCoreApi.DataServices.Masters.HsnMaster
{
    public class HsnMasterDataAccess
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int oEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);
            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            HsnMasterEntity oEntity = new HsnMasterEntity();
            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oEntity = getEntityGraph(oEntityRowId);
            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
            return oRetValue;
        }
        public static ApiOutputWrap getEntityGraph(string oEntityRowId, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            int nEntityRowId;

            try 
            {
                int.TryParse(oEntityRowId, out nEntityRowId);
                HsnMasterEntity oEntity = getEntityGraph(nEntityRowId);
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }
            catch (Exception oException)
            {
                string oErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "*Hsn Master saveEntityGraphMain() Exception Info *", oException.Message);
                oRetData.Add("StatusMsg", String.Format(oErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = oErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("Hsn Master saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }
        private static HsnMasterEntity getEntityGraph(int oEntityRowId)
        {
            HsnMasterEntity oEntity = new HsnMasterEntity();
            List<object> oDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;

            try
            {
                if (oEntityRowId < 0)
                {
                    oEntity.hsnmaster = (HsnMasterDataModel)RafaiWFOrmImplementation.getNewDataObject(typeof(HsnMasterDataModel));
                    oEntity.hsnmaster.DataState.DBAction = DBActionState.Create;
                    oEntity.hsnmaster.CreateDate = DateTime.Now;
                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand userSqlCmd = new SqlCommand("lgt_sp_getEntityGraphHsnMaster", oSqlConn))
                        {
                            userSqlCmd.CommandType = CommandType.StoredProcedure;
                            userSqlCmd.Parameters.AddWithValue("@nEntityRowId", oEntityRowId);
                            oSqlConn.Open();
                            oSqlReader = userSqlCmd.ExecuteReader();
                            oDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(HsnMasterDataModel), typeof(HsnMasterDataModel).GetProperties(), oSqlReader);

                            if (oDataObjects.Count > 0)
                            {
                                oEntity.hsnmaster = (HsnMasterDataModel)oDataObjects[0];
                                oEntity.hsnmaster.DataState.DBAction = DBActionState.Update;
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
        public static ApiOutputWrap saveEntityGraphMain(string oEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();
            HsnMasterEntity? oEntryEntity = null;
            HsnMasterEntity? oSavedEntity = null;
            string oStatusMsg = "";
            Boolean lIsNewEntry = false;

            try
            {
                oEntryEntity = JsonConvert.DeserializeObject<HsnMasterEntity>(oEntryEntityGraph);
                lIsNewEntry = (oEntryEntity.hsnmaster.DataState.DBAction == DBActionState.Create) ? true : false;

                oRetResponse = managePreSaveValidations(oEntryEntity, lIsNewEntry, oCoreSessionData);

                if (oRetResponse.Result == 1)
                {
                    oStatusMsg = (oEntryEntity.hsnmaster.DataState.DBAction == DBActionState.Create) ?
                        "New Hsn Master Entry created successfully with Hsn No. as '{0}'." : "Existing Hsn Master with Hsn No '{0}' updated successfully.";

                    oPreSaveData = managePreSaveData(oEntryEntity!, oCoreSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oEntryEntity!, oPreSaveData, oCoreSessionData);
                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.hsnmaster.RowId));

                    oRetData.Add("StatusMsg", String.Format(oStatusMsg, oSavedEntity.hsnmaster.HsnNo!));

                    if (lIsNewEntry)
                    {
                        oRetData.Add("DataEntity", JsonConvert.SerializeObject(getEntityGraph(-1)));
                    }
                    else
                    {
                        oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedEntity));
                    }

                    oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };

                }
                else
                {
                    oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = oRetResponse.ErrorMsg, DataOutPackets = oRetData };
                }

            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "* Hsn Master saveEntityGraphMain() Exception Info *", oException.Message);
                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("Hsn Master saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }
        private static ApiOutputWrap managePreSaveValidations(HsnMasterEntity oEntryEntity, Boolean lIsNewEntity, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() };
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            try
            {
                string jsonString = JsonConvert.SerializeObject(oEntryEntity);

                using (SqlConnection con = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))

                using (SqlCommand cmd = new SqlCommand("lgt_sp_PreSave_Validation_HsnMaster", con))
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
        private static Dictionary<string, string> managePreSaveData(HsnMasterEntity oEntryEntity, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            HsnMasterDataModel hsnhead = oEntryEntity.hsnmaster!;

            List<string> oAddedRowIds = new List<string>();
            List<string> oDeletedRowIds = new List<string>();

            if (hsnhead.DataState.DBAction == DBActionState.Create)
            {

            }

            string AddedIssueRowIds = string.Join(",", oAddedRowIds.ToArray());
            string DeletedIssueRowIds = string.Join(",", oDeletedRowIds.ToArray());
            oRetValues.Add("AddedRowIds", AddedIssueRowIds);
            oRetValues.Add("DeletedRowIds", DeletedIssueRowIds);
            return oRetValues;
        }
        private static HsnMasterEntity saveEntityGraphByOrm(HsnMasterEntity oPreProcessedEntity, Dictionary<string, string> oPreSaveData, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();

            oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            Boolean lIsNewEntry = (oPreProcessedEntity.hsnmaster.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear = "";

            string oSaveSql = "", oPostSaveSql = "";
            string oSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "Hsn Master Save Block");

            object[] oTableObjects = { };
            HsnMasterEntity oRetValue = new HsnMasterEntity();

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 01", String.Format("Saved Begin. Hsn Master Entry mode is '{0}'", oPreProcessedEntity.hsnmaster.DataState.DBAction));

            oSaveBlock = oSaveBlock.Replace("%SAVE-BLOCK-ID%", "Hsn Master Save Block");
            oSaveBlock = oSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            oSaveBlock = oSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");
            oPostSaveSql = @"

             exec lgt_sp_postSaveHsnMaster 
                 @nRowId = {0},
                 @lIsNewEntry = {1},
                 @nLoginBranchRowId = {2},
                 @sFinancialYear = '{3}',   
                 @sAddedRowIds = '{4}', 
                 @sDeletedRowIds = '{5}',
                 @sJsonEntity ='{6}';
                 ";


            if (lIsNewEntry)
            {

            }
            else
            {

            }

            oTableObjects = new List<HsnMasterDataModel>() { oPreProcessedEntity.hsnmaster! }.ToArray();
            oSaveSqls.Add("hsnmaster",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(HsnMasterDataModel)),
                        oTableObjects,
                        typeof(HsnMasterDataModel).GetProperties(), -1)
                    );

            oSaveSql = oSaveSql + oSaveSqls["hsnmaster"].DeleteSql;
            oSaveSql = oSaveSql + oSaveSqls["hsnmaster"].InsertSql;
            oSaveSql = oSaveSql + oSaveSqls["hsnmaster"].UpdateSql;
            

            oPostSaveSql = String.Format(oPostSaveSql,
                    oPreProcessedEntity.hsnmaster.RowId, (lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,

                    oPreSaveData["AddedRowIds"], oPreSaveData["DeletedRowIds"],
                    JsonConvert.SerializeObject(oPreProcessedEntity)
                );

            oSaveBlock = oSaveBlock.Replace("%CUSTOM-POST-SQL%", oPostSaveSql);
            oSaveBlock = oSaveBlock.Replace("%SAVE-SQL%", oSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", oSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref oSaveBlock);
            oRetValue = getEntityGraph(oPreProcessedEntity.hsnmaster.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 03", String.Format("Save Done. Row Id are {0} {1}", oRetValue.hsnmaster.RowId, oRetValue.hsnmaster.RowId));

            return oRetValue;
        }
    }
}
