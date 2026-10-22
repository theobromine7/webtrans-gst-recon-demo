using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using Microsoft.Data.SqlClient;

using System.Text;
using System.Threading.Tasks;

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
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.ServiceSubJobMaster;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.JobSubTypeMaster;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.WorkOrder;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.ServiceEntry;

namespace LogisticsCoreApi.DataServices.Masters.ServiceSubJobMaster
{
    public class ServiceSubJobDataAccess
    {

        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            ServiceSubJobEntity oEntity = new ServiceSubJobEntity();

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oEntity = getEntityGraph(nEntityRowId);
            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
           // oRetValue.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDetailEmptyRecord()));
           // oRetValue.Add("ServiceEntryHeadReminderEmptyRecord", JsonConvert.SerializeObject(getServiceEntryHeadReminderEmptyRecord()));
           // oRetValue.Add("JobSubtypeEmptyRecord", JsonConvert.SerializeObject(getJobSubtypeEmptyRecord()));
           // oRetValue.Add("ServiceSubJobEmptyRecord", JsonConvert.SerializeObject(getServiceSubJobEmptyRecord()));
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

        private static ServiceSubJobEntity getEntityGraph(int nEntityRowId)
        {
            ServiceSubJobEntity oEntity = new ServiceSubJobEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;


            try
            {
                if (nEntityRowId < 0)
                {
                    oEntity.serviceSubJobEntity = (ServiceSubJob)RafaiWFOrmImplementation.getNewDataObject(typeof(ServiceSubJob));
                    oEntity.serviceSubJobEntity.DataState.DBAction = DBActionState.Create;

                     oEntity.serviceSubJobEntity.CreatedDate = DateTime.Now;


                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getServiceSubJobEntityGraph", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(ServiceSubJob), typeof(ServiceSubJob).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {

                                oEntity.serviceSubJobEntity = (ServiceSubJob)aDataObjects[0];
                                oEntity.serviceSubJobEntity.DataState.DBAction = DBActionState.Update;
                            }
                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getGdmEntityGraph()", oException);
            }
            //ApiLogService.writeApiLog(LogType.Debug, "getGdmEntityGraph() 01", JsonConvert.SerializeObject(oGdmEntity));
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

                ServiceSubJobEntity oEntity = getEntityGraph(nEntityRowId);
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));


