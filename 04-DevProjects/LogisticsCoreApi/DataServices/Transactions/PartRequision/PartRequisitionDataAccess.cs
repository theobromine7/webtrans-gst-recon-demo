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
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.ServiceEntry;




namespace LogisticsCoreApi.DataServices.Transactions.PartRequisition
{
    
    internal class PartRequisionDataAccess
    {

        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            PartRequisionEntity oEntity = new PartRequisionEntity();


            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oEntity = getEntityGraph(nEntityRowId);

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
            oRetValue.Add("RequisionDetailEmptyRecord", JsonConvert.SerializeObject(getRequisionDetailEmptyRecord()));
          
            return oRetValue;
        }

       
        private static RequisitionDetail getRequisionDetailEmptyRecord()
        {
            RequisitionDetail oRetValue = new RequisitionDetail();
            oRetValue = (RequisitionDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(RequisitionDetail));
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

                PartRequisionEntity oEntity = getEntityGraph(nEntityRowId);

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
                ApiLogService.writeApiLog(LogType.Debug, "** PartRequision GetRequisionEntityGraph() Exception **", sErrorMsg);

                oRetData.Add("StatusMsg", string.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap()
                {
                    Result = -1,
                    ErrorMsg = sErrorMsg,
                    DataOutPackets = oRetData
                };
                ApiLogService.writeExceptionApiLog("PartRequision GetRequisionEntityGraph()", oException);
            }

            return oRetResponse;
        }

