using System;
using System.Collections.Generic;
using System.Data;
using Microsoft.Data.SqlClient;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Lr;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.TripCategory;
using LogisticsCoreApi.DataServices.Domain;
using Newtonsoft.Json;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.CoreDesign;
using RafaiWFCore.DataModel.Utility;
using RafaiWFCore.Utility;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Design;
using RafaiWFOrm.RafaiWFOrm.Implementation;

namespace LogisticsCoreApi.DataServices.Masters.TripCategory
{
    public class TripCategoryDataAccess
    {

        public static Dictionary<string, string> getTripCategoryEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            TripCategoryEntity oTripCategoryEntity = new TripCategoryEntity();

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oTripCategoryEntity = getEntityGraph(nEntityRowId);

            // oTripCategoryEntity.TripCategory OrderDetails.Add(getTDSOrderDetailEmptyRecord());
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("TripCategoryDataEntity", JsonConvert.SerializeObject(oTripCategoryEntity));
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

        public static ApiOutputWrap getTripCategoryEntityGraph(string sEntityRowId, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            int nEntityRowId;
            try
            {
                int.TryParse(sEntityRowId, out nEntityRowId);

                TripCategoryEntity oEntity = getEntityGraph(nEntityRowId);
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }

            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** TripCategory  saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("TripCategory  saveEntityGraphMain()", oException);
            }