                // oRetData.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDetailEmptyRecord()));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }

            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** POC saveEntityGraphMain() Exception Info **", oException.Message);
                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("ROUT saveEntityGraphMain()", oException);
            }

            return oRetResponse;
        }

        public static ApiOutputWrap saveEntityGraphMain(string sUserEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();

            ServiceSubJobEntity? oUserEntryEntity = new ServiceSubJobEntity();
            ServiceSubJobEntity? oSavedEntity = null;
            string sStatusMsg = "";

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);
                oUserEntryEntity.serviceSubJobEntity = JsonConvert.DeserializeObject<ServiceSubJob>(sUserEntryEntityGraph);
               // oUserEntryEntity = JsonConvert.DeserializeObject<ServiceSubJobEntity>(sUserEntryEntityGraph);
                lIsNewEntry = (oUserEntryEntity.serviceSubJobEntity.DataState.DBAction == DBActionState.Create) ? true : false;

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  
                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);

                // Perform Pre-Save Validations
                // oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);

                if (oRetResponse.Result == 0)
                {
                    // **If validation fails, return status message and stop further processing**
                    sStatusMsg = "Validation failed: " + oRetResponse.ErrorMsg;
                    oRetData.Add("StatusMsg", sStatusMsg);
                    return new ApiOutputWrap() { Result = 0, ErrorMsg = oRetResponse.ErrorMsg, DataOutPackets = oRetData };
                }
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (oUserEntryEntity.serviceSubJobEntity.DataState.DBAction == DBActionState.Create) ?

                        "New Job SubType Entry created successfully with name as '{0}'." : "Existing Job SubType Entry with name '{0}' Update successfully.";


                    oPreSaveData = managePreSaveData(oUserEntryEntity!, oLogisticSessionData);
                    if (oPreSaveData.ContainsKey("DuplicateLrError"))
                    {
                        oRetData.Add("StatusMsg", oPreSaveData["DuplicateLrError"]);
                        return new ApiOutputWrap() { Result = -1, ErrorMsg = oPreSaveData["DuplicateLrError"], DataOutPackets = oRetData };
                    }
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);

                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.serviceSubJobEntity.RowId));
                    oRetData.Add("DocEntityId", oSavedEntity.serviceSubJobEntity.SubJobName!);
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.serviceSubJobEntity.SubJobName!));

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
                ApiLogService.writeApiLog(LogType.Debug, "** POC saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("POC saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }
        private static ApiOutputWrap managePreSaveValidations(ServiceSubJobEntity oUserEntryEntity, bool lIsNewEntity, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap()
            {
                Result = 1,
                ErrorMsg = "",
                DataOutPackets = new Dictionary<string, string>()
            };

            DateTime currentDate = DateTime.Now;

            if (oUserEntryEntity?.serviceSubJobEntity != null)
            {
              
            }



            return oRetResponse;

            // --- Local function for returning early
            ApiOutputWrap Error(string message) => new ApiOutputWrap
            {
                Result = -1,
                ErrorMsg = message,
                DataOutPackets = new Dictionary<string, string>()
            };
        }

        private static Dictionary<string, string> managePreSaveData(ServiceSubJobEntity oUserEntryEntity, LogisticSessionData oLogisticSessionData)

        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            ServiceSubJob oLhsHead = oUserEntryEntity.serviceSubJobEntity!;
            double? dWeigtht = 0;
            string sAddedGcRowIds = "", sDeletedGcRowIds = "";

            List<string> aAddedRowIds = new List<string>(); List<string> aDeletedRowIds = new List<string>();
            List<string> aAddedLrRowIds = new List<string>();


            // Update manual fields 1st create specific 
            if (oLhsHead.DataState.DBAction == DBActionState.Create)
            {

            }

           
            
            string sAddedLRRowIds = string.Join(",", aAddedLrRowIds.ToArray());
            string sAddedGdmRowIds = string.Join(",", aAddedRowIds.ToArray());
            string sDeletedGdmRowIds = string.Join(",", aDeletedRowIds.ToArray());

            oRetValues.Add("AddedLRRowIds", sAddedLRRowIds);
            oRetValues.Add("AddedRowIds", sAddedGdmRowIds);
            oRetValues.Add("DeletedRowIds", sDeletedGdmRowIds);

            return oRetValues;
        }

        private static ServiceSubJobEntity saveEntityGraphByOrm(ServiceSubJobEntity oPreProcessedEntity, Dictionary<string, string> oPreSaveData, LogisticSessionData oLogisticSessionData)
        {


            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewEntry = (oPreProcessedEntity.serviceSubJobEntity.DataState.DBAction == DBActionState.Create) ? true : false;
            Boolean lIsNewEntryAdvance = false;


            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);
            //string sFinancialYear = "2024-2025";
            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "BillReceipt Save Block");

            object[] aTableObjects = { };
            ServiceSubJobEntity oRetValue = new ServiceSubJobEntity();

            ApiLogService.writeApiLog(LogType.Debug, "savepocEntityGraphByOrm() 01", String.Format("Saved Begin. BillReceipt Entry mode is '{0}'", oPreProcessedEntity.serviceSubJobEntity.DataState.DBAction));

            /* Name the save block for expection error handling, declare and pre not needed in BillReceipt */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "BillReceipt Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            sPostSaveSql = @"
                    exec lgt_sp_postSaveServiceSubJobEntity
                        @nRowId = {0},
                        @lIsNewEntry = {1},
                        @nLoginBranchRowId = {2},
	                    @sFinancialYear = '{3}',   
                        @sAddedRowIds = '{4}', 
                        @sDeletedRowIds = '{5}',
                        @sJsonEntity ='{6}',
                        @lIsNewEntryAdvance ={7};
                        ";


            if (lIsNewEntry)
            {
                /// oPreProcessedEntity.creditRecoveryHead.RecoveryId = Path.GetRandomFileName().Replace(".", "");


            }
            aTableObjects = new List<ServiceSubJob>() { oPreProcessedEntity.serviceSubJobEntity! }.ToArray();
            oSaveSqls.Add("ServiceSubJob",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(ServiceSubJob)),
                        aTableObjects,
                        typeof(ServiceSubJob).GetProperties(), -1)
                    );




            sSaveSql = sSaveSql + oSaveSqls["ServiceSubJob"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["ServiceSubJob"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["ServiceSubJob"].UpdateSql;



            sPostSaveSql = String.Format(sPostSaveSql,
                    oPreProcessedEntity.serviceSubJobEntity.RowId, (lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    oPreSaveData["AddedRowIds"], oPreSaveData["DeletedRowIds"],

                    JsonConvert.SerializeObject(oPreProcessedEntity),
                     (lIsNewEntryAdvance ? "1" : "0")

                );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);


            ApiLogService.writeApiLog(LogType.Debug, "savepocEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);
            oRetValue = getEntityGraph(oPreProcessedEntity.serviceSubJobEntity.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "savepocEntityGraphByOrm() 03", String.Format("Save Done. Row Id, ServiceSubJob Id are {0} {1}", oRetValue.serviceSubJobEntity.RowId, oRetValue.serviceSubJobEntity.SubJobName));

            return oRetValue;
        }

    }
}
