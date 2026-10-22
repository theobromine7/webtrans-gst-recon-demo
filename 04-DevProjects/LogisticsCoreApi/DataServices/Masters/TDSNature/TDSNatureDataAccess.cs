using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Data;
using LogisticsCoreApi.DataServices.Domain;
using Newtonsoft.Json;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.CoreDesign;
using RafaiWFCore.DataModel.Utility;
using RafaiWFCore.Utility;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Design;
using RafaiWFOrm.RafaiWFOrm.Implementation;
using Microsoft.Data.SqlClient;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.TDSNature;


namespace LogisticsCoreApi.DataServices.Masters.TDSNature
{


    public class TDSNatureDataAccess
    {
        public static Dictionary<string, string> getTDSNatureEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            TdsNatureEntity oTDSNatureEntity = new TdsNatureEntity();

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oTDSNatureEntity = getEntityGraph(nEntityRowId);

            // oTDSNatureEntity.TDSOrderDetails.Add(getTDSOrderDetailEmptyRecord());
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("TDSNatureDataEntity", JsonConvert.SerializeObject(oTDSNatureEntity));
            // oRetValue.Add("TDSDetailEmptyRecord", JsonConvert.SerializeObject(getTDSDetailEmptyRecord()));
            oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));

            return oRetValue;
        }

 
        public static ApiOutputWrap getTDSNatureEntityGraph(string sEntityRowId, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            int nEntityRowId;
            try
            {
                int.TryParse(sEntityRowId, out nEntityRowId);

                TdsNatureEntity oEntity = getEntityGraph(nEntityRowId);
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }

            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** TDS Nature saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("TDS Nature saveEntityGraphMain()", oException);
            }

            return oRetResponse;
        }
        private static TdsNatureEntity getEntityGraph(int nEntityRowId)
        {
            TdsNatureEntity oTDSNatureEntity = new TdsNatureEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            AppDropdownListElement oAppDropdownListElement = new AppDropdownListElement();
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = new Dictionary<string, List<AppDropdownListElement>>();

            try
            {
                if (nEntityRowId < 0)
                {

                    oTDSNatureEntity.tdsNatureDataModel = (TDSNatureDataModel)RafaiWFOrmImplementation.getNewDataObject(typeof(TDSNatureDataModel));
                     oTDSNatureEntity.tdsNatureDataModel.CreateDate = DateTime.UtcNow;

                    oTDSNatureEntity.tdsNatureDataModel.DataState.DBAction = DBActionState.Create;

                    //oTDSNatureEntity.batteryDetail = new List<TDSDetail>();
                    // oTDSNatureEntity.batteryDetail.Add((BatteryDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(BatteryDetail)));

                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getEntityGraphForTDSNature", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);
                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(TDSNatureDataModel), typeof(TDSNatureDataModel).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {

                                oTDSNatureEntity.tdsNatureDataModel = (TDSNatureDataModel)aDataObjects[0];
                                oTDSNatureEntity.tdsNatureDataModel.DataState.DBAction = DBActionState.Update;
                               // oTDSNatureEntity.tdsNatureDataModel.ModifyDate = DateTime.UtcNow;
                                oSqlReader.NextResult();
                          
                            }
                        }
                    }
                }
            }
            catch (Exception pException)
            {
                ApiLogService.writeExceptionApiLog("Exception in TDS Nature getEntityGraph()", pException);
            }
            return oTDSNatureEntity;
        }
        public static ApiOutputWrap saveTDSNatureEntityGraphMain(string sUserEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();

            TdsNatureEntity? oUserEntryEntity = null;
            TdsNatureEntity? oSavedEntity = null;
            string sStatusMsg = "";

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<TdsNatureEntity>(sUserEntryEntityGraph);

                lIsNewEntry = (oUserEntryEntity.tdsNatureDataModel.DataState.DBAction == DBActionState.Create) ? true : false;

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  
                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (oUserEntryEntity.tdsNatureDataModel.DataState.DBAction == DBActionState.Create) ?                    
                     "New TDS Nature Entry created successfully  as '{0}'." : "Existing Entity '{0}' updated successfully.";

                    oPreSaveData = managePreSaveData(oUserEntryEntity!, oLogisticSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);

                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.tdsNatureDataModel.RowId));
                    //oRetData.Add("DocEntityId", oSavedEntity.DocId!);
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.tdsNatureDataModel.TDSNature));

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
                ApiLogService.writeApiLog(LogType.Debug, "** TDS Nature Inventory saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog(" TDS Nature saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }
 
        private static ApiOutputWrap managePreSaveValidations(TdsNatureEntity oTDSNatureEntryEntity, Boolean lIsNewEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oParms = new Dictionary<string, string>();
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };
       
          //  if ((lIsNewEntity))
            //{
                // Call the duplicate validation method
                if (checkForDuplicateEntry(oTDSNatureEntryEntity, oLogisticSessionData))
                {
                    string errorMessage = "Duplicate entry detected. Please check the data and try again.";
                    oRetResponse = new ApiOutputWrap
                    {
                        Result = -1,
                        ErrorMsg = errorMessage,
                        DataOutPackets = new Dictionary<string, string> { { "StatusMsg", errorMessage } }
                    };
                    return oRetResponse;
                }

           // }
            else
            {

                ApiLogService.writeApiLog(LogType.Debug, "managePreSaveValidations() 01 Edit mode", "Distance managePreSaveValidations edit mode");
            }
            /* Add more pre save validations as needed in future ... */

            return oRetResponse;
        }

        private static bool checkForDuplicateEntry(TdsNatureEntity oTDSNatureEntryEntity, LogisticSessionData oLogisticSessionData)
        {
            bool isDuplicate = false;            

            try
            {
                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_checkDuplicateTDSNatureEntry", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;

                        // Add parameters for duplicate check. These should match the unique constraints of the entity.

                        oSqlCmd.Parameters.AddWithValue("@TDSNature", oTDSNatureEntryEntity.tdsNatureDataModel.TDSNature);
                        oSqlCmd.Parameters.AddWithValue("@RowId", oTDSNatureEntryEntity.tdsNatureDataModel.RowId);
                        oSqlCmd.Parameters.AddWithValue("@LedgerCode", oTDSNatureEntryEntity.tdsNatureDataModel.Ledger.Code);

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

        private static Dictionary<string, string> managePreSaveData(TdsNatureEntity tdsNatureEntryEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> batteryRetValues = new Dictionary<string, string>();
            TdsNatureEntity oTDSNatureEntity = tdsNatureEntryEntity!;

            List<string> tdsNatureAddedRowIds = new List<string>(); List<string> tdsNatureDeletedRowIds = new List<string>();

            if (oTDSNatureEntity.tdsNatureDataModel.DataState.DBAction == DBActionState.Create)
            {

            }
            string pAddedRowIds = string.Join(",", tdsNatureAddedRowIds.ToArray());
            string pDeletedRowIds = string.Join(",", tdsNatureDeletedRowIds.ToArray());
            batteryRetValues.Add("AddedRowIds", pAddedRowIds);
            batteryRetValues.Add("DeletedRowIds", pDeletedRowIds);
            return batteryRetValues;
        }

        private static TdsNatureEntity saveEntityGraphByOrm(TdsNatureEntity oPreProcessedTDSNatureEntity, Dictionary<string, string> oPreSaveTDSNatureOrderData, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewEntry = (oPreProcessedTDSNatureEntity.tdsNatureDataModel.DataState.DBAction == DBActionState.Create) ? true : false;
             string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);
           // string sFinancialYear = "2025-2026";
            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "TDS Nature Save Block");

            object[] aTableObjects = { };
            TdsNatureEntity oRetValue = new TdsNatureEntity();

            //  oPreProcessedTDSNatureEntity.partyMaster.CustBusAcc =  ;

            ApiLogService.writeApiLog(LogType.Debug, "save TDSNature EntityGraphByOrm() 01", String.Format("Saved Begin. TDS Nature Entry mode is '{0}'", oPreProcessedTDSNatureEntity.tdsNatureDataModel.DataState.DBAction));

            /* Name the save block for expection error handling, declare and pre not needed in TDSOrder */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "TDSNature Order Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            sPostSaveSql = @"
                    exec lgt_sp_postSaveTDSNatureEntity 
                        @nRowId = {0},
                        @lIsNewEntry = {1},
                        @nLoginBranchRowId = {2},
                        @sFinancialYear = '{3}',
                        @sAddedRowIds = '{4}',
                        @sDeletedRowIds = '{5}',
                        @sJsonEntity = '{6}'";

            if (lIsNewEntry)
            {
                // oPreProcessedTDSNatureEntity.tdsNatureDataModel.BatteryId = Path.GetRandomFileName().Replace(".", "");
                oPreProcessedTDSNatureEntity.tdsNatureDataModel.CreateDate = DateTime.UtcNow;
            }
            else
            {
                oPreProcessedTDSNatureEntity.tdsNatureDataModel.ModifyDate = DateTime.UtcNow;

            }
      
            aTableObjects = new List<TDSNatureDataModel>() { oPreProcessedTDSNatureEntity.tdsNatureDataModel! }.ToArray();
            oSaveSqls.Add("TDSNatureDataModel",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(TDSNatureDataModel)),
                        aTableObjects,
                        typeof(TDSNatureDataModel).GetProperties(), -1)
                    );
    
            sSaveSql = sSaveSql + oSaveSqls["TDSNatureDataModel"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["TDSNatureDataModel"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["TDSNatureDataModel"].UpdateSql;

       

            sPostSaveSql = String.Format(sPostSaveSql,
                    oPreProcessedTDSNatureEntity.tdsNatureDataModel.RowId, (@lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    oPreSaveTDSNatureOrderData["AddedRowIds"], oPreSaveTDSNatureOrderData["DeletedRowIds"],
                    JsonConvert.SerializeObject(oPreProcessedTDSNatureEntity)
                // oPreSavePartyData["HeadRowId"]
                );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "save TDS Nature EntityGraphByOrm() 02", String.Format("About to exec SQL generated block: {0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);
            oRetValue = getEntityGraph(oPreProcessedTDSNatureEntity.tdsNatureDataModel.RowId);


            ApiLogService.writeApiLog(LogType.Debug, "save TDS Nature EntityGraphByOrm() 03", String.Format("Save Done"));
            //ApiLogService.writeApiLog(LogType.Debug, "savepocEntityGraphByOrm() 03", String.Format("Save Done. Row Id, BillReceipt Id are {0} {1}", oRetValue.TDSNatureDataModel.RowId, oRetValue.tdsNatureDataModel));

            return oRetValue;
        }


    }


}
