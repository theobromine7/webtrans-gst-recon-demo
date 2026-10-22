using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.PodFwd;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.PodSubmission;
using LogisticsCoreApi.DataServices.Domain;
using LogisticsCoreApi.DomainDesign;
using Microsoft.Data.SqlClient;
using Newtonsoft.Json;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.BaseDataServices;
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

namespace LogisticsCoreApi.DataServices.Transactions.PodSubmission
{
    public class PodSubmissionDataAccess
    {
        public static Dictionary<string, string> getEntryPageData(
            Dictionary<string, string> oPageDataSpec,
            CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            // Initialize
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = new();
            PodSubmissionEntity oPodEntity = new();

            // App Variables
            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));

            // Dropdown Lists
            oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            // Entity Graph
            oPodEntity = getEntityGraph(nEntityRowId);

            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oPodEntity));

            // Empty Detail Record
            oRetValue.Add("PodSubmissionDetailEmptyRecord", JsonConvert.SerializeObject(GetPodSubmissionDetailEmptyRecord()));

            return oRetValue;
        }

        private static PodSubmissionDetail GetPodSubmissionDetailEmptyRecord()
        {
            var oRetValue = (PodSubmissionDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(PodSubmissionDetail));
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }

        public static ApiOutputWrap getEntityGraph(string sEntityRowId, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new();
            Dictionary<string, string> oRetData = new();
            int nEntityRowId;

            try
            {
                int.TryParse(sEntityRowId, out nEntityRowId);

                PodSubmissionEntity oEntity = getEntityGraph(nEntityRowId);
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "* PodSubmission getEntityGraph() Exception *", sErrorMsg);

                oRetData.Add("StatusMsg", sErrorMsg);
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("PodSubmission getEntityGraph()", oException);
            }

            return oRetResponse;
        }

        private static PodSubmissionEntity getEntityGraph(int nEntityRowId)
        {
            PodSubmissionEntity oPodEntity = new();
            List<object> aDataObjects = new();
            SqlDataReader oSqlReader = null!;

            try
            {
                if (nEntityRowId < 0)
                {
                    // New POD Submission entry
                    oPodEntity.PodSubmissionHead = (PodSubmissionHead)RafaiWFOrmImplementation.getNewDataObject(typeof(PodSubmissionHead));
                    oPodEntity.PodSubmissionHead.PodSubmissionDate = DateTime.UtcNow;
                    oPodEntity.PodSubmissionHead.DataState.DBAction = DBActionState.Create;

                    oPodEntity.PodSubmissionDetails = new List<PodSubmissionDetail>();
                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getPodSubmissionEntityGraph", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();

                            // Head
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(
                                typeof(PodSubmissionHead),
                                typeof(PodSubmissionHead).GetProperties(),
                                oSqlReader
                            );

                            if (aDataObjects.Count > 0)
                            {
                                oPodEntity.PodSubmissionHead = (PodSubmissionHead)aDataObjects[0];
                                oPodEntity.PodSubmissionHead.DataState.DBAction = DBActionState.Update;
                            }

                            // Details
                            oSqlReader.NextResult();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(
                                typeof(PodSubmissionDetail),
                                typeof(PodSubmissionDetail).GetProperties(),
                                oSqlReader
                            );

                            oPodEntity.PodSubmissionDetails = aDataObjects.Cast<PodSubmissionDetail>().ToList();
                            oPodEntity.PodSubmissionDetails.ForEach(r => r.DataState.DBAction = DBActionState.Update);
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ApiLogService.writeExceptionApiLog("PodSubmissionDataAccess.getEntityGraph()", ex);
            }

            return oPodEntity;
        }


        private static Dictionary<string, string> ManagePreSaveData(PodSubmissionEntity oUserEntryEntity, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> DetailRetValues = new Dictionary<string, string>();

            List<string> AddedRowIds = new List<string>();
            List<string> DeletedRowIds = new List<string>();

            string pAddedRowIds = string.Join(",", AddedRowIds);
            string pDeletedRowIds = string.Join(",", DeletedRowIds);

            DetailRetValues.Add("AddedRowIds", pAddedRowIds);
            DetailRetValues.Add("DeletedRowIds", pDeletedRowIds);

            return DetailRetValues;
        }
        private static ApiOutputWrap ManagePreSaveValidations(PodSubmissionEntity oUserEntryEntity, Boolean lIsNewEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oParms = new Dictionary<string, string>();
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };
            //Boolean lLockGdmSaveForTurChecking = Int32.Parse(AppGlobalConfigData.CATCHED_APP_VAR_DATA["GDM-LOCK-IN-TRANSIT-VEHICLE"]) > 0 ? true : false;
            /* As of now Lhs no and TUR validation done before new Gdm save is proceeeded to CRUD save */
            if ((lIsNewEntity))
            {

            }
            else
            {

                ApiLogService.writeApiLog(LogType.Debug, "managePreSaveValidations() 01 Edit mode", "ROUTE managePreSaveValidations edit mode");
            }
            /* Add more pre save validations as needed in future ... */

            return oRetResponse;
        }
        public static ApiOutputWrap saveEntityGraphMain(string sPodSUBEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();

            PodSubmissionEntity? oUserEntryEntity = null;
            PodSubmissionEntity? oSavedEntity = null;
            string sStatusMsg = "";

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                // Retrieve legacy session
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                // Deserialize entity graph from client
                oUserEntryEntity = JsonConvert.DeserializeObject<PodSubmissionEntity>(sPodSUBEntityGraph);

                lIsNewEntry = (oUserEntryEntity.PodSubmissionHead.DataState.DBAction == DBActionState.Create);
                if (lIsNewEntry)
                {
                    // oUserEntryEntity.PodSubmissionHead.CreatedBranch = oLogisticSessionData.LoginBranch;
                }
                else
                {
                    //oUserEntryEntity.PodSubmissionHead.UpdatedBranch = oLogisticSessionData.LoginBranch;
                }
                    // Pre-save validations
                    oRetResponse = ManagePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = lIsNewEntry ?
                        "New POD Submission Entry created successfully with ID as '{0}'." :
                        "Existing POD Submission Entry updated successfully with ID as '{0}'.";

                    // Manage pre-save data
                    oPreSaveData = ManagePreSaveData(oUserEntryEntity, oCoreSessionData);

                    // Save via ORM
                    // oSavedEntity = SaveEntityGraphByOrm(oUserEntryEntity, oPreSaveData, oCoreSessionData);
                    oSavedEntity = SaveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);

                    // Prepare API response
                    //oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.PodForwardedHead.PodFwdNumber));

                    //oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.PodForwardedHead.PodFwdNumber));

                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.PodSubmissionHead.RowId));
                    oRetData.Add("DocEntityId", oSavedEntity.PodSubmissionHead.PodSubmissionNo!);
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.PodSubmissionHead.PodSubmissionNo));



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
            catch (Exception ex)
            {
                string sErrorMsg = ex.Message;
                ApiLogService.writeApiLog(LogType.Debug, "* POD Submission Save Exception Info *", ex.Message);

                oRetData.Add("StatusMsg", sErrorMsg);
                oRetResponse = new ApiOutputWrap()
                {
                    Result = -1,
                    ErrorMsg = sErrorMsg,
                    DataOutPackets = oRetData
                };
                ApiLogService.writeExceptionApiLog("PodSUBService.SavePodSUBEntityGraph()", ex);
            }

            return oRetResponse;
        }
       
   
        public static ApiOutputWrap saveEntityGraphMain1(string sPodEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new();
            Dictionary<string, string> oRetData = new();
            Dictionary<string, string> oPreSaveData = new();

            PodSubmissionEntity? oUserEntryEntity = null;
            PodSubmissionEntity? oSavedEntity = null;
            string sStatusMsg = "";

            LogisticSessionData oLogisticSessionData = new();
            bool lIsNewEntry = false;

            try
            {
                // Retrieve legacy session
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                // Deserialize entity graph
                oUserEntryEntity = JsonConvert.DeserializeObject<PodSubmissionEntity>(sPodEntityGraph);

                lIsNewEntry = (oUserEntryEntity.PodSubmissionHead.DataState.DBAction == DBActionState.Create);
                
                    

                // Save via ORM
               // oSavedEntity = SaveEntityGraphByOrm(oUserEntryEntity, oCoreSessionData);
                oSavedEntity = SaveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);

                sStatusMsg = lIsNewEntry ?
                    "New POD Submission entry created successfully." :
                    "Existing POD Submission entry updated successfully.";

                // oRetData.Add("DocRowId", $"{oSavedEntity.PodSubmissionHead.RowId}");        
                // oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.PodSubmissionHead.RowId));
                //  oRetData.Add("StatusMsg", sStatusMsg);


                if (lIsNewEntry)
                    oRetData.Add("DataEntity", JsonConvert.SerializeObject(getEntityGraph(-1)));
                else
                    oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedEntity));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }
            catch (Exception ex)
            {
                string sErrorMsg = ex.Message;
                ApiLogService.writeApiLog(LogType.Debug, "* POD Submission Save Exception *", sErrorMsg);

                oRetData.Add("StatusMsg", sErrorMsg);
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("PodSubmissionService.SaveEntityGraph()", ex);
            }

            return oRetResponse;
        }

        private static PodSubmissionEntity SaveEntityGraphByOrm1(PodSubmissionEntity entity, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            bool lIsNewEntry = (entity.PodSubmissionHead.DataState.DBAction == DBActionState.Create);

            string sSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "POD Submission Save Block");

            object[] aTableObjects;

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            // Master
            aTableObjects = new List<PodSubmissionHead>() { entity.PodSubmissionHead }.ToArray();
            oSaveSqls.Add("PodSubmissionHead",
                RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(PodSubmissionHead)),
                    aTableObjects,
                    typeof(PodSubmissionHead).GetProperties(),
                    -1));

            // Detail
            aTableObjects = entity.PodSubmissionDetails.ToArray();
            oSaveSqls.Add("PodSubmissionDetail",
                RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(PodSubmissionDetail)),
                    aTableObjects,
                    typeof(PodSubmissionDetail).GetProperties(),
                    entity.PodSubmissionHead.RowId));

            // Merge SQLs
            foreach (var kvp in oSaveSqls)
            {
                sSaveSql += kvp.Value.DeleteSql;
                sSaveSql += kvp.Value.InsertSql;
                sSaveSql += kvp.Value.UpdateSql;
            }
           string  sPostSaveSql = "";
            sPostSaveSql += $@"
    EXEC lgt_sp_postSave_PodSubmission
  @PodSubmissionHeadRowId = {entity.PodSubmissionHead.RowId}";

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "savePodSubmissionEntityGraphByOrm", $"Executing SaveBlock: {sSaveBlock}");

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);

            return getEntityGraph(entity.PodSubmissionHead.RowId);
        }

        private static PodSubmissionEntity SaveEntityGraphByOrm(PodSubmissionEntity oPreProcessedPodSUBEntity, Dictionary<string, string> oPreSavePodSUBdData, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewEntry = (oPreProcessedPodSUBEntity.PodSubmissionHead.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);

            //string sFinancialYear = "2025-2026";
            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "PodSUB Save Block");

            object[] aTableObjects = { };
            PodSubmissionEntity oRetValue = new PodSubmissionEntity();

            ApiLogService.writeApiLog(LogType.Debug,
                "savePodSUBdEntityGraphByOrm() 01",
                String.Format("Saved Begin. POD SUBd Entry mode is '{0}'",
                oPreProcessedPodSUBEntity.PodSubmissionHead.DataState.DBAction));

            /* Name the save block */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "PodSUBd Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* ---------------- POST SAVE TEMPLATE ---------------- */
            sPostSaveSql = @"
        exec lgt_sp_postSave_PodSubmission
            @nRowId = {0},
            @lIsNewEntry = {1},
            @nLoginBranchRowId = {2},
            @sFinancialYear = '{3}',
            @sAddedRowIds = '{4}',
            @sDeletedRowIds = '{5}',
            @sJsonEntity = '{6}'";


            aTableObjects = new List<PodSubmissionHead>() { oPreProcessedPodSUBEntity.PodSubmissionHead! }.ToArray();
            oSaveSqls.Add("PodSubmissionHead",
                RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(PodSubmissionHead)),
                    aTableObjects,
                    typeof(PodSubmissionHead).GetProperties(),
                    -1));

            aTableObjects = oPreProcessedPodSUBEntity.PodSubmissionDetails.ToArray();
            oSaveSqls.Add("PodSubmissionDetail",
                RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(PodSubmissionDetail)),
                    aTableObjects,
                    typeof(PodSubmissionDetail).GetProperties(),
                    oPreProcessedPodSUBEntity.PodSubmissionHead.RowId));

            /* ---------------- MERGE SQL ---------------- */
            sSaveSql += oSaveSqls["PodSubmissionHead"].DeleteSql;
            sSaveSql += oSaveSqls["PodSubmissionHead"].InsertSql;
            sSaveSql += oSaveSqls["PodSubmissionHead"].UpdateSql;

            sSaveSql += oSaveSqls["PodSubmissionDetail"].DeleteSql;
            sSaveSql += oSaveSqls["PodSubmissionDetail"].InsertSql;
            sSaveSql += oSaveSqls["PodSubmissionDetail"].UpdateSql;

            /* ---------------- FORMAT POST SAVE ---------------- */
            sPostSaveSql = String.Format(
                sPostSaveSql,
                oPreProcessedPodSUBEntity.PodSubmissionHead.RowId,
                (lIsNewEntry ? "1" : "0"),
                oLogisticSessionData.LoginBranch.Code,
                sFinancialYear,
                oPreSavePodSUBdData["AddedRowIds"],
                oPreSavePodSUBdData["DeletedRowIds"],
                JsonConvert.SerializeObject(oPreProcessedPodSUBEntity)
            );

            /* ---------------- ADD SECOND SP (FROM first METHOD) ---------------- */
            //if (oPreProcessedPodSUBEntity.PodSubmissionHead.Received == 1)
            //{
            //    sPostSaveSql += $@" EXEC lgt_sp_postReceive_PodForwarding
            //      @PodSUBdHeadRowId = {oPreProcessedPodSUBEntity.PodSubmissionHead.RowId}; ";
            //}

  //                    string  sPostSaveSql = "";
  //          sPostSaveSql += $@"
  //  EXEC lgt_sp_postSave_PodSubmission
  //@PodSubmissionHeadRowId = {entity.PodSubmissionHead.RowId}";

            /* ---------------- FINAL SAVE BLOCK ---------------- */
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            ApiLogService.writeApiLog(LogType.Debug,
                "savePodSUBdEntityGraphByOrm() 02",
                String.Format("About to exec SQL generated block: {0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);

            oRetValue = getEntityGraph(oPreProcessedPodSUBEntity.PodSubmissionHead.RowId);

            ApiLogService.writeApiLog(LogType.Debug,
                "savePodSUBEntityGraphByOrm() 03",
                String.Format("Save Done"));

            return oRetValue;
        }

    }
}
