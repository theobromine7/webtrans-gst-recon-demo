using System;
using System.Collections.Generic;
using System.Data;
using Microsoft.Data.SqlClient;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.TyreInventory;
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


namespace LogisticsCoreApi.DataServices.Transactions.TyreInventory
{
    public class TyreInventoryDataAccess
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            TyreInventoryEntity oTyreEntity = new TyreInventoryEntity();

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oTyreEntity = getEntityGraph(nEntityRowId);

            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oTyreEntity));
            oRetValue.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getTyreInventoryDetailEmptyRecord()));
            oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));

            return oRetValue;
        }

        private static TyreInventoryDetail getTyreInventoryDetailEmptyRecord()
        {
            TyreInventoryDetail oRetValue = new TyreInventoryDetail();
            oRetValue = (TyreInventoryDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(TyreInventoryDetail));
            oRetValue.DataState.DBAction = DBActionState.Create;
            ApiLogService.writeApiLog(LogType.Debug, "get tyre Inventory Detail EmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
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

                TyreInventoryEntity oEntity = getEntityGraph(nEntityRowId);
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }

            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** Tyre Inventory save EntityGraph Main() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("Tyre Inventory save Entity GraphMain()", oException);
            }

            return oRetResponse;
        }
        private static TyreInventoryEntity getEntityGraph(int nEntityRowId)
        {
            TyreInventoryEntity oTyreInventoryEntity = new TyreInventoryEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            AppDropdownListElement oAppDropdownListElement = new AppDropdownListElement();
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = new Dictionary<string, List<AppDropdownListElement>>();

            try
            {
                if (nEntityRowId < 0)
                {

                    oTyreInventoryEntity.tyreInventoryHead = (TyreInventoryHead)RafaiWFOrmImplementation.getNewDataObject(typeof(TyreInventoryHead));
                    oTyreInventoryEntity.tyreInventoryHead.CreateDate = DateTime.UtcNow;

                    oTyreInventoryEntity.tyreInventoryHead.DataState.DBAction = DBActionState.Create;

                    oTyreInventoryEntity.tyreInventoryDetail = new List<TyreInventoryDetail>();
                    // oTyreInventoryEntity.tyreInventoryDetail.Add((TyreInventoryDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(TyreInventoryDetail)));

                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getEntityGraphForTyreInventory", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);
                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(TyreInventoryHead), typeof(TyreInventoryHead).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {

                                oTyreInventoryEntity.tyreInventoryHead = (TyreInventoryHead)aDataObjects[0];
                                oTyreInventoryEntity.tyreInventoryHead.DataState.DBAction = DBActionState.Update;
                                oTyreInventoryEntity.tyreInventoryHead.ModifyDate = DateTime.UtcNow;
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(TyreInventoryDetail), typeof(TyreInventoryDetail).GetProperties(), oSqlReader);
                                oTyreInventoryEntity.tyreInventoryDetail = aDataObjects.Cast<TyreInventoryDetail>().ToList();
                                // Set DBAction for each BusCustDept
                                oTyreInventoryEntity.tyreInventoryDetail.ForEach(ad => ad.DataState.DBAction = DBActionState.Update);

                            }
                        }
                    }
                }
            }
            catch (Exception pException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getEntityGraph()", pException);
            }
            return oTyreInventoryEntity;
        }
        public static ApiOutputWrap saveEntityGraphMain(string sUserEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();

            TyreInventoryEntity? oUserEntryEntity = null;
            TyreInventoryEntity? oSavedEntity = null;
            string sStatusMsg = "";

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<TyreInventoryEntity>(sUserEntryEntityGraph);

                lIsNewEntry = (oUserEntryEntity.tyreInventoryHead.DataState.DBAction == DBActionState.Create) ? true : false;

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  
                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (oUserEntryEntity.tyreInventoryHead.DataState.DBAction == DBActionState.Create) ?

                    "New Tyre  Inventory created successfully with  No. as '{0}'." : "Existing Entity with Name '{0}' updated successfully.";

                    oPreSaveData = managePreSaveData(oUserEntryEntity!, oLogisticSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);

                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.tyreInventoryHead.RowId));
                    oRetData.Add("DocEntityId", oSavedEntity.tyreInventoryHead.TyreInventoryNumber!);
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.tyreInventoryHead.TyreInventoryNumber));



                    //oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.batteryHead.RowId));
                    //oRetData.Add("DocEntityId", oSavedEntity.batteryHead.BatteryId!);
                    //oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.batteryHead.BatteryId));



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
                ApiLogService.writeApiLog(LogType.Debug, "** Tyre Inventory save EntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog(" Tyre save Entity Graph Main()", oException);
            }
            return oRetResponse;
        }
        private static ApiOutputWrap managePreSaveValidations(TyreInventoryEntity tyreInventoryEntryEntity, Boolean lIsNewEntity, LogisticSessionData tyreLogisticSessionData)
        {
            Dictionary<string, string> pParms = new Dictionary<string, string>();
            ApiOutputWrap oRetData = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };

            if ((lIsNewEntity))
            {

            }
            else
            {
                ApiLogService.writeApiLog(LogType.Debug, "managePreSaveValidations() 01 Edit mode", "Party Master managePreSaveValidations edit mode");
            }
            return oRetData;
        }

        private static Dictionary<string, string> managePreSaveData(TyreInventoryEntity purchaseEntryEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> purchaseRetValues = new Dictionary<string, string>();
            TyreInventoryEntity oTyreInventoryEntity = purchaseEntryEntity!;

            List<string> purchaseAddedRowIds = new List<string>(); List<string> purchaseDeletedRowIds = new List<string>();

            if (oTyreInventoryEntity.tyreInventoryHead.DataState.DBAction == DBActionState.Create)
            {

            }
            string pAddedRowIds = string.Join(",", purchaseAddedRowIds.ToArray());
            string pDeletedRowIds = string.Join(",", purchaseDeletedRowIds.ToArray());
            purchaseRetValues.Add("AddedRowIds", pAddedRowIds);
            purchaseRetValues.Add("DeletedRowIds", pDeletedRowIds);
            return purchaseRetValues;
        }

        private static TyreInventoryEntity saveEntityGraphByOrm(TyreInventoryEntity oPreProcessedTyreInventoryEntity, Dictionary<string, string> oPreSaveTyrerData, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewEntry = (oPreProcessedTyreInventoryEntity.tyreInventoryHead.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);
            //string sFinancialYear = "2025-2026";
            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "Tyre Inventory Save Block");

            object[] aTableObjects = { };
            TyreInventoryEntity oRetValue = new TyreInventoryEntity();

            ApiLogService.writeApiLog(LogType.Debug, "save Tyre Inventory Entity GraphByOrm() 01", String.Format("Saved Begin. Tyre Entry mode is '{0}'", oPreProcessedTyreInventoryEntity.tyreInventoryHead.DataState.DBAction));

            /* Name the save block for expection error handling, declare and pre not needed in tyre inventory */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "tyre inventory Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            sPostSaveSql = @"
                    exec lgt_sp_postSaveTyreInventoryEntity 
                        @nRowId = {0},
                        @lIsNewEntry = {1},
                        @nLoginBranchRowId = {2},
                        @sFinancialYear = '{3}',
                        @sAddedRowIds = '{4}',
                        @sDeletedRowIds = '{5}',
                        @sJsonEntity = '{6}'";

            if (lIsNewEntry)
            {
                oPreProcessedTyreInventoryEntity.tyreInventoryHead.TyreInventoryNumber = Path.GetRandomFileName().Replace(".", "");
                oPreProcessedTyreInventoryEntity.tyreInventoryHead.CreateDate = DateTime.UtcNow;
            }
            else
            {
                oPreProcessedTyreInventoryEntity.tyreInventoryHead.ModifyDate = DateTime.UtcNow;

            }
            aTableObjects = new List<TyreInventoryHead>() { oPreProcessedTyreInventoryEntity.tyreInventoryHead! }.ToArray();
            oSaveSqls.Add("TyreInventoryHead",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(TyreInventoryHead)),
                        aTableObjects,
                        typeof(TyreInventoryHead).GetProperties(), -1)
                    );

            aTableObjects = oPreProcessedTyreInventoryEntity.tyreInventoryDetail.ToArray();
            oSaveSqls.Add("TyreInventoryDetail",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(TyreInventoryDetail)),
                        aTableObjects,
                        typeof(TyreInventoryDetail).GetProperties(), oPreProcessedTyreInventoryEntity.tyreInventoryHead.RowId)
                    );


            sSaveSql = sSaveSql + oSaveSqls["TyreInventoryHead"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["TyreInventoryHead"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["TyreInventoryHead"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["TyreInventoryDetail"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["TyreInventoryDetail"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["TyreInventoryDetail"].UpdateSql;

            sPostSaveSql = String.Format(sPostSaveSql,
                    oPreProcessedTyreInventoryEntity.tyreInventoryHead.RowId, (@lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    oPreSaveTyrerData["AddedRowIds"], oPreSaveTyrerData["DeletedRowIds"],
                    JsonConvert.SerializeObject(oPreProcessedTyreInventoryEntity)
                // oPreSavePartyData["HeadRowId"]
                );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "save Tyre InventoryEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: {0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);
            oRetValue = getEntityGraph(oPreProcessedTyreInventoryEntity.tyreInventoryHead.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "save Tyre InventoryEntityGraphByOrm() 03", String.Format("Save Done"));

            return oRetValue;
        }

        public static ApiOutputWrap ShowExistingData(Dictionary<string, string> DataInPackets, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap userRetResponse = new ApiOutputWrap();

            try
            {

                // string week = DataInPackets.ContainsKey("UploadForWeek") ? DataInPackets["UploadForWeek"] : string.Empty;

                using (SqlConnection userSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand userSqlCmd = new SqlCommand("lgt_Sp_ShowExisting_Weekly", userSqlConn))
                    {
                        userSqlCmd.CommandType = CommandType.StoredProcedure;
                        //userSqlCmd.Parameters.AddWithValue("@CallType", "UPLOADED_TRIP_DATA");
                        // userSqlCmd.Parameters.AddWithValue("@loginid", oLogisticSessionData.LoginUser.Code);
                        // userSqlCmd.Parameters.AddWithValue("@Week", week);
                        userSqlCmd.CommandTimeout = 600;
                        userSqlConn.Open();

                        SqlDataReader reader = userSqlCmd.ExecuteReader();

                        // string success = "";
                        // List<string> errorMessages = new List<string>();
                        List<Dictionary<string, object>> resultData = new List<Dictionary<string, object>>();

                        do
                        {
                            if (reader.HasRows)
                            {
                                while (reader.Read())
                                {
                                    //success = reader["Success"].ToString();

                                    Dictionary<string, object> rowData = new Dictionary<string, object>();
                                    //errorMessages.Add(reader["Status"].ToString());


                                    for (int i = 0; i < reader.FieldCount; i++)
                                    {
                                        rowData[reader.GetName(i)] = reader.GetValue(i);
                                    }
                                    resultData.Add(rowData);

                                }
                            }
                        } while (reader.NextResult());

                        reader.Close();
                        userSqlConn.Close();

                        userRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() };
                        //   userRetResponse.DataOutPackets.Add("status", string.Join("; ", errorMessages));
                        userRetResponse.DataOutPackets.Add("data", JsonConvert.SerializeObject(resultData));


                    }
                }
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in ScheduleUpload: " + oException.Message;
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                userRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
            }
            return userRetResponse;
        }

        public static ApiOutputWrap TyreUpload(Dictionary<string, string> DataInPackets, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap userRetResponse = new ApiOutputWrap();
            Dictionary<string, string> userRetData = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);
                string jsonStr_head = DataInPackets.ContainsKey("JsonData") ? DataInPackets["JsonData"] : string.Empty;


                object jObj = JsonConvert.DeserializeObject(jsonStr_head);
                jsonStr_head = JsonConvert.SerializeObject(jObj);

                using (SqlConnection userSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                using (SqlCommand userSqlCmd = new SqlCommand("lgt_Sp_TyreInventory_Upload_ValidationOnly", userSqlConn))
                {
                    userSqlCmd.CommandType = CommandType.StoredProcedure;
                    userSqlCmd.Parameters.AddWithValue("@Json_TyreInventory", jsonStr_head);
                    userSqlCmd.Parameters.AddWithValue("@LoginId", oLogisticSessionData.LoginUser.Code);

                    userSqlConn.Open();
                    SqlDataReader reader = userSqlCmd.ExecuteReader();

                    string status = "";
                    string message = "Unknown error occurred.";
                    List<object> aDataObjects = new List<object>();
                    TyreInventoryEntity oTyreInventoryEntity = new TyreInventoryEntity();


                    if (reader.Read())
                    {
                        status = reader["status"].ToString();
                        message = reader["Return_Msg"].ToString();
                    }


                    if (reader.NextResult())
                    {
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(
                            typeof(TyreInventoryDetail),
                            typeof(TyreInventoryDetail).GetProperties(),
                            reader
                        );

                        oTyreInventoryEntity.tyreInventoryDetail = aDataObjects.Cast<TyreInventoryDetail>().ToList();
                        oTyreInventoryEntity.tyreInventoryDetail.ForEach(ad => ad.DataState.DBAction = DBActionState.Create);

                    }


                    userRetResponse = new ApiOutputWrap()
                    {
                        DataOutPackets = new Dictionary<string, string>()
                    };

                    userRetResponse.DataOutPackets.Add("message", message);

                    if (oTyreInventoryEntity.tyreInventoryDetail != null && oTyreInventoryEntity.tyreInventoryDetail.Count > 0)
                    {
                        string jsonData = JsonConvert.SerializeObject(oTyreInventoryEntity.tyreInventoryDetail);
                        userRetResponse.DataOutPackets.Add("TyreData", jsonData);
                    }


                    if (status == "1" || status.Equals("Valid", StringComparison.OrdinalIgnoreCase))
                    {
                        userRetResponse.Result = 1;
                        userRetResponse.ErrorMsg = "";
                    }
                    else if (status == "0") // Info case (some tyres not found)
                    {
                        userRetResponse.Result = 0;
                        userRetResponse.ErrorMsg = message;  // show message on UI
                    }
                    else
                    {
                        userRetResponse.Result = -1;
                        userRetResponse.ErrorMsg = message;
                    }

                }
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in TyreUpload: " + oException.Message;

                if (oException is SqlException sqlException && sqlException.Number == 2627)
                {
                    if (sqlException.Message.Contains("UK_TBL_TYRE_INVENTORY_DETAIL"))
                    {
                        sExceptionMsg = "Records already exist.";
                    }
                }

                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                userRetResponse = new ApiOutputWrap()
                {
                    Result = -1,
                    ErrorMsg = sExceptionMsg,
                    DataOutPackets = new Dictionary<string, string>()
                };
            }

            return userRetResponse;
        }

    }
}
