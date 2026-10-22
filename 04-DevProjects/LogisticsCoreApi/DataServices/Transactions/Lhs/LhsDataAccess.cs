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
//using System.Text.Json;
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
using SIM_TRACKING_API_INTEGRATION;

namespace LogisticsCoreApi.DataServices.Transactions.Lhs
{
    public class LhsDataAccess
    {
        public static Dictionary<string, string> getLhsList(string sLhsViewListSearchParms, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            Dictionary<string, string>? oLhsViewListSearchParms = new Dictionary<string, string>();
            Dictionary<string, string>? oRetValue = new Dictionary<string, string>();
            string sUmbrellaSearchText = ""; Boolean lIsShowOpenLhsList = false; Boolean lIsPageLoadApiCall = false;
            DateTime? fromDate = null;
            DateTime? toDate = null;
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
                if (oLhsViewListSearchParms.ContainsKey("fromDate") &&
            DateTime.TryParse(oLhsViewListSearchParms["fromDate"], out DateTime fd))
                {
                    fromDate = fd;
                }

                if (oLhsViewListSearchParms.ContainsKey("toDate") &&
                    DateTime.TryParse(oLhsViewListSearchParms["toDate"], out DateTime td))
                {
                    toDate = td;
                }


                ApiLogService.writeApiLog(LogType.Debug, "getLhsList() 02", String.Format("{0},{1},{2},{3}", oLogisticSessionData.LoginBranch.Code, sUmbrellaSearchText, lIsShowOpenLhsList, lIsPageLoadApiCall));

                if (lIsPageLoadApiCall)
                {
                    oRetValue.Add("AppVariables", AppDataAccess.getAppVariables("LGT_VIEWLIST_ADDLHS_OPTIONS"));
                    oRetValue.Add("DropdownList", JsonConvert.SerializeObject(UtilityDataAccess.getPageDropdownLists("LHS_TYPE")));
                }

                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getLhsList", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.CommandTimeout = 500;
                        oSqlCmd.Parameters.AddWithValue("@nLoginBranch", oLogisticSessionData.LoginBranch.Code);
                        oSqlCmd.Parameters.AddWithValue("@sUmbrellaSearchText", sUmbrellaSearchText);
                        oSqlCmd.Parameters.AddWithValue("@lIsShowOpenLhsList", lIsShowOpenLhsList);
                        oSqlCmd.Parameters.AddWithValue("@fromDate", (object?)fromDate ?? DBNull.Value);
                        oSqlCmd.Parameters.AddWithValue("@toDate", (object?)toDate ?? DBNull.Value);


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


        public static Dictionary<string, string> getLhsListAdvance(string sLhsViewListSearchParms, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            Dictionary<string, string>? oLhsViewListSearchParms = new Dictionary<string, string>();
            Dictionary<string, string>? oRetValue = new Dictionary<string, string>();
            string sUmbrellaSearchText = ""; Boolean lIsShowOpenLhsList = false; Boolean lIsPageLoadApiCall = false;
            DateTime? fromDate = null;
            DateTime? toDate = null;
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
                if (oLhsViewListSearchParms.ContainsKey("fromDate") &&
            DateTime.TryParse(oLhsViewListSearchParms["fromDate"], out DateTime fd))
                {
                    fromDate = fd;
                }

                if (oLhsViewListSearchParms.ContainsKey("toDate") &&
                    DateTime.TryParse(oLhsViewListSearchParms["toDate"], out DateTime td))
                {
                    toDate = td;
                }


                ApiLogService.writeApiLog(LogType.Debug, "getLhsList() 02", String.Format("{0},{1},{2},{3}", oLogisticSessionData.LoginBranch.Code, sUmbrellaSearchText, lIsShowOpenLhsList, lIsPageLoadApiCall));

                if (lIsPageLoadApiCall)
                {
                    oRetValue.Add("AppVariables", AppDataAccess.getAppVariables("LGT_VIEWLIST_ADDLHS_OPTIONS"));
                    oRetValue.Add("DropdownList", JsonConvert.SerializeObject(UtilityDataAccess.getPageDropdownLists("LHS_TYPE")));
                }

                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getLhsListAdvance", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.CommandTimeout = 500;
                        oSqlCmd.Parameters.AddWithValue("@nLoginBranch", oLogisticSessionData.LoginBranch.Code);
                        oSqlCmd.Parameters.AddWithValue("@sUmbrellaSearchText", sUmbrellaSearchText);
                        oSqlCmd.Parameters.AddWithValue("@lIsShowOpenLhsList", lIsShowOpenLhsList);
                        oSqlCmd.Parameters.AddWithValue("@fromDate", (object?)fromDate ?? DBNull.Value);
                        oSqlCmd.Parameters.AddWithValue("@toDate", (object?)toDate ?? DBNull.Value);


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


        public static Dictionary<string, string> getLhsEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));
            oRetValue.Add("LhsEmptyRecords", JsonConvert.SerializeObject(getLhsEmptyRecords(oLogisticSessionData, oDropdownListData)));
            oRetValue.Add("LhsDataEntity", JsonConvert.SerializeObject(getLhsEntityGraph(nEntityRowId, oLogisticSessionData)));

            return oRetValue;
        }

