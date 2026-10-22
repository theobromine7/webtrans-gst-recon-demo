using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.BillForwarding;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.PodFwd;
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


namespace LogisticsCoreApi.DataServices.Transactions.BillForwarding
{
    public class BillFwdDataAccess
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
            BillForwardedEntity oBillEntity = new BillForwardedEntity();

            // App variables
            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));

            // Dropdowns
            oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            // Entity graph
            oBillEntity = getEntityGraph(nEntityRowId);

            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oBillEntity));

            // Empty record for UI
            oRetValue.Add("BillForwardedDetailEmptyRecord", JsonConvert.SerializeObject(GetBillForwardedDetailEmptyRecord()));

            return oRetValue;
        }

        private static BillForwardedDetail GetBillForwardedDetailEmptyRecord()
        {
            var oRetValue = (BillForwardedDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(BillForwardedDetail));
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

                BillForwardedEntity oEntity = getEntityGraph(nEntityRowId);
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "* BillFwd getEntityGraph() Exception *", oException.Message);

                oRetData.Add("StatusMsg", sErrorMsg);
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("BillForwarded getEntityGraph()", oException);
            }

            return oRetResponse;
        }


        private static BillForwardedEntity getEntityGraph(int nEntityRowId)
        {
            BillForwardedEntity oBillEntity = new BillForwardedEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;

            try
            {
                if (nEntityRowId < 0)
                {
                    // New POD Forwarding entry
                    oBillEntity.BillForwardedHead = (BillForwardedHead)RafaiWFOrmImplementation.getNewDataObject(typeof(BillForwardedHead));
                    oBillEntity.BillForwardedHead.StartDate = DateTime.UtcNow;
                    oBillEntity.BillForwardedHead.DataState.DBAction = DBActionState.Create;

                    oBillEntity.BillForwardedDetails = new List<BillForwardedDetail>();
                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getBillFwdEntityGraph", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();

                            // BillForwardedHead
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(
                                typeof(BillForwardedHead),
                                typeof(BillForwardedHead).GetProperties(),
                                oSqlReader
                            );

                            if (aDataObjects.Count > 0)
                            {
                                oBillEntity.BillForwardedHead = (BillForwardedHead)aDataObjects[0];
                                oBillEntity.BillForwardedHead.DataState.DBAction = DBActionState.Update;
                            }

                            // PodForwardedDetails
                            oSqlReader.NextResult();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(
                                typeof(BillForwardedDetail),
                                typeof(BillForwardedDetail).GetProperties(),
                                oSqlReader
                            );

                            oBillEntity.BillForwardedDetails = aDataObjects.Cast<BillForwardedDetail>().ToList();
                            oBillEntity.BillForwardedDetails.ForEach(r => r.DataState.DBAction = DBActionState.Update);
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ApiLogService.writeExceptionApiLog("PodForwardingDataAccess.GetPodFwdEntityGraph()", ex);
            }

            return oBillEntity;
        }


        private static ApiOutputWrap ManagePreSaveValidations(BillForwardedEntity oUserEntryEntity, Boolean lIsNewEntity, LogisticSessionData oLogisticSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() };
            return oRetResponse;
        }


        public static ApiOutputWrap saveEntityGraphMain(string sBillEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();

            BillForwardedEntity? oUserEntryEntity = null;
            BillForwardedEntity? oSavedEntity = null;
            string sStatusMsg = "";

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                // Retrieve legacy session
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                // Deserialize entity graph from client
                //oUserEntryEntity = JsonConvert.DeserializeObject<BillForwardedEntity>(sBillEntityGraph);

                // Deserialize entity graph from client
                oUserEntryEntity = JsonConvert.DeserializeObject<BillForwardedEntity>(sBillEntityGraph);


                lIsNewEntry = (oUserEntryEntity.BillForwardedHead.DataState.DBAction == DBActionState.Create);
                if (lIsNewEntry)
                    oUserEntryEntity.BillForwardedHead.CreatedBranch = oLogisticSessionData.LoginBranch;
                else
                    oUserEntryEntity.BillForwardedHead.UpdatedBranch = oLogisticSessionData.LoginBranch;

                // Pre-save validations
                oRetResponse = ManagePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = lIsNewEntry ?
                        "New Bill Forwarding Entry created successfully with ID as '{0}'." :
                        "Existing Bill Forwarding Entry updated successfully with ID as '{0}'.";

                    // Manage pre-save data
                    oPreSaveData = ManagePreSaveData(oUserEntryEntity, oCoreSessionData);

                    // Save via ORM
                    // oSavedEntity = SaveEntityGraphByOrm(oUserEntryEntity, oPreSaveData, oCoreSessionData);
                    oSavedEntity = SaveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);

                    // Prepare API response
                    //oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.BillForwardedHead.PodFwdNumber));

                    //oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.BillForwardedHead.PodFwdNumber));

                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.BillForwardedHead.RowId));
                    oRetData.Add("DocEntityId", oSavedEntity.BillForwardedHead.BillFwdNumber!);
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.BillForwardedHead.BillFwdNumber));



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
                ApiLogService.writeApiLog(LogType.Debug, "* bill Forwarding Save Exception Info *", ex.Message);

                oRetData.Add("StatusMsg", sErrorMsg);
                oRetResponse = new ApiOutputWrap()
                {
                    Result = -1,
                    ErrorMsg = sErrorMsg,
                    DataOutPackets = oRetData
                };
                ApiLogService.writeExceptionApiLog("BillFwdService.SavePodFwdEntityGraph()", ex);
            }

            return oRetResponse;
        }
   
        private static BillForwardedEntity SaveEntityGraphByOrm(BillForwardedEntity entity, Dictionary<string, string> oPreSavePodForwardedData, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewEntry = (entity.BillForwardedHead.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);

            lIsNewEntry = (entity.BillForwardedHead.DataState.DBAction == DBActionState.Create);
            if (lIsNewEntry)
                entity.BillForwardedHead.CreatedBranch = oLogisticSessionData.LoginBranch;
            else
                entity.BillForwardedHead.UpdatedBranch = oLogisticSessionData.LoginBranch;

            //string sFinancialYear = "2025-2026";
            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "PodForwarded Save Block");

            object[] aTableObjects = { };
            BillForwardedEntity oRetValue = new BillForwardedEntity();

            ApiLogService.writeApiLog(LogType.Debug,
                "saveBillForwardedEntityGraphByOrm() 01",
                String.Format("Saved Begin. POD forwarded Entry mode is '{0}'",
                entity.DataState.DBAction));

            /* Name the save block */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "PodForwarded Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* ---------------- POST SAVE TEMPLATE ---------------- */
            sPostSaveSql = @"
        exec lgt_sp_postSave_BillForwarding
            @nRowId = {0},
            @lIsNewEntry = {1},
            @nLoginBranchRowId = {2},
            @sFinancialYear = '{3}',
            @sAddedRowIds = '{4}',
            @sDeletedRowIds = '{5}',
            @sJsonEntity = '{6}'";


            aTableObjects = new List<BillForwardedHead>() { entity.BillForwardedHead! }.ToArray();
            oSaveSqls.Add("BillForwardedHead",
                RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(BillForwardedHead)),
                    aTableObjects,
                    typeof(BillForwardedHead).GetProperties(),
                    -1));

            aTableObjects = entity.BillForwardedDetails.ToArray();
            oSaveSqls.Add("BillForwardedDetail",
                RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(BillForwardedDetail)),
                    aTableObjects,
                    typeof(BillForwardedDetail).GetProperties(),
                    entity.BillForwardedHead.RowId));

            /* ---------------- MERGE SQL ---------------- */
            sSaveSql += oSaveSqls["BillForwardedHead"].DeleteSql;
            sSaveSql += oSaveSqls["BillForwardedHead"].InsertSql;
            sSaveSql += oSaveSqls["BillForwardedHead"].UpdateSql;

            sSaveSql += oSaveSqls["BillForwardedDetail"].DeleteSql;
            sSaveSql += oSaveSqls["BillForwardedDetail"].InsertSql;
            sSaveSql += oSaveSqls["BillForwardedDetail"].UpdateSql;

            /* ---------------- FORMAT POST SAVE ---------------- */
            sPostSaveSql = String.Format(
                sPostSaveSql,
                entity.BillForwardedHead.RowId,
                (lIsNewEntry ? "1" : "0"),
                oLogisticSessionData.LoginBranch.Code,
                sFinancialYear,
                oPreSavePodForwardedData["AddedRowIds"],
                oPreSavePodForwardedData["DeletedRowIds"],
                JsonConvert.SerializeObject(entity)
            );

            /* ---------------- ADD SECOND SP (FROM first METHOD) ---------------- */
            //if (oPreProcessedBillForwardedEntity.BillForwardedHead.Received == 1)
            //{
            //    sPostSaveSql += $@" EXEC lgt_sp_postReceive_PodForwarding
            //      @BillForwardedHeadRowId = {oPreProcessedBillForwardedEntity.BillForwardedHead.RowId}; ";
            //}

            /* ---------------- ADD SECOND SP (FROM first METHOD) ---------------- */
            if (entity.BillForwardedHead?.Received == true)
            {
                sPostSaveSql += String.Format(
    @" EXEC lgt_sp_postReceive_BillForwarding
        @nRowId = {0},
        @lIsNewEntry = {1},
        @nLoginBranchRowId = {2},
        @sFinancialYear = '{3}',
        @sAddedRowIds = '{4}',
        @sDeletedRowIds = '{5}',
        @sJsonEntity = '{6}'",
    entity.BillForwardedHead.RowId,
    (lIsNewEntry ? "1" : "0"),
    oLogisticSessionData.LoginBranch.Code,
    sFinancialYear,
    oPreSavePodForwardedData["AddedRowIds"],
    oPreSavePodForwardedData["DeletedRowIds"],
    JsonConvert.SerializeObject(entity)
);


            }

            /* ---------------- FINAL SAVE BLOCK ---------------- */
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            ApiLogService.writeApiLog(LogType.Debug,
                "saveBillForwardedEntityGraphByOrm() 02",
                String.Format("About to exec SQL generated block: {0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);

            oRetValue = getEntityGraph(entity.BillForwardedHead.RowId);

            ApiLogService.writeApiLog(LogType.Debug,
                "saveBillForwardedEntityGraphByOrm() 03",
                String.Format("Save Done"));

            return oRetValue;
        }
        private static Dictionary<string, string> ManagePreSaveData(BillForwardedEntity oUserEntryEntity, CoreSessionData oCoreSessionData)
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
    }
}
