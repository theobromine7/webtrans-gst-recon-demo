//using System;
//using System.Collections.Generic;
//using System.Data;
//using System.Globalization;
//using System.Linq;
//using System.Text;
//using System.Threading.Tasks;
//using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.Accounts;
//using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Lhs;
//using LogisticsCoreApi.DataServices.Domain;
//using LogisticsCoreApi.DomainDesign;
//using Newtonsoft.Json;
//using RafaiWFCore.ApiLogger;
//using RafaiWFCore.CoreDesign;
//using RafaiWFCore.DataModel.Utility;
//using RafaiWFCore.Utility;
//using RafaiWFOrm.RafaiWFOrm.Configuration;
//using RafaiWFOrm.RafaiWFOrm.Design;
//using RafaiWFOrm.RafaiWFOrm.Implementation;
//using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Lhs;
//using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Gdm;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.Accounts;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.LHSFTL;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Expense;
using LogisticsCoreApi.DataServices.Domain;
using LogisticsCoreApi.DomainDesign;
using Microsoft.AspNetCore.Http;
using Microsoft.Data.SqlClient;
using Microsoft.SqlServer.Server;
using Newtonsoft.Json;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.CoreDesign;
using RafaiWFCore.DataModel.Utility;
using RafaiWFCore.Utility;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Design;
using RafaiWFOrm.RafaiWFOrm.Implementation;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Data;
using System.Globalization;
using System.Linq;
using System.Reflection;
using System.Runtime.CompilerServices;
using System.Text;
using System.Text.Json;
using System.Threading.Tasks;
using System.Web;
using static System.Data.Entity.Infrastructure.Design.Executor;
//using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Gdm;

namespace LogisticsCoreApi.DataServices.Transactions.LHSFTL
{
    public class LHSFTLDataAcces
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
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getLhsListFtl", oSqlConn))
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
            List<ObjectReference> oAdvanceChargeHeads = getChargeHeadsForTemplate("LHSADVANCE", true);
            List<ObjectReference> oExpenseChargeHeads = getChargeHeadsForTemplate("TRIPENTRY", false);
            oRetValue.Add("LhsEmptyRecords", JsonConvert.SerializeObject(getLhsEmptyRecords(oLogisticSessionData, oDropdownListData, oAdvanceChargeHeads)));
            oRetValue.Add("LhsDataEntity", JsonConvert.SerializeObject(getLhsEntityGraph(nEntityRowId, oLogisticSessionData)));
            oRetValue.Add("GdmDetailEmptyRecord", JsonConvert.SerializeObject(getGdmDetailEmptyRecord()));
            oRetValue.Add("AddExpDetailEmptyRecord", JsonConvert.SerializeObject(getLhsAddExpEmptyRecord(oLogisticSessionData)));
            oRetValue.Add("LhsAdvanceChargeHeads", JsonConvert.SerializeObject(oAdvanceChargeHeads));
            oRetValue.Add("LhsExpenseChargeHeads", JsonConvert.SerializeObject(oExpenseChargeHeads));

            //oRetValue.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getRouteEmptyRecord()));