        private static Dictionary<string, string> getLhsEmptyRecords(LogisticSessionData oLogisticSessionData, Dictionary<string, List<AppDropdownListElement>> oDropdownListData)
        {
            LhsDetail oLhsDetail = (LhsDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(LhsDetail));
            LhsAdvance oLhsAdvance = (LhsAdvance)RafaiWFOrmImplementation.getNewDataObject(typeof(LhsAdvance));
            LhsRoute oLhsRoute = (LhsRoute)RafaiWFOrmImplementation.getNewDataObject(typeof(LhsRoute));

            AppDropdownListElement oAppDropdownListElement = new AppDropdownListElement();
            Dictionary<string, string> oLhsEmptyRecords = new Dictionary<string, string>();

            oLhsEmptyRecords.Add("LhsDetail", JsonConvert.SerializeObject(oLhsDetail));

            oLhsAdvance.PayableAtBranch.Code = oLogisticSessionData.LoginBranch.Code;
            oLhsAdvance.PayableAtBranch.Text = oLogisticSessionData.LoginBranch.Text;
            oLhsEmptyRecords.Add("LhsAdvance", JsonConvert.SerializeObject(oLhsAdvance));

            oAppDropdownListElement = UtilityDataAccess.getAppDropdownListElementByRefText(oDropdownListData, "LHS_ROUTE_STATUS", "DISPATCHED");
            oLhsRoute.RouteStatus.Code = oAppDropdownListElement.Code;
            oLhsRoute.RouteStatus.Text = oAppDropdownListElement.Text;

            oLhsRoute.RouteAddressBranch.Code = oLogisticSessionData.LoginBranch.Code;
            oLhsRoute.RouteAddressBranch.Text = oLogisticSessionData.LoginBranch.Text;
            oLhsEmptyRecords.Add("LhsRoute", JsonConvert.SerializeObject(oLhsRoute));

            return oLhsEmptyRecords;
        }

