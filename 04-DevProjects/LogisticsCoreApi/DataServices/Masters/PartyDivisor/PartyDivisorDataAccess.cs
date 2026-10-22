using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.PartyDivisor;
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
using Microsoft.Data.SqlClient;


namespace LogisticsCoreApi.DataServices.Masters.PartyDivisor
{
    public class PartyDivisorDataAccess
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int oEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);
            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            PartyDivisorEntity oEntity = new PartyDivisorEntity();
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
                PartyDivisorEntity oEntity = getEntityGraph(nEntityRowId);
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }
            catch (Exception oException)
            {
                string oErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "*Party Divisor saveEntityGraphMain() Exception Info *", oException.Message);
                oRetData.Add("StatusMsg", String.Format(oErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = oErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("Party Divisor saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }
        private static PartyDivisorEntity getEntityGraph(int oEntityRowId)
        {
            PartyDivisorEntity oEntity = new PartyDivisorEntity();
            List<object> oDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;

            try
            {
                if (oEntityRowId < 0)
                {
                    oEntity.partydivisor = (PartyDivisorDataModel)RafaiWFOrmImplementation.getNewDataObject(typeof(PartyDivisorDataModel));
                    oEntity.partydivisor.DataState.DBAction = DBActionState.Create;
                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand userSqlCmd = new SqlCommand("lgt_sp_getEntityGraphPartyDivisor", oSqlConn))
                        {
                            userSqlCmd.CommandType = CommandType.StoredProcedure;
                            userSqlCmd.Parameters.AddWithValue("@nEntityRowId", oEntityRowId);
                            oSqlConn.Open();
                            oSqlReader = userSqlCmd.ExecuteReader();
                            oDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(PartyDivisorDataModel), typeof(PartyDivisorDataModel).GetProperties(), oSqlReader);

                            if (oDataObjects.Count > 0)
                            {
                                oEntity.partydivisor = (PartyDivisorDataModel)oDataObjects[0];
                                oEntity.partydivisor.DataState.DBAction = DBActionState.Update;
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
            PartyDivisorEntity? oEntryEntity = null;
            PartyDivisorEntity? oSavedEntity = null;
            string oStatusMsg = "";
            Boolean lIsNewEntry = false;

            try
            {
                oEntryEntity = JsonConvert.DeserializeObject<PartyDivisorEntity>(oEntryEntityGraph);
                lIsNewEntry = (oEntryEntity.partydivisor.DataState.DBAction == DBActionState.Create) ? true : false;

                oRetResponse = managePreSaveValidations(oEntryEntity, lIsNewEntry, oCoreSessionData);

                if (oRetResponse.Result == 1)
                {
                    oStatusMsg = (oEntryEntity.partydivisor.DataState.DBAction == DBActionState.Create) ?
                        "New Party Divisor Entry created successfully with Customer Name. as '{0}'." : "Existing Party Divisor with Name '{0}' updated successfully.";

                    oPreSaveData = managePreSaveData(oEntryEntity!, oCoreSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oEntryEntity!, oPreSaveData, oCoreSessionData);
                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.partydivisor.RowId));

                    oRetData.Add("StatusMsg", String.Format(oStatusMsg, oSavedEntity.partydivisor.CustomerId.Text!));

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
                ApiLogService.writeApiLog(LogType.Debug, "* Party Divisor saveEntityGraphMain() Exception Info *", oException.Message);
                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("Party Divisor saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }
        private static ApiOutputWrap managePreSaveValidations(PartyDivisorEntity oEntryEntity, Boolean lIsNewEntity, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };

            if ((lIsNewEntity))
            {
                try
                {
                    int customerId = int.Parse(oEntryEntity.partydivisor.CustomerId.Code);
                    int transportMode = int.Parse(oEntryEntity.partydivisor.TransportMode.Code);


                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand command = new SqlCommand("lgt_sp_Check_Divisor_Validation", oSqlConn))
                        {
                            command.CommandType = CommandType.StoredProcedure;

                            command.Parameters.AddWithValue("@CustomerId", customerId);
                            command.Parameters.AddWithValue("@TransportMode", transportMode);

                            oSqlConn.Open();

                            SqlDataReader reader = command.ExecuteReader();
                            if (reader.Read())
                            {
                                int result = reader.GetInt32(reader.GetOrdinal("Result"));
                                string message = reader.IsDBNull(reader.GetOrdinal("Message")) ? null : reader.GetString(reader.GetOrdinal("Message"));

                                if (result == 0)
                                {
                                    ApiLogService.writeApiLog(LogType.Debug, "Validation failed", message);
                                    oRetResponse.Result = -1;
                                    oRetResponse.ErrorMsg = message;
                                }
                            }
                        }
                    }
                }
                catch (Exception ex)
                {
                    ApiLogService.writeApiLog(LogType.Debug, "Database error during validation", ex.Message);
                    oRetResponse.Result = -1;
                    oRetResponse.ErrorMsg = "An internal error occurred during validation.";
                }
            }
            else
            {
                ApiLogService.writeApiLog(LogType.Debug, "managePreSaveValidations() 01 Edit mode", "Party Divisor managePreSaveValidations edit mode");
            }

            return oRetResponse;
        }
        private static Dictionary<string, string> managePreSaveData(PartyDivisorEntity oEntryEntity, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            PartyDivisorDataModel oexchangeHead = oEntryEntity.partydivisor!;

            List<string> oAddedRowIds = new List<string>();
            List<string> oDeletedRowIds = new List<string>();

            if (oexchangeHead.DataState.DBAction == DBActionState.Create)
            {

            }

            string AddedIssueRowIds = string.Join(",", oAddedRowIds.ToArray());
            string DeletedIssueRowIds = string.Join(",", oDeletedRowIds.ToArray());
            oRetValues.Add("AddedRowIds", AddedIssueRowIds);
            oRetValues.Add("DeletedRowIds", DeletedIssueRowIds);
            return oRetValues;
        }
        private static PartyDivisorEntity saveEntityGraphByOrm(PartyDivisorEntity oPreProcessedEntity, Dictionary<string, string> oPreSaveData, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();

            oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            Boolean lIsNewEntry = (oPreProcessedEntity.partydivisor.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear = "";

            string oSaveSql = "", oPostSaveSql = "";
            string oSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "Party Divisor Save Block");

            object[] oTableObjects = { };
            PartyDivisorEntity oRetValue = new PartyDivisorEntity();

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 01", String.Format("Saved Begin. Party Divisor Entry mode is '{0}'", oPreProcessedEntity.partydivisor.DataState.DBAction));

            oSaveBlock = oSaveBlock.Replace("%SAVE-BLOCK-ID%", "Party Divisor Save Block");
            oSaveBlock = oSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            oSaveBlock = oSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");
            oPostSaveSql = @"

             exec lgt_sp_postSavePartyDivisor 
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

            oTableObjects = new List<PartyDivisorDataModel>() { oPreProcessedEntity.partydivisor! }.ToArray();
            oSaveSqls.Add("partydivisor",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(PartyDivisorDataModel)),
                        oTableObjects,
                        typeof(PartyDivisorDataModel).GetProperties(), -1)
                    );

            oSaveSql = oSaveSql + oSaveSqls["partydivisor"].DeleteSql;
            oSaveSql = oSaveSql + oSaveSqls["partydivisor"].InsertSql;
            oSaveSql = oSaveSql + oSaveSqls["partydivisor"].UpdateSql;


            oPostSaveSql = String.Format(oPostSaveSql,
                    oPreProcessedEntity.partydivisor.RowId, (lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,

                    oPreSaveData["AddedRowIds"], oPreSaveData["DeletedRowIds"],
                    JsonConvert.SerializeObject(oPreProcessedEntity)
                );

            oSaveBlock = oSaveBlock.Replace("%CUSTOM-POST-SQL%", oPostSaveSql);
            oSaveBlock = oSaveBlock.Replace("%SAVE-SQL%", oSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", oSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref oSaveBlock);
            oRetValue = getEntityGraph(oPreProcessedEntity.partydivisor.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 03", String.Format("Save Done. Row Id are {0} {1}", oRetValue.partydivisor.RowId, oRetValue.partydivisor.RowId));

            return oRetValue;
        }
    }
}