            return oRetResponse;
        }
        private static TripCategoryEntity getEntityGraph(int nEntityRowId)
        {
            TripCategoryEntity oTripCategoryEntity = new TripCategoryEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            AppDropdownListElement oAppDropdownListElement = new AppDropdownListElement();
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = new Dictionary<string, List<AppDropdownListElement>>();

            try
            {
                if (nEntityRowId < 0)
                {

                    oTripCategoryEntity.tripCategoryDataModel = (TripCategoryDataModel)RafaiWFOrmImplementation.getNewDataObject(typeof(TripCategoryDataModel));
                    // oTripCategoryEntity.TripCategoryDataModel.CreateDate = DateTime.UtcNow;

                    oTripCategoryEntity.tripCategoryDataModel.DataState.DBAction = DBActionState.Create;

                    //oTripCategoryEntity.batteryDetail = new List<TripCategory Detail>();
                    // oTripCategoryEntity.batteryDetail.Add((BatteryDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(BatteryDetail)));

                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getEntityGraphForTripCategory ", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);
                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(TripCategoryDataModel), typeof(TripCategoryDataModel).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {

                                oTripCategoryEntity.tripCategoryDataModel = (TripCategoryDataModel)aDataObjects[0];
                                oTripCategoryEntity.tripCategoryDataModel.DataState.DBAction = DBActionState.Update;
                                oTripCategoryEntity.tripCategoryDataModel.ModifyDate = DateTime.UtcNow;
                                oSqlReader.NextResult();
                                //aDataObjects = new List<object>();
                                //aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(TripCategory Detail), typeof(TripCategory Detail).GetProperties(), oSqlReader);
                                //oTripCategoryEntity.batteryDetail = aDataObjects.Cast<TripCategory Detail>().ToList();
                                //// Set DBAction for each BusCustDept
                                //oTripCategoryEntity.batteryDetail.ForEach(ad => ad.DataState.DBAction = DBActionState.Update);

                            }
                        }
                    }
                }
            }
            catch (Exception pException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getEntityGraph()", pException);
            }
            return oTripCategoryEntity;
        }
        public static ApiOutputWrap saveTripCategoryEntityGraphMain(string sUserEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();

            TripCategoryEntity? oUserEntryEntity = null;
            TripCategoryEntity? oSavedEntity = null;
            string sStatusMsg = "";

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<TripCategoryEntity>(sUserEntryEntityGraph);

                lIsNewEntry = (oUserEntryEntity.tripCategoryDataModel.DataState.DBAction == DBActionState.Create) ? true : false;

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  
                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (oUserEntryEntity.tripCategoryDataModel.DataState.DBAction == DBActionState.Create) ?
                    // "New  Entry created successfully." : "Existing  Entry updated successfully.";
                    "New  Entry created successfully with Row Id. as '{0}'." : "Existing Entity with Row Id '{0}' updated successfully.";

                    oPreSaveData = managePreSaveData(oUserEntryEntity!, oLogisticSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);

                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.tripCategoryDataModel.RowId));
                    //oRetData.Add("DocEntityId", oSavedEntity.DocId!);
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.tripCategoryDataModel.RowId));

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
                ApiLogService.writeApiLog(LogType.Debug, "** TripCategory  Inventory saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog(" TripCategory  saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }
        private static ApiOutputWrap managePreSaveValidations(TripCategoryEntity tdsEntryEntity, Boolean lIsNewEntity, LogisticSessionData batteryLogisticSessionData)
        {
            Dictionary<string, string> pParms = new Dictionary<string, string>();
            ApiOutputWrap oRetData = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };

            if ((lIsNewEntity))
            {

            }
            else
            {
                ApiLogService.writeApiLog(LogType.Debug, "manage PreSaveValidations() 01 Edit mode", "TripCategory  Master managePreSaveValidations edit mode");
            }
            return oRetData;
        }

        private static Dictionary<string, string> managePreSaveData(TripCategoryEntity tripCategoryEntryEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> tripCategoryRetValues = new Dictionary<string, string>();
            TripCategoryEntity oTripCategoryEntity = tripCategoryEntryEntity!;

            List<string> tripCategoryAddedRowIds = new List<string>(); List<string> tripCategoryDeletedRowIds = new List<string>();

            if (oTripCategoryEntity.tripCategoryDataModel.DataState.DBAction == DBActionState.Create)
            {

            }
            string pAddedRowIds = string.Join(",", tripCategoryAddedRowIds.ToArray());
            string pDeletedRowIds = string.Join(",", tripCategoryDeletedRowIds.ToArray());
            tripCategoryRetValues.Add("AddedRowIds", pAddedRowIds);
            tripCategoryRetValues.Add("DeletedRowIds", pDeletedRowIds);
            return tripCategoryRetValues;
        }

        private static TripCategoryEntity saveEntityGraphByOrm(TripCategoryEntity oPreProcessedTripCategoryEntity, Dictionary<string, string> oPreSavebatteryOrderData, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewEntry = (oPreProcessedTripCategoryEntity.tripCategoryDataModel.DataState.DBAction == DBActionState.Create) ? true : false;
             string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);
           // string sFinancialYear = "2025-2026";
            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "TripCategory Order Save Block");

            object[] aTableObjects = { };
            TripCategoryEntity oRetValue = new TripCategoryEntity();

            //  oPreProcessedTripCategoryEntity.partyMaster.CustBusAcc =  ;

            ApiLogService.writeApiLog(LogType.Debug, "saveTripCategory Master EntityGraphByOrm() 01", String.Format("Saved Begin. TripCategory  Entry mode is '{0}'", oPreProcessedTripCategoryEntity.tripCategoryDataModel.DataState.DBAction));

            /* Name the save block for expection error handling, declare and pre not needed in TripCategory Order */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "TripCategory Order Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            sPostSaveSql = @"
                    exec lgt_sp_postSaveTripCategoryEntity 
                        @nRowId = {0},
                        @lIsNewEntry = {1},
                        @nLoginBranchRowId = {2},
                        @sFinancialYear = '{3}',
                        @sAddedRowIds = '{4}',
                        @sDeletedRowIds = '{5}',
                        @sJsonEntity = '{6}'";

            if (lIsNewEntry)
            {
                // oPreProcessedTripCategoryEntity.tripCategoryDataModel. = Path.GetRandomFileName().Replace(".", "");
                oPreProcessedTripCategoryEntity.tripCategoryDataModel.CreateDate = DateTime.UtcNow;
            }
            else
            {
                oPreProcessedTripCategoryEntity.tripCategoryDataModel.ModifyDate = DateTime.UtcNow;

            }
            aTableObjects = new List<TripCategoryDataModel>() { oPreProcessedTripCategoryEntity.tripCategoryDataModel! }.ToArray();
            oSaveSqls.Add("TripCategoryDataModel",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(TripCategoryDataModel)),
                        aTableObjects,
                        typeof(TripCategoryDataModel).GetProperties(), -1)
                    );

            sSaveSql = sSaveSql + oSaveSqls["TripCategoryDataModel"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["TripCategoryDataModel"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["TripCategoryDataModel"].UpdateSql;


            sPostSaveSql = String.Format(sPostSaveSql,
                    oPreProcessedTripCategoryEntity.tripCategoryDataModel.RowId, (@lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    oPreSavebatteryOrderData["AddedRowIds"], oPreSavebatteryOrderData["DeletedRowIds"],
                    JsonConvert.SerializeObject(oPreProcessedTripCategoryEntity)
                // oPreSavePartyData["HeadRowId"]
                );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "saveTripCategoryEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: {0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);
            oRetValue = getEntityGraph(oPreProcessedTripCategoryEntity.tripCategoryDataModel.RowId);


            ApiLogService.writeApiLog(LogType.Debug, "saveTripCategoryEntityGraphByOrm() 03", String.Format("Save Done"));
            //ApiLogService.writeApiLog(LogType.Debug, "saveTripCategoryEntityGraphByOrm() 03", String.Format("Save Done. Row Id, BillReceipt Id are {0} {1}", oRetValue.tripCategoryDataModel.RowId, oRetValue.tripCategoryDataModel));

            return oRetValue;
        }


    }
}



