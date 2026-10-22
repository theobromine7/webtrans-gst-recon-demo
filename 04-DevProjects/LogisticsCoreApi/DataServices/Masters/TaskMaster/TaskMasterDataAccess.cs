using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using Microsoft.Data.SqlClient;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.TaskMaster;
using LogisticsCoreApi.DataServices.Domain;
using Newtonsoft.Json;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.CoreDesign;
using RafaiWFCore.DataModel.Utility;
using RafaiWFCore.Utility;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Design;
using RafaiWFOrm.RafaiWFOrm.Implementation;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.PartyMaster;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.PartMaster;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.TDSNature;

namespace LogisticsCoreApi.DataServices.Masters.TaskMaster
{
  

    public class TaskMasterDataAccess
    {
        public static Dictionary<string, string> getTaskMasterEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            TaskMasterEntity oTaskMasterEntity = new TaskMasterEntity();

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oTaskMasterEntity = getEntityGraph(nEntityRowId);

            // oTaskMasterEntity.TDSOrderDetails.Add(getTDSOrderDetailEmptyRecord());
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("TaskMasterDataEntity", JsonConvert.SerializeObject(oTaskMasterEntity));
            // oRetValue.Add("TDSDetailEmptyRecord", JsonConvert.SerializeObject(getTDSDetailEmptyRecord()));
            oRetValue.Add("SubTaskEmptyRecord", JsonConvert.SerializeObject(getSubTaskEmptyRecord()));
            oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));

            return oRetValue;
        }
        private static SubTask getSubTaskEmptyRecord()
        {
            SubTask oRetValue = new SubTask();
            oRetValue = (SubTask)RafaiWFOrmImplementation.getNewDataObject(typeof(SubTask));
            oRetValue.DataState.DBAction = DBActionState.Create;

            ApiLogService.writeApiLog(LogType.Debug, "getSubTaskEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        public static ApiOutputWrap getTaskMasterEntityGraph(string sEntityRowId, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            int nEntityRowId;
            try
            {
                int.TryParse(sEntityRowId, out nEntityRowId);

                TaskMasterEntity oEntity = getEntityGraph(nEntityRowId);
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }

            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** Task Master saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("Task Master saveEntityGraphMain()", oException);
            }

            return oRetResponse;
        }
        private static TaskMasterEntity getEntityGraph(int nEntityRowId)
        {
            TaskMasterEntity oTaskMasterEntity = new TaskMasterEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            AppDropdownListElement oAppDropdownListElement = new AppDropdownListElement();
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = new Dictionary<string, List<AppDropdownListElement>>();

            try
            {
                if (nEntityRowId < 0)
                {

                    oTaskMasterEntity.taskMasterDataModel = (TaskMasterDataModel)RafaiWFOrmImplementation.getNewDataObject(typeof(TaskMasterDataModel));
                    oTaskMasterEntity.taskMasterDataModel.CreateDate = DateTime.UtcNow;

                    oTaskMasterEntity.taskMasterDataModel.DataState.DBAction = DBActionState.Create;

                    oTaskMasterEntity.subTask = new List<SubTask>();
                    // opartyEntity.busCustDept.Add((BusCustDept)RafaiWFOrmImplementation.getNewDataObject(typeof(BusCustDept)));

                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getEntityGraphForTaskMaster", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);
                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(TaskMasterDataModel), typeof(TaskMasterDataModel).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {

                                oTaskMasterEntity.taskMasterDataModel = (TaskMasterDataModel)aDataObjects[0];
                                oTaskMasterEntity.taskMasterDataModel.DataState.DBAction = DBActionState.Update;
                                // oTaskMasterEntity.taskMasterDataModel.ModifyDate = DateTime.UtcNow;
                              

                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(SubTask), typeof(SubTask).GetProperties(), oSqlReader);
                                oTaskMasterEntity.subTask = aDataObjects.Cast<SubTask>().ToList();
                                // Set DBAction for each BusCustDept
                                oTaskMasterEntity.subTask.ForEach(ad => ad.DataState.DBAction = DBActionState.Update);


                            }
                        }
                    }
                }
            }
            catch (Exception pException)
            {
                ApiLogService.writeExceptionApiLog("Exception in Task Master getEntityGraph()", pException);
            }
            return oTaskMasterEntity;
        }
        public static ApiOutputWrap saveTaskMasterEntityGraphMain(string sUserEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();

            TaskMasterEntity? oUserEntryEntity = null;
            TaskMasterEntity? oSavedEntity = null;
            string sStatusMsg = "";

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<TaskMasterEntity>(sUserEntryEntityGraph);

                lIsNewEntry = (oUserEntryEntity.taskMasterDataModel.DataState.DBAction == DBActionState.Create) ? true : false;

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  
                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (oUserEntryEntity.taskMasterDataModel.DataState.DBAction == DBActionState.Create) ?
                     "New Task Master Entry created successfully with RowID as '{0}'." : "Existing Entity with Name '{0}' updated successfully.";

                    oPreSaveData = managePreSaveData(oUserEntryEntity!, oLogisticSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);

                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.taskMasterDataModel.RowId));
                    //oRetData.Add("DocEntityId", oSavedEntity.DocId!);
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.taskMasterDataModel.RowId));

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
            }


            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** TaskMaster Inventory saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog(" TaskMaster saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }
        //private static ApiOutputWrap managePreSaveValidations(TaskMasterEntity taskMasterEntryEntity, Boolean lIsNewEntity, LogisticSessionData batteryLogisticSessionData)
        //{
        //    Dictionary<string, string> pParms = new Dictionary<string, string>();
        //    ApiOutputWrap oRetData = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };

        //    if ((lIsNewEntity))
        //    {

        //    }
        //    else
        //    {
        //        ApiLogService.writeApiLog(LogType.Debug, "managePreSaveValidations() 01 Edit mode", "TaskMaster managePreSaveValidations edit mode");
        //    }
        //    return oRetData;
        //}

        private static ApiOutputWrap managePreSaveValidations(TaskMasterEntity taskMasterEntryEntity, Boolean lIsNewEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oParms = new Dictionary<string, string>();
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };
                       
          
            // Call the duplicate validation method
            if (checkForDuplicateEntry(taskMasterEntryEntity, oLogisticSessionData))
            {
                string errorMessage = "Duplicate Title entry detected. Please check the data and try again.";
                oRetResponse = new ApiOutputWrap
                {
                    Result = -1,
                    ErrorMsg = errorMessage,
                    DataOutPackets = new Dictionary<string, string> { { "StatusMsg", errorMessage } }
                };
                return oRetResponse;
            }
           
            else
            {

                ApiLogService.writeApiLog(LogType.Debug, "managePreSaveValidations() 01 Edit mode", "Task Master managePreSaveValidations edit mode");
            }
            /* Add more pre save validations as needed in future ... */

            return oRetResponse;
        }

        private static bool checkForDuplicateEntry(TaskMasterEntity taskMasterEntryEntity, LogisticSessionData oLogisticSessionData)
        {
            bool isDuplicate = false;

            try
            {
                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_DuplicateTitleCheckForTaskMaster", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;

                        // Add parameters for duplicate check. These should match the unique constraints of the entity.

                        oSqlCmd.Parameters.AddWithValue("@Title", taskMasterEntryEntity.taskMasterDataModel.Title);
                        oSqlCmd.Parameters.AddWithValue("@RowId", taskMasterEntryEntity.taskMasterDataModel.RowId);                      

                        oSqlConn.Open();
                        var result = oSqlCmd.ExecuteScalar();

                        // If the stored procedure returns a count > 0, it's a duplicate.
                        if (result != null && Convert.ToInt32(result) > 0)
                        {
                            isDuplicate = true;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ApiLogService.writeExceptionApiLog("checkForDuplicateEntry", ex);
            }

            return isDuplicate;
        }

        private static Dictionary<string, string> managePreSaveData(TaskMasterEntity taskMasterEntryEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> batteryRetValues = new Dictionary<string, string>();
            TaskMasterEntity oTaskMasterEntity = taskMasterEntryEntity!;

            List<string> taskMasterAddedRowIds = new List<string>(); List<string> taskMasterDeletedRowIds = new List<string>();

            if (oTaskMasterEntity.taskMasterDataModel.DataState.DBAction == DBActionState.Create)
            {

            }
            string pAddedRowIds = string.Join(",", taskMasterAddedRowIds.ToArray());
            string pDeletedRowIds = string.Join(",", taskMasterDeletedRowIds.ToArray());
            batteryRetValues.Add("AddedRowIds", pAddedRowIds);
            batteryRetValues.Add("DeletedRowIds", pDeletedRowIds);
            return batteryRetValues;
        }

        private static TaskMasterEntity saveEntityGraphByOrm(TaskMasterEntity oPreProcessedTaskMasterEntity, Dictionary<string, string> oPreSaveTaskMasterOrderData, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewEntry = (oPreProcessedTaskMasterEntity.taskMasterDataModel.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);
            //string sFinancialYear = "2025-2026";
            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "TaskMaster Nature Save Block");

            object[] aTableObjects = { };
            TaskMasterEntity oRetValue = new TaskMasterEntity();

            //  oPreProcessedTaskMasterEntity.partyMaster.CustBusAcc =  ;

            ApiLogService.writeApiLog(LogType.Debug, "save TaskMaster EntityGraphByOrm() 01", String.Format("Saved Begin. Task Master Entry mode is '{0}'", oPreProcessedTaskMasterEntity.taskMasterDataModel.DataState.DBAction));

            /* Name the save block for expection error handling, declare and pre not needed in TaskMaster Order */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "TaskMaster Order Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            sPostSaveSql = @"
                    exec lgt_sp_postSaveTaskMasterEntity 
                        @nRowId = {0},
                        @lIsNewEntry = {1},
                        @nLoginBranchRowId = {2},
                        @sFinancialYear = '{3}',
                        @sAddedRowIds = '{4}',
                        @sDeletedRowIds = '{5}',
                        @sJsonEntity = '{6}'";

            if (lIsNewEntry)
            {
                // oPreProcessedTaskMasterEntity.taskMasterDataModel.BatteryId = Path.GetRandomFileName().Replace(".", "");
                oPreProcessedTaskMasterEntity.taskMasterDataModel.CreateDate = DateTime.UtcNow;
            }
            else
            {
                oPreProcessedTaskMasterEntity.taskMasterDataModel.ModifyDate = DateTime.UtcNow;

            }
  

            aTableObjects = new List<TaskMasterDataModel>() { oPreProcessedTaskMasterEntity.taskMasterDataModel! }.ToArray();
            oSaveSqls.Add("TaskMasterDataModel",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(TaskMasterDataModel)),
                        aTableObjects,
                        typeof(TaskMasterDataModel).GetProperties(), -1)
                    );

            aTableObjects = oPreProcessedTaskMasterEntity.subTask.ToArray();
            oSaveSqls.Add("SubTask",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(SubTask)),
                        aTableObjects,
                        typeof(SubTask).GetProperties(), oPreProcessedTaskMasterEntity.taskMasterDataModel.RowId)
                    );

            sSaveSql = sSaveSql + oSaveSqls["TaskMasterDataModel"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["TaskMasterDataModel"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["TaskMasterDataModel"].UpdateSql;


            sSaveSql = sSaveSql + oSaveSqls["SubTask"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["SubTask"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["SubTask"].UpdateSql;

            sPostSaveSql = String.Format(sPostSaveSql,
                    oPreProcessedTaskMasterEntity.taskMasterDataModel.RowId, (@lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    oPreSaveTaskMasterOrderData["AddedRowIds"], oPreSaveTaskMasterOrderData["DeletedRowIds"],
                    JsonConvert.SerializeObject(oPreProcessedTaskMasterEntity)
                // oPreSavePartyData["HeadRowId"]
                );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "save Task Master EntityGraphByOrm() 02", String.Format("About to exec SQL generated block: {0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);
            oRetValue = getEntityGraph(oPreProcessedTaskMasterEntity.taskMasterDataModel.RowId);


            ApiLogService.writeApiLog(LogType.Debug, "save Task Master EntityGraphByOrm() 03", String.Format("Save Done"));
            //ApiLogService.writeApiLog(LogType.Debug, "savepocEntityGraphByOrm() 03", String.Format("Save Done. Row Id, BillReceipt Id are {0} {1}", oRetValue.TaskMasterDataModel.RowId, oRetValue.taskMasterDataModel));

            return oRetValue;
        }


    }



}
