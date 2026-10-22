using Microsoft.Data.SqlClient;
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
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Lhs;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Gdm;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.Accounts;
using System.Reflection;
using Microsoft.AspNetCore.Http;
using Microsoft.SqlServer.Server;
using System.Globalization;
using Microsoft.AspNetCore.Components;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Lr;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.LhsFleet;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Poc;
using Microsoft.AspNetCore.CookiePolicy;

namespace LogisticsCoreApi.DataServices.Transactions.FleetLhs
{
    public class FleetLhsDataAccess
    {

        public static Dictionary<string, string> getFleetLhsList(string sLhsViewListSearchParms, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            Dictionary<string, string>? oLhsViewListSearchParms = new Dictionary<string, string>();
            Dictionary<string, string>? oRetValue = new Dictionary<string, string>();
            string sUmbrellaSearchText = ""; Boolean lIsShowOpenLhsList = false; Boolean lIsPageLoadApiCall = false;

            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            List<LhsViewList> aLhsViewList = new List<LhsViewList>();
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();

            try
            {
                oLhsViewListSearchParms = JsonConvert.DeserializeObject<Dictionary<string, string>>(sLhsViewListSearchParms);
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                ApiLogService.writeApiLog(LogType.Debug, "getLhsList() 01", JsonConvert.SerializeObject(oLhsViewListSearchParms));

                sUmbrellaSearchText = oLhsViewListSearchParms["sUmbrellaSearchText"];
                sUmbrellaSearchText = String.IsNullOrWhiteSpace(sUmbrellaSearchText) ? "%" : String.Format("%{0}%", sUmbrellaSearchText);
                lIsShowOpenLhsList = Boolean.Parse(oLhsViewListSearchParms["lIsShowOpenLhsList"]);
                lIsPageLoadApiCall = Boolean.Parse(oLhsViewListSearchParms["lIsPageLoadApiCall"]);

                ApiLogService.writeApiLog(LogType.Debug, "getLhsList() 02", String.Format("{0},{1},{2},{3}", oLogisticSessionData.LoginBranch.Code, sUmbrellaSearchText, lIsShowOpenLhsList, lIsPageLoadApiCall));

                if (lIsPageLoadApiCall)
                {
                    oRetValue.Add("AppVariables", AppDataAccess.getAppVariables("LGT_VIEWLIST_ADDLHS_OPTIONS"));
                    oRetValue.Add("DropdownList", JsonConvert.SerializeObject(UtilityDataAccess.getPageDropdownLists("LHS_TYPE")));
                }

                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getLhsFleetList", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.CommandTimeout = 500;
                        oSqlCmd.Parameters.AddWithValue("@nLoginBranch", oLogisticSessionData.LoginBranch.Code);
                        oSqlCmd.Parameters.AddWithValue("@sUmbrellaSearchText", sUmbrellaSearchText);
                        oSqlCmd.Parameters.AddWithValue("@lIsShowOpenLhsList", lIsShowOpenLhsList);

                        oSqlConn.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();
                        aDataObjects = new List<object>();
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LhsViewList), typeof(LhsViewList).GetProperties(), oSqlReader);
                        aLhsViewList = aDataObjects.Cast<LhsViewList>().ToList();
                    }
                }

                oRetValue.Add("LhsViewListResult", JsonConvert.SerializeObject(aLhsViewList));
                ApiLogService.writeApiLog(LogType.Debug, "getLhsList() 03", String.Format("No of Lhs Entries selected in view list results are {0}", aLhsViewList.Count));
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in Lhs view list API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
            }
            return oRetValue;
        }


        public static Dictionary<string, string> getFleetLhsEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            FleetLhsEntity oFleetLhsEntity = new FleetLhsEntity();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));
            oRetValue.Add("FleetLhsEmptyRecords", JsonConvert.SerializeObject(getFleetLhsEmptyRecords(oLogisticSessionData, ref oFleetLhsEntity)));
            oRetValue.Add("FleetLhsDataEntity", JsonConvert.SerializeObject(getFleetLhsEntityGraph(nEntityRowId, oLogisticSessionData)));

            return oRetValue;
        }

        /* All emtpy objects (with default values) collection will be created and can be called during retrieve & background population 
         * in API code.   
         *    #1 To avoid duplicate coding it returns dict <str,str> for page load purpose and empty entity as ref also to be used by back end code. 
         *    The code gets executed twice in some cases but it will be ok will not pose performance issues, as SQL fetch is for DDLs / App vars 
         *    quite light weight data     
         * Pending - Default fleet LHS values and other objects to be saved from code */
        private static Dictionary<string, string> getFleetLhsEmptyRecords(LogisticSessionData oLogisticSessionData, ref FleetLhsEntity oFleetLhsEntity)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            FleetLhsHead oFleetLhsHead = (FleetLhsHead)RafaiWFOrmImplementation.getNewDataObject(typeof(FleetLhsHead));
           // LrHead oFleetLrHead = (LrHead)RafaiWFOrmImplementation.getNewDataObject(typeof(LrHead));

            LhsAdvance oLhsAdvance = (LhsAdvance)RafaiWFOrmImplementation.getNewDataObject(typeof(LhsAdvance));
            oRetValue.Add("LhsAdvance", JsonConvert.SerializeObject(oLhsAdvance));

            FleetDieselEntry oFleetDieselEntry = (FleetDieselEntry)RafaiWFOrmImplementation.getNewDataObject(typeof(FleetDieselEntry));
            oRetValue.Add("FleetDieselEntry", JsonConvert.SerializeObject(oFleetDieselEntry));

            /* along with serilized objects populate entity tree object nodes too to avoid duplicate coding #1 note above */
            oFleetLhsEntity.lhsFleetHead = oFleetLhsHead;
            oFleetLhsEntity.lhsAdvances = new List<LhsAdvance>();
            oFleetLhsEntity.fleetDieselEntries = new List<FleetDieselEntry>();
            oFleetLhsEntity.lhsCharges = new List<LhsCharge>();
            oFleetLhsEntity.lrCharges = new List<LrCharge>();
          //  oFleetLhsEntity.lrHead = oFleetLrHead;

            return oRetValue;
        }

        private static FleetLhsEntity getFleetLhsEntityGraph(int nEntityRowId, LogisticSessionData oLogisticSessionData)
        {
            FleetLhsEntity oFleetLhsEntity = new FleetLhsEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;

            try
            {
                if (nEntityRowId < 0) {
                    getFleetLhsEmptyRecords(oLogisticSessionData, ref oFleetLhsEntity);    // throw away return value here we want new entity only
                }

                /* Read either just empty lhs & lr charges (nEntityRowId < 0) or whole entity (nEntityRowId > 0) */
                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getFleetLhsEntityGraph", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);
                        oSqlCmd.Parameters.AddWithValue("@nLoginBranchRowId", Int32.Parse(oLogisticSessionData.LoginBranch.Code!));

                        oSqlConn.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();

                        /* LHS charges - New or Existing = 1st SQL result  */
                        aDataObjects = new List<object>();
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LhsCharge), typeof(LhsCharge).GetProperties(), oSqlReader);
                        oFleetLhsEntity.lhsCharges = aDataObjects.Cast<LhsCharge>().ToList();
                        foreach (LhsCharge oLhsCharge in oFleetLhsEntity.lhsCharges) {
                            oLhsCharge.DataState.DBAction = (oLhsCharge.RowId < 0) ? DBActionState.Create : DBActionState.Read;
                        }

                        /* LR charges - new or existing = 2nd SQL result */
                        oSqlReader.NextResult();
                        aDataObjects = new List<object>();
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LrCharge), typeof(LrCharge).GetProperties(), oSqlReader);
                        oFleetLhsEntity.lrCharges = aDataObjects.Cast<LrCharge>().ToList();
                        foreach (LrCharge oLrCharge in oFleetLhsEntity.lrCharges) {
                            oLrCharge.DataState.DBAction = (oLrCharge.RowId < 0) ? DBActionState.Create : DBActionState.Read;
                        }

                        /* Rest all fetch Advance, Diesel, LR, GDM will be for existing only else for new No SQL results left beyond this */
                        if (nEntityRowId > 0)
                        {
                            /* Fleet LHS Head - existing = 3rd SQL result */
                            oSqlReader.NextResult();
                            aDataObjects = new List<object>();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(FleetLhsHead), typeof(FleetLhsHead).GetProperties(), oSqlReader);
                            oFleetLhsEntity.lhsFleetHead = aDataObjects.Cast<FleetLhsHead>().ToList()[0];

                            /* Fleet LHS Deails - existing = 4th SQL result */
                            oSqlReader.NextResult();
                            aDataObjects = new List<object>();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LhsDetail), typeof(LhsDetail).GetProperties(), oSqlReader);
                            oFleetLhsEntity.lhsDetails = aDataObjects.Cast<LhsDetail>().ToList();

                            /* Fleet LHS Diesel entries - existing = 5th SQL result */
                            oSqlReader.NextResult();
                            aDataObjects = new List<object>();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(FleetDieselEntry), typeof(FleetDieselEntry).GetProperties(), oSqlReader);
                            oFleetLhsEntity.fleetDieselEntries = aDataObjects.Cast<FleetDieselEntry>().ToList();

                            /* Fleet LHS Advance entries - existing = 6th SQL result */
                            oSqlReader.NextResult();
                            aDataObjects = new List<object>();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LhsAdvance), typeof(LhsAdvance).GetProperties(), oSqlReader);
                            oFleetLhsEntity.lhsAdvances = aDataObjects.Cast<LhsAdvance>().ToList();                            

                            ApiLogService.writeApiLog(LogType.Debug, "getFleetLhsEntityGraph() adv diesel list",
                                String.Format("{0}\n{1}", 
                                    JsonConvert.SerializeObject(oFleetLhsEntity.fleetDieselEntries),
                                    JsonConvert.SerializeObject(oFleetLhsEntity.lhsAdvances))
                                );

                            /* Linked Fleet LHS LR head - existing = 7th SQL result */
                            oSqlReader.NextResult();
                            aDataObjects = new List<object>();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LrHead), typeof(LrHead).GetProperties(), oSqlReader);
                            if (aDataObjects.Count > 0) {
                                oFleetLhsEntity.lrHead = aDataObjects.Cast<LrHead>().ToList()[0];
                            }

                            /* Linked Fleet LHS LR Details - existing = 8th SQL result */
                            oSqlReader.NextResult();
                            aDataObjects = new List<object>();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LrDetail), typeof(LrDetail).GetProperties(), oSqlReader);
                            oFleetLhsEntity.lrDetails = aDataObjects.Cast<LrDetail>().ToList();

                            /* Linked Fleet LHS Gdm head - existing = 9th SQL result */
                            oSqlReader.NextResult();
                            aDataObjects = new List<object>();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(GdmHead), typeof(GdmHead).GetProperties(), oSqlReader);
                            if (aDataObjects.Count > 0) {
                                oFleetLhsEntity.gdmHead = aDataObjects.Cast<GdmHead>().ToList()[0];
                            }

                            /* Linked Fleet Gdm Details - existing = 10th SQL result */
                            oSqlReader.NextResult();
                            aDataObjects = new List<object>();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(GdmDetail), typeof(GdmDetail).GetProperties(), oSqlReader);
                            oFleetLhsEntity.gdmDetails = aDataObjects.Cast<GdmDetail>().ToList();
                        }

                        ApiLogService.writeApiLog(LogType.Debug, "getFleetLhsEntityGraph() 02", 
                            String.Format("New Fleet LHS entity constructed for row id {0}\n{1}", nEntityRowId,JsonConvert.SerializeObject(oFleetLhsEntity)));
                        oSqlConn.Close();
                    }                    
                }
            } catch (Exception oException) {
                ApiLogService.writeExceptionApiLog("Exception in getFleetLhsEntityGraph()", oException);
            }

            return oFleetLhsEntity;
        }

        //public static ApiOutputWrap saveFleetLhsEntityGraphMain(string sUserEntryFleetLhsEntity, CoreSessionData oCoreSessionData)
        //{
        //    ApiOutputWrap oRetApiResponse = new ApiOutputWrap();
        //    EntitySaveResponse oSaveStatusData = new EntitySaveResponse();

        //    FleetLhsEntity? oUserEntryFleetLhsEntity = null;
        //    LogisticSessionData oLogisticSessionData = new LogisticSessionData();
        //    Boolean lIsNewFleetLhsEntry = true;

        //    try
        //    {
        //        oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);
        //        oUserEntryFleetLhsEntity = JsonConvert.DeserializeObject<FleetLhsEntity>(sUserEntryFleetLhsEntity);
        //        lIsNewFleetLhsEntry = (oUserEntryFleetLhsEntity.lhsFleetHead.DataState.DBAction == DBActionState.Create) ? true : false;

        //        ApiLogService.writeApiLog(LogType.Debug, "saveFleetLhsEntityGraphMain() 01",
        //            String.Format("fleet save begin {0},{1},{2}", 
        //                oUserEntryFleetLhsEntity.lhsFleetHead.DataState.DBAction, 
        //                oUserEntryFleetLhsEntity.lhsFleetHead.FromArea.Code, 
        //                oUserEntryFleetLhsEntity.lhsFleetHead.ToArea.Code));

        //        oRetApiResponse = manageFleetLhsPreSaveValidations(ref oUserEntryFleetLhsEntity, lIsNewFleetLhsEntry, oLogisticSessionData);

        //        if (oRetApiResponse.Result == 1) {
        //            oRetApiResponse = manageFleetLhsPreSaveData(ref oUserEntryFleetLhsEntity, lIsNewFleetLhsEntry, oLogisticSessionData);

        //            if (oRetApiResponse.Result == 1) {
        //                ApiLogService.writeApiLog(LogType.Debug, "saveFleetLhsEntityGraphMain() 02",
        //                    String.Format("fleet save begin {0},{1},{2}",
        //                        oUserEntryFleetLhsEntity.lhsFleetHead.DataState.DBAction,
        //                        oUserEntryFleetLhsEntity.lhsFleetHead.FromArea.Code,
        //                        oUserEntryFleetLhsEntity.lhsFleetHead.ToArea.Code));

        //                oRetApiResponse = saveFleetLhsEntityGraphByOrm(ref oUserEntryFleetLhsEntity, lIsNewFleetLhsEntry, oLogisticSessionData);
        //            }
        //        }                
        //        oSaveStatusData = JsonConvert.DeserializeObject<EntitySaveResponse>(oRetApiResponse.DataOutPackets["EntitySaveResponse"])!;

        //        ApiLogService.writeApiLog(LogType.Debug, "saveFleetLhsEntityGraphMain() fleet save end", oSaveStatusData.StatusMsg!);
        //    }
        //    catch (Exception oException)
        //    {
        //        string sErrorMsg = "Unexpected error occured during Fleet data save\n{0}";
        //        EntitySaveResponse oSaveErrorData = new EntitySaveResponse();
        //        oSaveErrorData.StatusMsg = String.Format(sErrorMsg + " '{0}'", oException.Message);

        //        oRetApiResponse = new ApiOutputWrap() {
        //            Result = -1,
        //            ErrorMsg = sErrorMsg,
        //            DataOutPackets = new Dictionary<string, string>()
        //                { { "EntitySaveResponse", JsonConvert.SerializeObject(oSaveErrorData) } }
        //        };

        //        ApiLogService.writeApiLog(LogType.Debug, "** saveFleetLhsEntityGraphMain() Exception Info **", oException.Message);
        //        ApiLogService.writeExceptionApiLog("saveFleetLhsEntityGraphMain()", oException);
        //    }
        //    return oRetApiResponse;
        //}

        public static ApiOutputWrap saveFleetLhsEntityGraphMain(string sUserEntryFleetLhsEntity, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetApiResponse = new ApiOutputWrap();
            EntitySaveResponse oSaveStatusData = new EntitySaveResponse();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();

            FleetLhsEntity? oUserEntryFleetLhsEntity = null;
            FleetLhsEntity? oSavedFleetLhsEntity = null;
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewFleetLhsEntry = true;
            string sStatusMsg = "";

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);
                oUserEntryFleetLhsEntity = JsonConvert.DeserializeObject<FleetLhsEntity>(sUserEntryFleetLhsEntity);
                lIsNewFleetLhsEntry = (oUserEntryFleetLhsEntity.lhsFleetHead.DataState.DBAction == DBActionState.Create);

                ApiLogService.writeApiLog(LogType.Debug, "saveFleetLhsEntityGraphMain() 01",
                    String.Format("Fleet LHS save begin {0},{1},{2}",
                        oUserEntryFleetLhsEntity.lhsFleetHead.DataState.DBAction,
                        oUserEntryFleetLhsEntity.lhsFleetHead.FromArea.Code,
                        oUserEntryFleetLhsEntity.lhsFleetHead.ToArea.Code));

                // Step 1: Pre validations
                oRetApiResponse = manageFleetLhsPreSaveValidations(ref oUserEntryFleetLhsEntity, lIsNewFleetLhsEntry, oLogisticSessionData);

                if (oRetApiResponse.Result == 1)
                {
                    // Step 2: Pre-save data setup
                    oRetApiResponse = manageFleetLhsPreSaveData(ref oUserEntryFleetLhsEntity, lIsNewFleetLhsEntry, oLogisticSessionData);

                    if (oRetApiResponse.Result == 1)
                    {
                        // Step 3: Actual save
                        oRetApiResponse = saveFleetLhsEntityGraphByOrm(ref oUserEntryFleetLhsEntity, lIsNewFleetLhsEntry, oLogisticSessionData);

                        // Deserialize response
                        oSaveStatusData = JsonConvert.DeserializeObject<EntitySaveResponse>(oRetApiResponse.DataOutPackets["EntitySaveResponse"])!;
                        oSavedFleetLhsEntity = oUserEntryFleetLhsEntity;

                        // Prepare success message
                        sStatusMsg = lIsNewFleetLhsEntry
                            ? $"New Fleet LHS Entry created successfully with LHS No '{oSavedFleetLhsEntity.lhsFleetHead.LhsNo}'."
                            : $"Existing Fleet LHS Entry with No '{oSavedFleetLhsEntity.lhsFleetHead.LhsNo}' saved successfully.";

                        // Prepare response data
                        oRetData.Add("DocRowId", oSavedFleetLhsEntity.lhsFleetHead.RowId.ToString());
                        oRetData.Add("DocEntityId", oSavedFleetLhsEntity.lhsFleetHead.LhsNo!);
                        oRetData.Add("StatusMsg", sStatusMsg);

                        // Return updated or new data accordingly
                        oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedFleetLhsEntity));

                        // Final response
                        oRetApiResponse = new ApiOutputWrap()
                        {
                            Result = 1,
                            ErrorMsg = "",
                            DataOutPackets = oRetData
                        };
                    }
                }

                ApiLogService.writeApiLog(LogType.Debug, "saveFleetLhsEntityGraphMain() fleet save end", sStatusMsg);
            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                EntitySaveResponse oSaveErrorData = new EntitySaveResponse();
                oSaveErrorData.StatusMsg = String.Format("Unexpected error occurred during Fleet LHS save: '{0}'", sErrorMsg);

                oRetApiResponse = new ApiOutputWrap()
                {
                    Result = -1,
                    ErrorMsg = sErrorMsg,
                    DataOutPackets = new Dictionary<string, string>()
                { { "EntitySaveResponse", JsonConvert.SerializeObject(oSaveErrorData) } }
                };

                ApiLogService.writeApiLog(LogType.Debug, "** saveFleetLhsEntityGraphMain() Exception Info **", oException.Message);
                ApiLogService.writeExceptionApiLog("saveFleetLhsEntityGraphMain()", oException);
            }

            return oRetApiResponse;
        }

        private static ApiOutputWrap manageFleetLhsPreSaveValidations(ref FleetLhsEntity oUserEntryFleetLhsEntity, Boolean lIsNewDataEntity, LogisticSessionData oLogisticSessionData)
        {
            return new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() };
        }
        
        /* Classical code pattern pre saved not used for Fleet mapping as too many fields so dedicated mapping methods written */
        private static ApiOutputWrap manageFleetLhsPreSaveData(ref FleetLhsEntity oUserEntryFleetLhsEntity, Boolean lIsNewDataEntity, LogisticSessionData oLogisticSessionData)
        {
            Double? dChargeAmount = 0.0;

            foreach (LrCharge oLrCharge in oUserEntryFleetLhsEntity.lrCharges) {
                dChargeAmount = (oLrCharge.Amount == null) ? 0.0 : oLrCharge.Amount;
                if ( (oLrCharge.DataState.DBAction == DBActionState.Create) && (dChargeAmount == 0.0) ) {
                    oLrCharge.DataState.DBAction = DBActionState.Read;
                }
            }

            foreach (LhsCharge oLhsCharge in oUserEntryFleetLhsEntity.lhsCharges)
            {
                dChargeAmount = (oLhsCharge.Amount == null) ? 0.0 : oLhsCharge.Amount;
                if ((oLhsCharge.DataState.DBAction == DBActionState.Create) && (dChargeAmount == 0.0)) {
                    oLhsCharge.DataState.DBAction = DBActionState.Read;
                }
            }

            foreach (FleetDieselEntry oFleetDieselEntry in oUserEntryFleetLhsEntity.fleetDieselEntries) {
                oFleetDieselEntry.VehicleRtoNo.Code = oUserEntryFleetLhsEntity.lhsFleetHead.VehicleRtoNo.Code;
            }

            return new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() };
        }

        private static ApiOutputWrap saveFleetLhsEntityGraphByOrm(ref FleetLhsEntity oPreProcessedFleetLhsEntity, Boolean lIsNewDataEntity, LogisticSessionData oLogisticSessionData)
        {
            EntitySaveResponse oRetData = new EntitySaveResponse();
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap() { Result = 1, ErrorMsg = "",
                DataOutPackets = new Dictionary<string, string>()
                { { "EntitySaveResponse", JsonConvert.SerializeObject(oRetData) } }
            };

            FleetLhsEntity oSavedLhsEntity = new FleetLhsEntity();

            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);            
            Dictionary<string, string> oDefaultValues = new Dictionary<string, string>();

            Dictionary<string, string> oBigParmValues = new Dictionary<string, string>();
            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "LHS Save Block");

            object[] aTableObjects = { };
            var oRandomGenerator = new Random();

            ApiLogService.writeApiLog(LogType.Debug, "saveFleetLhsEntityGraphByOrm() 01", String.Format("Fleet LHS Orm Save Begin, data mode is '{0}'/'{1}'", (lIsNewDataEntity ? "New" : "Edit"), sFinancialYear));

            /* Name the save block for expection error handling, declare and pre not needed */
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup DB action flag for LHS head on top of UI DB action management no harm, along with default data management */
            if (lIsNewDataEntity) {
                oDefaultValues = getFleetLhsDefaultValues(oLogisticSessionData);

                oPreProcessedFleetLhsEntity.lhsFleetHead.DataState.DBAction = DBActionState.Create;
                oPreProcessedFleetLhsEntity.lhsFleetHead.LhsNo = Path.GetRandomFileName().Replace(".", "");
                oPreProcessedFleetLhsEntity.lhsFleetHead.OriginalBranch.Code = oLogisticSessionData.LoginBranch.Code;
                oPreProcessedFleetLhsEntity.lhsFleetHead.FinalBranch.Code = oLogisticSessionData.LoginBranch.Code;
                 oPreProcessedFleetLhsEntity.lhsFleetHead.CurrentBranch.Code = oDefaultValues["FTL_FLEET_TO_BRANCH_CODE"];

                oPreProcessedFleetLhsEntity.lhsFleetHead.FinalBranch.Code = oLogisticSessionData.LoginBranch.Code;
                oPreProcessedFleetLhsEntity.lhsFleetHead.CreatedForAccount.Code = oLogisticSessionData.LoginAccount.Code;
                oPreProcessedFleetLhsEntity.lhsFleetHead.CreatedByDept.Code = oLogisticSessionData.LoginDept.Code;
                oPreProcessedFleetLhsEntity.lhsFleetHead.CreatedByUser.Code = oLogisticSessionData.LoginUser.Code;
                oPreProcessedFleetLhsEntity.lhsFleetHead.State.Code = oDefaultValues["LHS_NEW_STATE_CODE"];
                oPreProcessedFleetLhsEntity.lhsFleetHead.Status.Code = oDefaultValues["LHS_NEW_STATUS_CODE"];
                oPreProcessedFleetLhsEntity.lhsFleetHead.LhsType.Code = oDefaultValues["FLEET_LHS_TYPE_CODE"];
            } else {
                oPreProcessedFleetLhsEntity.lhsFleetHead.DataState.DBAction = DBActionState.Update;
                //oPreProcessedFleetLhsEntity.lhsFleetHead.CurrentBranch.Code = oLogisticSessionData.LoginBranch.Code;
               // oPreProcessedFleetLhsEntity.lhsFleetHead.CurrentBranch.Code = oDefaultValues["FTL_FLEET_TO_BRANCH_CODE"];
            }

            aTableObjects = new List<FleetLhsHead>() { oPreProcessedFleetLhsEntity.lhsFleetHead! }.ToArray();
            oSaveSqls.Add("FleetLhsHead",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(FleetLhsHead)),
                        aTableObjects,
                        typeof(FleetLhsHead).GetProperties(), -1)
                    );

            aTableObjects = oPreProcessedFleetLhsEntity.lhsCharges.ToArray();
            oSaveSqls.Add("LhsCharges",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(LhsCharge)),
                        aTableObjects,
                        typeof(LhsCharge).GetProperties(), oPreProcessedFleetLhsEntity.lhsFleetHead.RowId)
                    );

            aTableObjects = oPreProcessedFleetLhsEntity.fleetDieselEntries.ToArray();
            oSaveSqls.Add("FleetDieselEntries",
                        RafaiWFOrmImplementation.getSaveSql(RafaiWFOrmImplementation.getObjectInfo(typeof(FleetDieselEntry)),
                        aTableObjects,
                        typeof(FleetDieselEntry).GetProperties(), oPreProcessedFleetLhsEntity.lhsFleetHead.RowId)
                    );

            aTableObjects = oPreProcessedFleetLhsEntity.lhsAdvances.ToArray();
            oSaveSqls.Add("LhsAdvances",
                        RafaiWFOrmImplementation.getSaveSql(RafaiWFOrmImplementation.getObjectInfo(typeof(LhsAdvance)),
                        aTableObjects,
                        typeof(LhsAdvance).GetProperties(), oPreProcessedFleetLhsEntity.lhsFleetHead.RowId)
                    );

            /* Get LR entity existing or new do all data mapping by void sub method */
            mapLrEntityFromFleetData(ref oPreProcessedFleetLhsEntity, lIsNewDataEntity, oLogisticSessionData, oDefaultValues);

            aTableObjects = new List<LrHead>() { oPreProcessedFleetLhsEntity.lrHead! }.ToArray();
            oSaveSqls.Add("LrHead",
                        RafaiWFOrmImplementation.getSaveSql(RafaiWFOrmImplementation.getObjectInfo(typeof(LrHead)),
                        aTableObjects,
                        typeof(LrHead).GetProperties(), -1)
                    );


            //update lr ops 
            foreach (LrDetail oLrDet in oPreProcessedFleetLhsEntity.lrDetails)
            {
                if (oLrDet.DataState.DBAction == DBActionState.Create)
                {
                    oLrDet.ItemType.Code ="-1";
                    oLrDet.PackingType.Code ="-1";
                    
                }
                //else if (oLrCharge.DataState.DBAction == DBActionState.Update)
                //{
                //    oLrCharge.UpdatedDate = DateTime.Now;
                //    oLrCharge.Chrg_Updatedate = DateTime.Now;
                //}
                //;
            }

            aTableObjects = oPreProcessedFleetLhsEntity.lrDetails.ToArray();
            oSaveSqls.Add("LrDetails",
                        RafaiWFOrmImplementation.getSaveSql(RafaiWFOrmImplementation.getObjectInfo(typeof(LrDetail)),
                        aTableObjects,
                        typeof(LrDetail).GetProperties(), oPreProcessedFleetLhsEntity.lrHead.RowId)
                    );

            /* Set fleet LHS head row id for all new LR charges, also updated dates for update */
            foreach (LrCharge oLrCharge in oPreProcessedFleetLhsEntity.lrCharges) {
                if (oLrCharge.DataState.DBAction == DBActionState.Create) {
                    oLrCharge.FleetLhsHeadRowId = oPreProcessedFleetLhsEntity.lhsFleetHead.RowId;
                    oLrCharge.CreatedDate = DateTime.Now;
                } else if (oLrCharge.DataState.DBAction == DBActionState.Update) {
                    oLrCharge.UpdatedDate = DateTime.Now;
                    oLrCharge.Chrg_Updatedate = DateTime.Now;
                };
            }

            aTableObjects = oPreProcessedFleetLhsEntity.lrCharges.ToArray();
            oSaveSqls.Add("LrCharges",
                        RafaiWFOrmImplementation.getSaveSql(RafaiWFOrmImplementation.getObjectInfo(typeof(LrCharge)),
                        aTableObjects,
                        typeof(LrCharge).GetProperties(), oPreProcessedFleetLhsEntity.lrHead.RowId)
                    );

            /* Get Gdm entity existing or new do all data mapping by void sub method */
            mapGdmEntityFromFleetData(ref oPreProcessedFleetLhsEntity, lIsNewDataEntity, oLogisticSessionData, oDefaultValues);

            ApiLogService.writeApiLog(LogType.Debug, "saveFleetLhsEntityGraphByOrm() Gdm Head", 
                String.Format("{0},{1}", oPreProcessedFleetLhsEntity.gdmHead.GdmId, oPreProcessedFleetLhsEntity.gdmHead.FleetLhsHeadRowId));

            aTableObjects = new List<GdmHead>() { oPreProcessedFleetLhsEntity.gdmHead! }.ToArray();
                oSaveSqls.Add("GdmHead",
                RafaiWFOrmImplementation.getSaveSql(RafaiWFOrmImplementation.getObjectInfo(typeof(GdmHead)),
                aTableObjects,
                typeof(GdmHead).GetProperties(), -1)
            );

            /* Set FKs in GDM details for lr added since only LR one no loop needed, LR head, LR details row ids are ready to use */
            if (lIsNewDataEntity) {
                oPreProcessedFleetLhsEntity.gdmDetails[0].LrHeadRowId = oPreProcessedFleetLhsEntity.lrHead.RowId;
                oPreProcessedFleetLhsEntity.gdmDetails[0].LrDetailsRowId = oPreProcessedFleetLhsEntity.lrDetails[0].RowId;
            }

            aTableObjects = oPreProcessedFleetLhsEntity.gdmDetails.ToArray();
                oSaveSqls.Add("GdmDetails",
                RafaiWFOrmImplementation.getSaveSql(RafaiWFOrmImplementation.getObjectInfo(typeof(GdmDetail)),
                aTableObjects,
                typeof(GdmDetail).GetProperties(), oPreProcessedFleetLhsEntity.gdmHead.RowId)
            );

            /* At end we can get LHS details data */
            if (lIsNewDataEntity) {
                oPreProcessedFleetLhsEntity.lhsDetails = new List<LhsDetail>();
                oPreProcessedFleetLhsEntity.lhsDetails.Add((LhsDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(LhsDetail)));
                oPreProcessedFleetLhsEntity.lhsDetails[0].DataState.DBAction = DBActionState.Create;
                oPreProcessedFleetLhsEntity.lhsDetails[0].LinkedDate = DateTime.Now;
                oPreProcessedFleetLhsEntity.lhsDetails[0].LinkedGdmId.Code = oPreProcessedFleetLhsEntity.gdmHead.RowId.ToString();
                oPreProcessedFleetLhsEntity.lhsDetails[0].LinkingBranch.Code = oLogisticSessionData.LoginBranch.Code;
                oPreProcessedFleetLhsEntity.lhsDetails[0].LinkingUser.Code = oLogisticSessionData.LoginUser.Code;
            } else {
                oPreProcessedFleetLhsEntity.lhsDetails[0].DataState.DBAction = DBActionState.Update;
            }
            aTableObjects = oPreProcessedFleetLhsEntity.lhsDetails.ToArray();
            oSaveSqls.Add("LhsDetails",
                        RafaiWFOrmImplementation.getSaveSql(RafaiWFOrmImplementation.getObjectInfo(typeof(LhsDetail)),
                        aTableObjects,
                        typeof(LhsDetail).GetProperties(), oPreProcessedFleetLhsEntity.lhsFleetHead.RowId)
                    );

            sSaveSql = sSaveSql + oSaveSqls["FleetLhsHead"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["FleetLhsHead"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["FleetLhsHead"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["LhsCharges"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["LhsCharges"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["LhsCharges"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["FleetDieselEntries"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["FleetDieselEntries"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["FleetDieselEntries"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["LhsAdvances"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["LhsAdvances"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["LhsAdvances"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["LrHead"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["LrHead"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["LrHead"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["LrDetails"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["LrDetails"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["LrDetails"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["LrCharges"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["LrCharges"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["LrCharges"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["GdmHead"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["GdmHead"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["GdmHead"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["GdmDetails"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["GdmDetails"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["GdmDetails"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["LhsDetails"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["LhsDetails"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["LhsDetails"].UpdateSql;

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            sPostSaveSql = @"
                    exec lgt_sp_postSaveFleetLhsEntity 
                       @nFleetLhsHeadRowId = {0},
                       @lIsNewLhsEntry = {1},
	                   @nFleetGdmHeadRowId = {2},   
	                   @nFleetLrHeadRowId = {3},   
                       @nLoginBranchRowId = {4},  
                       @sFinancialYear = '{5}',
                       @sFleetLhsJsonEntity = null;";

            sPostSaveSql = String.Format(sPostSaveSql,
                    oPreProcessedFleetLhsEntity.lhsFleetHead.RowId, (lIsNewDataEntity ? "1" : "0"),
                    oPreProcessedFleetLhsEntity.gdmHead.RowId, oPreProcessedFleetLhsEntity.lrHead.RowId,
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear                    
                );
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "saveFleetLhsEntityGraphByOrm() 02", String.Format("Fleet LHS Orm Save End '{0}'", sSaveBlock));
            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock, null);

            return oApiOutputWrap;
        }

        private static Dictionary<string,string> getFleetLhsDefaultValues(LogisticSessionData oLogisticSessionData)
        {
            List<QueryParameter> aQryParameters = new List<QueryParameter>();
            List<List<Hashtable>> aQryResult = null!;
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            try
            {
                aQryResult = RafaiWFOrmImplementation.getSqlQueryResults("lgt_sp_getFleetLhsDefaultData", CommandType.StoredProcedure, aQryParameters, 1);
                if (aQryResult[0].Count > 0) {
                    foreach (Hashtable oEntry in aQryResult[0]) {
                        oRetValue.Add(String.Format("{0}",oEntry["default_item"]), String.Format("{0}", oEntry["default_value"]));
                    }                    
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("getFleetLhsDefaultValues()", oException);
            }           
            
            return oRetValue;
        }

        private static void mapLrEntityFromFleetData(ref FleetLhsEntity oFleetLhsEntity, Boolean lIsNewDataEntity, 
                LogisticSessionData oLogisticSessionData, Dictionary<string, string> oDefaultValues) {
            if (lIsNewDataEntity) {
                oFleetLhsEntity.lrHead = (LrHead)RafaiWFOrmImplementation.getNewDataObject(typeof(LrHead));
                
                oFleetLhsEntity.lrHead.DataState.DBAction = DBActionState.Create;
                oFleetLhsEntity.lrHead.LhsHeadRowId = oFleetLhsEntity.lhsFleetHead.RowId;
                oFleetLhsEntity.lrHead.LrId = Path.GetRandomFileName().Replace(".", "");
                oFleetLhsEntity.lrHead.CreationDate = DateTime.Now;
                oFleetLhsEntity.lrHead.EntryDate = DateTime.Now;
                oFleetLhsEntity.lrHead.CreatedByBranch.Code = oLogisticSessionData.LoginBranch.Code;
                oFleetLhsEntity.lrHead.FromBranch.Code = oLogisticSessionData.LoginBranch.Code;
                oFleetLhsEntity.lrHead.ToBranch.Code = oDefaultValues["FTL_FLEET_TO_BRANCH_CODE"];

                oFleetLhsEntity.lrHead.PaymentType.Code = oFleetLhsEntity.lhsFleetHead.PayType.Code;
                oFleetLhsEntity.lrHead.CreatedForAccount.Code = oLogisticSessionData.LoginAccount.Code;
                oFleetLhsEntity.lrHead.CreatedForBusDept.Code = oLogisticSessionData.LoginDept.Code;
                oFleetLhsEntity.lrHead.GowdownBranch.Code = oLogisticSessionData.LoginGodown.Code;
                oFleetLhsEntity.lrHead.UserCreated.Code = oLogisticSessionData.LoginUser.Code;

                oFleetLhsEntity.lrHead.LrType.Code = oDefaultValues["LR_FLEET_TYPE_CODE"];
                oFleetLhsEntity.lrHead.LrState.Code = oDefaultValues["LR_NEW_STATE_CODE"];
                oFleetLhsEntity.lrHead.OperationalStatus.Code = oDefaultValues["LR_NEW_STATUS_CODE"];
                oFleetLhsEntity.lrHead.CollectionType.Code = oDefaultValues["DIRECT_COLLECTION_CODE"];
                oFleetLhsEntity.lrHead.DeliveryType.Code = oDefaultValues["LOCAL_DELIVERY_CODE"];
                oFleetLhsEntity.lrHead.PayableBy.Code = oDefaultValues["LR_PAYABLE_BILLING_PARTY_CODE"];
                oFleetLhsEntity.lrHead.TransportMode.Code = oDefaultValues["TRANSPORT_MODE_SURFACE_CODE"];
                oFleetLhsEntity.lrHead.Consignor.Code = oDefaultValues["WALK_IN_PARTY_CODE"];
                oFleetLhsEntity.lrHead.Consignee.Code = oDefaultValues["WALK_IN_PARTY_CODE"];

                oFleetLhsEntity.lrDetails = new List<LrDetail>();
                oFleetLhsEntity.lrDetails.Add((LrDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(LrDetail)));
                oFleetLhsEntity.lrDetails[0].PackingType.Code = oDefaultValues["LR_PACKAGING_TYPE_CODE"];               
            }
            else {
                oFleetLhsEntity.lrHead.DataState.DBAction = DBActionState.Update;
                oFleetLhsEntity.lrDetails[0].DataState.DBAction = DBActionState.Update;
            }
            oFleetLhsEntity.lrHead.CurrentBranch.Code = oLogisticSessionData.LoginBranch.Code;
            oFleetLhsEntity.lrHead.ConsignorName = oFleetLhsEntity.lhsFleetHead.ConsignorName;
            oFleetLhsEntity.lrHead.ConsigneeName = oFleetLhsEntity.lhsFleetHead.ConsigneeName;
            oFleetLhsEntity.lrHead.VehicleNo.Code = oFleetLhsEntity.lhsFleetHead.VehicleRtoNo.Code;

            oFleetLhsEntity.lrHead.CollectionArea.Code = oFleetLhsEntity.lhsFleetHead.FromArea.Code;
            oFleetLhsEntity.lrHead.DeliveryArea.Code = oFleetLhsEntity.lhsFleetHead.ToArea.Code;
            oFleetLhsEntity.lrHead.CurrentBranch.Code = oLogisticSessionData.LoginBranch.Code;

            oFleetLhsEntity.lrHead.InvoiceNumber = oFleetLhsEntity.lhsFleetHead.InvoiceNo;
            oFleetLhsEntity.lrHead.InvoiceValue = oFleetLhsEntity.lhsFleetHead.InvoiceAmount;
            oFleetLhsEntity.lrDetails[0].InvoiceNo = oFleetLhsEntity.lhsFleetHead.InvoiceNo;
            oFleetLhsEntity.lrDetails[0].InvoiceAmount = oFleetLhsEntity.lhsFleetHead.InvoiceAmount;

            oFleetLhsEntity.lrDetails[0].ItemDescription = oFleetLhsEntity.lhsFleetHead.ItemDescription;

            oFleetLhsEntity.lrHead.TotalQty = oFleetLhsEntity.lhsFleetHead.Quantity;
            oFleetLhsEntity.lrDetails[0].ItemQty = oFleetLhsEntity.lhsFleetHead.Quantity;

            oFleetLhsEntity.lrHead.TotalWeight = oFleetLhsEntity.lhsFleetHead.LhsWeight;
            oFleetLhsEntity.lrDetails[0].ItemActualWeight = oFleetLhsEntity.lhsFleetHead.LhsWeight;
            oFleetLhsEntity.lrDetails[0].ItemChargedWeight = oFleetLhsEntity.lhsFleetHead.LhsWeight;
            oFleetLhsEntity.lrHead.EwayBillNumber = oFleetLhsEntity.lhsFleetHead.EwayBillNo;
            oFleetLhsEntity.lrDetails[0].EwayBillNumber = oFleetLhsEntity.lhsFleetHead.EwayBillNo;

            ApiLogService.writeApiLog(LogType.Debug, "saveFleet LR Mapping Data 01",
                String.Format("LR DB Action, LHS Row Id, LR Row Id, From Area, To Area {0},{1},{2},{3},{4}", oFleetLhsEntity.lrHead.DataState.DBAction, oFleetLhsEntity.lrHead.LhsHeadRowId,
                oFleetLhsEntity.lrHead.RowId, oFleetLhsEntity.lrHead.CollectionArea.Code, oFleetLhsEntity.lrHead.DeliveryArea.Code)
                );
        }

        private static void mapGdmEntityFromFleetData(ref FleetLhsEntity oFleetLhsEntity, Boolean lIsNewDataEntity, 
                LogisticSessionData oLogisticSessionData, Dictionary<string, string> oDefaultValues) {
            if (lIsNewDataEntity) {
                oFleetLhsEntity.gdmHead = (GdmHead)RafaiWFOrmImplementation.getNewDataObject(typeof(GdmHead));

                oFleetLhsEntity.gdmHead.FleetLhsHeadRowId = oFleetLhsEntity.lhsFleetHead.RowId;
                oFleetLhsEntity.gdmHead.GdmId = Path.GetRandomFileName().Replace(".", "");
                oFleetLhsEntity.gdmHead.GdmType.Code = oDefaultValues["GDM_TYPE_CODE"];
                oFleetLhsEntity.gdmHead.VmType.Code = oDefaultValues["GDM_TYPE_CODE"];
               // oFleetLhsEntity.gdmHead.CreatedDate = String.Format("{0:yyyy}/{1:MM}/{2:dd}", DateTime.Now, DateTime.Now, DateTime.Now);
                oFleetLhsEntity.gdmHead.CreatedDate = DateTime.UtcNow;

                oFleetLhsEntity.gdmHead.EntryDate = DateTime.Now;
                oFleetLhsEntity.gdmHead.GdmState.Code = oDefaultValues["GDM_STATE_CODE"];
                oFleetLhsEntity.gdmHead.GdmStatus.Code = oDefaultValues["GDM_STATUS_CODE"];            
                oFleetLhsEntity.gdmHead.FromBranch.Code = oLogisticSessionData.LoginBranch.Code;
                oFleetLhsEntity.gdmHead.CreatedByBranch.Code = oLogisticSessionData.LoginBranch.Code;
                //oFleetLhsEntity.gdmHead.ToBranch.Code = oDefaultValues["FTL_FLEET_TO_BRANCH_CODE"];
                oFleetLhsEntity.gdmHead.ToBranch.Code = oLogisticSessionData.LoginBranch.Code;
                oFleetLhsEntity.gdmHead.CreatedForAccount.Code = oLogisticSessionData.LoginAccount.Code;
                oFleetLhsEntity.gdmHead.CreatedByDept.Code = oLogisticSessionData.LoginDept.Code;
                oFleetLhsEntity.gdmHead.CreatedByUser.Code = oLogisticSessionData.LoginUser.Code;

                oFleetLhsEntity.gdmDetails = new List<GdmDetail>();
                oFleetLhsEntity.gdmDetails.Add((GdmDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(GdmDetail)));
            } else {
                oFleetLhsEntity.gdmDetails[0].DataState.DBAction = DBActionState.Update;
            }
            oFleetLhsEntity.gdmHead.VehicleRtoNo.Code = oFleetLhsEntity.lhsFleetHead.VehicleRtoNo.Code;
            oFleetLhsEntity.gdmHead.VehicleVendor.Code = oFleetLhsEntity.lhsFleetHead.VehicleVendor.Code;
            oFleetLhsEntity.gdmHead.VehicleType.Code = oFleetLhsEntity.lhsFleetHead.VehicleType.Code;
            oFleetLhsEntity.gdmHead.VehicleNature.Code = oFleetLhsEntity.lhsFleetHead.VehicleNature.Code;
            oFleetLhsEntity.gdmHead.VehicleNo = oFleetLhsEntity.lhsFleetHead.VehicleRtoNo.Text;

            oFleetLhsEntity.gdmHead.GdmWeight = oFleetLhsEntity.lhsFleetHead.LhsWeight;
            oFleetLhsEntity.gdmHead.Remarks = oFleetLhsEntity.lhsFleetHead.Remarks;
            oFleetLhsEntity.gdmHead.ToBranch.Code = oFleetLhsEntity.lhsFleetHead.FinalBranch.Code;
            oFleetLhsEntity.gdmDetails[0].LrItemQty = oFleetLhsEntity.lhsFleetHead.Quantity;
        }
    }
}
