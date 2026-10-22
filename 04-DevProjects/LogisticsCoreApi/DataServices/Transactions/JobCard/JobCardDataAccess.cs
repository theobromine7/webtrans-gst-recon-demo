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
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.JobCard;

using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.ServiceSubJobMaster;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.JobSubTypeMaster;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Lr;
using System.Data.Entity.Core.Common.CommandTrees.ExpressionBuilder;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Lhs;


namespace LogisticsCoreApi.DataServices.Transactions.JobCard
{

    internal class JobCardDataAccess
    {

        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            JobCardEntity oEntity = new JobCardEntity();


            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oEntity = getEntityGraph(nEntityRowId);

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
            oRetValue.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDetailEmptyRecord()));

            oRetValue.Add("RequisionDetailEmptyRecord", JsonConvert.SerializeObject(getRequisionDetailEmptyRecord()));
            // oRetValue.Add("JobCardHeadReminderEmptyRecord", JsonConvert.SerializeObject(getJobCardHeadReminderEmptyRecord()));
            oRetValue.Add("JobSubtypeEmptyRecord", JsonConvert.SerializeObject(getJobSubtypeEmptyRecord()));
            oRetValue.Add("ServiceSubJobEmptyRecord", JsonConvert.SerializeObject(getServiceSubJobEmptyRecord()));
            return oRetValue;
        }

        private static JobCardDetail getDetailEmptyRecord()
        {
            JobCardDetail oRetValue = new JobCardDetail();
            oRetValue = (JobCardDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(JobCardDetail));
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }
        private static RequisitionDetail getRequisionDetailEmptyRecord()
        {
            RequisitionDetail oRetValue = new RequisitionDetail();
            oRetValue = (RequisitionDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(RequisitionDetail));
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }
        //private static JobCardHeadReminder getJobCardHeadReminderEmptyRecord()
        //{
        //    JobCardHeadReminder oRetValue = new JobCardHeadReminder();
        //    oRetValue = (JobCardHeadReminder)RafaiWFOrmImplementation.getNewDataObject(typeof(JobCardHeadReminder));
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

        public static ApiOutputWrap getEntityGraph_workorder_for_service(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            int nEntityRowId;
            try
            {
                Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
                string sAppVariableNames = oPageDataSpec["AppVariableNames"];
                string sAppListRefNames = oPageDataSpec["AppListRefNames"];
                nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

                JobCardEntity oEntity = getEntityGraph_workorder_for_service(nEntityRowId);

                oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
                oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
                oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
                oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
                oRetValue.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDetailEmptyRecord()));
                //oRetValue.Add("JobCardHeadReminderEmptyRecord", JsonConvert.SerializeObject(getJobCardHeadReminderEmptyRecord()));
                oRetValue.Add("JobSubtypeEmptyRecord", JsonConvert.SerializeObject(getJobSubtypeEmptyRecord()));
                oRetValue.Add("ServiceSubJobEmptyRecord", JsonConvert.SerializeObject(getServiceSubJobEmptyRecord()));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetValue };
            }

            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** JobCard_WorkOrder saveEntityGraphMain() Exception Info **", oException.Message);

                oRetValue.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetValue };
                ApiLogService.writeExceptionApiLog("JobCard_WorkOrder saveEntityGraphMain()", oException);
            }

            return oRetResponse;
        }
        private static JobCardEntity getEntityGraph_workorder_for_service(int nEntityRowId)
        {
            JobCardEntity oEntity = new JobCardEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;


            try
            {
                if (nEntityRowId < 0)
                {
                    oEntity.JobCardHead = (JobCardHead)RafaiWFOrmImplementation.getNewDataObject(typeof(JobCardHead));
                    oEntity.JobCardHead.CreatedDate = DateTime.Now;
                    oEntity.JobCardHead.DataState.DBAction = DBActionState.Create;
                    oEntity.JobCardDetails = new List<JobCardDetail>();
                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getWorkOrderEntityGraph_for_service", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            // 1️⃣ Read WorkOrderHead
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(JobCardHead), typeof(JobCardHead).GetProperties(), oSqlReader);
                            if (aDataObjects.Count > 0)
                            {
                                oEntity.JobCardHead = (JobCardHead)aDataObjects[0];
                                // oEntity.JobCardHead.DataState.DBAction = nEntityRowId < 0 ? DBActionState.Create : DBActionState.Update;
                            }
                            else
                            {
                                oEntity.JobCardHead = (JobCardHead)RafaiWFOrmImplementation.getNewDataObject(typeof(JobCardHead));
                                oEntity.JobCardHead.CreatedDate = DateTime.Now;
                                oEntity.JobCardHead.DataState.DBAction = DBActionState.Create;
                            }

                            // 2️⃣ Read WorkOrderHeadReminders
                            //if (oSqlReader.NextResult())
                            //{

                            //    aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(JobCardHeadReminder), typeof(JobCardHeadReminder).GetProperties(), oSqlReader);
                            //    oEntity.JobCardHeadReminders = aDataObjects.Cast<JobCardHeadReminder>().ToList();
                            //}

                            // 3️⃣ Read WorkOrderDetails
                            if (oSqlReader.NextResult())
                            {
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(JobCardDetail), typeof(JobCardDetail).GetProperties(), oSqlReader);
                                oEntity.JobCardDetails = aDataObjects.Cast<JobCardDetail>().ToList();


                            }
                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getserviceEntityGraph()", oException);
            }
            //ApiLogService.writeApiLog(LogType.Debug, "getGdmEntityGraph() 01", JsonConvert.SerializeObject(oGdmEntity));
            return oEntity;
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

                JobCardEntity oEntity = getEntityGraph(nEntityRowId);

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
                ApiLogService.writeApiLog(LogType.Debug, "** JobCard GetJobCardEntityGraph() Exception **", sErrorMsg);

                oRetData.Add("StatusMsg", string.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap()
                {
                    Result = -1,
                    ErrorMsg = sErrorMsg,
                    DataOutPackets = oRetData
                };
                ApiLogService.writeExceptionApiLog("JobCard GetJobCardEntityGraph()", oException);
            }

            return oRetResponse;
        }

        public static JobCardEntity getEntityGraph(int nEntityRowId)
        {
            JobCardEntity oEntity = new JobCardEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            DateTime now = DateTime.Now;

            try
            {

                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getJobCardEntityGraph", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                        oSqlConn.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();

                        // 1️⃣ Read WorkOrderHead
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(JobCardHead), typeof(JobCardHead).GetProperties(), oSqlReader);
                        if (aDataObjects.Count > 0)
                        {
                            oEntity.JobCardHead = (JobCardHead)aDataObjects[0];
                            oEntity.JobCardHead.DataState.DBAction = nEntityRowId < 0 ? DBActionState.Create : DBActionState.Update;
                        }
                        else
                        {
                            oEntity.JobCardHead = (JobCardHead)RafaiWFOrmImplementation.getNewDataObject(typeof(JobCardHead));
                            oEntity.JobCardHead.CreatedDate = now;
                            oEntity.JobCardHead.DataState.DBAction = DBActionState.Create;
                        }


                        if (oSqlReader.NextResult())
                        {
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(JobCardDetail), typeof(JobCardDetail).GetProperties(), oSqlReader);
                            oEntity.JobCardDetails = aDataObjects.Cast<JobCardDetail>().ToList();


                        }

                        if (oSqlReader.NextResult())
                        {

                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(RequisitionHead), typeof(RequisitionHead).GetProperties(), oSqlReader);
                            if (aDataObjects.Count > 0)
                            {
                                oEntity.Requisition = (RequisitionHead)aDataObjects[0];
                                oEntity.Requisition.DataState.DBAction = oEntity.Requisition.RowId > 0 ? DBActionState.Update : DBActionState.Create;
                            }
                            else
                            {
                                oEntity.Requisition = (RequisitionHead)RafaiWFOrmImplementation.getNewDataObject(typeof(RequisitionHead));
                                oEntity.Requisition.CreatedDate = now;
                                oEntity.Requisition.DataState.DBAction = DBActionState.Create;
                            }
                        }
                        if (oSqlReader.NextResult())
                        {
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(RequisitionDetail), typeof(RequisitionDetail).GetProperties(), oSqlReader);
                            oEntity.RequisitionDetails = aDataObjects.Cast<RequisitionDetail>().ToList();
                        }


                        if (oSqlReader.NextResult())
                        {
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(
                                typeof(ServiceRepairOrder),
                                typeof(ServiceRepairOrder).GetProperties(),
                                oSqlReader);

                            oEntity.ServiceRepairOrders = aDataObjects.Cast<ServiceRepairOrder>().ToList();
                        }


                        if (oSqlReader.NextResult())
                        {
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(
                                typeof(RequisitionCommonResult),
                                typeof(RequisitionCommonResult).GetProperties(),
                                oSqlReader);

                            oEntity.RequisitionCommonResults = aDataObjects.Cast<RequisitionCommonResult>().ToList();
                        }


                    }
                }

            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in GetJobCardEntityGraph()", oException);
            }

            return oEntity;
        }

        public static ApiOutputWrap saveEntityGraphMain(string sUserEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();

            JobCardEntity? oUserEntryEntity = new JobCardEntity();
            JobCardEntity? oSavedEntity = null;
            string sStatusMsg = "";

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<JobCardEntity>(sUserEntryEntityGraph);
                lIsNewEntry = (oUserEntryEntity.JobCardHead.DataState.DBAction == DBActionState.Create) ? true : false;

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  
                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (oUserEntryEntity.JobCardHead.DataState.DBAction == DBActionState.Create) ?
                        "New Service head Entry created successfully with ID as '{0}'." : "Existing Service Entry with ID '{0}' saved successfully.";

                    oPreSaveData = managePreSaveData(oUserEntryEntity!, oCoreSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);



                    if (lIsNewEntry)
                    {

                        oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedEntity));
                        oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.JobCardHead.RowId));
                        oRetData.Add("DocEntityId", "");
                        oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.JobCardHead.JobNumber!));

                    }
                    else
                    {
                        oRetData.Add("DataEntity", JsonConvert.SerializeObject(getEntityGraph(-1)));
                        oRetData.Add("DocRowId", String.Format("{0}", "-1"));
                        oRetData.Add("DocEntityId", "");
                        oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.JobCardHead.JobNumber!));
                    }
                    oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };

                }
            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** JobCard SaveJobCardEntityGraph() Exception **", sErrorMsg);

                oRetData.Add("StatusMsg", string.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("JobCard SaveJobCardEntityGraph()", oException);
            }
            return oRetResponse;
        }

        private static ApiOutputWrap managePreSaveValidations(JobCardEntity oUserEntryEntity, Boolean lIsNewEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oParms = new Dictionary<string, string>();
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };
            //Boolean lLockGdmSaveForTurChecking = Int32.Parse(AppGlobalConfigData.CATCHED_APP_VAR_DATA["GDM-LOCK-IN-TRANSIT-VEHICLE"]) > 0 ? true : false;
            /* As of now Lhs no and TUR validation done before new Gdm save is proceeeded to CRUD save */
            DateTime CURRENTDATETIME = DateTime.Now;

            if ((lIsNewEntity))
            {
                if (oUserEntryEntity.JobCardHead.CreatedDate > CURRENTDATETIME)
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

        private static Dictionary<string, string> managePreSaveData(JobCardEntity oUserEntryEntity, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            JobCardHead oHead = oUserEntryEntity.JobCardHead!;

            List<string> aAddedRowIds = new List<string>();
            List<string> aDeletedRowIds = new List<string>();

            // Track Head creation
            if (oHead.DataState.DBAction == DBActionState.Create)
            {
                // Example: you can add branch migration or default fields logic here
                // e.g., oHead.WorkLocation = defaultBranchLocation;
            }
            if (oUserEntryEntity?.JobCardHead != null)
            {
                oUserEntryEntity.JobCardHead.IsWaitingForPart = oUserEntryEntity.JobCardHead.IsWaitingForPart ?? false;
            }
            // Track WorkOrderDetails
            if (oUserEntryEntity.JobCardDetails != null)
            {
                foreach (var detail in oUserEntryEntity.JobCardDetails)
                {
                    if (detail.DataState.DBAction == DBActionState.Create)
                        aAddedRowIds.Add(detail.RowId.ToString());
                    else if (detail.DataState.DBAction == DBActionState.Delete)
                        aDeletedRowIds.Add(detail.RowId.ToString());
                }
            }

            // Track Head Reminders
            //if (oUserEntryEntity.JobCardHeadReminders != null)
            //{
            //    foreach (var reminder in oUserEntryEntity.JobCardHeadReminders)
            //    {
            //        if (reminder.DataState.DBAction == DBActionState.Create)
            //            aAddedRowIds.Add(reminder.RowId.ToString());
            //        else if (reminder.DataState.DBAction == DBActionState.Delete)
            //            aDeletedRowIds.Add(reminder.RowId.ToString());
            //    }
            //}

            // Track WorkOrderDetailSubJobs
            if (oUserEntryEntity.RequisitionDetails != null)
            {
                foreach (var detail in oUserEntryEntity.RequisitionDetails)
                {
                    detail.JobCardRowId = oUserEntryEntity.JobCardHead.RowId;
                    if (detail.DataState.DBAction == DBActionState.Create)
                        aAddedRowIds.Add(detail.RowId.ToString());
                    else if (detail.DataState.DBAction == DBActionState.Delete)
                        aDeletedRowIds.Add(detail.RowId.ToString());

                }
            }

            // Convert to comma-separated strings
            string sAddedRowIds = string.Join(",", aAddedRowIds);
            string sDeletedRowIds = string.Join(",", aDeletedRowIds);

            oRetValues.Add("AddedRowIds", sAddedRowIds);
            oRetValues.Add("DeletedRowIds", sDeletedRowIds);

            return oRetValues;
        }



        private static JobCardEntity saveEntityGraphByOrm(JobCardEntity oPreProcessedEntity, Dictionary<string, string> oPreSaveData, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            bool lIsNewEntry = (oPreProcessedEntity.JobCardHead.DataState.DBAction == DBActionState.Create);
            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);

            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "JobCard Save Block");

            object[] aTableObjects = { };
            JobCardEntity oRetValue = new JobCardEntity();

            ApiLogService.writeApiLog(LogType.Debug, "SaveJobCardEntityGraphByOrm() 01",
                $"Save Begin. JobCard Entry mode is '{oPreProcessedEntity.JobCardHead.DataState.DBAction}'");

            // Setup save block
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "")
                                   .Replace("%CUSTOM-PRE-SQL%", "");

            // Post-save template
            sPostSaveSql = @"
        exec lgt_sp_postSaveJobCardEntity
            @nRowId = {0},
            @lIsNewEntry = {1},
            @nLoginBranchRowId = {2},
            @sFinancialYear = '{3}',
            @sAddedRowIds = '{4}',
            @sDeletedRowIds = '{5}',
            @sJsonEntity = '{6}';
    ";



            // Prepare JobCardHead SQL
            aTableObjects = new List<JobCardHead>() { oPreProcessedEntity.JobCardHead }.ToArray();
            oSaveSqls.Add("JobCardHead",
                RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(JobCardHead)),
                    aTableObjects,
                    typeof(JobCardHead).GetProperties(), -1
                )
            );

            // Prepare WorkOrderDetails SQL
            aTableObjects = oPreProcessedEntity.JobCardDetails?.ToArray() ?? Array.Empty<object>();
            oSaveSqls.Add("JobCardDetails",
                RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(JobCardDetail)),
                    aTableObjects,
                    typeof(JobCardDetail).GetProperties(),
                    oPreProcessedEntity.JobCardHead.RowId
                )
            );

            if (oPreProcessedEntity.RequisitionDetails != null &&
    oPreProcessedEntity.RequisitionDetails.Any(x =>
        x.DataState.DBAction != DBActionState.Delete))
            {

                aTableObjects = new List<RequisitionHead>() { oPreProcessedEntity.Requisition }.ToArray();
                oSaveSqls.Add("RequisitionHead",
                    RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(RequisitionHead)),
                        aTableObjects,
                        typeof(RequisitionHead).GetProperties(),
                        oPreProcessedEntity.JobCardHead.RowId
                    )
                );
                aTableObjects = oPreProcessedEntity.RequisitionDetails?.ToArray() ?? Array.Empty<object>();
                oSaveSqls.Add("RequisitionDetail",
                    RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(RequisitionDetail)),
                        aTableObjects,
                        typeof(RequisitionDetail).GetProperties(),
                        oPreProcessedEntity.Requisition.RowId
                    )
                );

            }


            // Prepare WorkOrderHeadReminders SQL
            //aTableObjects = oPreProcessedEntity.JobCardHeadReminders?.ToArray() ?? Array.Empty<object>();
            //oSaveSqls.Add("JobCardHeadReminders",
            //    RafaiWFOrmImplementation.getSaveSql(
            //        RafaiWFOrmImplementation.getObjectInfo(typeof(JobCardHeadReminder)),
            //        aTableObjects,
            //        typeof(JobCardHeadReminder).GetProperties(),
            //        oPreProcessedEntity.JobCardHead.RowId
            //    )
            //);



            // Combine save SQLs
            foreach (var sql in oSaveSqls.Values)
            {
                sSaveSql += sql.DeleteSql + sql.InsertSql + sql.UpdateSql;
            }

            sPostSaveSql = string.Format(sPostSaveSql,
                oPreProcessedEntity.JobCardHead.RowId,
                lIsNewEntry ? "1" : "0",
                oLogisticSessionData.LoginBranch.Code,
                sFinancialYear,
                oPreSaveData["AddedRowIds"],
                oPreSaveData["DeletedRowIds"],
                JsonConvert.SerializeObject(oPreProcessedEntity)
            );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql)
                                   .Replace("%SAVE-SQL%", sSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "SaveJobCardEntityGraphByOrm() 02",
                $"About to exec SQL generated block:\n{sSaveBlock}");

            // Execute save SQL via ORM
            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);

            // Reload full entity graph after save
            oRetValue = getEntityGraph(oPreProcessedEntity.JobCardHead.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "SaveJobCardEntityGraphByOrm() 03",
                $"Save Done. Row Id is {oRetValue.JobCardHead.RowId}");

            return oRetValue;
        }




    }
}