            return oRetValue;
        }
        private static ExpenseHead getLhsAddExpEmptyRecord(LogisticSessionData oLogisticSessionData)
        {
            ExpenseHead oRetValue = (ExpenseHead)RafaiWFOrmImplementation.getNewDataObject(typeof(ExpenseHead));
            oRetValue.CreateBranch = oLogisticSessionData.LoginBranch;
            oRetValue.Dept = oLogisticSessionData.LoginDept;
            oRetValue.BusAccount = oLogisticSessionData.LoginAccount;
            oRetValue.FinancialYear = oLogisticSessionData.FinancialYearObj;
            oRetValue.CreatedBy = oLogisticSessionData.LoginUser;
            oRetValue.DataState.DBAction = DBActionState.Create;

            ApiLogService.writeApiLog(LogType.Debug, "getGdmDetailEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }
        private static Dictionary<string, string> getLhsEmptyRecords(LogisticSessionData oLogisticSessionData, Dictionary<string, List<AppDropdownListElement>> oDropdownListData, List<ObjectReference> oAdvanceChargeHeads)
        {
            LhsDetail oLhsDetail = (LhsDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(LhsDetail));
            LhsAdvance oLhsAdvance = (LhsAdvance)RafaiWFOrmImplementation.getNewDataObject(typeof(LhsAdvance));
            LhsRoute oLhsRoute = (LhsRoute)RafaiWFOrmImplementation.getNewDataObject(typeof(LhsRoute));

            AppDropdownListElement oAppDropdownListElement = new AppDropdownListElement();
            Dictionary<string, string> oLhsEmptyRecords = new Dictionary<string, string>();

            oLhsEmptyRecords.Add("LhsDetail", JsonConvert.SerializeObject(oLhsDetail));

            oLhsAdvance.PayableAtBranch.Code = oLogisticSessionData.LoginBranch.Code;
            oLhsAdvance.PayableAtBranch.Text = oLogisticSessionData.LoginBranch.Text;
            oLhsAdvance.ChargeHead = oAdvanceChargeHeads.FirstOrDefault(o => String.Equals(o.Text, "ADVANCE", StringComparison.OrdinalIgnoreCase))
                ?? oAdvanceChargeHeads.FirstOrDefault()
                ?? new ObjectReference { Code = "-1", Text = "" };
            oLhsEmptyRecords.Add("LhsAdvance", JsonConvert.SerializeObject(oLhsAdvance));

            oAppDropdownListElement = UtilityDataAccess.getAppDropdownListElementByRefText(oDropdownListData, "LHS_ROUTE_STATUS", "DISPATCHED");
            oLhsRoute.RouteStatus.Code = oAppDropdownListElement.Code;
            oLhsRoute.RouteStatus.Text = oAppDropdownListElement.Text;

            oLhsRoute.RouteAddressBranch.Code = oLogisticSessionData.LoginBranch.Code;
            oLhsRoute.RouteAddressBranch.Text = oLogisticSessionData.LoginBranch.Text;
            oLhsEmptyRecords.Add("LhsRoute", JsonConvert.SerializeObject(oLhsRoute));

            return oLhsEmptyRecords;
        }

        private static List<ObjectReference> getChargeHeadsForTemplate(string sTemplateId, bool lFallbackToAdvance)
        {
            var oResult = new List<ObjectReference>();
            using SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn);
            using SqlCommand oSqlCmd = new SqlCommand(@"
                SELECT DISTINCT ch.row_id, ch.title
                FROM dbo.tbl_chrg_tmpl_def t WITH (NOLOCK)
                JOIN dbo.tbl_chrg_tmpl_det d WITH (NOLOCK)
                  ON d.chrg_tmpl_det2chrg_tmpl_def = t.row_id
                JOIN dbo.tbl_chrg_head ch WITH (NOLOCK)
                  ON ch.row_id = d.chrg_tmpl_det2chrg_head
                WHERE UPPER(t.tml_id) = UPPER(@TemplateId)
                ORDER BY ch.title;", oSqlConn);
            oSqlCmd.Parameters.Add("@TemplateId", SqlDbType.VarChar, 50).Value = sTemplateId;
            oSqlConn.Open();
            using (SqlDataReader oReader = oSqlCmd.ExecuteReader())
            {
                while (oReader.Read())
                    oResult.Add(new ObjectReference { Code = Convert.ToString(oReader["row_id"]), Text = Convert.ToString(oReader["title"]) });
            }

            if (lFallbackToAdvance && oResult.Count == 0)
            {
                using SqlCommand oFallbackCmd = new SqlCommand(@"
                    SELECT TOP (1) row_id, title
                    FROM dbo.tbl_chrg_head WITH (NOLOCK)
                    WHERE UPPER(chrg_code) = '@ADV' OR UPPER(title) = 'ADVANCE'
                    ORDER BY CASE WHEN UPPER(title) = 'ADVANCE' THEN 0 ELSE 1 END, row_id;", oSqlConn);
                using SqlDataReader oReader = oFallbackCmd.ExecuteReader();
                if (oReader.Read())
                    oResult.Add(new ObjectReference { Code = Convert.ToString(oReader["row_id"]), Text = Convert.ToString(oReader["title"]) });
            }
            return oResult;
        }

        private static ObjectReference getAppListElementReference(string sListRef, string sElementRef)
        {
            using SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn);
            using SqlCommand oSqlCmd = new SqlCommand(@"
                SELECT TOP (1) e.row_id, e.name
                FROM dbo.tbl_app_list l WITH (NOLOCK)
                JOIN dbo.tbl_app_list_elm e WITH (NOLOCK) ON e.list_elm2app_list = l.row_id
                WHERE UPPER(l.list_ref) = UPPER(@ListRef)
                  AND UPPER(e.elm_ref) = UPPER(@ElementRef)
                ORDER BY e.row_id;", oSqlConn);
            oSqlCmd.Parameters.Add("@ListRef", SqlDbType.VarChar, 100).Value = sListRef;
            oSqlCmd.Parameters.Add("@ElementRef", SqlDbType.VarChar, 100).Value = sElementRef;
            oSqlConn.Open();
            using SqlDataReader oReader = oSqlCmd.ExecuteReader();
            return oReader.Read()
                ? new ObjectReference { Code = Convert.ToString(oReader["row_id"]), Text = Convert.ToString(oReader["name"]) }
                : new ObjectReference { Code = "-1", Text = "" };
        }

        private static GdmDetail getGdmDetailEmptyRecord()
        {
            GdmDetail oRetValue = new GdmDetail();

            ApiLogService.writeApiLog(LogType.Debug, "getGdmDetailEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }
        private static LhsRoute getRouteEmptyRecord()
        {
            LhsRoute oRetValue = new LhsRoute();

            ApiLogService.writeApiLog(LogType.Debug, "getGdmDetailEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }



        /* 
         * LHS get empty or existing data entity. The method gets called (a) Page load method above (b) post save reload data back to UI 
         */
        private static LhsWithGdmEntity getLhsEntityGraph(int nEntityRowId, LogisticSessionData oLogisticSessionData)
        {
            LhsWithGdmEntity oLhsEntity = new LhsWithGdmEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            AppDropdownListElement oAppDropdownListElement = new AppDropdownListElement();
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = new Dictionary<string, List<AppDropdownListElement>>();

            try
            {
                if (nEntityRowId < 0)
                {
                    oLhsEntity.lhsHead = (LhsHead)RafaiWFOrmImplementation.getNewDataObject(typeof(LhsHead));
                    oLhsEntity.gdmHead = (GdmHead)RafaiWFOrmImplementation.getNewDataObject(typeof(GdmHead));
                    oLhsEntity.gdmHead.CreatedDate = DateTime.Now.ToString("yyyy/MM/dd");
                    oLhsEntity.gdmHead.EntryDate = DateTime.Now;
                    oLhsEntity.gdmHead.ReportingDate = DateTime.Now.ToString("yyyy/MM/dd");

                    //
                    oDropdownListData = UtilityDataAccess.getPageDropdownLists("GDM_STATE,GDM_OPS_STATUS,GDM_TYPE,VASULI_MEMO_TYPE");
                    oAppDropdownListElement = UtilityDataAccess.getAppDropdownListElementByRefText(oDropdownListData, "GDM_STATE", "NEW_GDM");
                    oLhsEntity.gdmHead.GdmState.Code = oAppDropdownListElement.Code;
                    oLhsEntity.gdmHead.GdmState.Text = oAppDropdownListElement.Text;

                    oAppDropdownListElement = UtilityDataAccess.getAppDropdownListElementByRefText(oDropdownListData, "GDM_OPS_STATUS", "LOADING");
                    oLhsEntity.gdmHead.GdmStatus.Code = oAppDropdownListElement.Code;
                    oLhsEntity.gdmHead.GdmStatus.Text = oAppDropdownListElement.Text;

                    oAppDropdownListElement = UtilityDataAccess.getAppDropdownListElementByRefText(oDropdownListData, "GDM_TYPE", "REGULAR_GDM");
                    oLhsEntity.gdmHead.GdmType.Code = oAppDropdownListElement.Code;
                    oLhsEntity.gdmHead.GdmType.Text = oAppDropdownListElement.Text;

                    oAppDropdownListElement = UtilityDataAccess.getAppDropdownListElementByRefText(oDropdownListData, "VASULI_MEMO_TYPE", "CROSSING_VM");
                    oLhsEntity.gdmHead.VmType.Code = oAppDropdownListElement.Code;
                    oLhsEntity.gdmHead.VmType.Text = oAppDropdownListElement.Text;
                    //
                    oLhsEntity.lhsHead.CreateDate = DateTime.Now;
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
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getLhsEntityGraphftl", oSqlConn))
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
                            oLhsEntity.gdmDetails = new List<GdmDetail>();
                            oLhsEntity.lhsAdvances = new List<LhsAdvance>();
                            oLhsEntity.lhsRoutes = new List<LhsRoute>();
                            oLhsEntity.lhsAddExp = new List<ExpenseHead>();


                            ApiLogService.writeApiLog(LogType.Debug, "getLhsEntityGraph() 01", String.Format("New LHS entity {0} {1} {2}", nEntityRowId, oLogisticSessionData.LoginBranch.Code!, aDataObjects.Count));

                        }
                        else
                        {
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LhsHead), typeof(LhsHead).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                oLhsEntity.lhsHead = (LhsHead)aDataObjects[0];
                            }

                            //

                            //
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
                                    else { oLhsCharge.DataState.DBAction = DBActionState.Update; }
                                }
                            }

                            // Read 4th result i.e. lhsAdvances
                            if (oSqlReader.NextResult())
                            {
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LhsAdvance), typeof(LhsAdvance).GetProperties(), oSqlReader);
                                oLhsEntity.lhsAdvances = aDataObjects.Cast<LhsAdvance>().ToList();
                                ObjectReference oDefaultAdvanceCharge = getChargeHeadsForTemplate("LHSADVANCE", true).FirstOrDefault()
                                    ?? new ObjectReference { Code = "-1", Text = "" };
                                foreach (LhsAdvance oAdvance in oLhsEntity.lhsAdvances)
                                {
                                    if (oAdvance.ChargeHead == null || !Int32.TryParse(oAdvance.ChargeHead.Code, out int nChargeId) || nChargeId < 1)
                                        oAdvance.ChargeHead = new ObjectReference { Code = oDefaultAdvanceCharge.Code, Text = oDefaultAdvanceCharge.Text };
                                }
                            }

                            // Read 5th result i.e. lhsRoutes
                            if (oSqlReader.NextResult())
                            {
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LhsRoute), typeof(LhsRoute).GetProperties(), oSqlReader);
                                oLhsEntity.lhsRoutes = aDataObjects.Cast<LhsRoute>().ToList();
                            }
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(GdmHead), typeof(GdmHead).GetProperties(), oSqlReader);

                            //if (oSqlReader.NextResult())
                            //{
                            //    oLhsEntity.gdmHead = (GdmHead)aDataObjects[0];
                            //}

                            //if (oSqlReader.NextResult())
                            //{
                            //    aDataObjects = new List<object>();
                            //    aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(GdmDetail), typeof(GdmDetail).GetProperties(), oSqlReader);
                            //    oLhsEntity.gdmDetails = aDataObjects.Cast<GdmDetail>().ToList();
                            //}
                            // Read 6th result i.e. gdmHead
                            if (oSqlReader.NextResult())
                            {
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(GdmHead), typeof(GdmHead).GetProperties(), oSqlReader);

                                if (aDataObjects.Count > 0)
                                {
                                    oLhsEntity.gdmHead = (GdmHead)aDataObjects[0];
                                }
                            }

                            // Read 7th result i.e. gdmDetails
                            if (oSqlReader.NextResult())
                            {
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(GdmDetail), typeof(GdmDetail).GetProperties(), oSqlReader);
                                oLhsEntity.gdmDetails = aDataObjects.Cast<GdmDetail>().ToList();
                            }
                        }
                        oSqlConn.Close();
                    }
                }
                if (nEntityRowId > 0)
                {
                    hydrateAdvanceChargeHeads(nEntityRowId, oLhsEntity.lhsAdvances ?? new List<LhsAdvance>());
                    oLhsEntity.lhsAddExp = getSharedLhsExpenses(nEntityRowId);
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getLhsEntityGraph()", oException);
                throw;
            }
            ApiLogService.writeApiLog(LogType.Debug, "getLhsEntityGraph() 02", JsonConvert.SerializeObject(oLhsEntity));
            return oLhsEntity;
        }

        private static void hydrateAdvanceChargeHeads(int nLhsHeadRowId, List<LhsAdvance> oAdvances)
        {
            if (oAdvances.Count == 0) return;
            var oById = oAdvances.ToDictionary(o => o.RowId);
            using SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn);
            using SqlCommand oSqlCmd = new SqlCommand(@"
                SELECT a.row_id, a.charge2charge_head, ch.title
                FROM dbo.tbl_lhs_advance a WITH (NOLOCK)
                LEFT JOIN dbo.tbl_chrg_head ch WITH (NOLOCK) ON ch.row_id = a.charge2charge_head
                WHERE a.lhs_advance2lhs_head = @LhsId;", oSqlConn);
            oSqlCmd.Parameters.Add("@LhsId", SqlDbType.Int).Value = nLhsHeadRowId;
            oSqlConn.Open();
            using SqlDataReader oReader = oSqlCmd.ExecuteReader();
            while (oReader.Read())
            {
                int nRowId = Convert.ToInt32(oReader["row_id"]);
                if (!oById.TryGetValue(nRowId, out LhsAdvance? oAdvance) || oReader["charge2charge_head"] == DBNull.Value) continue;
                oAdvance.ChargeHead = new ObjectReference
                {
                    Code = Convert.ToString(oReader["charge2charge_head"]),
                    Text = Convert.ToString(oReader["title"])
                };
            }
        }

        private static List<ExpenseHead> getSharedLhsExpenses(int nLhsHeadRowId)
        {
            var oRows = new List<ExpenseHead>();
            var oRowIds = new List<int>();
            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            {
                using (SqlCommand oIdsCmd = new SqlCommand(@"
                    IF EXISTS (SELECT 1 FROM dbo.TBL_LHS_ADDITIONAL_EXP WHERE lhs_addexp2lhs_head = @LhsId)
                        THROW 50001, 'Legacy LHS expenses must be migrated before editing this LHS.', 1;
                    SELECT row_id
                    FROM dbo.TBL_TRIP_EXPENSE_DETAILS WITH (NOLOCK)
                    WHERE lhs_id2lhs_head = @LhsId
                       OR (ISNULL(lhs_id2lhs_head, 0) <= 0 AND Doc_Id = @LhsId AND Doc_Type2app_list =
                           dbo.rwf_fn_getAppListElmRowId('CHALLAN_DOC_TYPE', 'LHS'))
                    ORDER BY row_id;", oSqlConn))
                {
                    oIdsCmd.Parameters.Add("@LhsId", SqlDbType.Int).Value = nLhsHeadRowId;
                    oSqlConn.Open();
                    using SqlDataReader oReader = oIdsCmd.ExecuteReader();
                    while (oReader.Read()) oRowIds.Add(Convert.ToInt32(oReader["row_id"]));
                }

                foreach (int nRowId in oRowIds)
                {
                    using SqlCommand oRowCmd = new SqlCommand("lgt_sp_getEntityGraphTripExpense", oSqlConn);
                    oRowCmd.CommandType = CommandType.StoredProcedure;
                    oRowCmd.Parameters.Add("@nEntityRowId", SqlDbType.Int).Value = nRowId;
                    using SqlDataReader oReader = oRowCmd.ExecuteReader();
                    List<object> oObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(ExpenseHead), typeof(ExpenseHead).GetProperties(), oReader);
                    if (oObjects.Count > 0)
                    {
                        ExpenseHead oRow = (ExpenseHead)oObjects[0];
                        oRow.DataState.DBAction = DBActionState.Update;
                        oRows.Add(oRow);
                    }
                }
            }
            return oRows;
        }

        public static ApiOutputWrap getNewLhsEntityGraph(CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            oRetResponse.DataOutPackets.Add("StatusMsg", "New LHS entry loaded on screen, please enter data and save");
            oRetResponse.DataOutPackets.Add("DataEntity", JsonConvert.SerializeObject(getLhsEntityGraph(-1, oLogisticSessionData)));

            return oRetResponse;
        }

        /*
           Looks for an LHS rate sheet covering From Branch + To City + Vehicle Type. Returns the
           same packet shape as the contract path when one is found, or null to let the caller fall
           back to lgt_sp_ApplyLhsPurchaseContract.
        */
        private static Dictionary<string, string>? applyLhsRateSheet(Dictionary<string, string> oApplyContractParms)
        {
            int nFromBranchRowId = parseRowId(oApplyContractParms, "FromBranchRowId");
            int nToCityRowId = parseRowId(oApplyContractParms, "ToCityRowId");
            int nVehicleTypeRowId = parseRowId(oApplyContractParms, "VehicleTypeRowId");

            /* Without a destination city there is nothing to key the sheet on. */
            if (nFromBranchRowId < 1 || nToCityRowId < 1) return null;

            LhsApplyContractResult oResult = new LhsApplyContractResult();
            List<object> aDataObjects;

            try
            {
                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getLhsRateForRoute", oSqlConn))
                {
                    oSqlCmd.CommandType = CommandType.StoredProcedure;
                    oSqlCmd.Parameters.AddWithValue("@nFromBranchRowId", nFromBranchRowId);
                    oSqlCmd.Parameters.AddWithValue("@nToCityRowId", nToCityRowId);
                    oSqlCmd.Parameters.AddWithValue("@nVehicleTypeRowId", nVehicleTypeRowId);

                    oSqlConn.Open();
                    SqlDataReader oSqlReader = oSqlCmd.ExecuteReader();

                    aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LhsApplyContract), typeof(LhsApplyContract).GetProperties(), oSqlReader);
                    if (aDataObjects.Count < 1) return null;      /* no sheet for this route */

                    oResult.lhsAppliedContract = (LhsApplyContract)aDataObjects[0];

                    if (oSqlReader.NextResult())
                    {
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LhsApplyContractCharge), typeof(LhsApplyContractCharge).GetProperties(), oSqlReader);
                        oResult.lhsApplyContractCharges = aDataObjects.Cast<LhsApplyContractCharge>().ToList();
                    }
                }

                if (oResult.lhsApplyContractCharges.Count < 1) return null;

                oResult.lhsAppliedContractInfo = new ApplyContractInfo() { HowManyContracts = 1, WhichGeoScope = "LHS Rate Master" };

                Dictionary<string, string> oRetValue = new Dictionary<string, string>();
                oRetValue.Add("NoOfContractsFound", "1");
                oRetValue.Add("applyLhsPurchaseContract", JsonConvert.SerializeObject(oResult));
                oRetValue.Add("StatusMsg", String.Format("LHS rate applied '{0}', found '{1}' charges",
                        oResult.lhsAppliedContract.AppliedContract.Text, oResult.lhsApplyContractCharges.Count));

                ApiLogService.writeApiLog(LogType.Debug, "applyLhsRateSheet 01", JsonConvert.SerializeObject(oRetValue));
                return oRetValue;
            }
            catch (Exception oException)
            {
                /* A rate sheet failure must not take Apply Contract down - fall back to the contract. */
                ApiLogService.writeExceptionApiLog("applyLhsRateSheet()", oException);
                return null;
            }
        }

        private static int parseRowId(Dictionary<string, string> oParms, string sKey)
        {
            int nRowId = -1;
            if (oParms.ContainsKey(sKey)) Int32.TryParse((oParms[sKey] ?? "").Trim(), out nRowId);
            return nRowId;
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

            /* The LHS rate master (From Branch + To City + Vehicle Type) is rated on the destination
               CITY, which the purchase contract lookup cannot do - its geo scopes only ever match on
               branch, area or region. Try the rate sheet first and fall back to the contract when no
               sheet covers this route, so existing contracts keep working untouched. */
            Dictionary<string, string>? oRateSheetResult = applyLhsRateSheet(oApplyContractParms!);
            if (oRateSheetResult != null) return oRateSheetResult;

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
                oRetResponse = ApiResult.Failed(oException, "getNewLhsEntryRouteData()", oRetValue);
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
                oRetResponse = ApiResult.Failed(oException, "getNewLhsEntryRouteData()", oRetValue);
                ApiLogService.writeExceptionApiLog("getNewLhsEntryRouteData()", oException);
            }
            return oRetResponse;
        }

        public static ApiOutputWrap saveLhsEntityGraphMain1(string sUserEntryLhsEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveLhsData = new Dictionary<string, string>();

            LhsWithGdmEntity? oUserEntryLhsEntity = null;
            LhsWithGdmEntity? oSavedLhsEntity = null;
            string sStatusMsg = "";
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewLhsEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryLhsEntity = JsonConvert.DeserializeObject<LhsWithGdmEntity>(sUserEntryLhsEntityGraph);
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
                    oSavedLhsEntity = saveLhsEntityGraphByOrm(oUserEntryLhsEntity!, oPreSaveLhsData, oLogisticSessionData);

                    oRetData.Add("DocRowId", String.Format("{0}", oSavedLhsEntity.lhsHead.RowId));
                    oRetData.Add("DocEntityId", oSavedLhsEntity.lhsHead.LhsNo!);
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedLhsEntity.lhsHead.LhsNo!));

                    if (lIsNewLhsEntry)
                    {
                        oRetData.Add("DataEntity", JsonConvert.SerializeObject(getLhsEntityGraph(-1, oLogisticSessionData)));
                    }
                    else
                    {
                        oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedLhsEntity));
                    }
                    oRetResponse = ApiResult.Ok(oRetData);
                }
            }
            catch (Exception oException)
            {
                /* ApiResult decides what the user is told: a [USER] message from
                   SQL is shown as written, anything else becomes a reference code
                   and the detail goes to the log.  It also logs. */
                oRetResponse = ApiResult.Failed(oException, "saveLhsEntityGraphMain()", oRetData);
            }
            return oRetResponse;
        }

        /* Entry point used by the web FTL LHS screen - resolves the logged in user's session and
           delegates. Behaviour is unchanged; the overload below exists so the LHS Approval flow can
           create the LHS under the REQUESTER's session instead of the approver's. */
        public static ApiOutputWrap saveLhsEntityGraphMain(string sUserEntryLhsEntityGraph, CoreSessionData oCoreSessionData)
        {
            return saveLhsEntityGraphMain(sUserEntryLhsEntityGraph, AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData));
        }

        public static ApiOutputWrap saveLhsEntityGraphMain(string sUserEntryLhsEntityGraph, LogisticSessionData oSaveAsSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveLhsData = new Dictionary<string, string>();

            LhsWithGdmEntity? oUserEntryLhsEntity = null;
            LhsWithGdmEntity? oSavedLhsEntity = null;
            string sStatusMsg = "";
            string sStatusMsgConsolidate = ""; int nEwayBillResultFlag = 0;
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewLhsEntry = false;
            Boolean lIsEwayBillApplicable = Int32.Parse(AppGlobalConfigData.CATCHED_APP_VAR_DATA["CHECKGDM_EWAYBILL"]) > 0 ? true : false;

            try
            {
                oLogisticSessionData = oSaveAsSessionData;

                oUserEntryLhsEntity = JsonConvert.DeserializeObject<LhsWithGdmEntity>(sUserEntryLhsEntityGraph);
                lIsNewLhsEntry = (oUserEntryLhsEntity.lhsHead.DataState.DBAction == DBActionState.Create) ? true : false;

                ApiLogService.writeApiLog(LogType.Debug, "saveLhsEntityGraphMain() 01", JsonConvert.SerializeObject(oUserEntryLhsEntity));

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  
                oRetResponse = managePreSaveValidations(oUserEntryLhsEntity, lIsNewLhsEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (lIsNewLhsEntry) ?
                        "New Trip Entry created successfully with Trip No as '{0}'." :
                        "Existing Trip Entry with No '{0}' saved successfully.";

                    oPreSaveLhsData = managePreSaveLhsData(oUserEntryLhsEntity!, lIsNewLhsEntry, oLogisticSessionData);
                    oSavedLhsEntity = saveLhsEntityGraphByOrm(oUserEntryLhsEntity!, oPreSaveLhsData, oLogisticSessionData);
                    string priviousvehicletext = oUserEntryLhsEntity.lhsHead.PriviousRtoNo ?? oSavedLhsEntity.lhsHead.VehicleRtoNo.Text;
                    if (lIsEwayBillApplicable)
                    {
                        nEwayBillResultFlag = ConsolidateEwaybillMain(oPreSaveLhsData["AddedLrRowIds"], priviousvehicletext, oSavedLhsEntity, lIsNewLhsEntry, oLogisticSessionData, ref sStatusMsgConsolidate);
                    }
                    ApiLogService.writeApiLog(LogType.Debug, "saveGdmEntityGraphMain() 01",
                        String.Format("Is Way Bill API called?, GdmId, Eway Bill Result, eway bill status msg = '{0}', '{1}', '{2}', '{3}'",
                            (lIsEwayBillApplicable) ? "Yes" : "No", oSavedLhsEntity.lhsHead.LhsNo, nEwayBillResultFlag, sStatusMsgConsolidate));

                    //        oRetData.Add("DocRowId", String.Format("{0}", oSavedLhsEntity.lhsHead.RowId));
                    //        oRetData.Add("DocEntityId", oSavedLhsEntity.lhsHead.LhsNo!);
                    //        oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedLhsEntity.lhsHead.LhsNo!));

                    //        if (lIsNewLhsEntry)
                    //        {
                    //            oRetData.Add("DataEntity", JsonConvert.SerializeObject(getLhsEntityGraph(-1, oLogisticSessionData)));
                    //        }
                    //        else
                    //        {
                    //            oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedLhsEntity));
                    //        }
                    //        oRetResponse = ApiResult.Ok(oRetData);
                    //    }
                    //}
                    if (nEwayBillResultFlag > 1)  // It means save success and consolidate ewaybill failed
                    {
                        //oRetData.Add("DocRowId", String.Format("{0}", "-1"));
                        //oRetData.Add("DocEntityId", "");
                        oRetData.Add("DocRowId", String.Format("{0}", oSavedLhsEntity.lhsHead.RowId));
                        oRetData.Add("DocEntityId", oSavedLhsEntity.lhsHead.LhsNo!);
                        //  oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedGdmEntity.gdmHead.GdmId!));
                        // Assuming sStatusMsg has one {0}
                        oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedLhsEntity.lhsHead.LhsNo!) + " " + sStatusMsgConsolidate);


                        //oRetData.Add("DataEntity", JsonConvert.SerializeObject(oPreSaveGdmData));

                        // oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sStatusMsgConsolidate, DataOutPackets = oRetData };
                        if (lIsNewLhsEntry)
                        {
                            oRetData.Add("DataEntity", JsonConvert.SerializeObject(getLhsEntityGraph(-1, oLogisticSessionData)));
                        }
                        else
                        {
                            oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedLhsEntity));
                        }
                        oRetResponse = ApiResult.Ok(oRetData);
                    }
                    else                        // else it means save and eway bill generation both success 
                    {
                        oRetData.Add("DocRowId", String.Format("{0}", oSavedLhsEntity.lhsHead.RowId));
                        oRetData.Add("DocEntityId", oSavedLhsEntity.gdmHead.GdmId!);
                        oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedLhsEntity.lhsHead.LhsNo!) + " " + sStatusMsgConsolidate);

                        if (lIsNewLhsEntry)
                        {
                            oRetData.Add("DataEntity", JsonConvert.SerializeObject(getLhsEntityGraph(-1, oLogisticSessionData)));
                        }
                        else
                        {
                            oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedLhsEntity));
                        }
                        oRetResponse = ApiResult.Ok(oRetData);
                    }
                }
            }
            catch (Exception oException)
            {
                /* ApiResult decides what the user is told: a [USER] message from
                   SQL is shown as written, anything else becomes a reference code
                   and the detail goes to the log.  It also logs. */
                oRetResponse = ApiResult.Failed(oException, "saveLhsEntityGraphMain()", oRetData);
            }
            return oRetResponse;
        }


        private static ApiOutputWrap managePreSaveValidations(LhsWithGdmEntity oUserEntryLhsEntity, Boolean lIsNewGdm, LogisticSessionData oLogisticSessionData)
        {
            ApiOutputWrap oResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() };

            string sMessage = "";
            DateTime dCreateDate = DateTime.Parse(oUserEntryLhsEntity.lhsHead.CreateDate.ToString()).Date;
            DateTime dPayDate;
            foreach (LhsAdvance oAdvance in oUserEntryLhsEntity.lhsAdvances!)
            {
                if (oAdvance.DataState.DBAction == DBActionState.Delete) continue;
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
            if (oUserEntryLhsEntity.lhsHead.RowId <= 0 || oUserEntryLhsEntity.lhsHead.PriviousRtoNo != oUserEntryLhsEntity.lhsHead.VehicleRtoNo.Text)
            {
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

        private static Dictionary<string, string> managePreSaveLhsData(LhsWithGdmEntity oUserEntryLhsEntity, Boolean lIsNewLhsEntry, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            string sAddedGdmRowIds = ""; string sDeletedGdmRowIds = "";
            string sAddedLrRowIds = ""; string sDeletedLrRowIds = "";

            double dLhsWeight = 0;
            List<string> aAddedGdmRowIds = new List<string>(); List<string> aDeletedGdmRowIds = new List<string>();
            List<string> aAddedLrRowIds = new List<string>(); List<string> aDeletedLrRowIds = new List<string>();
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

            ObjectReference oLhsDocType = getAppListElementReference("CHALLAN_DOC_TYPE", "LHS");
            ObjectReference oCreditPayMode = getAppListElementReference("BILL_RECEIPT_TYPES", "CREDIT");
            ObjectReference oInitiatedStatus = getAppListElementReference("TRIP_EXPENSE_APPROVAL_STATUS", "INITIATED");
            ObjectReference oOpenStatus = getAppListElementReference("TRIP_EXPENSE_STATUS", "OPEN");
            if (oInitiatedStatus.Code == "-1") oInitiatedStatus = new ObjectReference { Code = "999539024", Text = "Initiated" };
            if (oOpenStatus.Code == "-1") oOpenStatus = new ObjectReference { Code = "999539028", Text = "Open" };
            DateTime dLhsDate = oUserEntryLhsEntity.lhsHead.CreateDate ?? DateTime.Now;

            foreach (ExpenseHead oExpense in oUserEntryLhsEntity.lhsAddExp ?? new List<ExpenseHead>())
            {
                if (oExpense.DataState.DBAction == DBActionState.Delete) continue;
                oExpense.LhsHead = new ObjectReference { Code = oUserEntryLhsEntity.lhsHead.RowId.ToString(), Text = oUserEntryLhsEntity.lhsHead.LhsNo ?? "" };
                oExpense.DocNo = new ObjectReference { Code = oUserEntryLhsEntity.lhsHead.RowId.ToString(), Text = oUserEntryLhsEntity.lhsHead.LhsNo ?? "" };
                oExpense.DocType = oLhsDocType;
                oExpense.Vehicle = oUserEntryLhsEntity.lhsHead.VehicleRtoNo;
                oExpense.CreatedDate ??= dLhsDate;
                oExpense.TransactionDate ??= dLhsDate;
                if (oExpense.PaymentMode == null || !Int32.TryParse(oExpense.PaymentMode.Code, out int nPayModeId) || nPayModeId < 1)
                    oExpense.PaymentMode = oCreditPayMode;
                if (oExpense.ApprovalStatus == null || !Int32.TryParse(oExpense.ApprovalStatus.Code, out int nApprovalId) || nApprovalId < 1)
                    oExpense.ApprovalStatus = oInitiatedStatus;
                if (oExpense.OpsStatus == null || !Int32.TryParse(oExpense.OpsStatus.Code, out int nStatusId) || nStatusId < 1)
                    oExpense.OpsStatus = oOpenStatus;
                oExpense.CreateBranch ??= oLogisticSessionData.LoginBranch;
                oExpense.Dept ??= oLogisticSessionData.LoginDept;
                oExpense.BusAccount ??= oLogisticSessionData.LoginAccount;
                oExpense.FinancialYear ??= oLogisticSessionData.FinancialYearObj;
                oExpense.CreatedBy ??= oLogisticSessionData.LoginUser;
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

                //if (oLhsDetail.DataState.DBAction != DBActionState.Delete)
                //{
                //    dLhsWeight = dLhsWeight + (double)(oLhsDetail.GdmWeight! ?? 0)  ;
                //}
            }

            //for deleted lr and added lr//
            foreach (GdmDetail oGdmdetail in oUserEntryLhsEntity.gdmDetails)
            {
                if (oGdmdetail.DataState.DBAction == DBActionState.Create)
                {
                    aAddedLrRowIds.Add(oGdmdetail.LrHeadRowId.Code!);
                }
                else if (oGdmdetail.DataState.DBAction == DBActionState.Delete)
                {
                    aDeletedLrRowIds.Add(oGdmdetail.LrHeadRowId.Code!);
                }


            }
            //
            oUserEntryLhsEntity.lhsHead.VehicleNo = oUserEntryLhsEntity.lhsHead.VehicleRtoNo.Text;
            oUserEntryLhsEntity.lhsHead.LhsWeight = dLhsWeight;

            sAddedGdmRowIds = string.Join(",", aAddedGdmRowIds.ToArray());
            sDeletedGdmRowIds = string.Join(",", aDeletedGdmRowIds.ToArray());
            //for lr's
            sAddedLrRowIds = string.Join(",", aAddedLrRowIds.ToArray());
            sDeletedLrRowIds = string.Join(",", aDeletedLrRowIds.ToArray());

            oRetValues.Add("AddedGdmRowIds", sAddedGdmRowIds);
            oRetValues.Add("DeletedGdmRowIds", sDeletedGdmRowIds);
            //
            oRetValues.Add("AddedLrRowIds", sAddedLrRowIds);
            oRetValues.Add("DeletedLrRowIds", sDeletedLrRowIds);

            return oRetValues;
        }

        private static LhsWithGdmEntity saveLhsEntityGraphByOrm(LhsWithGdmEntity oPreProcessedLhsEntity, Dictionary<string, string> oPreSaveLhsData, LogisticSessionData oLogisticSessionData)
        {
            LhsWithGdmEntity oSavedLhsEntity = new LhsWithGdmEntity();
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
                oPreProcessedLhsEntity.gdmHead.GdmId = Path.GetRandomFileName().Replace(".", "");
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



            // for gdm auto entry start
            aTableObjects = new List<GdmHead>() { oPreProcessedLhsEntity.gdmHead }.ToArray();
            oSaveSqls.Add("GdmHead",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(GdmHead)),
                        aTableObjects,
                        typeof(GdmHead).GetProperties(), oPreProcessedLhsEntity.lhsHead.RowId)
                    );

            aTableObjects = oPreProcessedLhsEntity.gdmDetails.ToArray();
            oSaveSqls.Add("GdmDetail",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(GdmDetail)),
                        aTableObjects,
                        typeof(GdmDetail).GetProperties(), oPreProcessedLhsEntity.gdmHead.RowId)
                    );


            // for gdm auto entry end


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

            aTableObjects = (oPreProcessedLhsEntity.lhsAddExp ?? new List<ExpenseHead>()).ToArray();
            oSaveSqls.Add("LhsAdditionalExp",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(ExpenseHead)),
                        aTableObjects,
                        typeof(ExpenseHead).GetProperties(), oPreProcessedLhsEntity.lhsHead.RowId)
                    );

            sSaveSql = sSaveSql + oSaveSqls["LhsHead"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["LhsHead"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["LhsHead"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["LhsDetails"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["LhsDetails"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["LhsDetails"].UpdateSql;


            //for gdm auto entry

            sSaveSql = sSaveSql + oSaveSqls["GdmHead"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["GdmHead"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["GdmHead"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["GdmDetail"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["GdmDetail"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["GdmDetail"].UpdateSql;

            //

            sSaveSql = sSaveSql + oSaveSqls["LhsCharges"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["LhsCharges"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["LhsCharges"].UpdateSql;


            sSaveSql = sSaveSql + oSaveSqls["LhsRoutes"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["LhsRoutes"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["LhsRoutes"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["LhsAdvances"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["LhsAdvances"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["LhsAdvances"].UpdateSql;


            sSaveSql = sSaveSql + String.Format(
                "if exists (select 1 from dbo.tbl_lhs_additional_exp where lhs_addexp2lhs_head={0}) throw 50001, 'Legacy LHS expenses must be migrated before saving this LHS.', 1;",
                oPreProcessedLhsEntity.lhsHead.RowId);
            sSaveSql = sSaveSql + oSaveSqls["LhsAdditionalExp"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["LhsAdditionalExp"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["LhsAdditionalExp"].UpdateSql;

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            sPostSaveSql = @"
                    exec lgt_sp_postSaveLhsEntityftl 
                        @nLhsHeadRowId = {0},
                        @lIsNewLhsEntry = {1},
                        @nLoginBranchRowId = {2},
	                    @sFinancialYear = '{3}',   
                        @sAddedGdmRowIds = '{4}', 
                        @sDeletedGdmRowIds = '{5}',
                        @sAddedLrRowIds = '{6}', 
                        @sDeletedLrRowIds = '{7}',
                        @sLhsJsonEntity = @sLhsJsonEntity;

                    declare @nExpenseTripRowId int = null,
                            @sExpenseVehicleOwnership varchar(100) = '';

                    select @sExpenseVehicleOwnership = upper(coalesce(
                               nullif(ho.elm_ref, ''), nullif(ho.name, ''),
                               nullif(vo.elm_ref, ''), nullif(vo.name, ''), '')),
                           @nExpenseTripRowId = case
                               when upper(coalesce(nullif(ho.elm_ref, ''), nullif(ho.name, ''),
                                                   nullif(vo.elm_ref, ''), nullif(vo.name, ''), '')) like '%OWN%'
                                 or upper(coalesce(nullif(ho.elm_ref, ''), nullif(ho.name, ''),
                                                   nullif(vo.elm_ref, ''), nullif(vo.name, ''), '')) like '%COMPANY%'
                               then coalesce(nullif(v.row_id2trip, 0), nullif(h.lhs_head2trip, 0))
                               else null
                           end
                    from dbo.TBL_LHS_HEAD h
                    left join dbo.TBL_VEHICLE_MASTER v on v.row_id = h.veh_no2vehicle_master
                    left join dbo.TBL_APP_LIST_ELM ho on ho.row_id = h.lhs_veh_owner_type2app_elm
                    left join dbo.TBL_APP_LIST_ELM vo on vo.row_id = v.vehicle_ownership2app_elm
                    where h.row_id = {0};

                    if @nExpenseTripRowId is not null
                       and not exists
                       (
                           select 1 from dbo.tbl_trip t
                           join dbo.TBL_LHS_HEAD h on h.row_id = {0}
                           where t.row_id = @nExpenseTripRowId
                             and try_convert(int, t.vehicle_no) = h.veh_no2vehicle_master
                       )
                        set @nExpenseTripRowId = null;

                    update dbo.TBL_LHS_HEAD
                       set lhs_head2trip = @nExpenseTripRowId
                    where row_id = {0};

                    update e
                       set e.trip_id2trip_head = @nExpenseTripRowId,
                           e.vehicle2vehicle_master = h.veh_no2vehicle_master,
                           e.lhs_id2lhs_head = h.row_id,
                           e.Doc_Id = h.row_id,
                           e.Doc_Type2app_list = dbo.rwf_fn_getAppListElmRowId('CHALLAN_DOC_TYPE', 'LHS')
                    from dbo.TBL_TRIP_EXPENSE_DETAILS e
                    join dbo.TBL_LHS_HEAD h on h.row_id = e.lhs_id2lhs_head
                    where h.row_id = {0};

                    exec dbo.lgt_sp_sync_lhs_auxiliary_posting
                        @nLhsHeadRowId = {0},
                        @nLoginBranch = {2},
                        @nLoginAccount = {8},
                        @nLoginUser = {9},
                        @nLoginDept = {10},
                        @nFinYear = {11};";

            sPostSaveSql = String.Format(sPostSaveSql,
                    oPreProcessedLhsEntity.lhsHead.RowId, (@lIsNewLhsEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    oPreSaveLhsData["AddedGdmRowIds"], oPreSaveLhsData["DeletedGdmRowIds"], oPreSaveLhsData["AddedLrRowIds"], oPreSaveLhsData["DeletedLrRowIds"],
                    oLogisticSessionData.LoginAccount.Code, oLogisticSessionData.LoginUser.Code,
                    oLogisticSessionData.LoginDept.Code, oLogisticSessionData.FinancialYearObj.Code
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

        private static int ConsolidateEwaybillMain(string sAddedRowIds, string priviousvehicletext, LhsWithGdmEntity oSavedGdmEntity, Boolean lIsNewGdmEntry, LogisticSessionData oLogisticSessionData, ref string sEwayBillResultMsg)
        {
            int nRetResultFlag = 0;
            string sLrRowIds = sAddedRowIds;
            //foreach (GdmScreenDetail oLr in oSavedGdmEntity.gdmScreenDetail)
            //{
            //    if (oLr.DataState.DBAction == DBActionState.Create)
            //    {
            //        if (sLrRowIds == "") { sLrRowIds += oLr.DispatchedLr.Code; } else { sLrRowIds += "," + oLr.DispatchedLr.Code; }
            //    }
            //}
            string sConsolidateEwaybillResult = " ";
            if (sLrRowIds.Length > 4 || priviousvehicletext != oSavedGdmEntity.lhsHead.VehicleRtoNo.Text)
            {
                sConsolidateEwaybillResult = GenerateConsolidateEwaybill(oSavedGdmEntity.lhsHead.RowId.ToString(), oLogisticSessionData.LoginBranch.Code!, "LHS");
            }
            sConsolidateEwaybillResult = sConsolidateEwaybillResult.Replace("\"", "");
            if (sConsolidateEwaybillResult != " ")
            {
                if (sConsolidateEwaybillResult.Contains("Generated Succussfully"))
                {
                    nRetResultFlag = 1;
                    sEwayBillResultMsg += "  - " + sConsolidateEwaybillResult;

                }
                else
                {
                    nRetResultFlag = 2;
                    sEwayBillResultMsg += "'Generating Consoledate Ewaybill is failed'  " + sConsolidateEwaybillResult;

                    //if (!RevertGDM_details(Convert.ToString(oSavedGdmEntity.gdmHead.RowId), sLrRowIds, lIsNewGdmEntry ? "Insert" : "Update"))
                    //{
                    //    sEwayBillResultMsg += "'Generating Consoledate Ewaybill is failed, Reverting Gdm details is failed'  " + sConsolidateEwaybillResult;
                    //}
                    //else
                    //{
                    //    sEwayBillResultMsg += "Please Remove lr and save gdm again.!!! 'Problem in Generating consoledate Ewaybill no. ' " + sConsolidateEwaybillResult;
                    //}
                }
            }
            return nRetResultFlag;
        }

        private static string GenerateConsolidateEwaybill(string sGdmRowId, string sLoginBranchRowid, string DocType)
        {
            ApiLogService.writeApiLog(LogType.Debug, "GenerateConsolidateEwaybill() 01", String.Format("Consolidate Ewb Start. GDM Row Id - {0}, Branch - {1} , DocType {2}", sGdmRowId, sLoginBranchRowid, DocType));

            ConsolidateEwaybillRequest oRequest = new ConsolidateEwaybillRequest();
            oRequest.DocRowId = sGdmRowId;
            oRequest.LoginBranchRowId = sLoginBranchRowid;
            oRequest.DocType = DocType;
            string sResult = "";
            //string apiUrl = AppConfig.ConsolidateEwaybillApiUrl;
            string apiUrl = AppGlobalConfigData.ConsolidateEwaybillApiUrl;

            // JSON payload to send in the request body (replace with your actual payload)
            string jsonPayload = JsonConvert.SerializeObject(oRequest);// "{ \"key\": \"value\" }";

            // Create an instance of HttpClient
            using (HttpClient client = new HttpClient())
            {
                try
                {
                    // Set the content type of the request
                    client.DefaultRequestHeaders.Accept.Add(new System.Net.Http.Headers.MediaTypeWithQualityHeaderValue("application/json"));

                    // Create the HTTP content with JSON payload
                    HttpContent content = new StringContent(jsonPayload, Encoding.UTF8, "application/json");

                    // Make the POST request and get the Task
                    Task<HttpResponseMessage> task = client.PostAsync(apiUrl, content);

                    // Block and get the result synchronously
                    HttpResponseMessage response = task.Result;

                    // Check if the request was successful (status code 2xx)
                    if (response.IsSuccessStatusCode)
                    {
                        // Read and print the response content
                        sResult = response.Content.ReadAsStringAsync().Result;
                    }
                    else
                    {
                        sResult = response.StatusCode.ToString();
                        // Print the error status code
                        //Console.WriteLine("Error: " + response.StatusCode);
                    }
                }
                catch (Exception ex)
                {
                    sResult = "Exception: " + ex.Message;
                    ApiLogService.writeExceptionApiLog("Exception GenerateConsolidateEwaybill()", ex);
                }
            }
            ApiLogService.writeApiLog(LogType.Debug, "GenerateConsolidateEwaybill() 02", String.Format("Consolidate Ewb Done. GDM Row Id - {0}, Branch - {1} , DocType {2}, Resut = {3}", sGdmRowId, sLoginBranchRowid, DocType, sResult));

            return sResult;
        }

        public static bool RevertGDM_details(string gdmrowid, string lrrow_id, string sMode)
        {
            try
            {
                using (SqlConnection oDBConnection = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("GetRevert_GDMDetails_Failuer_Consoledate", oDBConnection))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@gdm_id", gdmrowid.ToString());
                        oSqlCmd.Parameters.AddWithValue("@mode", sMode);
                        oSqlCmd.Parameters.AddWithValue("@lr_row_id", lrrow_id);

                        if (oDBConnection.State == ConnectionState.Closed) { oDBConnection.Open(); }

                        oSqlCmd.ExecuteNonQuery();

                        oDBConnection.Close();
                    }
                }
                return true;
            }
            catch (Exception ex)
            {
                ApiLogService.writeExceptionApiLog("Exception RevertGDM_details()", ex);

                return false;
            }
        }

        #region LHS Approval

        /* --------------------------------------------------------------------------------------
           LHS Approval - an approval gate in front of the existing LHS creation chain.

           Nothing here reimplements that chain. A request that is within contract, and an approved
           request, both go through saveLhsEntityGraphMain exactly as the web FTL LHS screen does.
           The only additions are: the over-contract decision (server side), the pending record, and
           replaying the requester's session so an approved LHS belongs to the requester.
           -------------------------------------------------------------------------------------- */

        private const string LHS_APPROVER_APP_VAR = "LHS_APPROVER";
        /* FRT is in this list on purpose: freight is rated off the LR, not the purchase contract, so
           it takes no part in the approval comparison. Only the advance heads the contract rates are
           weighed against it, which is what the entry screen shows below its "Advance" divider. */
        private static readonly string[] aSkipChargesInApprovalTotal = new string[] { "ADV", "BAL", "TDS", "FRT" };

        /* Re-read from the DB on every call. The client flag is presentation only and is never trusted. */
        private static bool isLhsApprover(LogisticSessionData oLogisticSessionData)
        {
            bool lIsApprover = false;

            try
            {
                Dictionary<string, string> oAppVars = UtilityDataAccess.getAppVariables(LHS_APPROVER_APP_VAR);
                string sApproverList = oAppVars.ContainsKey(LHS_APPROVER_APP_VAR) ? (oAppVars[LHS_APPROVER_APP_VAR] ?? "") : "";
                int nLoginUserRowId = -1;
                Int32.TryParse((oLogisticSessionData.LoginUser.Code ?? "").Trim(), out nLoginUserRowId);

                /* An unresolved or expired session yields LoginUser.Code '-1'. Compare real row ids
                   only, so neither a '-1' session nor a placeholder entry in the app variable can
                   ever match and hand out approval rights. */
                if ((sApproverList.Length > 0) && (nLoginUserRowId > 0))
                {
                    foreach (string sApproverRowId in sApproverList.Split(','))
                    {
                        int nApproverRowId = -1;
                        Int32.TryParse(sApproverRowId.Trim(), out nApproverRowId);

                        if ((nApproverRowId > 0) && (nApproverRowId == nLoginUserRowId)) { lIsApprover = true; break; }
                    }
                }

                ApiLogService.writeApiLog(LogType.Debug, "isLhsApprover() 01",
                    String.Format("LHS_APPROVER '{0}', login user '{1}', is approver '{2}'", sApproverList, nLoginUserRowId, lIsApprover));
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("isLhsApprover()", oException);
            }

            return lIsApprover;
        }

        /* saveLhsEntityGraphMain reads CHECKGDM_EWAYBILL straight out of the lazily filled
           CATCHED_APP_VAR_DATA cache and throws a KeyNotFoundException when it is missing. The web
           screen happens to prime it because it asks for that variable on page load; this flow must
           not depend on what the client requested, so prime it here before every save. */
        private static void prepareAppVarCacheForLhsSave()
        {
            try
            {
                if (!AppGlobalConfigData.CATCHED_APP_VAR_DATA.ContainsKey("CHECKGDM_EWAYBILL"))
                {
                    AppDataAccess.getAppVariables("CHECKGDM_EWAYBILL");
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("prepareAppVarCacheForLhsSave()", oException);
            }
        }

        /* A logged out or expired session deserialises with every row id as '-1'. Acting on it would
           write approval rows owned by nobody, so every entry point checks this first. */
        private static bool isResolvedSession(LogisticSessionData oLogisticSessionData)
        {
            int nLoginUserRowId = -1, nLoginBranchRowId = -1;

            Int32.TryParse((oLogisticSessionData.LoginUser.Code ?? "").Trim(), out nLoginUserRowId);
            Int32.TryParse((oLogisticSessionData.LoginBranch.Code ?? "").Trim(), out nLoginBranchRowId);

            return (nLoginUserRowId > 0) && (nLoginBranchRowId > 0);
        }

        /* Advance heads only (freight excluded) - the total the approval decision is made on. */
        private static double getDisplayedChargeTotal(LhsWithGdmEntity oLhsEntity)
        {
            double dTotal = 0;

            foreach (LhsCharge oLhsCharge in oLhsEntity.lhsCharges ?? new List<LhsCharge>())
            {
                string sChargeCode = (oLhsCharge.ChargeCode ?? "").Trim().ToUpper();
                if (Array.IndexOf(aSkipChargesInApprovalTotal, sChargeCode) < 0)
                {
                    dTotal = dTotal + (oLhsCharge.Amount ?? 0);
                }
            }

            return dTotal;
        }

        /* Contract total over the same displayed heads, taken from the snapshot the screen captured
           when Apply Contract ran. TBL_LHS_CHARGES.contractual_amount is not populated by the
           existing save path, so the snapshot is the only reliable source. */
        private static double getContractTotalFromSnapshot(string sContractJson)
        {
            double dTotal = 0;

            try
            {
                if (!String.IsNullOrWhiteSpace(sContractJson))
                {
                    List<LhsApprovalContractCharge>? aContractCharges =
                        JsonConvert.DeserializeObject<List<LhsApprovalContractCharge>>(sContractJson);

                    foreach (LhsApprovalContractCharge oContractCharge in aContractCharges ?? new List<LhsApprovalContractCharge>())
                    {
                        string sChargeCode = (oContractCharge.ChargeCode ?? "").Trim().ToUpper();
                        if (Array.IndexOf(aSkipChargesInApprovalTotal, sChargeCode) < 0)
                        {
                            dTotal = dTotal + oContractCharge.ContractualAmount;
                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("getContractTotalFromSnapshot()", oException);
            }

            return dTotal;
        }

        private static void addSubmitApprovalParms(SqlCommand oSqlCmd, LhsApprovalRequest oRequest,
            LhsWithGdmEntity oLhsEntity, LogisticSessionData oLogisticSessionData,
            string sApprovalStatus, double dContractTotal, double dRequestedTotal, int nCreatedLhsRowId)
        {
            oSqlCmd.Parameters.AddWithValue("@nLoginBranchRowId", Int32.Parse(oLogisticSessionData.LoginBranch.Code!));
            oSqlCmd.Parameters.AddWithValue("@nLoginUserRowId", Int32.Parse(oLogisticSessionData.LoginUser.Code!));
            oSqlCmd.Parameters.AddWithValue("@sApprovalStatus", sApprovalStatus);
            oSqlCmd.Parameters.AddWithValue("@sEntryType", oRequest.PayOnAccountOnly ? "ON_ACCOUNT" : "LHS");
            oSqlCmd.Parameters.AddWithValue("@lPayOnAccountOnly", oRequest.PayOnAccountOnly);
            oSqlCmd.Parameters.AddWithValue("@sGcNo", oRequest.GcNo ?? "");
            oSqlCmd.Parameters.AddWithValue("@nGcLrHeadRowId", oRequest.GcLrHeadRowId);
            oSqlCmd.Parameters.AddWithValue("@sVehicleNo", oRequest.VehicleNo ?? "");
            oSqlCmd.Parameters.AddWithValue("@nVehicleRowId", oRequest.VehicleRowId);
            oSqlCmd.Parameters.AddWithValue("@sToCity", oRequest.ToCity ?? "");
            oSqlCmd.Parameters.AddWithValue("@nToCityRowId", oRequest.ToCityRowId);
            oSqlCmd.Parameters.AddWithValue("@sMobileNo", oRequest.MobileNo ?? "");
            oSqlCmd.Parameters.AddWithValue("@sBillingParty", oRequest.BillingParty ?? "");
            oSqlCmd.Parameters.AddWithValue("@sConsignor", oRequest.Consignor ?? "");
            oSqlCmd.Parameters.AddWithValue("@sDriverName", oRequest.DriverName ?? "");
            oSqlCmd.Parameters.AddWithValue("@nDriverRowId", oRequest.DriverRowId);
            oSqlCmd.Parameters.AddWithValue("@dContractAmount", dContractTotal);
            oSqlCmd.Parameters.AddWithValue("@dRequestedAmount", dRequestedTotal);
            oSqlCmd.Parameters.AddWithValue("@sEntityJson", JsonConvert.SerializeObject(oLhsEntity));
            oSqlCmd.Parameters.AddWithValue("@sContractJson", (object?)oRequest.ContractJson ?? DBNull.Value);
            oSqlCmd.Parameters.AddWithValue("@sRequestedSessionJson", JsonConvert.SerializeObject(oLogisticSessionData));
            oSqlCmd.Parameters.AddWithValue("@nCreatedLhsRowId", nCreatedLhsRowId);
        }

        private static int insertLhsApprovalRow(LhsApprovalRequest oRequest, LhsWithGdmEntity oLhsEntity,
            LogisticSessionData oLogisticSessionData, string sApprovalStatus,
            double dContractTotal, double dRequestedTotal, int nCreatedLhsRowId)
        {
            int nApprovalRowId = -1;

            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            {
                using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_submitLhsApproval", oSqlConn))
                {
                    oSqlCmd.CommandType = CommandType.StoredProcedure;
                    addSubmitApprovalParms(oSqlCmd, oRequest, oLhsEntity, oLogisticSessionData,
                        sApprovalStatus, dContractTotal, dRequestedTotal, nCreatedLhsRowId);

                    oSqlConn.Open();
                    object? oScalar = oSqlCmd.ExecuteScalar();
                    nApprovalRowId = (oScalar == null || oScalar == DBNull.Value) ? -1 : Convert.ToInt32(oScalar);
                    oSqlConn.Close();
                }
            }

            return nApprovalRowId;
        }

        /* --------------------------------------------------------------------------- submitLhsApproval
           Decides, server side, whether this entry is created straight away or parked for approval.
             pay on account only  -> always PENDING, nothing is created or posted
             grand total  > contract total -> PENDING, no LHS
             grand total <= contract total -> create the LHS now, record the row as AUTO so the
                                              single view list shows directly saved entries too
        */
        public static ApiOutputWrap submitLhsApproval(string sLhsApprovalRequest, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();

            try
            {
                LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                if (!isResolvedSession(oLogisticSessionData))
                {
                    return ApiResult.Invalid("Your session has expired. Please sign in again.", oRetData);
                }

                LhsApprovalRequest? oRequest = JsonConvert.DeserializeObject<LhsApprovalRequest>(sLhsApprovalRequest);

                if (oRequest == null || String.IsNullOrWhiteSpace(oRequest.EntityJson))
                {
                    return ApiResult.Invalid("The LHS request could not be read. Please reopen the screen and try again.", oRetData);
                }

                LhsWithGdmEntity? oLhsEntity = JsonConvert.DeserializeObject<LhsWithGdmEntity>(oRequest.EntityJson);
                if (oLhsEntity == null || oLhsEntity.lhsHead == null)
                {
                    return ApiResult.Invalid("The LHS details could not be read. Please reopen the screen and try again.", oRetData);
                }

                ApiLogService.writeApiLog(LogType.Debug, "submitLhsApproval() 01", sLhsApprovalRequest);

                /* ---------------------------------------- pay on account only: persist the request only */
                if (oRequest.PayOnAccountOnly)
                {
                    if (String.IsNullOrWhiteSpace(oRequest.VehicleNo))
                    {
                        return ApiResult.Invalid("Vehicle number is required for a pay on account request.", oRetData);
                    }

                    int nOnAccountRowId = insertLhsApprovalRow(oRequest, oLhsEntity, oLogisticSessionData, "PENDING", 0, 0, -1);

                    oRetData.Add("ApprovalRowId", String.Format("{0}", nOnAccountRowId));
                    oRetData.Add("ApprovalStatus", "PENDING");
                    return ApiResult.Ok(oRetData, "Pay on account request submitted for approval.");
                }

                /* ---------------------------------------- the contract must have been applied first */
                if (Convert.ToInt32(oLhsEntity.lhsHead.AppliedContractCount) < 1)
                {
                    return ApiResult.Invalid("Apply the purchase contract before saving.", oRetData);
                }

                double dRequestedTotal = getDisplayedChargeTotal(oLhsEntity);
                double dContractTotal = getContractTotalFromSnapshot(oRequest.ContractJson!);
                bool lNeedsApproval = dRequestedTotal > dContractTotal;

                ApiLogService.writeApiLog(LogType.Debug, "submitLhsApproval() 02",
                    String.Format("requested total '{0}', contract total '{1}', needs approval '{2}'",
                        dRequestedTotal, dContractTotal, lNeedsApproval));

                if (lNeedsApproval)
                {
                    int nApprovalRowId = insertLhsApprovalRow(oRequest, oLhsEntity, oLogisticSessionData,
                        "PENDING", dContractTotal, dRequestedTotal, -1);

                    oRetData.Add("ApprovalRowId", String.Format("{0}", nApprovalRowId));
                    oRetData.Add("ApprovalStatus", "PENDING");
                    oRetData.Add("StatusMsg", String.Format(
                        "Advance charges of {0:N2} exceed the applied contract of {1:N2}. LHS request submitted for approval.",
                        dRequestedTotal, dContractTotal));
                    return ApiResult.Ok(oRetData);
                }

                /* ------------------- within contract: create the LHS now through the existing chain */
                prepareAppVarCacheForLhsSave();
                ApiOutputWrap oSaveResponse = saveLhsEntityGraphMain(oRequest.EntityJson, oLogisticSessionData);

                if (oSaveResponse.Result != 1)
                {
                    return oSaveResponse;
                }

                int nCreatedLhsRowId = -1;
                if (oSaveResponse.DataOutPackets != null && oSaveResponse.DataOutPackets.ContainsKey("DocRowId"))
                {
                    Int32.TryParse(oSaveResponse.DataOutPackets["DocRowId"], out nCreatedLhsRowId);
                }

                insertLhsApprovalRow(oRequest, oLhsEntity, oLogisticSessionData, "AUTO",
                    dContractTotal, dRequestedTotal, nCreatedLhsRowId);

                oSaveResponse.DataOutPackets!["ApprovalStatus"] = "AUTO";
                return oSaveResponse;
            }
            catch (Exception oException)
            {
                oRetResponse = ApiResult.Failed(oException, "submitLhsApproval()", oRetData);
            }

            return oRetResponse;
        }

        /* --------------------------------------------------------------------------- getLhsApprovalList */
        public static ApiOutputWrap getLhsApprovalList(string sSearchJson, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();

            try
            {
                LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);
                Dictionary<string, string>? oSearch = JsonConvert.DeserializeObject<Dictionary<string, string>>(
                    String.IsNullOrWhiteSpace(sSearchJson) ? "{}" : sSearchJson);
                oSearch = oSearch ?? new Dictionary<string, string>();

                bool lIsApprover = isLhsApprover(oLogisticSessionData);
                List<object> aDataObjects = new List<object>();
                SqlDataReader oSqlReader = null!;

                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getLhsApprovalList", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@nLoginBranchRowId", Int32.Parse(oLogisticSessionData.LoginBranch.Code!));
                        oSqlCmd.Parameters.AddWithValue("@nLoginUserRowId", Int32.Parse(oLogisticSessionData.LoginUser.Code!));
                        oSqlCmd.Parameters.AddWithValue("@nIsApprover", lIsApprover);
                        oSqlCmd.Parameters.AddWithValue("@sSearchText", oSearch.ContainsKey("SearchText") ? (oSearch["SearchText"] ?? "") : "");
                        oSqlCmd.Parameters.AddWithValue("@sStatus", oSearch.ContainsKey("Status") ? (oSearch["Status"] ?? "ALL") : "ALL");

                        oSqlConn.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LhsApprovalViewList),
                            typeof(LhsApprovalViewList).GetProperties(), oSqlReader);
                        oSqlConn.Close();
                    }
                }

                oRetData.Add("LhsApprovalList", JsonConvert.SerializeObject(aDataObjects.Cast<LhsApprovalViewList>().ToList()));
                oRetData.Add("IsApprover", lIsApprover ? "true" : "false");
                oRetData.Add("StatusMsg", String.Format("Found '{0}' LHS requests", aDataObjects.Count));
                oRetResponse = ApiResult.Ok(oRetData);
            }
            catch (Exception oException)
            {
                oRetResponse = ApiResult.Failed(oException, "getLhsApprovalList()", oRetData);
            }

            return oRetResponse;
        }

        /* --------------------------------------------------------------------------- getLhsApproval
           Loads one request for the single entry screen. The screen decides its mode from
           ApprovalStatus plus IsApprover: new, read only, or approvable. */
        public static ApiOutputWrap getLhsApproval(string sApprovalRowId, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();

            try
            {
                LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);
                LhsApprovalRecord oApprovalRecord = readLhsApprovalRecord(Int32.Parse(sApprovalRowId));

                if (oApprovalRecord.RowId < 1)
                {
                    oRetData.Add("StatusMsg", "The LHS request could not be found.");
                    return new ApiOutputWrap() { Result = -1, ErrorMsg = "Request not found", DataOutPackets = oRetData };
                }

                /* An approved request keeps the amounts the approver settled on; everything else
                   shows what was submitted. */
                string sEntityJson = String.IsNullOrWhiteSpace(oApprovalRecord.ApprovedEntityJson)
                    ? oApprovalRecord.RequestJson! : oApprovalRecord.ApprovedEntityJson!;

                oRetData.Add("LhsDataEntity", sEntityJson);

                oRetData.Add("ContractJson", oApprovalRecord.ContractJson ?? "[]");
                /* The screen needs the LHSADVANCE template to tell an advance line from a charge
                   line, the same way the entry screen does. */
                oRetData.Add("LhsAdvanceChargeHeads", JsonConvert.SerializeObject(getChargeHeadsForTemplate("LHSADVANCE", true)));
                oRetData.Add("ApprovalRecord", JsonConvert.SerializeObject(oApprovalRecord));
                oRetData.Add("IsApprover", isLhsApprover(oLogisticSessionData) ? "true" : "false");
                oRetData.Add("StatusMsg", String.Format("LHS request '{0}' loaded", oApprovalRecord.RequestNo));
                oRetResponse = ApiResult.Ok(oRetData);
            }
            catch (Exception oException)
            {
                oRetResponse = ApiResult.Failed(oException, "getLhsApproval()", oRetData);
            }

            return oRetResponse;
        }

        private static LhsApprovalRecord readLhsApprovalRecord(int nApprovalRowId)
        {
            LhsApprovalRecord oRetValue = new LhsApprovalRecord();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;

            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            {
                using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getLhsApproval", oSqlConn))
                {
                    oSqlCmd.CommandType = CommandType.StoredProcedure;
                    oSqlCmd.Parameters.AddWithValue("@nApprovalRowId", nApprovalRowId);

                    oSqlConn.Open();
                    oSqlReader = oSqlCmd.ExecuteReader();
                    aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LhsApprovalRecord),
                        typeof(LhsApprovalRecord).GetProperties(), oSqlReader);
                    oSqlConn.Close();
                }
            }

            if (aDataObjects.Count > 0) { oRetValue = (LhsApprovalRecord)aDataObjects[0]; }
            return oRetValue;
        }

        private static void runLhsApprovalProcedure(string sProcedureName, Action<SqlCommand> oAddParms)
        {
            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            {
                using (SqlCommand oSqlCmd = new SqlCommand(sProcedureName, oSqlConn))
                {
                    oSqlCmd.CommandType = CommandType.StoredProcedure;
                    oAddParms(oSqlCmd);

                    oSqlConn.Open();
                    oSqlCmd.ExecuteNonQuery();
                    oSqlConn.Close();
                }
            }
        }

        /* --------------------------------------------------------------------------- decideLhsApproval
           Approve: claim the row, create the LHS under the REQUESTER's session with the approver's
           amounts, then record the decision. The claim is released if the save fails, so exactly one
           LHS can ever be created for a request.
           Reject: no LHS is created and a reason is mandatory. A rejection is final. */
        public static ApiOutputWrap decideLhsApproval(string sDecisionJson, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            int nApprovalRowId = -1; bool lIsClaimed = false;

            try
            {
                LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                if (!isResolvedSession(oLogisticSessionData))
                {
                    oRetData.Add("StatusMsg", "Your session has expired. Please sign in again.");
                    return new ApiOutputWrap() { Result = -1, ErrorMsg = "Session expired", DataOutPackets = oRetData };
                }

                /* Authorisation is decided here, never by the caller. */
                if (!isLhsApprover(oLogisticSessionData))
                {
                    oRetData.Add("StatusMsg", "Not authorised to approve LHS");
                    return new ApiOutputWrap() { Result = -1, ErrorMsg = "Not authorised to approve LHS", DataOutPackets = oRetData };
                }

                LhsApprovalDecision? oDecision = JsonConvert.DeserializeObject<LhsApprovalDecision>(sDecisionJson);
                if (oDecision == null || oDecision.ApprovalRowId < 1)
                {
                    oRetData.Add("StatusMsg", "The approval decision payload is missing.");
                    return new ApiOutputWrap() { Result = -1, ErrorMsg = "Invalid decision", DataOutPackets = oRetData };
                }

                nApprovalRowId = oDecision.ApprovalRowId;
                string sDecisionValue = (oDecision.Decision ?? "").Trim().ToUpper();
                int nApproverUserRowId = Int32.Parse(oLogisticSessionData.LoginUser.Code!);
                int nApproverAccessClassRowId = Int32.Parse(
                    String.IsNullOrWhiteSpace(oLogisticSessionData.LoginUserAccessClass.Code) ? "-1" : oLogisticSessionData.LoginUserAccessClass.Code!);

                ApiLogService.writeApiLog(LogType.Debug, "decideLhsApproval() 01", sDecisionJson);

                /* ------------------------------------------------------------------------- reject */
                if (sDecisionValue == "REJECTED")
                {
                    if (String.IsNullOrWhiteSpace(oDecision.Reason))
                    {
                        oRetData.Add("StatusMsg", "A rejection reason is required.");
                        return new ApiOutputWrap() { Result = -1, ErrorMsg = "Reason required", DataOutPackets = oRetData };
                    }

                    runLhsApprovalProcedure("lgt_sp_decideLhsApproval", delegate (SqlCommand oSqlCmd)
                    {
                        oSqlCmd.Parameters.AddWithValue("@nApprovalRowId", nApprovalRowId);
                        oSqlCmd.Parameters.AddWithValue("@sDecision", "REJECTED");
                        oSqlCmd.Parameters.AddWithValue("@nApproverUserRowId", nApproverUserRowId);
                        oSqlCmd.Parameters.AddWithValue("@nApproverAccessClassRowId", nApproverAccessClassRowId);
                        oSqlCmd.Parameters.AddWithValue("@sReason", oDecision.Reason!);
                        oSqlCmd.Parameters.AddWithValue("@sApprovedEntityJson", DBNull.Value);
                        oSqlCmd.Parameters.AddWithValue("@nCreatedLhsRowId", "");
                    });

                    oRetData.Add("ApprovalStatus", "REJECTED");
                    oRetData.Add("StatusMsg", "LHS request rejected. No LHS has been created.");
                    return new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
                }

                if (sDecisionValue != "APPROVED")
                {
                    oRetData.Add("StatusMsg", "Invalid LHS approval decision.");
                    return new ApiOutputWrap() { Result = -1, ErrorMsg = "Invalid decision", DataOutPackets = oRetData };
                }

                /* ------------------------------------------------------------------------ approve */
                LhsApprovalRecord oApprovalRecord = readLhsApprovalRecord(nApprovalRowId);
                if (oApprovalRecord.RowId < 1)
                {
                    oRetData.Add("StatusMsg", "The LHS request could not be found.");
                    return new ApiOutputWrap() { Result = -1, ErrorMsg = "Request not found", DataOutPackets = oRetData };
                }

                if (oApprovalRecord.PayOnAccountOnly)
                {
                    /* Pay on account requests carry no LHS. Record the decision only. */
                    runLhsApprovalProcedure("lgt_sp_claimLhsApproval", delegate (SqlCommand oSqlCmd)
                    {
                        oSqlCmd.Parameters.AddWithValue("@nApprovalRowId", nApprovalRowId);
                        oSqlCmd.Parameters.AddWithValue("@nApproverUserRowId", nApproverUserRowId);
                        oSqlCmd.Parameters.AddWithValue("@nApproverAccessClassRowId", nApproverAccessClassRowId);
                    });
                    lIsClaimed = true;

                    runLhsApprovalProcedure("lgt_sp_decideLhsApproval", delegate (SqlCommand oSqlCmd)
                    {
                        oSqlCmd.Parameters.AddWithValue("@nApprovalRowId", nApprovalRowId);
                        oSqlCmd.Parameters.AddWithValue("@sDecision", "APPROVED");
                        oSqlCmd.Parameters.AddWithValue("@nApproverUserRowId", nApproverUserRowId);
                        oSqlCmd.Parameters.AddWithValue("@nApproverAccessClassRowId", nApproverAccessClassRowId);
                        oSqlCmd.Parameters.AddWithValue("@sReason", "");
                        oSqlCmd.Parameters.AddWithValue("@sApprovedEntityJson", oApprovalRecord.RequestJson!);
                        oSqlCmd.Parameters.AddWithValue("@nCreatedLhsRowId", "");
                    });
                    lIsClaimed = false;

                    oRetData.Add("ApprovalStatus", "APPROVED");
                    oRetData.Add("StatusMsg", "Pay on account request approved.");
                    return new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
                }

                /* The approver may have edited amounts; fall back to what was submitted. */
                string sEntityToSave = String.IsNullOrWhiteSpace(oDecision.EntityJson)
                    ? oApprovalRecord.RequestJson! : oDecision.EntityJson!;

                /* Replay the requester's session so the LHS belongs to them, not to the approver. */
                LogisticSessionData oRequesterSessionData = oLogisticSessionData;
                if (!String.IsNullOrWhiteSpace(oApprovalRecord.RequestedSessionJson))
                {
                    LogisticSessionData? oStoredSession =
                        JsonConvert.DeserializeObject<LogisticSessionData>(oApprovalRecord.RequestedSessionJson!);
                    if (oStoredSession != null && !String.IsNullOrWhiteSpace(oStoredSession.LoginUser.Code))
                    {
                        oRequesterSessionData = oStoredSession;
                    }
                }

                ApiLogService.writeApiLog(LogType.Debug, "decideLhsApproval() 02",
                    String.Format("creating LHS for request '{0}' as user '{1}' branch '{2}'",
                        oApprovalRecord.RequestNo, oRequesterSessionData.LoginUser.Code, oRequesterSessionData.LoginBranch.Code));

                runLhsApprovalProcedure("lgt_sp_claimLhsApproval", delegate (SqlCommand oSqlCmd)
                {
                    oSqlCmd.Parameters.AddWithValue("@nApprovalRowId", nApprovalRowId);
                    oSqlCmd.Parameters.AddWithValue("@nApproverUserRowId", nApproverUserRowId);
                    oSqlCmd.Parameters.AddWithValue("@nApproverAccessClassRowId", nApproverAccessClassRowId);
                });
                lIsClaimed = true;

                prepareAppVarCacheForLhsSave();
                ApiOutputWrap oSaveResponse = saveLhsEntityGraphMain(sEntityToSave, oRequesterSessionData);

                if (oSaveResponse.Result != 1)
                {
                    runLhsApprovalProcedure("lgt_sp_releaseLhsApproval", delegate (SqlCommand oSqlCmd)
                    {
                        oSqlCmd.Parameters.AddWithValue("@nApprovalRowId", nApprovalRowId);
                    });
                    lIsClaimed = false;
                    return oSaveResponse;
                }

                string sCreatedLhsRowId = (oSaveResponse.DataOutPackets != null && oSaveResponse.DataOutPackets.ContainsKey("DocRowId"))
                    ? oSaveResponse.DataOutPackets["DocRowId"] : "";

                runLhsApprovalProcedure("lgt_sp_decideLhsApproval", delegate (SqlCommand oSqlCmd)
                {
                    oSqlCmd.Parameters.AddWithValue("@nApprovalRowId", nApprovalRowId);
                    oSqlCmd.Parameters.AddWithValue("@sDecision", "APPROVED");
                    oSqlCmd.Parameters.AddWithValue("@nApproverUserRowId", nApproverUserRowId);
                    oSqlCmd.Parameters.AddWithValue("@nApproverAccessClassRowId", nApproverAccessClassRowId);
                    oSqlCmd.Parameters.AddWithValue("@sReason", "");
                    oSqlCmd.Parameters.AddWithValue("@sApprovedEntityJson", sEntityToSave);
                    oSqlCmd.Parameters.AddWithValue("@nCreatedLhsRowId", sCreatedLhsRowId);
                });
                lIsClaimed = false;

                oSaveResponse.DataOutPackets!["ApprovalStatus"] = "APPROVED";
                return oSaveResponse;
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("decideLhsApproval()", oException);

                if (lIsClaimed && nApprovalRowId > 0)
                {
                    try
                    {
                        int nRowIdToRelease = nApprovalRowId;
                        runLhsApprovalProcedure("lgt_sp_releaseLhsApproval", delegate (SqlCommand oSqlCmd)
                        {
                            oSqlCmd.Parameters.AddWithValue("@nApprovalRowId", nRowIdToRelease);
                        });
                    }
                    catch (Exception oReleaseException)
                    {
                        ApiLogService.writeExceptionApiLog("decideLhsApproval() release", oReleaseException);
                    }
                }

                oRetResponse = ApiResult.Failed(oException, "decideLhsApproval()", oRetData);
            }

            return oRetResponse;
        }

        #endregion

    }
}
