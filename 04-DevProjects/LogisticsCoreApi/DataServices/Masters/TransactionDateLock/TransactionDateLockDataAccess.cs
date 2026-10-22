using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.TransactionDateLockModel;
using LogisticsCoreApi.DataServices.Domain;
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
using Microsoft.Data.SqlClient;
using System.Data;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DomainDesign;

namespace LogisticsCoreApi.DataServices.Masters.TransactionDateLock
{
    public class TransactionDateLockDataAccess
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> transactionDatePageDataSpec, CoreSessionData transactionDateCoreSessionData)
        {
            Dictionary<string, string> tRetValue = new Dictionary<string, string>();
            string tAppVariableNames = transactionDatePageDataSpec["AppVariableNames"];
            string tAppListRefNames = transactionDatePageDataSpec["AppListRefNames"];
            int tEntityRowId = Int32.Parse(transactionDatePageDataSpec["EntityRowId"]);
            Dictionary<string, List<AppDropdownListElement>> tDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            TransactionDate tEntity = new TransactionDate();
            tDropdownListdata = UtilityDataAccess.getPageDropdownLists(tAppListRefNames);
            tEntity = getEntityGraph(tEntityRowId);
            tRetValue.Add("AppVariables", AppDataAccess.getAppVariables(tAppVariableNames));
            tRetValue.Add("DropdownList", JsonConvert.SerializeObject(tDropdownListdata));
            tRetValue.Add("DataEntity", JsonConvert.SerializeObject(tEntity));
            tRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(transactionDateCoreSessionData)));
            return tRetValue;
        }
        public static ApiOutputWrap getEntityGraph(string transactionDateEntityRowId, CoreSessionData tCoreSessionData)
        {
            ApiOutputWrap tRetResponse = new ApiOutputWrap();
            Dictionary<string, string> tRetData = new Dictionary<string, string>();
            int tEntityRowId;
            try
            {
                int.TryParse(transactionDateEntityRowId, out tEntityRowId);
                TransactionDate tEntity = getEntityGraph(tEntityRowId);
                tRetData.Add("DataEntity", JsonConvert.SerializeObject(tEntity));
                tRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = tRetData };
            }
            catch (Exception tException)
            {
                string sErrorMsg = tException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** Transaction Date Lock saveEntityGraphMain() Exception Info **", tException.Message);
                tRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", tException.Message));
                tRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = tRetData };
                ApiLogService.writeExceptionApiLog("Transaction Date Lock saveEntityGraphMain()", tException);
            }

            return tRetResponse;
        }
        private static TransactionDate getEntityGraph(int tEntityRowId)
        {
            TransactionDate tEntity = new TransactionDate();
            List<object> tDataObjects = new List<object>();
            SqlDataReader tSqlReader = null!;
            try
            {
                if (tEntityRowId < 0)
                {
                    tEntity = (TransactionDate)RafaiWFOrmImplementation.getNewDataObject(typeof(TransactionDate));
                    tEntity.DataState.DBAction = DBActionState.Create;
                }
                else
                {
                    using (SqlConnection tSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand tSqlCmd = new SqlCommand("lgt_sp_getTransactionDateLockEntityGraph", tSqlConn))   
                        {
                            tSqlCmd.CommandType = CommandType.StoredProcedure;
                            tSqlCmd.Parameters.AddWithValue("@nEntityRowId", tEntityRowId);
                            tSqlConn.Open();
                            tSqlReader = tSqlCmd.ExecuteReader();
                            tDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(TransactionDate), typeof(TransactionDate).GetProperties(), tSqlReader);

                            if (tDataObjects.Count > 0)
                            {
                                tEntity = (TransactionDate)tDataObjects[0];
                                tEntity.DataState.DBAction = DBActionState.Update;
                            }
                        }
                    }
                }
            }
            catch (Exception tException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getEntityGraph()", tException);
            }
            return tEntity;
        }
        public static ApiOutputWrap saveEntityGraphMain(string tEntityGraph, CoreSessionData tCoreSessionData)
        {
            ApiOutputWrap tRetResponse = new ApiOutputWrap();
            Dictionary<string, string> tRetData = new Dictionary<string, string>();
            Dictionary<string, string> tPreSaveData = new Dictionary<string, string>();
            TransactionDate? tEntity = null;
            TransactionDate? tSavedEntity = null;
            string tStatusMsg = "";
            LogisticSessionData tLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                tLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(tCoreSessionData);
                tEntity = JsonConvert.DeserializeObject<TransactionDate>(tEntityGraph);
                lIsNewEntry = (tEntity.DataState.DBAction == DBActionState.Create) ? true : false;
                tRetResponse = managePreSaveValidations(tEntity, lIsNewEntry, tLogisticSessionData);
                if (tRetResponse.Result == 1)
                {
                    tStatusMsg = (tEntity.DataState.DBAction == DBActionState.Create) ?
                    "New Transaction Date Lock Entry created successfully with ID as '{0}'." : "Existing Transaction Date Lock Entry with ID '{0}' saved successfully.";
                    tPreSaveData = managePreSaveData(tEntity!, tLogisticSessionData);
                    tSavedEntity = saveEntityGraphByOrm(tEntity!, tPreSaveData, tLogisticSessionData);

                    tRetData.Add("StatusMsg", String.Format(tStatusMsg, tSavedEntity.RowId!));

                    if (lIsNewEntry)
                    {
                        tRetData.Add("DataEntity", JsonConvert.SerializeObject(getEntityGraph(-1)));
                    }
                    else
                    {
                        tRetData.Add("DataEntity", JsonConvert.SerializeObject(tSavedEntity));
                    }
                    tRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = tRetData };
                }
            }
            catch (Exception tException)
            {
                string tErrorMsg = tException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** Transaction Date Lock saveEntityGraphMain() Exception Info **", tException.Message);

                tRetData.Add("StatusMsg", String.Format(tErrorMsg + " '{0}'", tException.Message));
                tRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = tErrorMsg, DataOutPackets = tRetData };
                ApiLogService.writeExceptionApiLog("Transaction Date Lock saveEntityGraphMain()", tException);
            }
            return tRetResponse;
        }
        private static ApiOutputWrap managePreSaveValidations(TransactionDate transactionEntryEntity, Boolean lIsNewEntity, LogisticSessionData transactionLogisticSessionData)
        {
            Dictionary<string, string> tParms = new Dictionary<string, string>();
            ApiOutputWrap transactionRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };

            if ((lIsNewEntity))
            {

            }
            else
            {
                ApiLogService.writeApiLog(LogType.Debug, "managePreSaveValidations() 01 Edit mode", "Transaction managePreSaveValidations edit mode");
            }

            return transactionRetResponse;
        }
        private static Dictionary<string, string> managePreSaveData(TransactionDate tEntryEntity, LogisticSessionData tLogisticSessionData)
        {
            Dictionary<string, string> tRetValues = new Dictionary<string, string>();
            TransactionDate transactionTat = tEntryEntity!;

            List<string> tAddedRowIds = new List<string>(); List<string> tDeletedRowIds = new List<string>();

            if (transactionTat.DataState.DBAction == DBActionState.Create)
            {

            }
            string sAddedRowIds = string.Join(",", tAddedRowIds.ToArray());
            string sDeletedRowIds = string.Join(",", tDeletedRowIds.ToArray());
            tRetValues.Add("AddedRowIds", sAddedRowIds);
            tRetValues.Add("DeletedRowIds", sDeletedRowIds);
            return tRetValues;
        }
        private static TransactionDate saveEntityGraphByOrm(TransactionDate transactionPreProcessedEntity, Dictionary<string, string> transactionPreSaveData, LogisticSessionData transactionLogisticSessionData)
        {
            Dictionary<string, SaveSql> tSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewEntry = (transactionPreProcessedEntity.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear = transactionLogisticSessionData.FinancialYear.Substring(transactionLogisticSessionData.FinancialYear.Length - 2);
            string tSaveSql = "", tPostSaveSql = "";
            string tSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "Transaction Date Lock Save Block");
            object[] tTableObjects = { };
            TransactionDate tRetValue = new TransactionDate();
            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 01", String.Format("Saved Begin. Transaction Date Lock Entry mode is '{0}'", transactionPreProcessedEntity.DataState.DBAction));

            /* Name the save block for expection error handling, declare and pre not needed in Transaction Date Lock */

            tSaveBlock = tSaveBlock.Replace("%SAVE-BLOCK-ID%", "Transaction Date Lock Save Block");
            tSaveBlock = tSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            tSaveBlock = tSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            tPostSaveSql = @"
                    exec [lgt_sp_postSaveTransactionDateLockEntity]   
                         @nRowId = {0},
                         @lIsNewEntry = {1},
                         @nLoginBranchRowId = {2},
                         @sFinancialYear = '{3}',
                         @sAddedRowIds = '{4}',
                         @sDeletedRowIds = '{5}',
                         @sJsonEntity = '{6}'";
            if (lIsNewEntry)
            {
               
            }
            tTableObjects = new List<TransactionDate>() { transactionPreProcessedEntity! }.ToArray();
            tSaveSqls.Add("TransactionDate",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(TransactionDate)),
                        tTableObjects,
                        typeof(TransactionDate).GetProperties(), -1)
                    );

            tSaveSql = tSaveSql + tSaveSqls["TransactionDate"].DeleteSql;
            tSaveSql = tSaveSql + tSaveSqls["TransactionDate"].InsertSql;
            tSaveSql = tSaveSql + tSaveSqls["TransactionDate"].UpdateSql;

            tPostSaveSql = String.Format(tPostSaveSql,
                    transactionPreProcessedEntity.RowId, (lIsNewEntry ? "1" : "0"),
                    transactionLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    transactionPreSaveData["AddedRowIds"], transactionPreSaveData["DeletedRowIds"],
                    JsonConvert.SerializeObject(transactionPreProcessedEntity)
                );

            tSaveBlock = tSaveBlock.Replace("%CUSTOM-POST-SQL%", tPostSaveSql);
            tSaveBlock = tSaveBlock.Replace("%SAVE-SQL%", tSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", tSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref tSaveBlock);
            tRetValue = getEntityGraph(transactionPreProcessedEntity.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 03", String.Format("Save Done. Row Id, Transaction Date Lock Id are {0} {1}", tRetValue.RowId, tRetValue.RowId));

            return tRetValue;
        }

    }
}