        /* 
         * LHS get empty or existing data entity. The method gets called (a) Page load method above (b) post save reload data back to UI 
         */
        private static LhsEntity getLhsEntityGraph(int nEntityRowId, LogisticSessionData oLogisticSessionData)
        {
            LhsEntity oLhsEntity = new LhsEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            AppDropdownListElement oAppDropdownListElement = new AppDropdownListElement();
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = new Dictionary<string, List<AppDropdownListElement>>();

            try
            {
                if (nEntityRowId < 0)
                {
                    oLhsEntity.lhsHead = (LhsHead)RafaiWFOrmImplementation.getNewDataObject(typeof(LhsHead));
                    oLhsEntity.lhsHead.CreatedDate = DateTime.Now;
                    oLhsEntity.lhsHead.EntryDate = DateTime.Now;

                    oDropdownListData = UtilityDataAccess.getPageDropdownLists("LHS_STATE,LHS_STATUS,GDM_TYPE,LHS_DEMAND_STATUS");
                    oAppDropdownListElement = UtilityDataAccess.getAppDropdownListElementByRefText(oDropdownListData, "LHS_STATE", "NEW_LHS");
                    oLhsEntity.lhsHead.State.Code = oAppDropdownListElement.Code;
                    oLhsEntity.lhsHead.State.Text = oAppDropdownListElement.Text;

                    oAppDropdownListElement = UtilityDataAccess.getAppDropdownListElementByRefText(oDropdownListData, "LHS_STATUS", "INITIATED");
                    oLhsEntity.lhsHead.Status.Code = oAppDropdownListElement.Code;
                    oLhsEntity.lhsHead.Status.Text = oAppDropdownListElement.Text;

                    oAppDropdownListElement = UtilityDataAccess.getAppDropdownListElementByRefText(oDropdownListData, "GDM_TYPE", "REGULAR_GDM");
                    oLhsEntity.lhsHead.LoadType.Code = oAppDropdownListElement.Code;
                    oLhsEntity.lhsHead.LoadType.Text = oAppDropdownListElement.Text;

                    oAppDropdownListElement = UtilityDataAccess.getAppDropdownListElementByRefText(oDropdownListData, "LHS_DEMAND_STATUS", "NOT_RAISED");
                    oLhsEntity.lhsHead.DemandStatus.Code = oAppDropdownListElement.Code;
                    oLhsEntity.lhsHead.DemandStatus.Text = oAppDropdownListElement.Text;
                }

                /* Read either just empty lhs charges (nEntityRowId < 0) or whole entity (nEntityRowId > 0) */
                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getLhsEntityGraph", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);
                        oSqlCmd.Parameters.AddWithValue("@nLoginBranchRowId", Int32.Parse(oLogisticSessionData.LoginBranch.Code!));

                        oSqlConn.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();

                        if (nEntityRowId < 0)
                        {
                            aDataObjects = new List<object>();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LhsCharge), typeof(LhsCharge).GetProperties(), oSqlReader);
                            oLhsEntity.lhsCharges = aDataObjects.Cast<LhsCharge>().ToList();
                            foreach (LhsCharge oLhsCharge in oLhsEntity.lhsCharges)
                            {
                                oLhsCharge.DataState.DBAction = DBActionState.Create;
                            }

                            oLhsEntity.lhsDetails = new List<LhsDetail>();
                            oLhsEntity.lhsAdvances = new List<LhsAdvance>();
                            oLhsEntity.lhsRoutes = new List<LhsRoute>();

                            ApiLogService.writeApiLog(LogType.Debug, "getLhsEntityGraph() 01", String.Format("New LHS entity {0} {1} {2}", nEntityRowId, oLogisticSessionData.LoginBranch.Code!, aDataObjects.Count));

                        }
                        else
                        {
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LhsHead), typeof(LhsHead).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                oLhsEntity.lhsHead = (LhsHead)aDataObjects[0];
                            }
                    //        ApiLogService.writeApiLog(LogType.Debug, "getLhsEntityGraph() 01", String.Format("Existing LHS entity {0} {1} {2}", nEntityRowId, oLogisticSessionData.LoginBranch.Code!, oLhsEntity.lhsHead.IsDisableModify));

                            // Read 2nd result i.e. lhsDetails
                            if (oSqlReader.NextResult())
                            {
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LhsDetail), typeof(LhsDetail).GetProperties(), oSqlReader);
                                oLhsEntity.lhsDetails = aDataObjects.Cast<LhsDetail>().ToList();
                            }

                            // Read 3nd result i.e. lhsCharges
                            if (oSqlReader.NextResult())
                            {
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LhsCharge), typeof(LhsCharge).GetProperties(), oSqlReader);
                                oLhsEntity.lhsCharges = aDataObjects.Cast<LhsCharge>().ToList();
                                foreach (LhsCharge oLhsCharge in oLhsEntity.lhsCharges)
                                {
                                    if (oLhsCharge.RowId < 0) { oLhsCharge.DataState.DBAction = DBActionState.Create; }
                                }
                            }

                            // Read 4th result i.e. lhsAdvances
                            if (oSqlReader.NextResult())
                            {
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LhsAdvance), typeof(LhsAdvance).GetProperties(), oSqlReader);
                                oLhsEntity.lhsAdvances = aDataObjects.Cast<LhsAdvance>().ToList();
                            }

                            // Read 5th result i.e. lhsRoutes
                            if (oSqlReader.NextResult())
                            {
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LhsRoute), typeof(LhsRoute).GetProperties(), oSqlReader);
                                oLhsEntity.lhsRoutes = aDataObjects.Cast<LhsRoute>().ToList();
                            }
                        }
                        oSqlConn.Close();
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getLhsEntityGraph()", oException);
            }
            ApiLogService.writeApiLog(LogType.Debug, "getLhsEntityGraph() 02", JsonConvert.SerializeObject(oLhsEntity));
            return oLhsEntity;
        }

        public static ApiOutputWrap getNewLhsEntityGraph(CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            oRetResponse.DataOutPackets.Add("StatusMsg", "New LHS entry loaded on screen, please enter data and save");
            oRetResponse.DataOutPackets.Add("DataEntity", JsonConvert.SerializeObject(getLhsEntityGraph(-1, oLogisticSessionData)));

            return oRetResponse;
        }

        public static Dictionary<string, string> applyLhsPurchaseContract(string sApplyContractParms, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            Dictionary<string, string>? oApplyContractParms = JsonConvert.DeserializeObject<Dictionary<string, string>>(sApplyContractParms);

            List<object> aDataObjects = new List<object>();

            LhsApplyContract oLhsApplyContract = new LhsApplyContract(); ApplyContractInfo oApplyContractInfo = new ApplyContractInfo();
            List<LhsApplyContractCharge> aLhsApplyContractCharge = new List<LhsApplyContractCharge>();
            LhsApplyContractResult oLhsApplyContractResult = new LhsApplyContractResult();

            SqlDataReader oSqlReader = null!; string sContractId = "";
            ApiLogService.writeApiLog(LogType.Debug, "applyLhsPurchaseContract 01", JsonConvert.SerializeObject(oApplyContractParms));

            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            {
                using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_ApplyLhsPurchaseContract", oSqlConn))
                {
                    oSqlCmd.CommandType = CommandType.StoredProcedure;
                    oSqlCmd.Parameters.AddWithValue("@nCallingContext", 0);
                    oSqlCmd.Parameters.AddWithValue("@sLoadTypeRefText", "REGULAR_GDM");
                    oSqlCmd.Parameters.AddWithValue("@nVehicleNoRowId", oApplyContractParms["VehicleNoRowId"]);
                    oSqlCmd.Parameters.AddWithValue("@nVehicleVendorRowId", oApplyContractParms["VehicleNoRowId"]);
                    oSqlCmd.Parameters.AddWithValue("@nFromBranchRowId", oApplyContractParms["FromBranchRowId"]);
                    //oSqlCmd.Parameters.AddWithValue("@nToBranchRowId", -1);
                    oSqlCmd.Parameters.AddWithValue("@nToBranchRowId", oApplyContractParms["ToBranchRowId"]);
                    oSqlCmd.Parameters.AddWithValue("@nFromCityRowId", -1);
                    oSqlCmd.Parameters.AddWithValue("@nToCityRowId", -1);
                    oSqlCmd.Parameters.AddWithValue("@sLhsDate", oApplyContractParms["LhsDate"]);
                    oSqlCmd.Parameters.AddWithValue("@nLhsDistance", 0);
                    oSqlCmd.Parameters.AddWithValue("@nLhsWeight", 0);
                    oSqlConn.Open();
                    oSqlReader = oSqlCmd.ExecuteReader();

                    aDataObjects = new List<object>();
                    aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LhsApplyContract), typeof(LhsApplyContract).GetProperties(), oSqlReader);
                    oLhsApplyContractResult.lhsAppliedContract = aDataObjects.Count > 0 ? (LhsApplyContract)aDataObjects[0] : new LhsApplyContract();

                    ApiLogService.writeApiLog(LogType.Debug, "applyLhsPurchaseContract 02-01", String.Format("{0}", aDataObjects.Count));

                    if (oSqlReader.NextResult())
                    {
                        aDataObjects = new List<object>();
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LhsApplyContractCharge), typeof(LhsApplyContractCharge).GetProperties(), oSqlReader);
                        oLhsApplyContractResult.lhsApplyContractCharges = aDataObjects.Cast<LhsApplyContractCharge>().ToList();
                        ApiLogService.writeApiLog(LogType.Debug, "applyLhsPurchaseContract 02-02", String.Format("{0}", aDataObjects.Count));
                    }
                    if (aDataObjects.Count > 0)
                    {
                        sContractId = oLhsApplyContractResult.lhsAppliedContract.AppliedContract.Text!;
                    }
                    else
                    {
                        sContractId = "No Contract";
                    }

                    if (oSqlReader.NextResult())
                    {
                        aDataObjects = new List<object>();
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(ApplyContractInfo), typeof(ApplyContractInfo).GetProperties(), oSqlReader);
                        oLhsApplyContractResult.lhsAppliedContractInfo = (ApplyContractInfo)aDataObjects[0];
                        ApiLogService.writeApiLog(LogType.Debug, "applyLhsPurchaseContract 02-03", String.Format("{0}", aDataObjects.Count));
                    }
                    oRetValue.Add("NoOfContractsFound", String.Format("{0}", oLhsApplyContractResult.lhsAppliedContractInfo.HowManyContracts));
                    oRetValue.Add("applyLhsPurchaseContract", JsonConvert.SerializeObject(oLhsApplyContractResult));
                    oRetValue.Add("StatusMsg", String.Format("LHS purchase contract applied '{0}', found '{1}' charges",
                            sContractId, oLhsApplyContractResult.lhsApplyContractCharges.Count));
                    ApiLogService.writeApiLog(LogType.Debug, "applyLhsPurchaseContract 03", JsonConvert.SerializeObject(oRetValue));
                }
                oSqlConn.Close();
            }
            return oRetValue;
        }

        public static ApiOutputWrap getNewLhsEntryRouteData(string sRouteDataSpec, CoreSessionData oCoreSessionData)
        {
            List<object> aDataObjects = new List<object>(); List<LhsRoute> aLhsRoutes = new List<LhsRoute>();
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            Dictionary<string, string>? oNewLhsEntryRouteParms = JsonConvert.DeserializeObject<Dictionary<string, string>>(sRouteDataSpec);

            SqlDataReader oSqlReader = null!;
            int nFromBranchRowId = Int32.Parse(oNewLhsEntryRouteParms["FromBranchRowId"]);
            int nFinalBranchRowId = Int32.Parse(oNewLhsEntryRouteParms["FinalBranchRowId"]);

            ApiLogService.writeApiLog(LogType.Debug, "getNewLhsEntryRouteData 01", String.Format("Parms {0} {1}", nFromBranchRowId, nFinalBranchRowId));

            try
            {
                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getNewLhsEntryRouteData", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@nFromBranchRowId", nFromBranchRowId);
                        oSqlCmd.Parameters.AddWithValue("@nFinalBranchRowId", nFinalBranchRowId);
                        oSqlCmd.Parameters.AddWithValue("@nLhsHeadRowId", 0);

                        oSqlConn.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();

                        aDataObjects = new List<object>();
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LhsRoute), typeof(LhsRoute).GetProperties(), oSqlReader);
                        aLhsRoutes = aDataObjects.Cast<LhsRoute>().ToList();
                        foreach (LhsRoute oLhsRoute in aLhsRoutes)
                        {
                            oLhsRoute.DataState.DBAction = DBActionState.Create;
                        }
                        oRetValue.Add("NewLhsEntryRouteData", JsonConvert.SerializeObject(aLhsRoutes));
                        oRetValue.Add("StatusMsg", String.Format("Found '{0}' routes configured for final selected branch", aDataObjects.Count));
                        oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetValue };
                        ApiLogService.writeApiLog(LogType.Debug, "getNewLhsEntryRouteData 02", String.Format("List Result {0} {1}", aDataObjects.Count, nFinalBranchRowId));
                    }
                    oSqlConn.Close();
                }
            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** getNewLhsEntryRouteData() Exception Info **", oException.Message);

                oRetValue.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = "Error occured in getting configured routes", DataOutPackets = oRetValue };
                ApiLogService.writeExceptionApiLog("getNewLhsEntryRouteData()", oException);
            }

            return oRetResponse;
        }

        public static ApiOutputWrap getGstCalculationData(string sGstParams)
        {
            List<object> aDataObjects = new List<object>(); GstTaxDetails oGstTaxDetails = new GstTaxDetails();
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            Dictionary<string, string>? oGstParams = JsonConvert.DeserializeObject<Dictionary<string, string>>(sGstParams);

            SqlDataReader oSqlReader = null!;
            int nVendorRowId = Int32.Parse(oGstParams["VendorRowId"]);
            int nFromBranchRowId = Int32.Parse(oGstParams["FromBranchRowId"]);
            int nToBranchRowId = Int32.Parse(oGstParams["ToBranchRowId"]);

            try
            {
                ApiLogService.writeApiLog(LogType.Debug, "getGstCalculationData 01",
                    String.Format("Parms {0} {1} {2}", nVendorRowId, nFromBranchRowId, nToBranchRowId));

                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getGstCalculationData", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@nVendorRowId", nVendorRowId);
                        oSqlCmd.Parameters.AddWithValue("@nFromBranchRowId", nFromBranchRowId);
                        oSqlCmd.Parameters.AddWithValue("@nToBranchRowId", nToBranchRowId);

                        oSqlConn.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();

                        aDataObjects = new List<object>();
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(GstTaxDetails), typeof(GstTaxDetails).GetProperties(), oSqlReader);
                        if (aDataObjects.Count > 0)
                        {
                            oGstTaxDetails = aDataObjects.Cast<GstTaxDetails>().ToList()[0];
                        }
                        oRetValue.Add("GstCalculationData", JsonConvert.SerializeObject(oGstTaxDetails));
                        oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetValue };
                    }
                    oSqlConn.Close();
                }
                ApiLogService.writeApiLog(LogType.Debug, "getGstCalculationData 02",
                    String.Format("Parms {0}\n{1}", nVendorRowId, JsonConvert.SerializeObject(oGstTaxDetails)));
            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** getNewLhsEntryRouteData() Exception Info **", oException.Message);

                oRetValue.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = "Error occured in getting configured routes", DataOutPackets = oRetValue };
                ApiLogService.writeExceptionApiLog("getNewLhsEntryRouteData()", oException);
            }
            return oRetResponse;
        }

        public static ApiOutputWrap saveLhsEntityGraphMain(string sUserEntryLhsEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveLhsData = new Dictionary<string, string>();

            LhsEntity? oUserEntryLhsEntity = null;
            LhsEntity? oSavedLhsEntity = null;
            string sStatusMsg = "";
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewLhsEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryLhsEntity = JsonConvert.DeserializeObject<LhsEntity>(sUserEntryLhsEntityGraph);
                lIsNewLhsEntry = (oUserEntryLhsEntity.lhsHead.DataState.DBAction == DBActionState.Create) ? true : false;

                ApiLogService.writeApiLog(LogType.Debug, "saveLhsEntityGraphMain() 01", JsonConvert.SerializeObject(oUserEntryLhsEntity));

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  
                oRetResponse = managePreSaveValidations(oUserEntryLhsEntity, lIsNewLhsEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (lIsNewLhsEntry) ?
                        "New Lhs Entry created successfully with Lhs No as '{0}'." :
                        "Existing Lhs Entry with No '{0}' saved successfully.";

                    oPreSaveLhsData = managePreSaveLhsData(oUserEntryLhsEntity!, lIsNewLhsEntry, oLogisticSessionData);
                    if (oPreSaveLhsData.ContainsKey("GdmNotInRoute"))
                    {
                        oRetData.Add("StatusMsg", oPreSaveLhsData["GdmNotInRoute"]);
                        return new ApiOutputWrap() { Result = -1, ErrorMsg = oPreSaveLhsData["GdmNotInRoute"], DataOutPackets = oRetData };
                    }
                    oSavedLhsEntity = saveLhsEntityGraphByOrm(oUserEntryLhsEntity!, oPreSaveLhsData, oLogisticSessionData);

                    oRetData.Add("DocRowId", String.Format("{0}", oSavedLhsEntity.lhsHead.RowId));
                    oRetData.Add("DocEntityId", oSavedLhsEntity.lhsHead.LhsNo!);
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedLhsEntity.lhsHead.LhsNo!));
                    //TraqoApiRajK trip = new TraqoApiRajK();

                   // TripCreateAPI.CreateTrip(oSavedLhsEntity.lhsHead.LhsNo);

                    if (lIsNewLhsEntry)
                    {
                        if (oSavedLhsEntity.lhsHead.IsCreateTripId == 1)
                        {
                        try
                        {
                            TripCreateAPI.CreateTrip(oSavedLhsEntity.lhsHead.LhsNo);

                        }
                        catch (Exception ex)
                        {
                            throw new Exception("Error during Create TripId for lhs: " + oSavedLhsEntity.lhsHead.LhsNo + " - " + ex.Message, ex);

                        }

                        }

                            oRetData.Add("DataEntity", JsonConvert.SerializeObject(getLhsEntityGraph(-1, oLogisticSessionData)));
                    }
                    else
                    {
                        oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedLhsEntity));
                    }
                    oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
                }
            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** saveLhsEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("saveLhsEntityGraphMain()", oException);
            }
            return oRetResponse;
        }


        //public static ApiOutputWrap SaveLhsEntityGraphMain2(string lhsNo, CoreSessionData oCoreSessionData)
        //{
        //    ApiOutputWrap oRetResponse = new ApiOutputWrap();

        //    try
        //    {
        //        // Call the existing API method using lhs_no
        //        object oRes = new object();
        //        oRes = TripCreateAPI.CreateTrip(lhsNo);


        //    }
        //    catch (Exception ex)
        //    {
        //        // Capture any errors
        //        //oRetResponse.Status = "Error";
        //       // oRetResponse.Result = $"Error while sending trip details: {ex.Message}";
        //    }

        //    return oRetResponse;
        //}
        public static ApiOutputWrap SaveLhsEntityGraphMain2(string lhsNo, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();

            try
            {
                var oRes = TripCreateAPI.CreateTrip(lhsNo);

                if (oRes is bool result && result == true)
                {
                    oRetData.Add("StatusMsg", $"Trip generated successfully for LHS No: {lhsNo}");
                    oRetResponse = new ApiOutputWrap()
                    {
                        Result = 1,
                        ErrorMsg = "",
                        DataOutPackets = oRetData
                    };
                }
                else
                {
                    oRetData.Add("StatusMsg", $"Trip not generated for LHS No: {lhsNo}");
                    oRetResponse = new ApiOutputWrap()
                    {
                        Result = 0,
                        ErrorMsg = "Trip not generated",
                        DataOutPackets = oRetData
                    };
                }
            }
            catch (Exception ex)
            {
                oRetData.Add("StatusMsg", $"Error while generating trip for LHS No: {lhsNo}. {ex.Message}");
                oRetResponse = new ApiOutputWrap()
                {
                    Result = -1,
                    ErrorMsg = ex.Message,
                    DataOutPackets = oRetData
                };
            }

            return oRetResponse;
        }



        private static ApiOutputWrap managePreSaveValidations(LhsEntity oUserEntryLhsEntity, Boolean lIsNewGdm, LogisticSessionData oLogisticSessionData)
        {
            ApiOutputWrap oResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() };

            string sMessage = "";
            DateTime dCreateDate = DateTime.Parse(oUserEntryLhsEntity.lhsHead.CreatedDate.ToString()).Date;
            DateTime dPayDate;
            foreach (LhsAdvance oAdvance in oUserEntryLhsEntity.lhsAdvances!)
            {
                //DateTime.TryParse(oAdvance.PayDate.SqlValue,out dPayDate);
                //dPayDate = dPayDate.Date;

                dPayDate = DateTime.ParseExact(oAdvance.PayDate.EntryValue!, oAdvance.PayDate.EntryFormat!, CultureInfo.InvariantCulture);
                //ApiLogService.writeApiLog(LogType.Debug, "managePreSaveValidations 01", String.Format("{0} {1} {2}", dCreateDate, oAdvance.PayDate.SqlValue, dPayDate));

                if (dPayDate < dCreateDate)
                {
                    sMessage = "Advance date should be greater than or equal to LHS Date.";
                }
                else if (dPayDate > DateTime.Now.Date)
                {
                    sMessage = "Advance date should not be future Date.";
                }

                if (sMessage.Length > 0) { oResponse.Result = -1; oResponse.ErrorMsg = sMessage; break; }

            }
            
                string nLoginBranch = oLogisticSessionData.LoginBranch.Code;
                string nVehicleId = oUserEntryLhsEntity.lhsHead.VehicleRtoNo.Code;
            if(oUserEntryLhsEntity.lhsHead.RowId <= 0 || oUserEntryLhsEntity.lhsHead.PriviousRtoNo != oUserEntryLhsEntity.lhsHead.VehicleRtoNo.Text) { 
                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_isvehiclereadytoload", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@sLoginBranch", nLoginBranch);
                        oSqlCmd.Parameters.AddWithValue("@sRtoNo", nVehicleId);

                        try
                        {
                            oSqlConn.Open();
                            using (SqlDataReader reader = oSqlCmd.ExecuteReader())
                            {
                                if (reader.Read())
                                {
                                    string rtoNo = reader["rto_no"]?.ToString();
                                    string lhsNo = reader["LhsNo"]?.ToString();
                                    string branchName = reader["BranchName"]?.ToString();
                                    string statusName = reader["VehicleStatus"]?.ToString();

                                    oResponse.Result = -1;
                                    oResponse.ErrorMsg = $"Selected RTO No '{rtoNo}' is already used in LHS '{lhsNo}' and is marked '{statusName}' at branch '{branchName}'. Please unload the vehicle before reuse.";
                                    return oResponse;
                                }
                            }
                        }
                        catch (SqlException ex)
                        {
                            throw new Exception("Error during vehicle readiness validation: " + ex.Message);
                        }
                    }
                
            }

            }
            return oResponse;
        }

        private static Dictionary<string, string> managePreSaveLhsData(LhsEntity oUserEntryLhsEntity, Boolean lIsNewLhsEntry, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            string sAddedGdmRowIds = ""; string sDeletedGdmRowIds = ""; double dLhsWeight = 0;
            List<string> aAddedGdmRowIds = new List<string>(); List<string> aDeletedGdmRowIds = new List<string>();
            List<LhsCharge> aNonZeroAmountCharges = new List<LhsCharge>();
            DateTime oAdvanceDate = DateTime.Now;

            if (lIsNewLhsEntry)
            {
                oUserEntryLhsEntity.lhsHead.OriginalBranch.Code = oLogisticSessionData.LoginBranch.Code;
                oUserEntryLhsEntity.lhsHead.CurrentBranch.Code = oLogisticSessionData.LoginBranch.Code;
                oUserEntryLhsEntity.lhsHead.CreatedByUser.Code = oLogisticSessionData.LoginUser.Code;
                oUserEntryLhsEntity.lhsHead.CreatedForAccount.Code = oLogisticSessionData.LoginAccount.Code;
                oUserEntryLhsEntity.lhsHead.CreatedByDept.Code = oLogisticSessionData.LoginDept.Code;
            }
            else
            {
                oUserEntryLhsEntity.lhsHead.DataState.DBAction = DBActionState.Update;
            }

            foreach (LhsCharge oLhsCharge in oUserEntryLhsEntity.lhsCharges!)
            {
                //ApiLogService.writeApiLog(LogType.Debug, "Charges data flag checking 01", String.Format("{0} {1} {2}", oLhsCharge.ChargeCode, oLhsCharge.DataState.DBAction, oLhsCharge.Amount));
                if (oLhsCharge.ChargeCode == "BAL")
                {
                    if ((oLhsCharge.Amount != oUserEntryLhsEntity.lhsHead.BalanceAmount) && (oLhsCharge.DataState.DBAction == DBActionState.Read))
                    {
                        oLhsCharge.DataState.DBAction = DBActionState.Update;
                    }
                    oLhsCharge.Amount = oUserEntryLhsEntity.lhsHead.BalanceAmount;

                }
                else if (oLhsCharge.ChargeCode == "ADV")
                {
                    if ((oLhsCharge.Amount != oUserEntryLhsEntity.lhsHead.TotalAdvance) && (oLhsCharge.DataState.DBAction == DBActionState.Read))
                    {
                        oLhsCharge.DataState.DBAction = DBActionState.Update;
                    }
                    oLhsCharge.Amount = oUserEntryLhsEntity.lhsHead.TotalAdvance;
                }
                else if (oLhsCharge.ChargeCode == "TDS")
                {
                    if ((oLhsCharge.Amount != oUserEntryLhsEntity.lhsHead.TdsAmount) && (oLhsCharge.DataState.DBAction == DBActionState.Read))
                    {
                        oLhsCharge.DataState.DBAction = DBActionState.Update;
                    }
                    oLhsCharge.Amount = oUserEntryLhsEntity.lhsHead.TdsAmount;
                }
            }

            // Prevent zero amount charge (insert) record to be saved (LHS may be in new or edit mode)
            foreach (LhsCharge oLhsCharge in oUserEntryLhsEntity.lhsCharges!)
            {
                if (oLhsCharge.DataState.DBAction != DBActionState.Create)
                {
                    aNonZeroAmountCharges.Add(oLhsCharge);
                }
                else if ((oLhsCharge.DataState.DBAction == DBActionState.Create) && (oLhsCharge.Amount > 0))
                {
                    aNonZeroAmountCharges.Add(oLhsCharge);
                }
            }
            oUserEntryLhsEntity.lhsCharges = aNonZeroAmountCharges;

            //ApiLogService.writeApiLog(LogType.Debug, "managePreSaveLhsData 01", JsonConvert.SerializeObject(oUserEntryLhsEntity.lhsDetails));

            foreach (LhsDetail oLhsDetail in oUserEntryLhsEntity.lhsDetails)
            {
                if (oLhsDetail.DataState.DBAction == DBActionState.Create)
                {
                    aAddedGdmRowIds.Add(oLhsDetail.LinkedGdmId.Code!);
                }
                else if (oLhsDetail.DataState.DBAction == DBActionState.Delete)
                {
                    aDeletedGdmRowIds.Add(oLhsDetail.LinkedGdmId.Code!);
                }

                if (oLhsDetail.DataState.DBAction != DBActionState.Delete)
                {
                    dLhsWeight = dLhsWeight + (double)(oLhsDetail.GdmWeight!);
                }
            }
            oUserEntryLhsEntity.lhsHead.VehicleNo = oUserEntryLhsEntity.lhsHead.VehicleRtoNo.Text;
            oUserEntryLhsEntity.lhsHead.LhsWeight = dLhsWeight;

            sAddedGdmRowIds = string.Join(",", aAddedGdmRowIds.ToArray());
            sDeletedGdmRowIds = string.Join(",", aDeletedGdmRowIds.ToArray());

            oRetValues.Add("AddedGdmRowIds", sAddedGdmRowIds);
            oRetValues.Add("DeletedGdmRowIds", sDeletedGdmRowIds);
            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            {
                using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_checkGdmExistsInLhsRoute", oSqlConn))
                {
                    oSqlCmd.CommandType = CommandType.StoredProcedure;

                    oSqlCmd.Parameters.AddWithValue("@GdmRowIds", sAddedGdmRowIds);
                    oSqlCmd.Parameters.AddWithValue("@FromBranchRowId", oLogisticSessionData.LoginBranch.Code);
                    oSqlCmd.Parameters.AddWithValue("@FinalBranchRowId", oUserEntryLhsEntity.lhsHead.FinalBranch.Code);

                    try
                    {
                        oSqlConn.Open();

                        using (SqlDataReader reader = oSqlCmd.ExecuteReader())
                        {
                            // List of invalid GDMs
                            List<string> invalidGdmNos = new List<string>();

                            while (reader.Read())
                            {
                                // Read gdm_no from SP result
                                string gdmNo = reader["gdm_no"]?.ToString();

                                if (!string.IsNullOrEmpty(gdmNo))
                                {
                                    invalidGdmNos.Add(gdmNo);
                                }
                            }

                            if (invalidGdmNos.Any())
                            {
                                string resultMessage =
                                    "Please remove GDM(s): " + string.Join(", ", invalidGdmNos) +
                                    " because their final branch is not present in selected route.";

                                oRetValues["GdmNotInRoute"] = resultMessage;
                                return oRetValues;
                            }
                        }
                    }
                    catch (SqlException ex)
                    {
                        throw new Exception("Unexpected SQL error during GDM route validation: " + ex.Message);
                    }
                }
            }

            return oRetValues;
        }
        public static Dictionary<string, string> getCloneEntityGraph(
      Dictionary<string, string> oPageDataSpec,
      CoreSessionData oCoreSessionData)
        {
            LhsDetail oLhsDetail = (LhsDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(LhsDetail));
            LhsAdvance oLhsAdvance = (LhsAdvance)RafaiWFOrmImplementation.getNewDataObject(typeof(LhsAdvance));
            LhsRoute oLhsRoute = (LhsRoute)RafaiWFOrmImplementation.getNewDataObject(typeof(LhsRoute));

          

           

           
            
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));
            oRetValue.Add("LhsEmptyRecords", JsonConvert.SerializeObject(getLhsEmptyRecords(oLogisticSessionData, oDropdownListData)));

            // ✅ Get full entity graph
            var lhsEntity = getLhsEntityGraph(nEntityRowId, oLogisticSessionData);

            // ✅ Apply reset logic (clone resets)
            lhsEntity.lhsAdvances = new List<LhsAdvance> { oLhsAdvance };
            if (lhsEntity?.lhsHead != null)
            {
                lhsEntity.lhsHead.LhsCloneNo = lhsEntity.lhsHead.RowId;
                lhsEntity.lhsHead.RowId = -1;
                lhsEntity.lhsHead.DataState = lhsEntity.lhsHead.DataState ?? new DataState();
                lhsEntity.lhsHead.DataState.DBAction = 0;
                //lhsEntity.lhsHead.CreatedDate = DateTime.UtcNow;
                

                lhsEntity.lhsHead.VehicleNo = string.Empty;
                lhsEntity.lhsHead.TotalAdvance = 0.0;
               
                lhsEntity.lhsHead.BalanceAmount = 0.0;

                if (lhsEntity.lhsHead.VehicleRtoNo != null)
                {
                    lhsEntity.lhsHead.VehicleRtoNo.Code = "-1";
                    lhsEntity.lhsHead.VehicleRtoNo.Text = string.Empty;
                }

                if (lhsEntity.lhsHead.VehicleVendor != null)
                {
                    lhsEntity.lhsHead.VehicleVendor.Code = "-1";
                    lhsEntity.lhsHead.VehicleVendor.Text = string.Empty;
                }
            }

            if (lhsEntity?.lhsCharges != null)
            {
                foreach (var detail in lhsEntity.lhsCharges)
                {
                    detail.Amount = 0;
                    detail.RowId = -1;
                    detail.ParentRowId = -1;
                    detail.DataState = detail.DataState ?? new DataState();
                    detail.DataState.DBAction = 0;
                }
            }

            if (lhsEntity?.lhsDetails != null)
            {
                foreach (var detail in lhsEntity.lhsDetails)
                {
                    detail.RowId = -1;
                    detail.ParentRowId = -1;
                    detail.DataState = detail.DataState ?? new DataState();
                    detail.DataState.DBAction = 0;
                }
            }

            // ✅ Finally, add the modified entity back to return dictionary
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(lhsEntity));
            return oRetValue;
        }


        private static LhsEntity saveLhsEntityGraphByOrm(LhsEntity oPreProcessedLhsEntity, Dictionary<string, string> oPreSaveLhsData, LogisticSessionData oLogisticSessionData)
        {
            LhsEntity oSavedLhsEntity = new LhsEntity();
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewLhsEntry = (oPreProcessedLhsEntity.lhsHead.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);

            Dictionary<string, string> oBigParmValues = new Dictionary<string, string>();
            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "LHS Save Block");

            object[] aTableObjects = { };

            ApiLogService.writeApiLog(LogType.Debug, "saveLhsEntityGraphByOrm() 01", String.Format("Saved Begin. Lhs Entry mode is '{0}'", oPreProcessedLhsEntity.lhsHead.DataState.DBAction));

            /* Name the save block for expection error handling, declare and pre not needed in GDM */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "LHS Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            if (lIsNewLhsEntry)
            {
                oPreProcessedLhsEntity.lhsHead.LhsNo = Path.GetRandomFileName().Replace(".", "");
            }
            aTableObjects = new List<LhsHead>() { oPreProcessedLhsEntity.lhsHead }.ToArray();
            oSaveSqls.Add("LhsHead",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(LhsHead)),
                        aTableObjects,
                        typeof(LhsHead).GetProperties(), -1)
                    );

            aTableObjects = oPreProcessedLhsEntity.lhsDetails.ToArray();
            oSaveSqls.Add("LhsDetails",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(LhsDetail)),
                        aTableObjects,
                        typeof(LhsDetail).GetProperties(), oPreProcessedLhsEntity.lhsHead.RowId)
                    );

            aTableObjects = oPreProcessedLhsEntity.lhsCharges.ToArray();
            aTableObjects = oPreProcessedLhsEntity.lhsCharges.ToArray();
            oSaveSqls.Add("LhsCharges",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(LhsCharge)),
                        aTableObjects,
                        typeof(LhsCharge).GetProperties(), oPreProcessedLhsEntity.lhsHead.RowId)
                    );

            aTableObjects = oPreProcessedLhsEntity.lhsRoutes.ToArray();
            oSaveSqls.Add("LhsRoutes",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(LhsRoute)),
                        aTableObjects,
                        typeof(LhsRoute).GetProperties(), oPreProcessedLhsEntity.lhsHead.RowId)
                    );

            aTableObjects = oPreProcessedLhsEntity.lhsAdvances.ToArray();
            oSaveSqls.Add("LhsAdvances",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(LhsAdvance)),
                        aTableObjects,
                        typeof(LhsAdvance).GetProperties(), oPreProcessedLhsEntity.lhsHead.RowId)
                    );

            sSaveSql = sSaveSql + oSaveSqls["LhsHead"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["LhsHead"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["LhsHead"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["LhsDetails"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["LhsDetails"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["LhsDetails"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["LhsCharges"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["LhsCharges"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["LhsCharges"].UpdateSql;


            sSaveSql = sSaveSql + oSaveSqls["LhsRoutes"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["LhsRoutes"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["LhsRoutes"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["LhsAdvances"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["LhsAdvances"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["LhsAdvances"].UpdateSql;

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            sPostSaveSql = @"
                    exec lgt_sp_postSaveLhsEntity 
                        @nLhsHeadRowId = {0},
                        @lIsNewLhsEntry = {1},
                        @nLoginBranchRowId = {2},
	                    @sFinancialYear = '{3}',   
                        @sAddedGdmRowIds = '{4}', 
                        @sDeletedGdmRowIds = '{5}',
                        @sLhsJsonEntity = @sLhsJsonEntity;";

            sPostSaveSql = String.Format(sPostSaveSql,
                    oPreProcessedLhsEntity.lhsHead.RowId, (@lIsNewLhsEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    oPreSaveLhsData["AddedGdmRowIds"], oPreSaveLhsData["DeletedGdmRowIds"]
                );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            oBigParmValues.Add("sLhsJsonEntity", JsonConvert.SerializeObject(oPreProcessedLhsEntity));
            ApiLogService.writeApiLog(LogType.Debug, "saveLhsEntityGraphByOrm() 02",
                String.Format("About to exec SQL generated block: \n{0}\n{1}", oBigParmValues["sLhsJsonEntity"].Length, sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock, oBigParmValues);
            oSavedLhsEntity = getLhsEntityGraph(oPreProcessedLhsEntity.lhsHead.RowId, oLogisticSessionData);

            ApiLogService.writeApiLog(LogType.Debug, "saveLhsEntityGraphByOrm() 03",
                String.Format("Save Done. Row Id, Lhs No are {0} {1}", oSavedLhsEntity.lhsHead.RowId, oSavedLhsEntity.lhsHead.LhsNo));

            return oSavedLhsEntity;
        }
    }
}
