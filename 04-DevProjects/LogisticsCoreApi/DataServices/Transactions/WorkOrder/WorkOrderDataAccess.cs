using Microsoft.Data.SqlClient;
using RafaiWFOrm;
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
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.WorkOrder;

using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.ServiceSubJobMaster;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.JobSubTypeMaster;


namespace LogisticsCoreApi.DataServices.Transactions.WorkOrder
{
    
    internal class WorkOrderDataAccess
    {

        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            WorkOrderEntity oEntity = new WorkOrderEntity();


            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oEntity = getEntityGraph(nEntityRowId);

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
            oRetValue.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDetailEmptyRecord()));
           // oRetValue.Add("WorkOrderHeadReminderEmptyRecord", JsonConvert.SerializeObject(getWorkOrderHeadReminderEmptyRecord()));
            oRetValue.Add("JobSubtypeEmptyRecord", JsonConvert.SerializeObject(getJobSubtypeEmptyRecord()));
            oRetValue.Add("ServiceSubJobEmptyRecord", JsonConvert.SerializeObject(getServiceSubJobEmptyRecord()));
            return oRetValue;
        }

        private static WorkOrderDetail getDetailEmptyRecord()
        {
            WorkOrderDetail oRetValue = new WorkOrderDetail();
            oRetValue = (WorkOrderDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(WorkOrderDetail));
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }
        //private static WorkOrderHeadReminder getWorkOrderHeadReminderEmptyRecord()
        //{
        //    WorkOrderHeadReminder oRetValue = new WorkOrderHeadReminder();
        //    oRetValue = (WorkOrderHeadReminder)RafaiWFOrmImplementation.getNewDataObject(typeof(WorkOrderHeadReminder));
        //    oRetValue.DataState.DBAction = DBActionState.Create;
        //    return oRetValue;
        //}
        private static JobSubtype getJobSubtypeEmptyRecord()
        {
            JobSubtype oRetValue = new JobSubtype();
            oRetValue = (JobSubtype)RafaiWFOrmImplementation.getNewDataObject(typeof(JobSubtype));
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }
        private static ServiceSubJob getServiceSubJobEmptyRecord()
        {
            ServiceSubJob oRetValue = new ServiceSubJob();
            oRetValue = (ServiceSubJob)RafaiWFOrmImplementation.getNewDataObject(typeof(ServiceSubJob));
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }

        /* The method gets called (a) Page load method above (b) cancel button from UI (c) post save reload data back to UI */
        public static ApiOutputWrap getEntityGraph(string sEntityRowId, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            int nEntityRowId;

            try
            {
                int.TryParse(sEntityRowId, out nEntityRowId);

                WorkOrderEntity oEntity = getEntityGraph(nEntityRowId);

                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));

                oRetResponse = new ApiOutputWrap()
                {
                    Result = 1,
                    ErrorMsg = "",
                    DataOutPackets = oRetData
                };
            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** WorkOrder GetWorkOrderEntityGraph() Exception **", sErrorMsg);

                oRetData.Add("StatusMsg", string.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap()
                {
                    Result = -1,
                    ErrorMsg = sErrorMsg,
                    DataOutPackets = oRetData
                };
                ApiLogService.writeExceptionApiLog("WorkOrder GetWorkOrderEntityGraph()", oException);
            }

            return oRetResponse;
        }

        public static WorkOrderEntity getEntityGraph(int nEntityRowId)
        {
            WorkOrderEntity oEntity = new WorkOrderEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            DateTime now = DateTime.Now;

            try
            {
                
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getWorkOrderEntityGraph", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();

                            // 1️⃣ Read WorkOrderHead
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(WorkOrderHead), typeof(WorkOrderHead).GetProperties(), oSqlReader);
                            if (aDataObjects.Count > 0)
                            {
                                oEntity.WorkOrderHead = (WorkOrderHead)aDataObjects[0];
                                oEntity.WorkOrderHead.DataState.DBAction = nEntityRowId < 0 ? DBActionState.Create : DBActionState.Update;
                            }
                            else
                            {
                                oEntity.WorkOrderHead = (WorkOrderHead)RafaiWFOrmImplementation.getNewDataObject(typeof(WorkOrderHead));
                                oEntity.WorkOrderHead.CreatedDate = now;
                                oEntity.WorkOrderHead.DataState.DBAction = DBActionState.Create;
                            }

                            // 2️⃣ Read WorkOrderHeadReminders
                            //if (oSqlReader.NextResult())
                            //{
                                
                            //    aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(WorkOrderHeadReminder), typeof(WorkOrderHeadReminder).GetProperties(), oSqlReader);
                            //    oEntity.WorkOrderHeadReminders = aDataObjects.Cast<WorkOrderHeadReminder>().ToList();
                            //}

                            // 3️⃣ Read WorkOrderDetails
                            if (oSqlReader.NextResult())
                            {
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(WorkOrderDetail), typeof(WorkOrderDetail).GetProperties(), oSqlReader);
                                oEntity.WorkOrderDetails = aDataObjects.Cast<WorkOrderDetail>().ToList();

                                // 4️⃣ For each WorkOrderDetail, read JobSubTypes and ServiceSubJobs
                                //foreach (var detail in oEntity.WorkOrderDetails)
                                //{
                                //    // Example: Load JobSubTypes (assumes stored procedure or query returns them)
                                //    using (SqlCommand cmdJobSub = new SqlCommand("lgt_sp_getWorkOrderDetailJobSubTypes", oSqlConn))
                                //    {
                                //        cmdJobSub.CommandType = CommandType.StoredProcedure;
                                //        cmdJobSub.Parameters.AddWithValue("@nDetailRowId", detail.RowId);
                                //        using (var readerJobSub = cmdJobSub.ExecuteReader())
                                //        {
                                //            var jobSubObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(JobSubtype), typeof(JobSubtype).GetProperties(), readerJobSub);

                                //            detail.JobSubType = jobSubObjects.Cast<ObjectReference>().ToList();
                                //        }
                                //    }

                                //    // Example: Load ServiceSubJobs via WorkOrderDetailSubJob
                                //    using (SqlCommand cmdSubJobs = new SqlCommand("lgt_sp_getWorkOrderDetailServiceSubJobs", oSqlConn))
                                //    {
                                //        cmdSubJobs.CommandType = CommandType.StoredProcedure;
                                //        cmdSubJobs.Parameters.AddWithValue("@nDetailRowId", detail.RowId);
                                //        using (var readerSubJobs = cmdSubJobs.ExecuteReader())
                                //        {
                                //            var subJobObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(ServiceSubJob), typeof(ServiceSubJob).GetProperties(), readerSubJobs);
                                //            detail.ServiceSubJobs = subJobObjects.Cast<ObjectReference>().ToList();

                                //            // Optional: store linking table objects
                                //            detail.DetailSubJobs = subJobObjects.Cast<WorkOrderDetailSubJob>().ToList();
                                //        }
                                //    }
                                //}
                            }
                        }
                    }
                
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in GetWorkOrderEntityGraph()", oException);
            }

            return oEntity;
        }

        public static ApiOutputWrap saveEntityGraphMain(string sUserEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();

            WorkOrderEntity? oUserEntryEntity = null;
            WorkOrderEntity? oSavedEntity = null;
            string sStatusMsg = "";

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<WorkOrderEntity>(sUserEntryEntityGraph);
                lIsNewEntry = (oUserEntryEntity.WorkOrderHead.DataState.DBAction == DBActionState.Create) ? true : false;

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  
                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (oUserEntryEntity.WorkOrderHead.DataState.DBAction == DBActionState.Create) ?
                        "New WorkOrder head Entry created successfully with ID as '{0}'." : "Existing WorkOrder Entry with ID '{0}' saved successfully.";

                    oPreSaveData = managePreSaveData(oUserEntryEntity!, oCoreSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);



                    if (lIsNewEntry)
                    {
                        
                            oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedEntity));
                            oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.WorkOrderHead.RowId));
                            oRetData.Add("DocEntityId", String.Format("{0}", oSavedEntity.WorkOrderHead.WorkOrderId));
                            oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.WorkOrderHead.WorkOrderId!));
                        
                    }
                    else
                    {
                        oRetData.Add("DataEntity", JsonConvert.SerializeObject(getEntityGraph(-1)));
                        oRetData.Add("DocRowId", String.Format("{0}", "-1"));
                        oRetData.Add("DocEntityId", "");
                        oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.WorkOrderHead.WorkOrderId!));
                    }
                    oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };

                }
            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** WorkOrder SaveWorkOrderEntityGraph() Exception **", sErrorMsg);

                oRetData.Add("StatusMsg", string.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("WorkOrder SaveWorkOrderEntityGraph()", oException);
            }
            return oRetResponse;
        }

        private static ApiOutputWrap managePreSaveValidations(WorkOrderEntity oUserEntryEntity, Boolean lIsNewEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oParms = new Dictionary<string, string>();
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };
            //Boolean lLockGdmSaveForTurChecking = Int32.Parse(AppGlobalConfigData.CATCHED_APP_VAR_DATA["GDM-LOCK-IN-TRANSIT-VEHICLE"]) > 0 ? true : false;
            /* As of now Lhs no and TUR validation done before new Gdm save is proceeeded to CRUD save */
            DateTime CURRENTDATETIME = DateTime.Now;

            if ((lIsNewEntity))
            {
                if (oUserEntryEntity.WorkOrderHead.CreatedDate > CURRENTDATETIME)
                {
                    oRetResponse.Result = -1;
                    oRetResponse.ErrorMsg = "Future Date is not Allowed";
                }
                
            }
            else if ((!lIsNewEntity))
            {

                
            }
            else
            {

                ApiLogService.writeApiLog(LogType.Debug, "managePreSaveValidations() 01 Edit mode", "Indent managePreSaveValidations edit mode");
            }
            /* Add more pre save validations as needed in future ... */

            return oRetResponse;
        }

        /* 
         * This function manage pre save data issues like and returns 
         * (a) (return value) pre save data like list of added and deleted lrs  
         * (b) (by ref update to entity instance) manual updates like sum weight, gdm id etc 
         * (c) If new GDM calls new num scheme setup for each new save and GDM id field is set to new GDM id
        */
        
        private static Dictionary<string, string> managePreSaveData(WorkOrderEntity oUserEntryEntity, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            WorkOrderHead oHead = oUserEntryEntity.WorkOrderHead!;

            List<string> aAddedRowIds = new List<string>();
            List<string> aDeletedRowIds = new List<string>();

            // Track Head creation
            if (oHead.DataState.DBAction == DBActionState.Create)
            {
                // Example: you can add branch migration or default fields logic here
                // e.g., oHead.WorkLocation = defaultBranchLocation;
            }

            // Track WorkOrderDetails
            if (oUserEntryEntity.WorkOrderDetails != null)
            {
                foreach (var detail in oUserEntryEntity.WorkOrderDetails)
                {
                    if (detail.DataState.DBAction == DBActionState.Create)
                        aAddedRowIds.Add(detail.RowId.ToString());
                    else if (detail.DataState.DBAction == DBActionState.Delete)
                        aDeletedRowIds.Add(detail.RowId.ToString());
                }
            }

            //// Track Head Reminders
            //if (oUserEntryEntity.WorkOrderHeadReminders != null)
            //{
            //    foreach (var reminder in oUserEntryEntity.WorkOrderHeadReminders)
            //    {
            //        if (reminder.DataState.DBAction == DBActionState.Create)
            //            aAddedRowIds.Add(reminder.RowId.ToString());
            //        else if (reminder.DataState.DBAction == DBActionState.Delete)
            //            aDeletedRowIds.Add(reminder.RowId.ToString());
            //    }
            //}

            // Track WorkOrderDetailSubJobs
            if (oUserEntryEntity.WorkOrderDetails != null)
            {
                //foreach (var detail in oUserEntryEntity.WorkOrderDetails)
                //{
                //    if (detail.DetailSubJobs != null)
                //    {
                //        foreach (var subJob in detail.DetailSubJobs)
                //        {
                //            if (subJob.DataState.DBAction == DBActionState.Create)
                //                aAddedRowIds.Add(subJob.RowId.ToString());
                //            else if (subJob.DataState.DBAction == DBActionState.Delete)
                //                aDeletedRowIds.Add(subJob.RowId.ToString());
                //        }
                //    }
                //}
            }

            // Convert to comma-separated strings
            string sAddedRowIds = string.Join(",", aAddedRowIds);
            string sDeletedRowIds = string.Join(",", aDeletedRowIds);

            oRetValues.Add("AddedRowIds", sAddedRowIds);
            oRetValues.Add("DeletedRowIds", sDeletedRowIds);

            return oRetValues;
        }


        
        private static WorkOrderEntity saveEntityGraphByOrm(WorkOrderEntity oPreProcessedEntity,Dictionary<string, string> oPreSaveData,LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            bool lIsNewEntry = (oPreProcessedEntity.WorkOrderHead.DataState.DBAction == DBActionState.Create);
            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);

            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "WorkOrder Save Block");

            object[] aTableObjects = { };
            WorkOrderEntity oRetValue = new WorkOrderEntity();

            ApiLogService.writeApiLog(LogType.Debug, "SaveWorkOrderEntityGraphByOrm() 01",
                $"Save Begin. WorkOrder Entry mode is '{oPreProcessedEntity.WorkOrderHead.DataState.DBAction}'");

            // Setup save block
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "")
                                   .Replace("%CUSTOM-PRE-SQL%", "");

            // Post-save template
            sPostSaveSql = @"
        exec lgt_sp_postSaveWorkOrderEntity
            @nRowId = {0},
            @lIsNewEntry = {1},
            @nLoginBranchRowId = {2},
            @sFinancialYear = '{3}',
            @sAddedRowIds = '{4}',
            @sDeletedRowIds = '{5}',
            @sJsonEntity = '{6}';
    ";

           

            // Prepare WorkOrderHead SQL
            aTableObjects = new List<WorkOrderHead>() { oPreProcessedEntity.WorkOrderHead }.ToArray();
            oSaveSqls.Add("WorkOrderHead",
                RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(WorkOrderHead)),
                    aTableObjects,
                    typeof(WorkOrderHead).GetProperties(), -1
                )
            );

            // Prepare WorkOrderDetails SQL
            aTableObjects = oPreProcessedEntity.WorkOrderDetails?.ToArray() ?? Array.Empty<object>();
            oSaveSqls.Add("WorkOrderDetails",
                RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(WorkOrderDetail)),
                    aTableObjects,
                    typeof(WorkOrderDetail).GetProperties(),
                    oPreProcessedEntity.WorkOrderHead.RowId
                )
            );

            // Prepare WorkOrderHeadReminders SQL
            //aTableObjects = oPreProcessedEntity.WorkOrderHeadReminders?.ToArray() ?? Array.Empty<object>();
            //oSaveSqls.Add("WorkOrderHeadReminders",
            //    RafaiWFOrmImplementation.getSaveSql(
            //        RafaiWFOrmImplementation.getObjectInfo(typeof(WorkOrderHeadReminder)),
            //        aTableObjects,
            //        typeof(WorkOrderHeadReminder).GetProperties(),
            //        oPreProcessedEntity.WorkOrderHead.RowId
            //    )
            //);

            // Prepare WorkOrderDetailSubJobs SQL
            //List<object> subJobObjects = new List<object>();
            //if (oPreProcessedEntity.WorkOrderDetails != null)
            //{
            //    foreach (var detail in oPreProcessedEntity.WorkOrderDetails)
            //    {
            //        if (detail.DetailSubJobs != null)
            //            subJobObjects.AddRange(detail.DetailSubJobs);
            //    }
            //}
            //oSaveSqls.Add("WorkOrderDetailSubJobs",
            //    RafaiWFOrmImplementation.getSaveSql(
            //        RafaiWFOrmImplementation.getObjectInfo(typeof(WorkOrderDetailSubJob)),
            //        subJobObjects.ToArray(),
            //        typeof(WorkOrderDetailSubJob).GetProperties(),
            //        oPreProcessedEntity.WorkOrderHead.RowId
            //    )
            //);

            // Combine save SQLs
            foreach (var sql in oSaveSqls.Values)
            {
                sSaveSql += sql.DeleteSql + sql.InsertSql + sql.UpdateSql;
            }

            // Format post-save SQL
            sPostSaveSql = string.Format(sPostSaveSql,
                oPreProcessedEntity.WorkOrderHead.RowId,
                lIsNewEntry ? "1" : "0",
                oLogisticSessionData.LoginBranch.Code,
                sFinancialYear,
                oPreSaveData["AddedRowIds"],
                oPreSaveData["DeletedRowIds"],
                JsonConvert.SerializeObject(oPreProcessedEntity)
            );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql)
                                   .Replace("%SAVE-SQL%", sSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "SaveWorkOrderEntityGraphByOrm() 02",
                $"About to exec SQL generated block:\n{sSaveBlock}");

            // Execute save SQL via ORM
            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);

            // Reload full entity graph after save
            oRetValue = getEntityGraph(oPreProcessedEntity.WorkOrderHead.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "SaveWorkOrderEntityGraphByOrm() 03",
                $"Save Done. Work-Order Id is {oRetValue.WorkOrderHead.WorkOrderId}");

            return oRetValue;
        }

        //private static string getNewIndentId(LogisticSessionData oLogisticSessionData)
        //{
        //    int nLoginBranchRowId = 0;
        //    string sFinancialYear = "";
        //    string sNewIndentId = "";
        //    string sFailedMessage = "";

        //    try
        //    {
        //        Int32.TryParse(oLogisticSessionData.LoginBranch.Code, out nLoginBranchRowId);
        //        sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);

        //        using (SqlConnection oDBConnection = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
        //        {
        //            using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getNewIndentId", oDBConnection))
        //            {
        //                oSqlCmd.CommandType = CommandType.StoredProcedure;
        //                oSqlCmd.Parameters.AddWithValue("@nLoginBranchRowId", nLoginBranchRowId);
        //                oSqlCmd.Parameters.AddWithValue("@sFinancialYear", sFinancialYear);

        //                SqlParameter oNewId = oSqlCmd.Parameters.Add("@sNewId", SqlDbType.VarChar, 20);
        //                oNewId.Direction = ParameterDirection.Output;

        //                if (oDBConnection.State == ConnectionState.Open) { oDBConnection.Close(); }
        //                oDBConnection.Open();
        //                oSqlCmd.ExecuteNonQuery();

        //                sNewIndentId = (string)(oNewId.Value);

        //                oDBConnection.Close();

        //                if (sFailedMessage.Trim().Length > 0)
        //                {
        //                    throw new Exception(sFailedMessage);
        //                }
        //            }
        //        }
        //    }
        //    catch (Exception oException)
        //    {
        //        ApiLogService.writeExceptionApiLog("Exception getNewIndentId()", oException);
        //    }
        //    return sNewIndentId;
        //}

       


    }
}
