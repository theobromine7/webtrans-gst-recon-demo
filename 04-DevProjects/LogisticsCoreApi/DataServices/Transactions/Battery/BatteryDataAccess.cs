using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataServices.Domain;
using Newtonsoft.Json;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.CoreDesign;
using RafaiWFCore.DataModel.Utility;
using RafaiWFCore.Utility;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Design;
using RafaiWFOrm.RafaiWFOrm.Implementation;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Battery;
using Microsoft.Data.SqlClient;

namespace LogisticsCoreApi.DataServices.Transactions.Battery
{
    public class BatteryDataAccess
    {
        public static Dictionary<string, string> getBatteryEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            BatteryEntity oBatteryEntity = new BatteryEntity();

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oBatteryEntity = getEntityGraph(nEntityRowId);

            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("BatteryDataEntity", JsonConvert.SerializeObject(oBatteryEntity));
            oRetValue.Add("BatteryDetailEmptyRecord", JsonConvert.SerializeObject(getBatteryDetailEmptyRecord()));
            oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));

            return oRetValue;
        }

        private static BatteryDetail getBatteryDetailEmptyRecord()
        {
            BatteryDetail oRetValue = new BatteryDetail();
            oRetValue = (BatteryDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(BatteryDetail));
            oRetValue.DataState.DBAction = DBActionState.Create;
            ApiLogService.writeApiLog(LogType.Debug, "getBatteryDetailEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        public static ApiOutputWrap getBatteryEntityGraph(string sEntityRowId, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            int nEntityRowId;
            try
            {
                int.TryParse(sEntityRowId, out nEntityRowId);

                BatteryEntity oEntity = getEntityGraph(nEntityRowId);
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }

            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** batteryInventory saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("BatteryInventory saveEntityGraphMain()", oException);
            }

            return oRetResponse;
        }
        private static BatteryEntity getEntityGraph(int nEntityRowId)
        {
            BatteryEntity oBatteryEntity = new BatteryEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            AppDropdownListElement oAppDropdownListElement = new AppDropdownListElement();
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = new Dictionary<string, List<AppDropdownListElement>>();

            try
            {
                if (nEntityRowId < 0)
                {

                    oBatteryEntity.batteryHead = (BatteryHead)RafaiWFOrmImplementation.getNewDataObject(typeof(BatteryHead));
                    oBatteryEntity.batteryHead.CreateDate = DateTime.UtcNow;

                    oBatteryEntity.batteryHead.DataState.DBAction = DBActionState.Create;

                    oBatteryEntity.batteryDetail = new List<BatteryDetail>();
                    // oBatteryEntity.batteryDetail.Add((BatteryDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(BatteryDetail)));

                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getEntityGraphForBattery", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);
                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(BatteryHead), typeof(BatteryHead).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {

                                oBatteryEntity.batteryHead = (BatteryHead)aDataObjects[0];
                                oBatteryEntity.batteryHead.DataState.DBAction = DBActionState.Update;
                                oBatteryEntity.batteryHead.ModifyDate = DateTime.UtcNow;
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(BatteryDetail), typeof(BatteryDetail).GetProperties(), oSqlReader);
                                oBatteryEntity.batteryDetail = aDataObjects.Cast<BatteryDetail>().ToList();
                                // Set DBAction for each BusCustDept
                                oBatteryEntity.batteryDetail.ForEach(ad => ad.DataState.DBAction = DBActionState.Update);

                            }
                        }
                    }
                }
            }
            catch (Exception pException)
            {
                ApiLogService.writeExceptionApiLog("Exception in battery getEntityGraph()", pException);
            }
            return oBatteryEntity;
        }
        public static ApiOutputWrap saveBatteryEntityGraphMain(string sUserEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();

            BatteryEntity? oUserEntryEntity = null;
            BatteryEntity? oSavedEntity = null;
            string sStatusMsg = "";

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<BatteryEntity>(sUserEntryEntityGraph);

                lIsNewEntry = (oUserEntryEntity.batteryHead.DataState.DBAction == DBActionState.Create) ? true : false;

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  
                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (oUserEntryEntity.batteryHead.DataState.DBAction == DBActionState.Create) ?
                    "New  Entry created successfully with ID  as '{0}'." : "Existing Entity  updated successfully.";

                    oPreSaveData = managePreSaveData(oUserEntryEntity!, oLogisticSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);

                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.batteryHead.RowId));
                    oRetData.Add("DocEntityId", oSavedEntity.batteryHead.BatteryId!);
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.batteryHead.BatteryId));

                    //oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.grnHead.RowId));
                    //oRetData.Add("DocEntityId", oSavedEntity.grnHead.GRNNumber!);
                    //oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.grnHead.GRNNumber!));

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
                ApiLogService.writeApiLog(LogType.Debug, "** Battery Inventory saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog(" Battery saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }
        private static ApiOutputWrap managePreSaveValidations(BatteryEntity batteryEntryEntity, Boolean lIsNewEntity, LogisticSessionData batteryLogisticSessionData)
        {
            Dictionary<string, string> pParms = new Dictionary<string, string>();
            ApiOutputWrap oRetData = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };

            if ((lIsNewEntity))
            {

            }
            else
            {
                ApiLogService.writeApiLog(LogType.Debug, "managePreSaveValidations() 01 Edit mode", "Battery managePreSaveValidations edit mode");
            }
            return oRetData;
        }

        private static Dictionary<string, string> managePreSaveData(BatteryEntity batteryEntryEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> batteryRetValues = new Dictionary<string, string>();
            BatteryEntity oBatteryEntity = batteryEntryEntity!;

            List<string> batteryAddedRowIds = new List<string>(); List<string> batteryDeletedRowIds = new List<string>();

            if (oBatteryEntity.batteryHead.DataState.DBAction == DBActionState.Create)
            {

            }
            string pAddedRowIds = string.Join(",", batteryAddedRowIds.ToArray());
            string pDeletedRowIds = string.Join(",", batteryDeletedRowIds.ToArray());
            batteryRetValues.Add("AddedRowIds", pAddedRowIds);
            batteryRetValues.Add("DeletedRowIds", pDeletedRowIds);
            return batteryRetValues;
        }

        private static BatteryEntity saveEntityGraphByOrm(BatteryEntity oPreProcessedBatteryEntity, Dictionary<string, string> oPreSavebatteryOrderData, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewEntry = (oPreProcessedBatteryEntity.batteryHead.DataState.DBAction == DBActionState.Create) ? true : false;
             string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);
            //string sFinancialYear = "2025-2026";
            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "batteryOrder Save Block");

            object[] aTableObjects = { };
            BatteryEntity oRetValue = new BatteryEntity();

            //  oPreProcessedBatteryEntity.partyMaster.CustBusAcc =  ;

            ApiLogService.writeApiLog(LogType.Debug, "saveBatteryEntityGraphByOrm() 01", String.Format("Saved Begin. battery Entry mode is '{0}'", oPreProcessedBatteryEntity.batteryHead.DataState.DBAction));

            /* Name the save block for expection error handling, declare and pre not needed in batteryOrder */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "batteryOrder Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            sPostSaveSql = @"
                    exec lgt_sp_postSaveBatteryEntity 
                        @nRowId = {0},
                        @lIsNewEntry = {1},
                        @nLoginBranchRowId = {2},
                        @sFinancialYear = '{3}',
                        @sAddedRowIds = '{4}',
                        @sDeletedRowIds = '{5}',
                        @sJsonEntity = '{6}'";

            if (lIsNewEntry)
            {
                // oPreProcessedBatteryEntity.batteryHead.BatteryId = Path.GetRandomFileName().Replace(".", "");
                oPreProcessedBatteryEntity.batteryHead.CreateDate = DateTime.UtcNow;
            }
            else
            {
                oPreProcessedBatteryEntity.batteryHead.ModifyDate = DateTime.UtcNow;

            }
            aTableObjects = new List<BatteryHead>() { oPreProcessedBatteryEntity.batteryHead! }.ToArray();
            oSaveSqls.Add("BatteryHead",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(BatteryHead)),
                        aTableObjects,
                        typeof(BatteryHead).GetProperties(), -1)
                    );

            aTableObjects = oPreProcessedBatteryEntity.batteryDetail.ToArray();
            oSaveSqls.Add("BatteryDetail",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(BatteryDetail)),
                        aTableObjects,
                        typeof(BatteryDetail).GetProperties(), oPreProcessedBatteryEntity.batteryHead.RowId)
                    );


            sSaveSql = sSaveSql + oSaveSqls["BatteryHead"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["BatteryHead"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["BatteryHead"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["BatteryDetail"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["BatteryDetail"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["BatteryDetail"].UpdateSql;

            sPostSaveSql = String.Format(sPostSaveSql,
                    oPreProcessedBatteryEntity.batteryHead.RowId, (@lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    oPreSavebatteryOrderData["AddedRowIds"], oPreSavebatteryOrderData["DeletedRowIds"],
                    JsonConvert.SerializeObject(oPreProcessedBatteryEntity)
                // oPreSavePartyData["HeadRowId"]
                );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "saveBatteryEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: {0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);
            oRetValue = getEntityGraph(oPreProcessedBatteryEntity.batteryHead.RowId);

            //ApiLogService.writeApiLog(LogType.Debug, "saveBatteryEntityGraphByOrm() 03", String.Format("Save Done"));
            ApiLogService.writeApiLog(LogType.Debug, "save EntityGraphByOrm() 03", String.Format("Save Done. Row Id, BillReceipt Id are {0} {1}", oRetValue.batteryHead.RowId, oRetValue.batteryHead));

            return oRetValue;
        }


        public static ApiOutputWrap BatteryUpload(Dictionary<string, string> DataInPackets, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> userRetData = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);
                string jsonStr_head = DataInPackets.ContainsKey("JsonData") ? DataInPackets["JsonData"] : string.Empty;


                object jObj = JsonConvert.DeserializeObject(jsonStr_head);
                jsonStr_head = JsonConvert.SerializeObject(jObj);

                using (SqlConnection userSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                using (SqlCommand userSqlCmd = new SqlCommand("lgt_Sp_Upload_ValidationForBattery", userSqlConn))
                {
                    userSqlCmd.CommandType = CommandType.StoredProcedure;
                    userSqlCmd.Parameters.AddWithValue("@Json_BatteryInventory", jsonStr_head);
                    userSqlCmd.Parameters.AddWithValue("@LoginId", oLogisticSessionData.LoginUser.Code);

                    userSqlConn.Open();
                    SqlDataReader reader = userSqlCmd.ExecuteReader();

                    string status = "";
                    string message = "Unknown error occurred.";
                    List<object> aDataObjects = new List<object>();
                    BatteryEntity oBatteryEntity = new BatteryEntity();


                    if (reader.Read())
                    {
                        status = reader["status"].ToString();
                        message = reader["Return_Msg"].ToString();
                    }


                    if (reader.NextResult())
                    {
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(BatteryDetail), typeof(BatteryDetail).GetProperties(), reader);

                        oBatteryEntity.batteryDetail = aDataObjects.Cast<BatteryDetail>().ToList();
                        oBatteryEntity.batteryDetail.ForEach(ad => ad.DataState.DBAction = DBActionState.Create);

                    }

                    oRetResponse.DataOutPackets.Add("message", message);

                    if (oBatteryEntity.batteryDetail != null && oBatteryEntity.batteryDetail.Count > 0)
                    {
                        string jsonData = JsonConvert.SerializeObject(oBatteryEntity.batteryDetail);
                        oRetResponse.DataOutPackets.Add("BatteryData", jsonData);
                    }


                    if (status == "1" || status.Equals("Valid", StringComparison.OrdinalIgnoreCase))
                    {
                        oRetResponse.Result = 1;
                        oRetResponse.ErrorMsg = "";
                    }
                    else if (status == "0") // Info case (some batterys not found)
                    {
                        oRetResponse.Result = 0;
                        oRetResponse.ErrorMsg = message;  // show message on UI
                    }
                    else
                    {
                        oRetResponse.Result = -1;
                        oRetResponse.ErrorMsg = message;
                    }

                }
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in BatteryUpload: " + oException.Message;

                if (oException is SqlException sqlException && sqlException.Number == 2627)
                {
                    if (sqlException.Message.Contains("UK_TBL_Battery_INVENTORY_DETAIL"))
                    {
                        sExceptionMsg = "Records already exist.";
                    }
                }

                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oRetResponse = new ApiOutputWrap()
                {
                    Result = -1,
                    ErrorMsg = sExceptionMsg,
                    DataOutPackets = new Dictionary<string, string>()
                };
            }

            return oRetResponse;
        }

    }
}
