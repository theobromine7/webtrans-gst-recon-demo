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
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.ServiceEntry;

using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.ServiceSubJobMaster;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.JobSubTypeMaster;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Lr;
using System.Data.Entity.Core.Common.CommandTrees.ExpressionBuilder;


namespace LogisticsCoreApi.DataServices.Transactions.ServiceEntry
{
    
    internal class ServiceEntryDataAccess
    {

        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            ServiceEntryEntity oEntity = new ServiceEntryEntity();


            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oEntity = getEntityGraph(nEntityRowId);

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
            oRetValue.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDetailEmptyRecord()));
           // oRetValue.Add("ServiceEntryHeadReminderEmptyRecord", JsonConvert.SerializeObject(getServiceEntryHeadReminderEmptyRecord()));
            oRetValue.Add("JobSubtypeEmptyRecord", JsonConvert.SerializeObject(getJobSubtypeEmptyRecord()));
            oRetValue.Add("ServiceSubJobEmptyRecord", JsonConvert.SerializeObject(getServiceSubJobEmptyRecord()));
            return oRetValue;
        }

        private static ServiceEntryDetail getDetailEmptyRecord()
        {
            ServiceEntryDetail oRetValue = new ServiceEntryDetail();
            oRetValue = (ServiceEntryDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(ServiceEntryDetail));
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }
        //private static ServiceEntryHeadReminder getServiceEntryHeadReminderEmptyRecord()
        //{
        //    ServiceEntryHeadReminder oRetValue = new ServiceEntryHeadReminder();
        //    oRetValue = (ServiceEntryHeadReminder)RafaiWFOrmImplementation.getNewDataObject(typeof(ServiceEntryHeadReminder));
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

                ServiceEntryEntity oEntity = getEntityGraph_workorder_for_service(nEntityRowId);

                oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
                oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
                oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
                oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
                oRetValue.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDetailEmptyRecord()));
                //oRetValue.Add("ServiceEntryHeadReminderEmptyRecord", JsonConvert.SerializeObject(getServiceEntryHeadReminderEmptyRecord()));
                oRetValue.Add("JobSubtypeEmptyRecord", JsonConvert.SerializeObject(getJobSubtypeEmptyRecord()));
                oRetValue.Add("ServiceSubJobEmptyRecord", JsonConvert.SerializeObject(getServiceSubJobEmptyRecord()));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetValue };
            }

            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** Indent saveEntityGraphMain() Exception Info **", oException.Message);

                oRetValue.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetValue };
                ApiLogService.writeExceptionApiLog("Indent saveEntityGraphMain()", oException);
            }

            return oRetResponse;
        }
        private static ServiceEntryEntity getEntityGraph_workorder_for_service(int nEntityRowId)
        {
            ServiceEntryEntity oEntity = new ServiceEntryEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;


            try
            {
                if (nEntityRowId < 0)
                {
                    oEntity.serviceEntryHead = (ServiceEntryHead)RafaiWFOrmImplementation.getNewDataObject(typeof(ServiceEntryHead));
                    oEntity.serviceEntryHead.CreatedDate = DateTime.Now;
                    oEntity.serviceEntryHead.DataState.DBAction = DBActionState.Create;
                    oEntity.serviceEntryDetails= new List<ServiceEntryDetail>();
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
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(ServiceEntryHead), typeof(ServiceEntryHead).GetProperties(), oSqlReader);
                            if (aDataObjects.Count > 0)
                            {
                                oEntity.serviceEntryHead = (ServiceEntryHead)aDataObjects[0];
                               // oEntity.serviceEntryHead.DataState.DBAction = nEntityRowId < 0 ? DBActionState.Create : DBActionState.Update;
                            }
                            else
                            {
                                oEntity.serviceEntryHead = (ServiceEntryHead)RafaiWFOrmImplementation.getNewDataObject(typeof(ServiceEntryHead));
                                oEntity.serviceEntryHead.CreatedDate = DateTime.Now;
                                oEntity.serviceEntryHead.DataState.DBAction = DBActionState.Create;
                            }

                            // 2️⃣ Read WorkOrderHeadReminders
                            //if (oSqlReader.NextResult())
                            //{

                            //    aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(ServiceEntryHeadReminder), typeof(ServiceEntryHeadReminder).GetProperties(), oSqlReader);
                            //    oEntity.serviceEntryHeadReminders = aDataObjects.Cast<ServiceEntryHeadReminder>().ToList();
                            //}

                            // 3️⃣ Read WorkOrderDetails
                            if (oSqlReader.NextResult())
                            {
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(ServiceEntryDetail), typeof(ServiceEntryDetail).GetProperties(), oSqlReader);
                                oEntity.serviceEntryDetails = aDataObjects.Cast<ServiceEntryDetail>().ToList();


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

                ServiceEntryEntity oEntity = getEntityGraph(nEntityRowId);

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
                ApiLogService.writeApiLog(LogType.Debug, "** ServiceEntry GetServiceEntryEntityGraph() Exception **", sErrorMsg);

                oRetData.Add("StatusMsg", string.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap()
                {
                    Result = -1,
                    ErrorMsg = sErrorMsg,
                    DataOutPackets = oRetData
                };
                ApiLogService.writeExceptionApiLog("ServiceEntry GetServiceEntryEntityGraph()", oException);
            }

            return oRetResponse;
        }

        public static ServiceEntryEntity getEntityGraph(int nEntityRowId)
        {
            ServiceEntryEntity oEntity = new ServiceEntryEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            DateTime now = DateTime.Now;

            try
            {
                
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getServiceEntryEntityGraph", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();

                            // 1️⃣ Read WorkOrderHead
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(ServiceEntryHead), typeof(ServiceEntryHead).GetProperties(), oSqlReader);
                            if (aDataObjects.Count > 0)
                            {
                                oEntity.serviceEntryHead = (ServiceEntryHead)aDataObjects[0];
                                oEntity.serviceEntryHead.DataState.DBAction = nEntityRowId < 0 ? DBActionState.Create : DBActionState.Update;
                            }
                            else
                            {
                                oEntity.serviceEntryHead = (ServiceEntryHead)RafaiWFOrmImplementation.getNewDataObject(typeof(ServiceEntryHead));
                                oEntity.serviceEntryHead.CreatedDate = now;
                                oEntity.serviceEntryHead.DataState.DBAction = DBActionState.Create;
                            }

                            // 2️⃣ Read WorkOrderHeadReminders
                            //if (oSqlReader.NextResult())
                            //{
                                
                            //    aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(ServiceEntryHeadReminder), typeof(ServiceEntryHeadReminder).GetProperties(), oSqlReader);
                            //    oEntity.serviceEntryHeadReminders = aDataObjects.Cast<ServiceEntryHeadReminder>().ToList();
                            //}

                            // 3️⃣ Read WorkOrderDetails
                            if (oSqlReader.NextResult())
                            {
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(ServiceEntryDetail), typeof(ServiceEntryDetail).GetProperties(), oSqlReader);
                                oEntity.serviceEntryDetails = aDataObjects.Cast<ServiceEntryDetail>().ToList();

                                
                            }
                        }
                    }
                
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in GetServiceEntryEntityGraph()", oException);
            }

            return oEntity;
        }

        public static ApiOutputWrap saveEntityGraphMain(string sUserEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();

            ServiceEntryEntity? oUserEntryEntity = new ServiceEntryEntity();
            ServiceEntryEntity? oSavedEntity = null;
            string sStatusMsg = "";

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<ServiceEntryEntity>(sUserEntryEntityGraph);
                lIsNewEntry = (oUserEntryEntity.serviceEntryHead.DataState.DBAction == DBActionState.Create) ? true : false;

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  
                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (oUserEntryEntity.serviceEntryHead.DataState.DBAction == DBActionState.Create) ?
                        "New Service head Entry created successfully with ID as '{0}'." : "Existing Service Entry with ID '{0}' saved successfully.";

                    oPreSaveData = managePreSaveData(oUserEntryEntity!, oCoreSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);



                    if (lIsNewEntry)
                    {
                        
                            oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedEntity));
                            oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.serviceEntryHead.RowId));
                            oRetData.Add("DocEntityId", "");
                            oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.serviceEntryHead.RowId!));
                        
                    }
                    else
                    {
                        oRetData.Add("DataEntity", JsonConvert.SerializeObject(getEntityGraph(-1)));
                        oRetData.Add("DocRowId", String.Format("{0}", "-1"));
                        oRetData.Add("DocEntityId", "");
                        oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.serviceEntryHead.RowId!));
                    }
                    oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };

                }
            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** ServiceEntry SaveServiceEntryEntityGraph() Exception **", sErrorMsg);

                oRetData.Add("StatusMsg", string.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("ServiceEntry SaveServiceEntryEntityGraph()", oException);
            }
            return oRetResponse;
        }

        private static ApiOutputWrap managePreSaveValidations(ServiceEntryEntity oUserEntryEntity, Boolean lIsNewEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oParms = new Dictionary<string, string>();
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };
            //Boolean lLockGdmSaveForTurChecking = Int32.Parse(AppGlobalConfigData.CATCHED_APP_VAR_DATA["GDM-LOCK-IN-TRANSIT-VEHICLE"]) > 0 ? true : false;
            /* As of now Lhs no and TUR validation done before new Gdm save is proceeeded to CRUD save */
            DateTime CURRENTDATETIME = DateTime.Now;

            if ((lIsNewEntity))
            {
                if (oUserEntryEntity.serviceEntryHead.CreatedDate > CURRENTDATETIME)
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
        
        private static Dictionary<string, string> managePreSaveData(ServiceEntryEntity oUserEntryEntity, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            ServiceEntryHead oHead = oUserEntryEntity.serviceEntryHead!;

            List<string> aAddedRowIds = new List<string>();
            List<string> aDeletedRowIds = new List<string>();

            // Track Head creation
            if (oHead.DataState.DBAction == DBActionState.Create)
            {
                // Example: you can add branch migration or default fields logic here
                // e.g., oHead.WorkLocation = defaultBranchLocation;
            }

            // Track WorkOrderDetails
            if (oUserEntryEntity.serviceEntryDetails != null)
            {
                foreach (var detail in oUserEntryEntity.serviceEntryDetails)
                {
                    if (detail.DataState.DBAction == DBActionState.Create)
                        aAddedRowIds.Add(detail.RowId.ToString());
                    else if (detail.DataState.DBAction == DBActionState.Delete)
                        aDeletedRowIds.Add(detail.RowId.ToString());
                }
            }

            // Track Head Reminders
            //if (oUserEntryEntity.serviceEntryHeadReminders != null)
            //{
            //    foreach (var reminder in oUserEntryEntity.serviceEntryHeadReminders)
            //    {
            //        if (reminder.DataState.DBAction == DBActionState.Create)
            //            aAddedRowIds.Add(reminder.RowId.ToString());
            //        else if (reminder.DataState.DBAction == DBActionState.Delete)
            //            aDeletedRowIds.Add(reminder.RowId.ToString());
            //    }
            //}

            // Track WorkOrderDetailSubJobs
            if (oUserEntryEntity.serviceEntryDetails != null)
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


        
        private static ServiceEntryEntity saveEntityGraphByOrm(ServiceEntryEntity oPreProcessedEntity,Dictionary<string, string> oPreSaveData,LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            bool lIsNewEntry = (oPreProcessedEntity.serviceEntryHead.DataState.DBAction == DBActionState.Create);
            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);

            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "ServiceEntry Save Block");

            object[] aTableObjects = { };
            ServiceEntryEntity oRetValue = new ServiceEntryEntity();

            ApiLogService.writeApiLog(LogType.Debug, "SaveServiceEntryEntityGraphByOrm() 01",
                $"Save Begin. ServiceEntry Entry mode is '{oPreProcessedEntity.serviceEntryHead.DataState.DBAction}'");

            // Setup save block
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "")
                                   .Replace("%CUSTOM-PRE-SQL%", "");

            // Post-save template
            sPostSaveSql = @"
        exec lgt_sp_postSaveServiceEntryEntity
            @nRowId = {0},
            @lIsNewEntry = {1},
            @nLoginBranchRowId = {2},
            @sFinancialYear = '{3}',
            @sAddedRowIds = '{4}',
            @sDeletedRowIds = '{5}',
            @sJsonEntity = '{6}';
    ";



            // Prepare ServiceEntryHead SQL
            aTableObjects = new List<ServiceEntryHead>() { oPreProcessedEntity.serviceEntryHead }.ToArray();
            oSaveSqls.Add("ServiceEntryHead",
                RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(ServiceEntryHead)),
                    aTableObjects,
                    typeof(ServiceEntryHead).GetProperties(), -1
                )
            );

            // Prepare WorkOrderDetails SQL
            aTableObjects = oPreProcessedEntity.serviceEntryDetails?.ToArray() ?? Array.Empty<object>();
            oSaveSqls.Add("ServiceEntryDetails",
                RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(ServiceEntryDetail)),
                    aTableObjects,
                    typeof(ServiceEntryDetail).GetProperties(),
                    oPreProcessedEntity.serviceEntryHead.RowId
                )
            );

            // Prepare WorkOrderHeadReminders SQL
            //aTableObjects = oPreProcessedEntity.serviceEntryHeadReminders?.ToArray() ?? Array.Empty<object>();
            //oSaveSqls.Add("ServiceEntryHeadReminders",
            //    RafaiWFOrmImplementation.getSaveSql(
            //        RafaiWFOrmImplementation.getObjectInfo(typeof(ServiceEntryHeadReminder)),
            //        aTableObjects,
            //        typeof(ServiceEntryHeadReminder).GetProperties(),
            //        oPreProcessedEntity.serviceEntryHead.RowId
            //    )
            //);

            

            // Combine save SQLs
            foreach (var sql in oSaveSqls.Values)
            {
                sSaveSql += sql.DeleteSql + sql.InsertSql + sql.UpdateSql;
            }

            // Format post-save SQL
            sPostSaveSql = string.Format(sPostSaveSql,
                oPreProcessedEntity.serviceEntryHead.RowId,
                lIsNewEntry ? "1" : "0",
                oLogisticSessionData.LoginBranch.Code,
                sFinancialYear,
                oPreSaveData["AddedRowIds"],
                oPreSaveData["DeletedRowIds"],
                JsonConvert.SerializeObject(oPreProcessedEntity)
            );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql)
                                   .Replace("%SAVE-SQL%", sSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "SaveServiceEntryEntityGraphByOrm() 02",
                $"About to exec SQL generated block:\n{sSaveBlock}");

            // Execute save SQL via ORM
            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);

            // Reload full entity graph after save
            oRetValue = getEntityGraph(oPreProcessedEntity.serviceEntryHead.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "SaveServiceEntryEntityGraphByOrm() 03",
                $"Save Done. Row Id is {oRetValue.serviceEntryHead.RowId}");

            return oRetValue;
        }

      


    }
}