        public static PartRequisionEntity getEntityGraph(int nEntityRowId)
        {
            PartRequisionEntity oEntity = new PartRequisionEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            DateTime now = DateTime.Now;

            try
            {
                
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getRequisitionEntityGraph", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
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
                            oEntity.Requisition.RequisitionDate = now;
                            oEntity.Requisition.DataState.DBAction = DBActionState.Create;
                        }
                       
                        if (oSqlReader.NextResult())
                        {
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(RequisitionDetail), typeof(RequisitionDetail).GetProperties(), oSqlReader);
                            oEntity.RequisitionDetails = aDataObjects.Cast<RequisitionDetail>().ToList();
                        }
                        }
                    }
                
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in GetPartRequisionEntityGraph()", oException);
            }

            return oEntity;
        }

        public static ApiOutputWrap saveEntityGraphMain(string sUserEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();

            PartRequisionEntity? oUserEntryEntity = new PartRequisionEntity();
            PartRequisionEntity? oSavedEntity = null;
            string sStatusMsg = "";

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<PartRequisionEntity>(sUserEntryEntityGraph);
                lIsNewEntry = (oUserEntryEntity.Requisition.DataState.DBAction == DBActionState.Create) ? true : false;

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  
                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (oUserEntryEntity.Requisition.DataState.DBAction == DBActionState.Create) ?
                        "New PartRequision head Entry created successfully with ID as '{0}'." : "Existing PartRequision Entry with ID '{0}' saved successfully.";

                    oPreSaveData = managePreSaveData(oUserEntryEntity!, oCoreSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);



                    if (lIsNewEntry)
                    {
                        
                            oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedEntity));
                            oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.Requisition.RowId));
                            oRetData.Add("DocEntityId", String.Format("{0}", oSavedEntity.Requisition.RequisitionNo));
                            oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.Requisition.RequisitionNo!));
                        
                    }
                    else
                    {
                        oRetData.Add("DataEntity", JsonConvert.SerializeObject(getEntityGraph(-1)));
                        oRetData.Add("DocRowId", String.Format("{0}", "-1"));
                        oRetData.Add("DocEntityId", "");
                        oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity?.Requisition?.RequisitionNo!));
                    }
                    oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };

                }
            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** PartRequision SavePartRequisionEntityGraph() Exception **", sErrorMsg);

                oRetData.Add("StatusMsg", string.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("PartRequision SavePartRequisionEntityGraph()", oException);
            }
            return oRetResponse;
        }

        private static ApiOutputWrap managePreSaveValidations(PartRequisionEntity oUserEntryEntity, Boolean lIsNewEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oParms = new Dictionary<string, string>();
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };
            //Boolean lLockGdmSaveForTurChecking = Int32.Parse(AppGlobalConfigData.CATCHED_APP_VAR_DATA["GDM-LOCK-IN-TRANSIT-VEHICLE"]) > 0 ? true : false;
            /* As of now Lhs no and TUR validation done before new Gdm save is proceeeded to CRUD save */
            DateTime CURRENTDATETIME = DateTime.Now;

            if ((lIsNewEntity))
            {
                
                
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
        
        private static Dictionary<string, string> managePreSaveData(PartRequisionEntity oUserEntryEntity, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            RequisitionHead oHead = oUserEntryEntity.Requisition!;

            List<string> aAddedRowIds = new List<string>();
            List<string> aDeletedRowIds = new List<string>();

            // Track Head creation
            if (oHead.DataState.DBAction == DBActionState.Create)
            {
                // Example: you can add branch migration or default fields logic here
                // e.g., oHead.WorkLocation = defaultBranchLocation;
            }

            
            

            // Track WorkOrderDetailSubJobs
            if (oUserEntryEntity.RequisitionDetails != null)
            {
                foreach (var detail in oUserEntryEntity.RequisitionDetails)
                {
                    //detail.JobCardRowId = oUserEntryEntity.;
                    detail.ParentRowId = oUserEntryEntity.Requisition.RowId;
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


        
        private static PartRequisionEntity saveEntityGraphByOrm(PartRequisionEntity oPreProcessedEntity,Dictionary<string, string> oPreSaveData,LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            bool lIsNewEntry = (oPreProcessedEntity.Requisition.DataState.DBAction == DBActionState.Create);
            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);

            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "JobCard Save Block");

            object[] aTableObjects = { };
            PartRequisionEntity oRetValue = new PartRequisionEntity();

            ApiLogService.writeApiLog(LogType.Debug, "SavePartRequisionEntityGraphByOrm() 01",
                $"Save Begin. JobCard Entry mode is '{oPreProcessedEntity.Requisition.DataState.DBAction}'");

            // Setup save block
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "")
                                   .Replace("%CUSTOM-PRE-SQL%", "");

            // Post-save template
            sPostSaveSql = @"
        exec lgt_sp_postSavePartRequision
            @nRowId = {0},
            @lIsNewEntry = {1},
            @nLoginBranchRowId = {2},
            @sFinancialYear = '{3}',
            @sAddedRowIds = '{4}',
            @sDeletedRowIds = '{5}',
            @sJsonEntity = '{6}';
    ";



           
            aTableObjects = new List<RequisitionHead>() { oPreProcessedEntity.Requisition}.ToArray();
            oSaveSqls.Add("RequisitionHead",
                RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(RequisitionHead)),
                    aTableObjects,
                    typeof(RequisitionHead).GetProperties(),
                    oPreProcessedEntity.Requisition.RowId
                )
            );
            aTableObjects = oPreProcessedEntity.RequisitionDetails?.ToArray() ?? Array.Empty<object>();
            oSaveSqls.Add("RequisitionDetails",
                RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(RequisitionDetail)),
                    aTableObjects,
                    typeof(RequisitionDetail).GetProperties(),
                    oPreProcessedEntity.Requisition.RowId
                )
            );

            //sSaveSql = sSaveSql + oSaveSqls["RequisitionHead"].DeleteSql;
            //sSaveSql = sSaveSql + oSaveSqls["RequisitionHead"].InsertSql;
            //sSaveSql = sSaveSql + oSaveSqls["RequisitionHead"].UpdateSql;


            //sSaveSql = sSaveSql + oSaveSqls["RequisitionDetails"].DeleteSql;
            //sSaveSql = sSaveSql + oSaveSqls["RequisitionDetails"].InsertSql;
            //sSaveSql = sSaveSql + oSaveSqls["RequisitionDetails"].UpdateSql;
            // Format post-save SQL
            // Combine save SQLs
            foreach (var sql in oSaveSqls.Values)
            {
                sSaveSql += sql.DeleteSql + sql.InsertSql + sql.UpdateSql;
            }

            // Format post-save SQL
            sPostSaveSql = string.Format(sPostSaveSql,
                oPreProcessedEntity.Requisition.RowId,
                lIsNewEntry ? "1" : "0",
                oLogisticSessionData.LoginBranch.Code,
                sFinancialYear,
                oPreSaveData["AddedRowIds"],
                oPreSaveData["DeletedRowIds"],
                JsonConvert.SerializeObject(oPreProcessedEntity)
            );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql)
                                   .Replace("%SAVE-SQL%", sSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "SavePartRequisionEntityGraphByOrm() 02",
                $"About to exec SQL generated block:\n{sSaveBlock}");

            // Execute save SQL via ORM
            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);

            // Reload full entity graph after save
            oRetValue = getEntityGraph(oPreProcessedEntity.Requisition.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "SavePartRequisionEntityGraphByOrm() 03",
                $"Save Done. Row Id is {oRetValue.Requisition.RowId}");

            return oRetValue;
        }

        public static ApiOutputWrap getEntityGraph_jobcard_for_requisition(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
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

                PartRequisionEntity oEntity = getEntityGraph_jobcard_for_requisition(nEntityRowId);

                oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
                oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
                oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
                oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
                oRetValue.Add("RequisionDetailEmptyRecord", JsonConvert.SerializeObject(getRequisionDetailEmptyRecord()));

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
        public static PartRequisionEntity getEntityGraph_jobcard_for_requisition(int nEntityRowId)
        {
            PartRequisionEntity oEntity = new PartRequisionEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            DateTime now = DateTime.Now;

            try
            {

                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getJobcardRequisitionEntityGraph", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                        oSqlConn.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();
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

                        if (oSqlReader.NextResult())
                        {
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(RequisitionDetail), typeof(RequisitionDetail).GetProperties(), oSqlReader);
                            oEntity.RequisitionDetails = aDataObjects.Cast<RequisitionDetail>().ToList();
                        }
                    }
                }

            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in GetPartRequisionEntityGraph()", oException);
            }

            return oEntity;
        }



    }
}
