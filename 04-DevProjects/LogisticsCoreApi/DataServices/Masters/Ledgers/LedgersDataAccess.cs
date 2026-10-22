
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.Ledgers;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.TDSNature;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.VendorMaster;
using LogisticsCoreApi.DataServices.Domain;
using Microsoft.Data.SqlClient;
using Newtonsoft.Json;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.CoreDesign;
using RafaiWFCore.DataModel.Utility;
using RafaiWFCore.Utility;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Design;
using RafaiWFOrm.RafaiWFOrm.Implementation;
using System.Data;


namespace LogisticsCoreApi.DataServices.Masters.Ledgers
{
    public class LedgersDataAccess
    {
        public static Dictionary<string, string> getLedgersEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            LedgersEntity oLedgersEntity = new LedgersEntity();

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oLedgersEntity = getEntityGraph(nEntityRowId);
            //if (nEntityRowId == -1)
            //{
            //    oLedgersEntity.ledgers2CostCategory.Add(getledgers2CostCategoryEmptyRecord());
            //    oLedgersEntity.ledgersDepartment.Add(getDepartmentEmptyRecord());
            //}

            //oLedgersEntity.ledgersDepartment.Add(getDepartmentEmptyRecord());
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("LedgersDataEntity", JsonConvert.SerializeObject(oLedgersEntity));            
           // oRetValue.Add("ledgers2CostCategoryEmptyRecord", JsonConvert.SerializeObject(getledgers2CostCategoryEmptyRecord()));
            oRetValue.Add("departmentEmptyRecord", JsonConvert.SerializeObject(getDepartmentEmptyRecord()));
            oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));

            return oRetValue;
        }

        private static Ledgers2CostCategory getledgers2CostCategoryEmptyRecord()
        {
            Ledgers2CostCategory oRetValue = new Ledgers2CostCategory();
            oRetValue = (Ledgers2CostCategory)RafaiWFOrmImplementation.getNewDataObject(typeof(Ledgers2CostCategory));
            oRetValue.DataState.DBAction = DBActionState.Create;
            ApiLogService.writeApiLog(LogType.Debug, "getLEDGERS2COSTCATEGORYDetailEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }
        private static LedgersDepartment getDepartmentEmptyRecord()
        {
            LedgersDepartment oRetValue = new LedgersDepartment();
            oRetValue = (LedgersDepartment)RafaiWFOrmImplementation.getNewDataObject(typeof(LedgersDepartment));
            oRetValue.DataState.DBAction = DBActionState.Create;
            ApiLogService.writeApiLog(LogType.Debug, "getDepartmentEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        public static ApiOutputWrap getLedgersEntityGraph(string sEntityRowId, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            int nEntityRowId;
            try
            {
                int.TryParse(sEntityRowId, out nEntityRowId);

                LedgersEntity oEntity = getEntityGraph(nEntityRowId);
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }

            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** Ledgers saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("Ledgers saveEntityGraphMain()", oException);
            }

            return oRetResponse;
        }
        private static LedgersEntity getEntityGraph(int nEntityRowId)
        {
            LedgersEntity oLedgersEntity = new LedgersEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            AppDropdownListElement oAppDropdownListElement = new AppDropdownListElement();
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = new Dictionary<string, List<AppDropdownListElement>>();

            try
            {
                if (nEntityRowId < 0)
                {

                    oLedgersEntity.ledgersDataModel = (LedgersDataModel)RafaiWFOrmImplementation.getNewDataObject(typeof(LedgersDataModel));
                    oLedgersEntity.ledgersDataModel.CreateDate = DateTime.UtcNow;

                    oLedgersEntity.ledgersDataModel.DataState.DBAction = DBActionState.Create;

                    oLedgersEntity.ledgers2CostCategory = (Ledgers2CostCategory)RafaiWFOrmImplementation.getNewDataObject(typeof(Ledgers2CostCategory));
                    oLedgersEntity.ledgers2CostCategory.DataState.DBAction = DBActionState.Create;
                    // oLedgersEntity.ledgers2CostCategory.Add((LEDGERS2COSTCATEGORY)RafaiWFOrmImplementation.getNewDataObject(typeof(LEDGERS2COSTCATEGORY)));

                    oLedgersEntity.ledgersDepartment = new List<LedgersDepartment>();
                    // oLedgersEntity.LedgersDepartment.Add((LedgersDepartment)RafaiWFOrmImplementation.getNewDataObject(typeof(LedgersDepartment)));

                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getEntityGraphForLedgers", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);
                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LedgersDataModel), typeof(LedgersDataModel).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {

                                oLedgersEntity.ledgersDataModel = (LedgersDataModel)aDataObjects[0];
                                oLedgersEntity.ledgersDataModel.DataState.DBAction = DBActionState.Update;
                                // oLedgersEntity.LedgersDataModel.ModifyDate = DateTime.UtcNow;                               

                                oSqlReader.NextResult();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(Ledgers2CostCategory), typeof(Ledgers2CostCategory).GetProperties(), oSqlReader);
                                oLedgersEntity.ledgers2CostCategory = aDataObjects.Count > 0 ? (Ledgers2CostCategory)aDataObjects[0] : (Ledgers2CostCategory)RafaiWFOrmImplementation.getNewDataObject(typeof(Ledgers2CostCategory));
                                oLedgersEntity.ledgers2CostCategory.DataState.DBAction = aDataObjects.Count > 0 ? DBActionState.Update : DBActionState.Create;

                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LedgersDepartment), typeof(LedgersDepartment).GetProperties(), oSqlReader);
                                oLedgersEntity.ledgersDepartment = aDataObjects.Cast<LedgersDepartment>().ToList();
                                // Set DBAction for each BusCustDept
                                oLedgersEntity.ledgersDepartment.ForEach(ad => ad.DataState.DBAction = DBActionState.Update);

                            }

                        }
                    }
                }
            }
            catch (Exception pException)
            {
                ApiLogService.writeExceptionApiLog("Exception in Ledgers getEntityGraph()", pException);
            }
            return oLedgersEntity;
        }
        public static ApiOutputWrap saveLedgersEntityGraphMain(string sUserEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();

            LedgersEntity? oUserEntryEntity = null;
            LedgersEntity? oSavedEntity = null;
            string sStatusMsg = "";

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<LedgersEntity>(sUserEntryEntityGraph);

                lIsNewEntry = (oUserEntryEntity.ledgersDataModel.DataState.DBAction == DBActionState.Create) ? true : false;

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  
                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (oUserEntryEntity.ledgersDataModel.DataState.DBAction == DBActionState.Create) ?
                     "New Ledgers Entry created successfully with RowId  as '{0}'." : "Existing Entity  updated successfully.";

                    oPreSaveData = managePreSaveData(oUserEntryEntity!, oLogisticSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);

                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.ledgersDataModel.RowId));
                    //oRetData.Add("DocEntityId", oSavedEntity.DocId!);
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.ledgersDataModel.RowId));

                    if (lIsNewEntry)
                    {
                        oRetData.Add("DataEntity", JsonConvert.SerializeObject(getEntityGraph(-1)));
                        oRetData.Add("DataEntityWithNewEntryData", JsonConvert.SerializeObject(oSavedEntity));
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
                ApiLogService.writeApiLog(LogType.Debug, "** Ledgers  saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog(" Ledgers saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }
        // private static ApiOutputWrap managePreSaveValidations(LedgersEntity ledgersEntryEntity, Boolean lIsNewEntity, LogisticSessionData batteryLogisticSessionData)
        // {
        // Dictionary<string, string> pParms = new Dictionary<string, string>();
        // ApiOutputWrap oRetData = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };

        //if ((lIsNewEntity))
        //{

        //}
        //else
        //{
        //    ApiLogService.writeApiLog(LogType.Debug, "managePreSaveValidations() 01 Edit mode", "Ledgers managePreSaveValidations edit mode");
        //}
        // return oRetData;
        // }

        private static ApiOutputWrap managePreSaveValidations(LedgersEntity oLedgersEntity, Boolean lIsNewEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oParms = new Dictionary<string, string>();
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };

            //  if ((lIsNewEntity))
            //{
            // Call the duplicate validation method
            if (checkForDuplicateEntry(oLedgersEntity, oLogisticSessionData))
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

        private static bool checkForDuplicateEntry(LedgersEntity oLedgersEntity, LogisticSessionData oLogisticSessionData)
        {
            bool isDuplicate = false;

            try
            {
                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_checkDuplicateLedgersEntry", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;

                        // Add parameters for duplicate check. These should match the unique constraints of the entity.

                        oSqlCmd.Parameters.AddWithValue("@Ledger", oLedgersEntity.ledgersDataModel.Ledger);
                        oSqlCmd.Parameters.AddWithValue("@RowId", oLedgersEntity.ledgersDataModel.RowId);
                       // oSqlCmd.Parameters.AddWithValue("@CostCategory", oLedgersEntity.ledgers2CostCategory[0].CostCategory.Code);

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

        private static Dictionary<string, string> managePreSaveData(LedgersEntity ledgersEntryEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> ledgersRetValues = new Dictionary<string, string>();
            LedgersEntity oLedgersEntity = ledgersEntryEntity!;

            List<string> ledgersAddedRowIds = new List<string>(); List<string> ledgersDeletedRowIds = new List<string>();

            if (oLedgersEntity.ledgersDataModel.DataState.DBAction == DBActionState.Create)
            {

            }
            string pAddedRowIds = string.Join(",", ledgersAddedRowIds.ToArray());
            string pDeletedRowIds = string.Join(",", ledgersDeletedRowIds.ToArray());
            ledgersRetValues.Add("AddedRowIds", pAddedRowIds);
            ledgersRetValues.Add("DeletedRowIds", pDeletedRowIds);
            return ledgersRetValues;
        }

        private static LedgersEntity saveEntityGraphByOrm(LedgersEntity oPreProcessedLedgersEntity, Dictionary<string, string> oPreSaveLedgersOrderData, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewEntry = (oPreProcessedLedgersEntity.ledgersDataModel.DataState.DBAction == DBActionState.Create) ? true : false;
             string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);
           // string sFinancialYear = "2025-2026";
            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "Ledgers Save Block");

            object[] aTableObjects = { };
            LedgersEntity oRetValue = new LedgersEntity();

            //  oPreProcessedLedgersEntity.partyMaster.CustBusAcc =  ;

            ApiLogService.writeApiLog(LogType.Debug, "save Ledgers EntityGraphByOrm() 01", String.Format("Saved Begin. Ledgers Entry mode is '{0}'", oPreProcessedLedgersEntity.ledgersDataModel.DataState.DBAction));

            /* Name the save block for expection error handling, declare and pre not needed in TDSOrder */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "Ledgers Order Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            sPostSaveSql = @"
                    exec lgt_sp_postSaveForLedgersEntity 
                        @nRowId = {0},
                        @lIsNewEntry = {1},
                        @nLoginBranchRowId = {2},
                        @sFinancialYear = '{3}',
                        @sAddedRowIds = '{4}',
                        @sDeletedRowIds = '{5}',
                        @sJsonEntity = '{6}'";

            if (lIsNewEntry)
            {
                
                oPreProcessedLedgersEntity.ledgersDataModel.CreateDate = DateTime.UtcNow;
            }
            else
            {
                oPreProcessedLedgersEntity.ledgersDataModel.ModifyDate = DateTime.UtcNow;

            }
         
            aTableObjects = new List<LedgersDataModel>() { oPreProcessedLedgersEntity.ledgersDataModel! }.ToArray();
            oSaveSqls.Add("LedgersDataModel",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(LedgersDataModel)),
                        aTableObjects,
                        typeof(LedgersDataModel).GetProperties(), -1)
                    );
      

            aTableObjects = oPreProcessedLedgersEntity.ledgersDepartment.ToArray();
            oSaveSqls.Add("LedgersDepartment",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(LedgersDepartment)),
                        aTableObjects,
                        typeof(LedgersDepartment).GetProperties(), oPreProcessedLedgersEntity.ledgersDataModel.RowId)
                    );
            sSaveSql = sSaveSql + oSaveSqls["LedgersDataModel"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["LedgersDataModel"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["LedgersDataModel"].UpdateSql;


            sSaveSql = sSaveSql + oSaveSqls["LedgersDepartment"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["LedgersDepartment"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["LedgersDepartment"].UpdateSql;

            sPostSaveSql = String.Format(sPostSaveSql,
                    oPreProcessedLedgersEntity.ledgersDataModel.RowId, (@lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    oPreSaveLedgersOrderData["AddedRowIds"], oPreSaveLedgersOrderData["DeletedRowIds"],
                    JsonConvert.SerializeObject(oPreProcessedLedgersEntity)
                // oPreSavePartyData["HeadRowId"]
                );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "save Ledgers EntityGraphByOrm() 02", String.Format("About to exec SQL generated block: {0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);
            oRetValue = getEntityGraph(oPreProcessedLedgersEntity.ledgersDataModel.RowId);


            ApiLogService.writeApiLog(LogType.Debug, "save Ledgers EntityGraphByOrm() 03", String.Format("Save Done"));
            //ApiLogService.writeApiLog(LogType.Debug, "savepocEntityGraphByOrm() 03", String.Format("Save Done. Row Id, BillReceipt Id are {0} {1}", oRetValue.LedgersDataModel.RowId, oRetValue.ledgersDataModel));

            return oRetValue;
        }

    }
}
