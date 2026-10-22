using System;
using System.Collections.Generic;
using System.Data;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.TDS;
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
using System;
using System.Collections.Generic;
using static LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.DistanceMaster.DistanceMasterDataModel;

namespace LogisticsCoreApi.DataServices.Masters.TDS
{
   
    public class TDSDataAccess
    {
        public static Dictionary<string, string> getTDSEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            TdsMasterEntity oTDSEntity = new TdsMasterEntity();

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oTDSEntity = getEntityGraph(nEntityRowId);

            // oTDSEntity.TDSOrderDetails.Add(getTDSOrderDetailEmptyRecord());
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("TDSMasterDataEntity", JsonConvert.SerializeObject(oTDSEntity));
           // oRetValue.Add("TDSDetailEmptyRecord", JsonConvert.SerializeObject(getTDSDetailEmptyRecord()));
            oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));

            return oRetValue;
        }

        //private static TDSDetail getTDSDetailEmptyRecord()
        //{
        //    TDSDetail oRetValue = new TDSDetail();
        //    oRetValue = (TDSDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(TDSDetail));
        //    oRetValue.DataState.DBAction = DBActionState.Create;
        //    ApiLogService.writeApiLog(LogType.Debug, "getTDSDetailEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
        //    return oRetValue;
        //}

        public static ApiOutputWrap getTDSEntityGraph(string sEntityRowId, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            int nEntityRowId;
            try
            {
                int.TryParse(sEntityRowId, out nEntityRowId);

                TdsMasterEntity oEntity = getEntityGraph(nEntityRowId);
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }

            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** TDS saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("TDS saveEntityGraphMain()", oException);
            }

            return oRetResponse;
        }
        private static TdsMasterEntity getEntityGraph(int nEntityRowId)
        {
            TdsMasterEntity oTDSEntity = new TdsMasterEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            AppDropdownListElement oAppDropdownListElement = new AppDropdownListElement();
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = new Dictionary<string, List<AppDropdownListElement>>();

            try
            {
                if (nEntityRowId < 0)
                {

                    oTDSEntity.tdsDataModel = (TDSDataModel)RafaiWFOrmImplementation.getNewDataObject(typeof(TDSDataModel));
                   // oTDSEntity.TDSDataModel.CreateDate = DateTime.UtcNow;

                    oTDSEntity.tdsDataModel.DataState.DBAction = DBActionState.Create;

                    //oTDSEntity.batteryDetail = new List<TDSDetail>();
                    // oTDSEntity.batteryDetail.Add((BatteryDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(BatteryDetail)));

                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getEntityGraphForTDS", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);
                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(TDSDataModel), typeof(TDSDataModel).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {

                                oTDSEntity.tdsDataModel = (TDSDataModel)aDataObjects[0];
                                oTDSEntity.tdsDataModel.DataState.DBAction = DBActionState.Update;
                                oTDSEntity.tdsDataModel.ModifyDate = DateTime.UtcNow;
                                oSqlReader.NextResult();
                                //aDataObjects = new List<object>();
                                //aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(TDSDetail), typeof(TDSDetail).GetProperties(), oSqlReader);
                                //oTDSEntity.batteryDetail = aDataObjects.Cast<TDSDetail>().ToList();
                                //// Set DBAction for each BusCustDept
                                //oTDSEntity.batteryDetail.ForEach(ad => ad.DataState.DBAction = DBActionState.Update);

                            }
                        }
                    }
                }
            }
            catch (Exception pException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getEntityGraph()", pException);
            }
            return oTDSEntity;
        }
        public static ApiOutputWrap saveTDSEntityGraphMain(string sUserEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();

            TdsMasterEntity? oUserEntryEntity = null;
            TdsMasterEntity? oSavedEntity = null;
            string sStatusMsg = "";

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<TdsMasterEntity>(sUserEntryEntityGraph); 

                lIsNewEntry = (oUserEntryEntity.tdsDataModel.DataState.DBAction == DBActionState.Create) ? true : false;

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  
                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (oUserEntryEntity.tdsDataModel.DataState.DBAction == DBActionState.Create) ?
                     // "New  Entry created successfully." : "Existing  Entry updated successfully.";
                    "New TDS Entry created successfully as '{0}'." : "Existing TDS Entity '{0}' updated successfully.";

                    oPreSaveData = managePreSaveData(oUserEntryEntity!, oLogisticSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);

                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.tdsDataModel.RowId));
                    //oRetData.Add("DocEntityId", oSavedEntity.DocId!);
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.tdsDataModel.Title));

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


            //catch (Exception oException)
            //{
            //    string sErrorMsg = oException.Message;
            //    ApiLogService.writeApiLog(LogType.Debug, "** TDS Master saveEntityGraphMain() Exception Info **", oException.Message);

            //    oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
            //    oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
            //    ApiLogService.writeExceptionApiLog(" TDS save EntityGraphMain()", oException);
            //}

            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;

                // 🔹 Handle Duplicate Title Error
                if (sErrorMsg.Contains("UQ_TDS_MASTER_Title"))
                {
                    sErrorMsg = "Title already exists. Please enter a unique Title.";
                }

                ApiLogService.writeApiLog(LogType.Debug, "** TDS Master saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", sErrorMsg);

                oRetResponse = new ApiOutputWrap()
                {
                    Result = -1,
                    ErrorMsg = sErrorMsg,
                    DataOutPackets = oRetData
                };

                ApiLogService.writeExceptionApiLog("TDS save EntityGraphMain()", oException);
            }
            return oRetResponse;
        }
        //private static ApiOutputWrap managePreSaveValidations(TdsMasterEntity tdsEntryEntity, Boolean lIsNewEntity, LogisticSessionData batteryLogisticSessionData)
        //{
        //    Dictionary<string, string> pParms = new Dictionary<string, string>();
        //    ApiOutputWrap oRetData = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };

        //    if ((lIsNewEntity))
        //    {

        //    }
        //    else
        //    {
        //        ApiLogService.writeApiLog(LogType.Debug, "manage PreSaveValidations() 01 Edit mode", "TDS Master managePreSaveValidations edit mode");
        //    }
        //    return oRetData;
        //}

        private static ApiOutputWrap managePreSaveValidations(TdsMasterEntity otdsEntryEntity, Boolean lIsNewEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oParms = new Dictionary<string, string>();
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };
         
            // Call the duplicate validation method
            if (checkForDuplicateEntry(otdsEntryEntity, oLogisticSessionData))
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

           
            else
            {

                ApiLogService.writeApiLog(LogType.Debug, "managePreSaveValidations() 01 Edit mode", "Distance managePreSaveValidations edit mode");
            }
            /* Add more pre save validations as needed in future ... */

            return oRetResponse;
        }

        private static bool checkForDuplicateEntry(TdsMasterEntity oEntity, LogisticSessionData oLogisticSessionData)
        {
            bool isDuplicate = false;
            

            try
            {
                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_checkDuplicateTDSEntry", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;

                           // Add parameters for duplicate check. These should match the unique constraints of the entity.
                        
                        oSqlCmd.Parameters.AddWithValue("@RowId", oEntity.tdsDataModel.RowId);
                        oSqlCmd.Parameters.AddWithValue("@TdsNature", oEntity.tdsDataModel.TdsNature.Code);
                        oSqlCmd.Parameters.AddWithValue("@CategoryId", oEntity.tdsDataModel.CategoryId.Code);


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


        private static Dictionary<string, string> managePreSaveData(TdsMasterEntity tdsEntryEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> batteryRetValues = new Dictionary<string, string>();
            TdsMasterEntity oTDSEntity = tdsEntryEntity!;

            List<string> batteryAddedRowIds = new List<string>(); List<string> batteryDeletedRowIds = new List<string>();

            if (oTDSEntity.tdsDataModel.DataState.DBAction == DBActionState.Create)
            {

            }
            string pAddedRowIds = string.Join(",", batteryAddedRowIds.ToArray());
            string pDeletedRowIds = string.Join(",", batteryDeletedRowIds.ToArray());
            batteryRetValues.Add("AddedRowIds", pAddedRowIds);
            batteryRetValues.Add("DeletedRowIds", pDeletedRowIds);
            return batteryRetValues;
        }

        private static TdsMasterEntity saveEntityGraphByOrm(TdsMasterEntity oPreProcessedTDSEntity, Dictionary<string, string> oPreSavebatteryOrderData, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewEntry = (oPreProcessedTDSEntity.tdsDataModel.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);
            //string sFinancialYear = "2025-2026";
            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "TDSOrder Save Block");

            object[] aTableObjects = { };
            TdsMasterEntity oRetValue = new TdsMasterEntity();

            //  oPreProcessedTDSEntity.partyMaster.CustBusAcc =  ;

            ApiLogService.writeApiLog(LogType.Debug, "saveTDSMaster EntityGraphByOrm() 01", String.Format("Saved Begin. TDS Entry mode is '{0}'", oPreProcessedTDSEntity.tdsDataModel.DataState.DBAction));

            /* Name the save block for expection error handling, declare and pre not needed in TDSOrder */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "TDSOrder Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            sPostSaveSql = @"
                    exec lgt_sp_postSaveTDSEntity 
                        @nRowId = {0},
                        @lIsNewEntry = {1},
                        @nLoginBranchRowId = {2},
                        @sFinancialYear = '{3}',
                        @sAddedRowIds = '{4}',
                        @sDeletedRowIds = '{5}',
                        @sJsonEntity = '{6}'";

            if (lIsNewEntry)
            {
               // oPreProcessedTDSEntity.tdsDataModel. = Path.GetRandomFileName().Replace(".", "");
                oPreProcessedTDSEntity.tdsDataModel.CreateDate = DateTime.UtcNow;
            }
            else
            {
                oPreProcessedTDSEntity.tdsDataModel.ModifyDate = DateTime.UtcNow;

            }
            aTableObjects = new List<TDSDataModel>() { oPreProcessedTDSEntity.tdsDataModel! }.ToArray();
            oSaveSqls.Add("TDSDataModel",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(TDSDataModel)),
                        aTableObjects,
                        typeof(TDSDataModel).GetProperties(), -1)
                    );     

            sSaveSql = sSaveSql + oSaveSqls["TDSDataModel"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["TDSDataModel"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["TDSDataModel"].UpdateSql;

   
            sPostSaveSql = String.Format(sPostSaveSql,
                    oPreProcessedTDSEntity.tdsDataModel.RowId, (@lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    oPreSavebatteryOrderData["AddedRowIds"], oPreSavebatteryOrderData["DeletedRowIds"],
                    JsonConvert.SerializeObject(oPreProcessedTDSEntity)
                // oPreSavePartyData["HeadRowId"]
                );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "saveTDSEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: {0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);
            oRetValue = getEntityGraph(oPreProcessedTDSEntity.tdsDataModel.RowId);


            ApiLogService.writeApiLog(LogType.Debug, "saveTDSEntityGraphByOrm() 03", String.Format("Save Done"));
            //ApiLogService.writeApiLog(LogType.Debug, "savepocEntityGraphByOrm() 03", String.Format("Save Done. Row Id, BillReceipt Id are {0} {1}", oRetValue.tdsDataModel.RowId, oRetValue.tdsDataModel));

            return oRetValue;
        }

        
    }

}
