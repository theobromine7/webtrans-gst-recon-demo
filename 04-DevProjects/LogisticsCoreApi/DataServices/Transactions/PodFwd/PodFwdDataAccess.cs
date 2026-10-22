using LogisticsCoreApi.DataModel.DotNetCoreOrm.Transactions.Route;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.PODEntry;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.PodFwd;

using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.TripClosing;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.TyreInventory;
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
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataServices.Transactions.PodFwd
{
    public class PodFwdDataAccess
    {
        public static Dictionary<string, string> getEntryPageData(
    Dictionary<string, string> oPageDataSpec,
    CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = new Dictionary<string, List<AppDropdownListElement>>();
            PodForwardedEntity oPodEntity = new PodForwardedEntity();

            // App variables
            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));

            // Dropdowns
            oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            // Entity graph
            oPodEntity = getEntityGraph(nEntityRowId);

            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));
           oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oPodEntity));

            // Empty records for UI
            oRetValue.Add("PodForwardedDetailEmptyRecord", JsonConvert.SerializeObject(GetPodForwardedDetailEmptyRecord()));

            return oRetValue;
        }

        private static PodForwardedDetail GetPodForwardedDetailEmptyRecord()
        {
            var oRetValue = (PodForwardedDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(PodForwardedDetail));
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }

        public static ApiOutputWrap getEntityGraph(string sEntityRowId, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            int nEntityRowId;
            try
            {
                int.TryParse(sEntityRowId, out nEntityRowId);

                PodForwardedEntity oEntity = getEntityGraph(nEntityRowId);
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "* PodFwd getEntityGraph() Exception *", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("PodForwarded getEntityGraph()", oException);
            }

            return oRetResponse;
        }
        private static PodForwardedEntity getEntityGraph(int nEntityRowId)
        {
            PodForwardedEntity oPodEntity = new PodForwardedEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;

            try
            {
                if (nEntityRowId < 0)
                {
                    // New POD Forwarding entry
                    oPodEntity.PodForwardedHead = (PodForwardedHead)RafaiWFOrmImplementation.getNewDataObject(typeof(PodForwardedHead));
                    oPodEntity.PodForwardedHead.StartDate = DateTime.UtcNow;
                    oPodEntity.PodForwardedHead.DataState.DBAction = DBActionState.Create;

                    oPodEntity.PodForwardedDetails = new List<PodForwardedDetail>();
                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getPodFwdEntityGraph", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();

                            // PodForwardedHead
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(
                                typeof(PodForwardedHead),
                                typeof(PodForwardedHead).GetProperties(),
                                oSqlReader
                            );

                            if (aDataObjects.Count > 0)
                            {
                                oPodEntity.PodForwardedHead = (PodForwardedHead)aDataObjects[0];
                                oPodEntity.PodForwardedHead.DataState.DBAction = DBActionState.Update;
                            }

                            // PodForwardedDetails
                            oSqlReader.NextResult();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(
                                typeof(PodForwardedDetail),
                                typeof(PodForwardedDetail).GetProperties(),
                                oSqlReader
                            );

                            oPodEntity.PodForwardedDetails = aDataObjects.Cast<PodForwardedDetail>().ToList();
                            oPodEntity.PodForwardedDetails.ForEach(r => r.DataState.DBAction = DBActionState.Update);
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ApiLogService.writeExceptionApiLog("PodForwardingDataAccess.GetPodFwdEntityGraph()", ex);
            }

            return oPodEntity;
        }
        private static Dictionary<string, string> ManagePreSaveData1(PodForwardedEntity oUserEntryEntity, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> TollTaxDetailRetValues = new Dictionary<string, string>();

            List<string> AddedRowIds = new List<string>();
            List<string> DeletedRowIds = new List<string>();

            string pAddedRowIds = string.Join(",", AddedRowIds);
            string pDeletedRowIds = string.Join(",", DeletedRowIds);

            TollTaxDetailRetValues.Add("AddedRowIds", pAddedRowIds);
            TollTaxDetailRetValues.Add("DeletedRowIds", pDeletedRowIds);

            return TollTaxDetailRetValues;
        }
        private static Dictionary<string, string> managePreSaveData(PodForwardedEntity oUserEntryEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            ////   LarHead oLARHead = oUserPODEntryEntity.PodEntryHead!;
            PodForwardedHead oPODFWDHead = oUserEntryEntity.PodForwardedHead!;
            //ApiLogService.writeApiLog(LogType.Debug, "managePreSaveLARData() 01",        

            ////   oLARHead.DataState.DBAction = (oLARHead.DataState.DBAction == DBActionState.Create) ? oLARHead.DataState.DBAction : DBActionState.Update;

            string sDeletedRowIds = "", sAddedRowIds = "";
            // get added and deleted GC nos as comma seprated list
            List<string> aDeletedRowIds = new List<string>();
            List<string> aAddedRowIds = new List<string>();



            foreach (PodForwardedDetail oPodFWDDetails in oUserEntryEntity.PodForwardedDetails)
            {
                if (oPodFWDDetails.DataState.DBAction == DBActionState.Delete)
                {

                    aDeletedRowIds.Add(oPodFWDDetails.PodToLrHead.Code!);

                }
                if (oPodFWDDetails.DataState.DBAction == DBActionState.Create)
                {

                    aAddedRowIds.Add(oPodFWDDetails.PodToLrHead.Code!);

                }
                if (oPodFWDDetails.DataState.DBAction == DBActionState.Read)
                {

                    oPodFWDDetails.DataState.DBAction = DBActionState.Update;

                }
            }

            sDeletedRowIds = string.Join(",", aDeletedRowIds.ToArray());

            sAddedRowIds = string.Join(",", aAddedRowIds.ToArray());
            oRetValues.Add("DeletedRowIds", sDeletedRowIds);
            oRetValues.Add("AddedRowIds", sAddedRowIds);

            //oRetValues.Add("DeletedChargesRowIds", sDeletedChargesRowIds);

            return oRetValues;

        }

        private static ApiOutputWrap ManagePreSaveValidations(PodForwardedEntity oUserEntryEntity, Boolean lIsNewEntity, LogisticSessionData oLogisticSessionData)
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
        public static ApiOutputWrap saveEntityGraphMain(string sPodEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();

            PodForwardedEntity? oUserEntryEntity = null;
            PodForwardedEntity? oSavedEntity = null;
            string sStatusMsg = "";

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                // Retrieve legacy session
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                // Deserialize entity graph from client
                //oUserEntryEntity = JsonConvert.DeserializeObject<PodForwardedEntity>(sPodEntityGraph);

                // Deserialize entity graph from client
                oUserEntryEntity = JsonConvert.DeserializeObject<PodForwardedEntity>(sPodEntityGraph);

             
                lIsNewEntry = (oUserEntryEntity.PodForwardedHead.DataState.DBAction == DBActionState.Create);
                if (lIsNewEntry)
                    oUserEntryEntity.PodForwardedHead.CreatedBranch = oLogisticSessionData.LoginBranch;
                else
                    oUserEntryEntity.PodForwardedHead.UpdatedBranch = oLogisticSessionData.LoginBranch;

                    // Pre-save validations
                    oRetResponse = ManagePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = lIsNewEntry ?
                        "New POD Forwarding Entry created successfully with ID as '{0}'." :
                        "Existing POD Forwarding Entry updated successfully with ID as '{0}'.";

                    // Manage pre-save data
                    oPreSaveData = managePreSaveData(oUserEntryEntity, oLogisticSessionData);

                    // Save via ORM
                   // oSavedEntity = SaveEntityGraphByOrm(oUserEntryEntity, oPreSaveData, oCoreSessionData);
                    oSavedEntity = SaveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);

                    // Prepare API response
                    //oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.PodForwardedHead.PodFwdNumber));

                    //oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.PodForwardedHead.PodFwdNumber));

                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.PodForwardedHead.RowId));
                    oRetData.Add("DocEntityId", oSavedEntity.PodForwardedHead.PodFwdNumber!);
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.PodForwardedHead.PodFwdNumber));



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
                ApiLogService.writeApiLog(LogType.Debug, "* POD Forwarding Save Exception Info *", ex.Message);

                oRetData.Add("StatusMsg", sErrorMsg);
                oRetResponse = new ApiOutputWrap()
                {
                    Result = -1,
                    ErrorMsg = sErrorMsg,
                    DataOutPackets = oRetData
                };
                ApiLogService.writeExceptionApiLog("PodFwdService.SavePodFwdEntityGraph()", ex);
            }

            return oRetResponse;
        }
        private static PodForwardedEntity SaveEntityGraphByOrm1(PodForwardedEntity entity, Dictionary<string, string> preSaveData, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);
            string sPostSaveSql;
            bool lIsNewEntry = (entity.PodForwardedHead.DataState.DBAction == DBActionState.Create);

            string sSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "POD Forwarding Save Block");

            object[] aTableObjects = { };

            if (lIsNewEntry)
                entity.PodForwardedHead.StartDate = DateTime.UtcNow;
            else
                entity.PodForwardedHead.UpdateDate = DateTime.UtcNow;

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            // Master - PodForwardedHead
            aTableObjects = new List<PodForwardedHead>() { entity.PodForwardedHead }.ToArray();
            oSaveSqls.Add("PodForwardedHead",
                RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(PodForwardedHead)),
                    aTableObjects,
                    typeof(PodForwardedHead).GetProperties(),
                    -1));

            // Detail - PodForwardedDetail
            aTableObjects = entity.PodForwardedDetails.ToArray();
            oSaveSqls.Add("PodForwardedDetail",
                RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(PodForwardedDetail)),
                    aTableObjects,
                    typeof(PodForwardedDetail).GetProperties(),
                    entity.PodForwardedHead.RowId));

            // Merge SQLs
            foreach (var kvp in oSaveSqls)
            {
                sSaveSql += kvp.Value.DeleteSql;
                sSaveSql += kvp.Value.InsertSql;
                sSaveSql += kvp.Value.UpdateSql;
            }
            sPostSaveSql = "";
            sPostSaveSql += $@"
    EXEC lgt_sp_postSave_PodForwarding
  @PodForwardedHeadRowId = {entity.PodForwardedHead.RowId}";
            if (entity.PodForwardedHead.IsFinal == true)
            {
                sPostSaveSql += $@"
EXEC lgt_sp_postReceive_PodForwarding
    @PodForwardedHeadRowId = {entity.PodForwardedHead.RowId};

";
            }
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%",sPostSaveSql); // No post-save SP for now
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "savePodFwdEntityGraphByOrm", $"Executing SaveBlock: {sSaveBlock}");
            ApiLogService.writeApiLog(LogType.Debug,
               " {oSavedEntity.PodForwardedHead.RowId}", $"Executing SaveBlock: {sSaveBlock}");

                RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);

            return getEntityGraph(entity.PodForwardedHead.RowId);



        }

        private static PodForwardedEntity SaveEntityGraphByOrm( PodForwardedEntity oPreProcessedPodForwardedEntity, Dictionary<string, string> oPreSavePodForwardedData, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewEntry = (oPreProcessedPodForwardedEntity.PodForwardedHead.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);

            //string sFinancialYear = "2025-2026";
            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "PodForwarded Save Block");

            object[] aTableObjects = { };
            PodForwardedEntity oRetValue = new PodForwardedEntity();

            ApiLogService.writeApiLog(LogType.Debug,
                "savePodForwardedEntityGraphByOrm() 01",
                String.Format("Saved Begin. POD forwarded Entry mode is '{0}'",
                oPreProcessedPodForwardedEntity.PodForwardedHead.DataState.DBAction));

            /* Name the save block */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "PodForwarded Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* ---------------- POST SAVE TEMPLATE ---------------- */
            sPostSaveSql = @"
        exec lgt_sp_postSave_PodForwarding
            @nRowId = {0},
            @lIsNewEntry = {1},
            @nLoginBranchRowId = {2},
            @sFinancialYear = '{3}',
            @sAddedRowIds = '{4}',
            @sDeletedRowIds = '{5}',
            @sJsonEntity = '{6}'";

           
            aTableObjects = new List<PodForwardedHead>() { oPreProcessedPodForwardedEntity.PodForwardedHead! }.ToArray();
            oSaveSqls.Add("PodForwardedHead",
                RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(PodForwardedHead)),
                    aTableObjects,
                    typeof(PodForwardedHead).GetProperties(),
                    -1));

            aTableObjects = oPreProcessedPodForwardedEntity.PodForwardedDetails.ToArray();
            oSaveSqls.Add("PodForwardedDetail",
                RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(PodForwardedDetail)),
                    aTableObjects,
                    typeof(PodForwardedDetail).GetProperties(),
                    oPreProcessedPodForwardedEntity.PodForwardedHead.RowId));

            /* ---------------- MERGE SQL ---------------- */
            sSaveSql += oSaveSqls["PodForwardedHead"].DeleteSql;
            sSaveSql += oSaveSqls["PodForwardedHead"].InsertSql;
            sSaveSql += oSaveSqls["PodForwardedHead"].UpdateSql;

            sSaveSql += oSaveSqls["PodForwardedDetail"].DeleteSql;
            sSaveSql += oSaveSqls["PodForwardedDetail"].InsertSql;
            sSaveSql += oSaveSqls["PodForwardedDetail"].UpdateSql;

            /* ---------------- FORMAT POST SAVE ---------------- */
            sPostSaveSql = String.Format(
                sPostSaveSql,
                oPreProcessedPodForwardedEntity.PodForwardedHead.RowId,
                (lIsNewEntry ? "1" : "0"),
                oLogisticSessionData.LoginBranch.Code,
                sFinancialYear,
                oPreSavePodForwardedData["AddedRowIds"],
                oPreSavePodForwardedData["DeletedRowIds"],
                JsonConvert.SerializeObject(oPreProcessedPodForwardedEntity)
            );

            /* ---------------- ADD SECOND SP (FROM first METHOD) ---------------- */
            //if (oPreProcessedPodForwardedEntity.PodForwardedHead.Received == 1)
            //{
            //    sPostSaveSql += $@" EXEC lgt_sp_postReceive_PodForwarding
            //      @PodForwardedHeadRowId = {oPreProcessedPodForwardedEntity.PodForwardedHead.RowId}; ";
            //}

            /* ---------------- ADD SECOND SP (FROM first METHOD) ---------------- */
            if (oPreProcessedPodForwardedEntity.PodForwardedDetails != null &&
                oPreProcessedPodForwardedEntity.PodForwardedDetails.Any(d => d.Received == true))
            {
                sPostSaveSql += String.Format(
    @" EXEC lgt_sp_postReceive_PodForwarding
        @nRowId = {0},
        @lIsNewEntry = {1},
        @nLoginBranchRowId = {2},
        @sFinancialYear = '{3}',
        @sAddedRowIds = '{4}',
        @sDeletedRowIds = '{5}',
        @sJsonEntity = '{6}'",
    oPreProcessedPodForwardedEntity.PodForwardedHead.RowId,
    (lIsNewEntry ? "1" : "0"),
    oLogisticSessionData.LoginBranch.Code,
    sFinancialYear,
    oPreSavePodForwardedData["AddedRowIds"],
    oPreSavePodForwardedData["DeletedRowIds"],
    JsonConvert.SerializeObject(oPreProcessedPodForwardedEntity)
);


            }

            /* ---------------- FINAL SAVE BLOCK ---------------- */
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            ApiLogService.writeApiLog(LogType.Debug,
                "savePodForwardedEntityGraphByOrm() 02",
                String.Format("About to exec SQL generated block: {0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);

            oRetValue = getEntityGraph(oPreProcessedPodForwardedEntity.PodForwardedHead.RowId);

            ApiLogService.writeApiLog(LogType.Debug,
                "savePodForwardedEntityGraphByOrm() 03",
                String.Format("Save Done"));

            return oRetValue;
        }


    }

}
