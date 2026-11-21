using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Expense;
using LogisticsCoreApi.DataServices.Domain;
using LogisticsCoreApi.DomainDesign;
using Microsoft.Data.SqlClient;
using Newtonsoft.Json;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.CoreDesign;
using RafaiWFCore.DataModel.Utility;
using RafaiWFCore.Utility;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Design;
using RafaiWFOrm.RafaiWFOrm.Implementation;

namespace LogisticsCoreApi.DataServices.Transactions.Expense
{
    public class ExpenseDataAccess
    {

        public static ApiOutputWrap getUploadTrip(Dictionary<string, string> oPackets)
        {
            string sTripId = oPackets["TripId"].Trim();
            if (String.IsNullOrWhiteSpace(sTripId) ||
                !Int32.TryParse(oPackets["VehicleRowId"], out int nVehicleRowId) || nVehicleRowId <= 0)
            {
                return new ApiOutputWrap { Result = -1, ErrorMsg = "Trip and a valid vehicle are required." };
            }

            // Trip Sheet and its expense modal use tbl_trip.RowId, not TBL_TRIP_HEAD.
            using var oConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn);
            using var oCmd = new SqlCommand(@"
                SELECT TOP (2) row_id, trip_id, trip_status, is_final_close, is_terminated
                FROM tbl_trip
                WHERE trip_id = @TripId AND vehicle_no = @VehicleRowId", oConn);
            oCmd.Parameters.Add("@TripId", SqlDbType.VarChar, 100).Value = sTripId;
            oCmd.Parameters.Add("@VehicleRowId", SqlDbType.Int).Value = nVehicleRowId;
            oConn.Open();
            using var oReader = oCmd.ExecuteReader();
            if (!oReader.Read())
                return new ApiOutputWrap { Result = -1, ErrorMsg = $"Trip '{sTripId}' was not found for the selected vehicle." };

            string sCode = Convert.ToString(oReader["row_id"])!;
            string sText = Convert.ToString(oReader["trip_id"])!;
            bool lOpen = (oReader["is_final_close"] == DBNull.Value || !Convert.ToBoolean(oReader["is_final_close"]))
                && (oReader["is_terminated"] == DBNull.Value || !Convert.ToBoolean(oReader["is_terminated"]));
            if (oReader.Read())
                return new ApiOutputWrap { Result = -1, ErrorMsg = $"Trip '{sTripId}' matches multiple records for the selected vehicle." };
            if (!lOpen)
                return new ApiOutputWrap { Result = -1, ErrorMsg = $"Trip '{sTripId}' is closed or terminated." };

            return new ApiOutputWrap
            {
                Result = 1,
                ErrorMsg = "",
                DataOutPackets = new Dictionary<string, string> {
                { "TripHead", JsonConvert.SerializeObject(new { Code = sCode, Text = sText }) }
            }
            };
        }
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int oEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);
            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            ExpenseEntity oEntity = new ExpenseEntity();
            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oEntity = getEntityGraph(oEntityRowId);
            oEntity.ExpenseBatchRows = getExpenseBatchRows(oEntityRowId);
            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
            return oRetValue;
        }

        private static List<ExpenseHead> getExpenseBatchRows(int nEntityRowId)
        {
            var oRows = new List<ExpenseHead>();
            var oExistingChargeHeadIds = new HashSet<int>();

            if (nEntityRowId > 0)
            {
                using var oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn);
                using var oSqlCmd = new SqlCommand(@"
                    DECLARE @TripId int, @LhsId int, @DocTypeId int, @DocId int;

                    SELECT @TripId = trip_id2trip_head,
                           @LhsId = lhs_id2lhs_head,
                           @DocTypeId = Doc_Type2app_list,
                           @DocId = Doc_Id
                    FROM dbo.TBL_TRIP_EXPENSE_DETAILS WITH (NOLOCK)
                    WHERE row_id = @EntityRowId;

                    SELECT row_id
                    FROM dbo.TBL_TRIP_EXPENSE_DETAILS WITH (NOLOCK)
                    WHERE trip_id2trip_head = @TripId
                      AND
                      (
                          (@DocId IS NOT NULL
                           AND Doc_Id = @DocId
                           AND ISNULL(Doc_Type2app_list, -1) = ISNULL(@DocTypeId, -1))
                          OR
                          (@DocId IS NULL AND lhs_id2lhs_head = @LhsId)
                      )
                      AND ISNULL(IsExcluded, 0) = 0
                    ORDER BY charge2charge_head, row_id;", oSqlConn);
                oSqlCmd.Parameters.Add("@EntityRowId", SqlDbType.Int).Value = nEntityRowId;
                oSqlConn.Open();

                var aRowIds = new List<int>();
                using (var oReader = oSqlCmd.ExecuteReader())
                {
                    while (oReader.Read())
                        aRowIds.Add(Convert.ToInt32(oReader["row_id"]));
                }

                foreach (int nRowId in aRowIds)
                {
                    ExpenseHead? oHead = getEntityGraph(nRowId).expenseHead;
                    if (oHead == null) continue;

                    oRows.Add(oHead);
                    if (oHead.ChargeHead != null && Int32.TryParse(oHead.ChargeHead.Code, out int nChargeHeadId))
                        oExistingChargeHeadIds.Add(nChargeHeadId);
                }
            }

            using (var oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            using (var oSqlCmd = new SqlCommand(@"
               SELECT DISTINCT ch.row_id, ch.title
 FROM dbo.tbl_chrg_tmpl_def t WITH (NOLOCK)
 INNER JOIN dbo.tbl_chrg_tmpl_det d WITH (NOLOCK)
     ON d.chrg_tmpl_det2chrg_tmpl_def = t.row_id
 INNER JOIN dbo.TBL_CHRG_HEAD ch WITH (NOLOCK)
     ON ch.row_id = d.chrg_tmpl_det2chrg_head
 WHERE t.tml_id = 'TRIPENTRY'
 ORDER BY ch.title;", oSqlConn))
            {
                oSqlConn.Open();
                using var oReader = oSqlCmd.ExecuteReader();
                while (oReader.Read())
                {
                    int nChargeHeadId = Convert.ToInt32(oReader["row_id"]);
                    if (oExistingChargeHeadIds.Contains(nChargeHeadId)) continue;

                    var oHead = (ExpenseHead)RafaiWFOrmImplementation.getNewDataObject(typeof(ExpenseHead));
                    oHead.ChargeHead = new ObjectReference
                    {
                        Code = nChargeHeadId.ToString(),
                        Text = Convert.ToString(oReader["title"])
                    };
                    oHead.Amount = 0;
                    oHead.Description = String.Empty;
                    oHead.Remark = String.Empty;
                    oHead.DataState.DBAction = DBActionState.Create;
                    oRows.Add(oHead);
                }
            }

            return oRows
                .OrderBy(oRow => oRow.ChargeHead?.Text)
                .ThenBy(oRow => oRow.RowId)
                .ToList();
        }
        public static ApiOutputWrap getEntityGraph(string oEntityRowId, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            int nEntityRowId;

            try
            {
                int.TryParse(oEntityRowId, out nEntityRowId);
                ExpenseEntity oEntity = getEntityGraph(nEntityRowId);
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }
            catch (Exception oException)
            {
                string oErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "*Trip Expense saveEntityGraphMain() Exception Info *", oException.Message);
                oRetData.Add("StatusMsg", String.Format(oErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = oErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("Trip Expense saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }
        private static ExpenseEntity getEntityGraph(int oEntityRowId)
        {
            ExpenseEntity oEntity = new ExpenseEntity();
            List<object> oDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;

            try
            {
                if (oEntityRowId < 0)
                {
                    oEntity.expenseHead = (ExpenseHead)RafaiWFOrmImplementation.getNewDataObject(typeof(ExpenseHead));
                    oEntity.expenseHead.CreatedDate = DateTime.Now;
                    oEntity.expenseHead.TransactionDate = DateTime.Now;
                    oEntity.expenseHead.DataState.DBAction = DBActionState.Create;
                }

                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand userSqlCmd = new SqlCommand("lgt_sp_getEntityGraphTripExpense", oSqlConn))
                        {
                            userSqlCmd.CommandType = CommandType.StoredProcedure;
                            userSqlCmd.Parameters.AddWithValue("@nEntityRowId", oEntityRowId);
                            oSqlConn.Open();
                            oSqlReader = userSqlCmd.ExecuteReader();
                            oDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(ExpenseHead), typeof(ExpenseHead).GetProperties(), oSqlReader);

                            if (oDataObjects.Count > 0)
                            {
                                oEntity.expenseHead = (ExpenseHead)oDataObjects[0];
                                oEntity.expenseHead.DataState.DBAction = DBActionState.Update;
                            }
                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getEntityGraph()", oException);
            }

            //   ApiLogService.writeApiLog(LogType.Debug, "getEntityGraph() 01", JsonConvert.SerializeObject(oEntity));

            return oEntity;
        }
        public static ApiOutputWrap saveEntityGraphMain(string oEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();
            ExpenseEntity? oEntryEntity = null;
            ExpenseEntity? oSavedEntity = null;
            string oStatusMsg = "";
            Boolean lIsNewEntry = false;


            try
            {
                oEntryEntity = JsonConvert.DeserializeObject<ExpenseEntity>(oEntryEntityGraph);
                lIsNewEntry = (oEntryEntity.expenseHead.DataState.DBAction == DBActionState.Create) ? true : false;

                oRetResponse = managePreSaveValidations(oEntryEntity, lIsNewEntry, oCoreSessionData);

                if (oRetResponse.Result == 1)
                {
                    oStatusMsg = (oEntryEntity.expenseHead.DataState.DBAction == DBActionState.Create) ?
                        "New Trip Expense Entry created successfully with Expense No. as '{0}'." : "Existing Trip Expense with Name '{0}' updated successfully.";

                    oPreSaveData = managePreSaveData(oEntryEntity!, oCoreSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oEntryEntity!, oPreSaveData, oCoreSessionData);
                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.expenseHead.RowId));

                    oRetData.Add("StatusMsg", String.Format(oStatusMsg, oSavedEntity.expenseHead.RowId!));

                    // Return the persisted row for creates as well as updates so
                    // callers receive its generated RowId and saved references.
                    oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedEntity));

                    oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };

                }
                else
                {
                    oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = oRetResponse.ErrorMsg, DataOutPackets = oRetData };
                }

            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "* Trip Expense saveEntityGraphMain() Exception Info *", oException.Message);
                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("Trip Expense saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }
        private static ApiOutputWrap managePreSaveValidations(ExpenseEntity oEntryEntity, Boolean lIsNewEntity, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oParms = new Dictionary<string, string>();
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };

            if ((lIsNewEntity))
            {

            }
            else
            {
                ApiLogService.writeApiLog(LogType.Debug, "managePreSaveValidations() 01 Edit mode", "Trip Expense managePreSaveValidations edit mode");
            }

            return oRetResponse;
        }
        private static Dictionary<string, string> managePreSaveData(ExpenseEntity oEntryEntity, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            ExpenseHead oexpenseHead = oEntryEntity.expenseHead!;

            List<string> oAddedRowIds = new List<string>();
            List<string> oDeletedRowIds = new List<string>();

            if (oexpenseHead.DataState.DBAction == DBActionState.Create)
            {

            }

            //foreach (IssueDeatils oDetail in oEntryEntity.issueDeatils)
            //{
            //    if (oDetail.DataState.DBAction == DBActionState.Create)
            //    {
            //        oAddedRowIds.Add(oDetail.RowId.ToString());
            //    }
            //    else if (oDetail.DataState.DBAction == DBActionState.Delete)
            //    {
            //        oDeletedRowIds.Add(oDetail.RowId.ToString());
            //    }
            //}

            string AddedIssueRowIds = string.Join(",", oAddedRowIds.ToArray());
            string DeletedIssueRowIds = string.Join(",", oDeletedRowIds.ToArray());
            oRetValues.Add("AddedRowIds", AddedIssueRowIds);
            oRetValues.Add("DeletedRowIds", DeletedIssueRowIds);
            return oRetValues;
        }
        private static ExpenseEntity saveEntityGraphByOrm(ExpenseEntity oPreProcessedEntity, Dictionary<string, string> oPreSaveData, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();

            oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            Boolean lIsNewEntry = (oPreProcessedEntity.expenseHead.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);


            string oSaveSql = "", oPostSaveSql = "";
            string oSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "Trip Expense Save Block");

            object[] oTableObjects = { };
            ExpenseEntity oRetValue = new ExpenseEntity();

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 01", String.Format("Saved Begin. Trip Expense Entry mode is '{0}'", oPreProcessedEntity.expenseHead.DataState.DBAction));

            oSaveBlock = oSaveBlock.Replace("%SAVE-BLOCK-ID%", "Trip Expense Save Block");
            oSaveBlock = oSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            oSaveBlock = oSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");
            oPostSaveSql = @"
             exec lgt_sp_postSaveTripExpense 
                       @nRowId = {0},
                       @lIsNewEntry = {1},
                       @nLoginBranchRowId = {2},
                       @nLoginAccount = {3},
                        @nLoginUser = {4},
                        @LoginDeptID = {5},
                        @finYearID ={6},
	                    @sFinancialYear = '{7}',   
                        @sAddedRowIds = '{8}', 
                        @sDeletedRowIds = '{9}',
                        @sJsonEntity ='{10}',
                        @PostTripExpenseOnSave = {11};
                 ";


            if (lIsNewEntry)
            {
                //oPreProcessedEntity.expenseHead.Vehicle = Path.GetRandomFileName().Replace(".", "");
            }
            else
            {
                oPreProcessedEntity.expenseHead.ModifiedDate = DateTime.Now;
            }

            oTableObjects = new List<ExpenseHead>() { oPreProcessedEntity.expenseHead! }.ToArray();
            oSaveSqls.Add("expenseHead",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(ExpenseHead)),
                        oTableObjects,
                        typeof(ExpenseHead).GetProperties(), -1)
                    );

            oSaveSql = oSaveSql + oSaveSqls["expenseHead"].DeleteSql;
            oSaveSql = oSaveSql + oSaveSqls["expenseHead"].InsertSql;
            oSaveSql = oSaveSql + oSaveSqls["expenseHead"].UpdateSql;


            oPostSaveSql = String.Format(oPostSaveSql,
                    oPreProcessedEntity.expenseHead.RowId, (lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code,
                      oLogisticSessionData.LoginAccount.Code,
                    oLogisticSessionData.LoginUser.Code,
                    oLogisticSessionData.LoginDept.Code,
                    oLogisticSessionData.FinancialYearObj.Code,
                    sFinancialYear,

                    oPreSaveData["AddedRowIds"], oPreSaveData["DeletedRowIds"],
                    JsonConvert.SerializeObject(oPreProcessedEntity),
                    (oPreProcessedEntity.PostTripExpenseOnSave ? "1" : "0")
                );

            oSaveBlock = oSaveBlock.Replace("%CUSTOM-POST-SQL%", oPostSaveSql);
            oSaveBlock = oSaveBlock.Replace("%SAVE-SQL%", oSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", oSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref oSaveBlock);
            oRetValue = getEntityGraph(oPreProcessedEntity.expenseHead.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 03", String.Format("Save Done. Row Id, Expense Head Id are {0} {1}", oRetValue.expenseHead.RowId, oRetValue.expenseHead.RowId));

            return oRetValue;
        }
    }
}
