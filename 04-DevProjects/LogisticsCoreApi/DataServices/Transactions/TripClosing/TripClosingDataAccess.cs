
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Settlement;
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
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataServices.Contract;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Contract;
using RafaiWFCore.BaseDataServices;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.TripClosing;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Lhs;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Firstmile;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Expense;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.SalesContract;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.DRS;


namespace LogisticsCoreApi.DataServices.Transactions.TripClosing
{
    public class TripClosingDataAccess : BaseUiDataServicesHandler
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            TripEntity oTripEntity = new TripEntity();

            // app variables
            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));

            // dropdowns
            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            // entity graph
            ensureTripNumber(nEntityRowId);
            oTripEntity = getEntityGraph(nEntityRowId);

            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oTripEntity));

            // empty records for UI
            oRetValue.Add("EmptyRunEmptyRecord", JsonConvert.SerializeObject(getEmptyRunEmptyRecord()));
            oRetValue.Add("AdvanceEmptyRecord", JsonConvert.SerializeObject(getAdvanceEmptyRecord()));
            oRetValue.Add("DieselEmptyRecord", JsonConvert.SerializeObject(getDieselEmptyRecord()));
            oRetValue.Add("TollTaxDetailEmptyRecord", JsonConvert.SerializeObject(getTollTaxDetailEmptyRecord()));
            oRetValue.Add("LASEmptyRecord", JsonConvert.SerializeObject(getLASEmptyRecord()));
            oRetValue.Add("ExpenseDetailRecord", JsonConvert.SerializeObject(getExpenseEmptyRecord()));

            return oRetValue;
        }
        private static ExpenseHead getExpenseEmptyRecord()
        {
            var oRetValue = (ExpenseHead)RafaiWFOrmImplementation.getNewDataObject(typeof(ExpenseHead));
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;

        }

        // -------- Empty Records (for UI binding) ----------
        private static EmptyRunEntry getEmptyRunEmptyRecord()
        {
            var oRetValue = (EmptyRunEntry)RafaiWFOrmImplementation.getNewDataObject(typeof(EmptyRunEntry));
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }

        private static AdvanceEntry getAdvanceEmptyRecord()
        {
            var oRetValue = new AdvanceEntry
            {
                DataState = new DataState { DBAction = DBActionState.Create, Filtered = false, Valid = true }
            };
            return oRetValue;
        }

        private static FuelDataModel getDieselEmptyRecord()
        {
            var oRetValue = (FuelDataModel)RafaiWFOrmImplementation.getNewDataObject(typeof(FuelDataModel));
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }

        private static TollTaxDetailModel getTollTaxDetailEmptyRecord()
        {
            var oRetValue = (TollTaxDetailModel)RafaiWFOrmImplementation.getNewDataObject(typeof(TollTaxDetailModel));
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }

        private static LASIndentEntry getLASEmptyRecord()
        {
            var oRetValue = (LASIndentEntry)RafaiWFOrmImplementation.getNewDataObject(typeof(LASIndentEntry));
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }

        // -------- Get Entity Graph ----------
        public static ApiOutputWrap getEntityGraph(string sEntityRowId, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            int nEntityRowId;
            try
            {
                int.TryParse(sEntityRowId, out nEntityRowId);

                ensureTripNumber(nEntityRowId);
                TripEntity oEntity = getEntityGraph(nEntityRowId);
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "* TripClosing getEntityGraph() Exception *", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("TripClosing getEntityGraph()", oException);
            }

            return oRetResponse;
        }

        public static ApiOutputWrap getTripPrintData(string sEntityRowId)
        {
            var oResult = new ApiOutputWrap
            {
                Result = 1,
                ErrorMsg = "",
                DataOutPackets = new Dictionary<string, string>()
            };

            if (!int.TryParse(sEntityRowId, out int nEntityRowId) || nEntityRowId <= 0)
            {
                return new ApiOutputWrap
                {
                    Result = -1,
                    ErrorMsg = "A saved Trip Closing row is required for printing.",
                    DataOutPackets = new Dictionary<string, string>()
                };
            }

            try
            {
                using var oConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn);
                using var oCmd = new SqlCommand("dbo.lgt_sp_getTripSettlementReportData", oConn)
                {
                    CommandType = CommandType.StoredProcedure
                };
                oCmd.Parameters.Add("@TripRowId", SqlDbType.Int).Value = nEntityRowId;
                oConn.Open();

                var reportData = oCmd.ExecuteScalar() as string;
                if (string.IsNullOrWhiteSpace(reportData))
                    throw new InvalidOperationException("Trip Closing report data was not returned.");

                oResult.DataOutPackets["ReportData"] = reportData;
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("TripClosingDataAccess.getTripPrintData()", oException);
                oResult.Result = -1;
                oResult.ErrorMsg = "Unable to load Trip Closing print data.";
            }

            return oResult;
        }

        // The UI calls this after a vehicle is selected for a new trip.  Keeping the
        // lookup here makes the previous-trip KM rule authoritative and avoids
        // relying on a value cached in the browser.
        public static ApiOutputWrap getVehicleKmStatus(string sVehicleRowId, string sTripRowId)
        {
            var oResult = new ApiOutputWrap { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() };
            if (!int.TryParse(sVehicleRowId, out int nVehicleRowId) || nVehicleRowId <= 0)
                return oResult;

            int.TryParse(sTripRowId, out int nTripRowId);
            const string sSql = @"
SELECT TOP (1) close_km
FROM dbo.tbl_trip WITH (NOLOCK)
WHERE vehicle_no = @VehicleRowId
  AND is_final_close = 1
  AND row_id <> @TripRowId
  AND close_km IS NOT NULL
ORDER BY close_date DESC, row_id DESC;";
            using var oConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn);
            using var oCmd = new SqlCommand(sSql, oConn);
            oCmd.Parameters.AddWithValue("@VehicleRowId", nVehicleRowId);
            oCmd.Parameters.AddWithValue("@TripRowId", nTripRowId);
            oConn.Open();
            object? oKm = oCmd.ExecuteScalar();
            oResult.DataOutPackets["PreviousCloseKm"] = oKm == null || oKm == DBNull.Value ? "" : Convert.ToString(oKm) ?? "";
            return oResult;
        }

        // An older/open trip can exist before its document number was created.
        // Repair it as it is read so all screens use the same persisted number.
        private static void ensureTripNumber(int nTripRowId)
        {
            if (nTripRowId <= 0)
                return;

            using var oConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn);
            using var oCmd = new SqlCommand("dbo.lgt_sp_ensureTripClosingTripId", oConn)
            {
                CommandType = CommandType.StoredProcedure
            };
            oCmd.Parameters.AddWithValue("@nRowId", nTripRowId);
            oConn.Open();
            oCmd.ExecuteNonQuery();
        }

        private static TripEntity getEntityGraph(int nEntityRowId, string sStoredProcedure = "lgt_sp_getTripEntityGraph")
        {
            TripEntity oTripEntity = new TripEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;

            try
            {
                if (nEntityRowId < 0)
                {
                    // New Trip
                    oTripEntity.TripDetail = (TripDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(TripDetail));
                    oTripEntity.TripDetail.CreateDate = DateTime.UtcNow;
                    oTripEntity.TripDetail.DataState.DBAction = DBActionState.Create;

                    oTripEntity.EmptyRuns = new List<EmptyRunEntry>();
                    oTripEntity.Advances = new List<AdvanceEntry>();
                    oTripEntity.Diesels = new List<FuelDataModel>();
                    oTripEntity.TollTaxDetails = new List<TollTaxDetailModel>();
                    oTripEntity.LASIndents = new List<LASIndentEntry>();
                    oTripEntity.ExpenseDetails = new List<ExpenseHead>();
                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand(sStoredProcedure, oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);
                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();

                            // TripDetail
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(TripDetail), typeof(TripDetail).GetProperties(), oSqlReader);
                            if (aDataObjects.Count > 0)
                            {
                                oTripEntity.TripDetail = (TripDetail)aDataObjects[0];
                                oTripEntity.TripDetail.DataState.DBAction = DBActionState.Update;
                            }

                            // EmptyRuns
                            oSqlReader.NextResult();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(EmptyRunEntry), typeof(EmptyRunEntry).GetProperties(), oSqlReader);
                            oTripEntity.EmptyRuns = aDataObjects.Cast<EmptyRunEntry>().ToList();
                            oTripEntity.EmptyRuns.ForEach(r => r.DataState.DBAction = DBActionState.Update);

                            // Advances
                            oSqlReader.NextResult();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LhsAdvance), typeof(LhsAdvance).GetProperties(), oSqlReader);
                            oTripEntity.LhsAdvances = aDataObjects.Cast<LhsAdvance>().ToList();
                            oTripEntity.LhsAdvances.ForEach(r => r.DataState.DBAction = DBActionState.Update);




                            oSqlReader.NextResult();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(FirstmileCharge), typeof(FirstmileCharge).GetProperties(), oSqlReader);
                            oTripEntity.FirstMileCharges = aDataObjects.Cast<FirstmileCharge>().ToList();
                            oTripEntity.FirstMileCharges.ForEach(r => r.DataState.DBAction = DBActionState.Update);

                            oSqlReader.NextResult();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(DRSPurchaseCharge), typeof(DRSPurchaseCharge).GetProperties(), oSqlReader);
                            oTripEntity.DrsCharges = aDataObjects.Cast<DRSPurchaseCharge>().ToList();
                            oTripEntity.DrsCharges.ForEach(r => r.DataState.DBAction = DBActionState.Update);




                            // Diesels
                            oSqlReader.NextResult();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(FuelDataModel), typeof(FuelDataModel).GetProperties(), oSqlReader);
                            oTripEntity.Diesels = aDataObjects.Cast<FuelDataModel>().ToList();
                            oTripEntity.Diesels.ForEach(r => r.DataState.DBAction = DBActionState.Update);

                            // Fastags
                            oSqlReader.NextResult();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(TollTaxDetailModel), typeof(TollTaxDetailModel).GetProperties(), oSqlReader);
                            oTripEntity.TollTaxDetails = aDataObjects.Cast<TollTaxDetailModel>().ToList();
                            oTripEntity.TollTaxDetails.ForEach(r => r.DataState.DBAction = DBActionState.Update);

                            // LAS Indents
                            oSqlReader.NextResult();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LhsHead), typeof(LhsHead).GetProperties(), oSqlReader);
                            oTripEntity.lhsheadList = aDataObjects.Cast<LhsHead>().ToList();
                            populateLhsTouchingBranches(oTripEntity.lhsheadList);
                            oTripEntity.lhsheadList.ForEach(r => r.DataState.DBAction = DBActionState.Update);

                            oSqlReader.NextResult();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(DRSHead), typeof(DRSHead).GetProperties(), oSqlReader);
                            oTripEntity.drsheadList = aDataObjects.Cast<DRSHead>().ToList();
                            oTripEntity.drsheadList.ForEach(r => r.DataState.DBAction = DBActionState.Update);

                            oSqlReader.NextResult();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(ExpenseHead), typeof(ExpenseHead).GetProperties(), oSqlReader);
                            oTripEntity.ExpenseDetails = aDataObjects.Cast<ExpenseHead>().ToList();
                            oTripEntity.ExpenseDetails.ForEach(r => r.DataState.DBAction = DBActionState.Update);

                        }
                    }

                    filterStaleVehicleDocuments(oTripEntity);
                }
            }
            catch (Exception ex)
            {
                ApiLogService.writeExceptionApiLog("TripClosingDataAccess.getEntityGraph()", ex);
            }

            return oTripEntity;
        }

        // The graph SP returns TouchingBranches, but it is a calculated field
        // (not a tbl_lhs_head column) and older ORM mappings can omit it. Read
        // it explicitly so the DOC grid always receives the GDM To Branch list.
        private static void populateLhsTouchingBranches(IEnumerable<LhsHead> aLhsHeads)
        {
            var aLhsRows = aLhsHeads
                .Where(oLhs => oLhs.RowId > 0)
                .ToList();

            if (!aLhsRows.Any())
                return;

            string sLhsRowIds = string.Join(",", aLhsRows.Select(oLhs => oLhs.RowId).Distinct());
            const string sSqlPrefix = @"
;WITH TouchingBranchData AS
(
    SELECT DISTINCT
        ld.lhs_det2lhs_head AS LhsRowId,
        b.branch_name
    FROM dbo.tbl_lhs_det AS ld
    INNER JOIN dbo.tbl_gdm_head AS gh
        ON gh.row_id = ld.lhs_gdm2gdm_head
    INNER JOIN dbo.tbl_branch AS b
        ON b.row_id = gh.gdm_to_br2branch
    WHERE NULLIF(LTRIM(RTRIM(b.branch_name)), '') IS NOT NULL
      AND ld.lhs_det2lhs_head IN (";
            const string sSqlSuffix = @")
)
SELECT LhsRowId, STRING_AGG(branch_name, ', ') AS TouchingBranches
FROM TouchingBranchData
GROUP BY LhsRowId;";

            var oTouchingBranchByLhs = new Dictionary<int, string>();
            using var oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn);
            using var oSqlCmd = new SqlCommand(sSqlPrefix + sLhsRowIds + sSqlSuffix, oSqlConn);
            oSqlConn.Open();
            using var oSqlReader = oSqlCmd.ExecuteReader();
            while (oSqlReader.Read())
            {
                int nLhsRowId = Convert.ToInt32(oSqlReader["LhsRowId"]);
                oTouchingBranchByLhs[nLhsRowId] = oSqlReader["TouchingBranches"]?.ToString() ?? string.Empty;
            }

            foreach (var oLhs in aLhsRows)
                oLhs.TouchingBranches = oTouchingBranchByLhs.TryGetValue(oLhs.RowId, out string? sTouchingBranches)
                    ? sTouchingBranches
                    : string.Empty;
        }

        private static void filterStaleVehicleDocuments(TripEntity oTripEntity)
        {
            if (oTripEntity?.TripDetail == null)
                return;

            // Finalized trips already receive only their linked DOC rows from
            // the read model; their child details still need the same scope.
            if (oTripEntity.TripDetail.IsFinalClose)
            {
                filterDetailRowsToDocumentTab(oTripEntity);
                return;
            }

            int nTripRowId = oTripEntity.TripDetail.RowId;
            DateTime? dTripCreateDate = oTripEntity.TripDetail.CreateDate;

            var lhsTripLinks = getHeadTripLinks(
                "tbl_lhs_head",
                "lhs_head2trip",
                oTripEntity.lhsheadList.Select(x => x.RowId)
            );

            oTripEntity.lhsheadList = oTripEntity.lhsheadList
                .Where(x => isEligibleTripClosingDocumentStatus(x.Status) && shouldKeepHeadForOpenTrip(
                    x.RowId,
                    x.CreatedDate ?? x.EntryDate,
                    nTripRowId,
                    dTripCreateDate,
                    lhsTripLinks))
                .ToList();

            var drsTripLinks = getHeadTripLinks(
                "TBL_TEMPOSHEET_HEAD",
                "ts_head2trip",
                oTripEntity.drsheadList.Select(x => x.RowId)
            );

            oTripEntity.drsheadList = oTripEntity.drsheadList
                .Where(x => isEligibleTripClosingDocumentStatus(x.DRSStatus) && shouldKeepHeadForOpenTrip(
                    x.RowId,
                    x.EntryDate == DateTime.MinValue ? x.TDate : x.EntryDate,
                    nTripRowId,
                    dTripCreateDate,
                    drsTripLinks))
                .ToList();

            // Advance is read through its own procedure. Fuel, FASTag and trip
            // expense are returned with the graph, so make their document scope
            // match the DOC tab as well.  Unlinked rows stay visible because
            // they are valid trip-level entries, not document-level entries.
            filterDetailRowsToDocumentTab(oTripEntity);
        }

        private static void filterDetailRowsToDocumentTab(TripEntity oTripEntity)
        {
            var aLhsIds = oTripEntity.lhsheadList
                .Where(x => x.RowId > 0)
                .Select(x => x.RowId)
                .ToHashSet();
            var aDrsIds = oTripEntity.drsheadList
                .Where(x => x.RowId > 0)
                .Select(x => x.RowId)
                .ToHashSet();

            bool isDocumentInDocTab(ObjectReference? oDocumentType, ObjectReference? oDocumentNo, ObjectReference? oLhs)
            {
                if (int.TryParse(oLhs?.Code, out int nLhsId) && nLhsId > 0)
                    return aLhsIds.Contains(nLhsId);

                if (!int.TryParse(oDocumentNo?.Code, out int nDocumentId) || nDocumentId <= 0)
                    return true;

                string sDocumentType = (oDocumentType?.Text ?? string.Empty).Trim().ToUpperInvariant();
                return sDocumentType switch
                {
                    "LHS" => aLhsIds.Contains(nDocumentId),
                    "DRS" or "TS" => aDrsIds.Contains(nDocumentId),
                    // First-mile documents are not part of the DOC grid.
                    // Preserve them so existing first-mile workflow is unchanged.
                    _ => true
                };
            }

            oTripEntity.Diesels = oTripEntity.Diesels
                .Where(x => isDocumentInDocTab(x.DocType, x.DocNo, x.LhsHead))
                .ToList();
            oTripEntity.TollTaxDetails = oTripEntity.TollTaxDetails
                .Where(x => isDocumentInDocTab(x.DocType, x.DocNo, x.LhsId2LhsHead))
                .ToList();
            oTripEntity.ExpenseDetails = oTripEntity.ExpenseDetails
                .Where(x => isDocumentInDocTab(x.DocType, x.DocNo, x.LhsHead))
                .ToList();
        }

        private static bool isEligibleTripClosingDocumentStatus(ObjectReference? oStatus)
        {
            string sStatus = (oStatus?.Text ?? string.Empty).Trim().ToUpperInvariant();
            if (string.IsNullOrWhiteSpace(sStatus))
                return true;

            string[] aClosedStatusTexts =
            {
                //"CLOSED",
                //"DELIVERED",
                //"CANCELED",
                //"CANCELLED",
                //"PARKED",
                //"SETTLED"
                ""
            };

            return !aClosedStatusTexts.Contains(sStatus);
        }

        private static bool shouldKeepHeadForOpenTrip(
            int nRowId,
            DateTime? dDocumentDate,
            int nTripRowId,
            DateTime? dTripCreateDate,
            Dictionary<int, int?> tripLinks)
        {
            if (tripLinks.TryGetValue(nRowId, out int? nLinkedTripId) && nLinkedTripId.HasValue && nLinkedTripId.Value > 0)
                return nLinkedTripId.Value == nTripRowId;

            if (!dTripCreateDate.HasValue || !dDocumentDate.HasValue)
                return true;

            return dDocumentDate.Value >= dTripCreateDate.Value;
        }

        private static Dictionary<int, int?> getHeadTripLinks(string sTableName, string sTripColumnName, IEnumerable<int> aRowIds)
        {
            var aSafeRowIds = aRowIds
                .Where(nRowId => nRowId > 0)
                .Distinct()
                .ToList();

            var aRetValue = new Dictionary<int, int?>();
            if (!aSafeRowIds.Any())
                return aRetValue;

            string sRowIds = string.Join(",", aSafeRowIds);
            string sSql = $@"
SELECT row_id, {sTripColumnName}
FROM dbo.{sTableName} WITH (NOLOCK)
WHERE row_id IN ({sRowIds});";

            using var oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn);
            using var oSqlCmd = new SqlCommand(sSql, oSqlConn);
            oSqlConn.Open();
            using var oReader = oSqlCmd.ExecuteReader();
            while (oReader.Read())
            {
                int nRowId = Convert.ToInt32(oReader["row_id"]);
                int? nTripId = oReader[sTripColumnName] == DBNull.Value
                    ? null
                    : Convert.ToInt32(oReader[sTripColumnName]);

                aRetValue[nRowId] = nTripId;
            }

            return aRetValue;
        }

        public static FirstmileHead GetFirstMileHeadByRowId(int rowId)
        {
            using var oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn);
            using var oSqlCmd = new SqlCommand("lgt_sp_getFirstmileHeadForUpdate", oSqlConn);
            SqlDataReader oSqlReader = null!;
            oSqlCmd.CommandType = CommandType.StoredProcedure;
            oSqlCmd.Parameters.AddWithValue("@FirstmileID", rowId);
            oSqlConn.Open();
            oSqlReader = oSqlCmd.ExecuteReader();




            var objs = RafaiWFOrmImplementation.getSqlToObject(
                typeof(FirstmileHead),
                typeof(FirstmileHead).GetProperties(),
                oSqlReader
            );

            return objs.Count > 0 ? (FirstmileHead)objs[0] : null;
        }
        public static LhsHead getLhsHeadByRowId(int rowId)
        {
            using var oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn);
            using var oSqlCmd = new SqlCommand("lgt_sp_getLhsHead", oSqlConn);
            SqlDataReader oSqlReader = null!;
            oSqlCmd.CommandType = CommandType.StoredProcedure;
            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", rowId);
            oSqlConn.Open();
            oSqlReader = oSqlCmd.ExecuteReader();




            var objs = RafaiWFOrmImplementation.getSqlToObject(
                typeof(LhsHead),
                typeof(LhsHead).GetProperties(),
                oSqlReader
            );

            return objs.Count > 0 ? (LhsHead)objs[0] : null;

        }

        public static ApiOutputWrap saveEntityGraphMain(string sTripEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new();
            Dictionary<string, string> oPreSaveData = new();

            TripEntity? oUserEntryEntity = null;
            TripEntity? oSavedEntity = null;
            string sStatusMsg = "";

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);
                oUserEntryEntity = JsonConvert.DeserializeObject<TripEntity>(sTripEntityGraph);

                lIsNewEntry = (oUserEntryEntity.TripDetail.DataState.DBAction == DBActionState.Create);

                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oCoreSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (oUserEntryEntity.TripDetail.DataState.DBAction == DBActionState.Create) ?
                    " New Entry created successfully with submission  as '{0}'." : "Existing Entry with Id '{0}' saved successfully.";


                    oPreSaveData = managePreSaveData(oUserEntryEntity, oCoreSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity, oPreSaveData, oCoreSessionData);

                    oRetData.Add("DocRowId", $"{oSavedEntity.TripDetail.RowId}");
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.TripDetail.TripId!));

                    if (lIsNewEntry)
                        oRetData.Add("DataEntity", JsonConvert.SerializeObject(getEntityGraph(-1)));
                    else
                        oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedEntity));

                    oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
                }
            }
            catch (Exception ex)
            {
                string sErrorMsg = ex.Message;
                ApiLogService.writeApiLog(LogType.Debug, "* TripClosing saveEntityGraphMain() Exception Info *", ex.Message);

                oRetData.Add("StatusMsg", sErrorMsg);
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("TripClosing saveEntityGraphMain()", ex);
            }
            return oRetResponse;
        }

        private static ApiOutputWrap managePreSaveValidations(TripEntity tripEntity, Boolean lIsNewEntity, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetData = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new() };

            try
            {
                double nStartKm = tripEntity.TripDetail.StartKm ?? 0;
                double nCloseKm = tripEntity.TripDetail.CloseKm ?? 0;
                bool lIsFinalClose = tripEntity.TripDetail.IsFinalClose;

                // An open trip may not have a Close KM yet.  Once a Close KM
                // is supplied, and always at Final Close, it cannot precede
                // the recorded Start KM.
                if ((lIsFinalClose || nCloseKm > 0) && nCloseKm < nStartKm)
                {
                    oRetData.Result = -1;
                    oRetData.ErrorMsg = "Close KM cannot be less than Start KM.";
                    return oRetData;
                }

                // Example: prevent duplicate TripId
                if (lIsNewEntity && !string.IsNullOrEmpty(tripEntity.TripDetail.TripId))
                {
                    if (false)
                    {
                        oRetData.Result = -1;
                        oRetData.ErrorMsg = "Duplicate TripId found!";
                        return oRetData;
                    }
                }
            }
            catch (Exception ex)
            {
                ApiLogService.writeExceptionApiLog("managePreSaveValidations(TripClosing)", ex);
                oRetData.Result = -1;
                oRetData.ErrorMsg = "Error in TripClosing validations: " + ex.Message;
            }

            return oRetData;
        }

        private static bool CheckIfTripIdExists(string tripId, int currentRowId)
        {
            bool exists = false;
            using (SqlConnection conn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            using (SqlCommand cmd = new SqlCommand("lgt_sp_validate_TripId", conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;
                cmd.Parameters.AddWithValue("@TripId", tripId);
                cmd.Parameters.AddWithValue("@RowID", currentRowId);
                conn.Open();
                int count = Convert.ToInt32(cmd.ExecuteScalar());
                exists = count > 0;
            }
            return exists;
        }

        private static Dictionary<string, string> managePreSaveData(TripEntity tripEntity, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> ret = new();
            List<string> added = new();
            List<string> deleted = new();

            // Track child inserts/deletes for each child collection

            // EmptyRuns
            foreach (var run in tripEntity.EmptyRuns)
            {
                if (run.DataState.DBAction == DBActionState.Create)
                    added.Add(run.RowId.ToString());
                else if (run.DataState.DBAction == DBActionState.Delete)
                    deleted.Add(run.RowId.ToString());
            }

            // Advances
            foreach (var adv in tripEntity.Advances)
            {
                if (adv.DataState.DBAction == DBActionState.Create)
                    added.Add(adv.RowId.ToString());
                else if (adv.DataState.DBAction == DBActionState.Delete)
                    deleted.Add(adv.RowId.ToString());
            }

            // Diesels
            foreach (var diesel in tripEntity.Diesels)
            {
                if (diesel.DataState.DBAction == DBActionState.Create)
                    added.Add(diesel.RowId.ToString());
                else if (diesel.DataState.DBAction == DBActionState.Delete)
                    deleted.Add(diesel.RowId.ToString());
            }

            // Fastags / TollTaxDetails
            foreach (var toll in tripEntity.TollTaxDetails)
            {
                if (toll.DataState.DBAction == DBActionState.Create)
                    added.Add(toll.RowId.ToString());
                else if (toll.DataState.DBAction == DBActionState.Delete)
                    deleted.Add(toll.RowId.ToString());
            }

            // Add joined strings to dictionary
            ret.Add("AddedRowIds", string.Join(",", added));
            ret.Add("DeletedRowIds", string.Join(",", deleted));

            return ret;
        }


        public static ApiOutputWrap ExcelImport(Dictionary<string, string> DataInPackets, CoreSessionData oLogisticSessionData)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            SqlConnection oSqlConn = null;
            SqlCommand oSqlCmd = null;
            SqlDataReader oSqlReader = null;

            try
            {

                // The JSON data (Excel data) received from frontend
                string jsonData = DataInPackets.ContainsKey("JsonData") ? DataInPackets["JsonData"] : string.Empty;

                if (string.IsNullOrWhiteSpace(jsonData))
                {
                    oApiOutputWrap.Result = -1;
                    oApiOutputWrap.ErrorMsg = "No Excel data received.";
                    return oApiOutputWrap;
                }

                using (oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (oSqlCmd = new SqlCommand("lgt_sp_getExcelToll", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@JsonData", jsonData);

                        oSqlConn.Open();
                        using (SqlDataAdapter da = new SqlDataAdapter(oSqlCmd))
                        {

                            DataTable dtResult = new DataTable();
                            da.Fill(dtResult);

                            // ✅ Convert DataTable → JSON string
                            string jsonResult = JsonConvert.SerializeObject(dtResult);

                            oApiOutputWrap.Result = 1;
                            oApiOutputWrap.ErrorMsg = string.Empty;

                            oApiOutputWrap.DataOutPackets = new Dictionary<string, string>
                            {
                                {
                                    "ResultData", jsonResult
                                }
                            };


                        }
                    }
                }
            }
            catch (Exception ex)
            {
                oApiOutputWrap.Result = -1;
                oApiOutputWrap.ErrorMsg = "Error while processing Excel import: " + ex.Message;
            }

            return oApiOutputWrap;
        }

        private static TripEntity saveEntityGraphByOrm(TripEntity entity, Dictionary<string, string> preSaveData, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            bool lIsNewEntry = (entity.TripDetail.DataState.DBAction == DBActionState.Create);
            int.TryParse(oLogisticSessionData.LoginUser?.Code, out int nLoginUserRowId);
            int.TryParse(oLogisticSessionData.LoginBranch?.Code, out int nLoginBranchRowId);
            var oLoginBranch = new ObjectReference
            {
                Code = nLoginBranchRowId > 0 ? nLoginBranchRowId.ToString() : "-1",
                Text = oLogisticSessionData.LoginBranch?.Text ?? string.Empty
            };

            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "TripClosing Save Block");

            object[] aTableObjects = { };
            object[] oTableObjects = { };

            if (lIsNewEntry)
            {
                entity.TripDetail.CreateDate = DateTime.UtcNow;
                entity.TripDetail.CreatedBy = nLoginUserRowId > 0 ? nLoginUserRowId : null;
                entity.TripDetail.TripCreateUser = nLoginUserRowId > 0 ? nLoginUserRowId : null;
                entity.TripDetail.TripCreateBranch = oLoginBranch;
            }
            else
            {
                entity.TripDetail.UpdateDate = DateTime.UtcNow;
                entity.TripDetail.UpdatedBy = nLoginUserRowId > 0 ? nLoginUserRowId : null;
                if (nLoginBranchRowId > 0)
                    entity.TripDetail.TripUpdateBranch = oLoginBranch;

                // Older trips may not have creation audit values. Keep the
                // original values when present and backfill only missing ones.
                if (!entity.TripDetail.CreatedBy.HasValue || entity.TripDetail.CreatedBy <= 0)
                    entity.TripDetail.CreatedBy = nLoginUserRowId > 0 ? nLoginUserRowId : null;
                if (!entity.TripDetail.TripCreateUser.HasValue || entity.TripDetail.TripCreateUser <= 0)
                    entity.TripDetail.TripCreateUser = entity.TripDetail.CreatedBy;
                if (entity.TripDetail.TripCreateBranch == null ||
                    !Int32.TryParse(entity.TripDetail.TripCreateBranch.Code, out int nCreatedBranchId) ||
                    nCreatedBranchId <= 0)
                    entity.TripDetail.TripCreateBranch = oLoginBranch;
            }
            sSaveBlock = @"
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET ARITHABORT ON;
SET NUMERIC_ROUNDABORT OFF;
" + sSaveBlock;
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");
            // Master

            aTableObjects = new List<TripDetail>() { entity.TripDetail }.ToArray();

            oSaveSqls.Add("TripDetail",
                RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(TripDetail)),
                    aTableObjects,
                    typeof(TripDetail).GetProperties(),
                    -1));

            // EmptyRun
            aTableObjects = entity.lhsheadList.ToArray();

            oSaveSqls.Add("LhsheadList",
               RafaiWFOrmImplementation.getSaveSql(
                   RafaiWFOrmImplementation.getObjectInfo(typeof(LhsHead)),
                   aTableObjects,
                   typeof(LhsHead).GetProperties(),
                   -1));

            aTableObjects = entity.drsheadList.ToArray();
            oSaveSqls.Add("DrsHeadList",
              RafaiWFOrmImplementation.getSaveSql(
                  RafaiWFOrmImplementation.getObjectInfo(typeof(DRSHead)),
                  aTableObjects,
                  typeof(DRSHead).GetProperties(),
                  -1));
            aTableObjects = entity.EmptyRuns.ToArray();
            oSaveSqls.Add("EmptyRun",
                RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(EmptyRunEntry)),
                    aTableObjects,
                    typeof(EmptyRunEntry).GetProperties(),
                    entity.TripDetail.RowId));

            // 4. Save LHS Advances
            int idx = 0;

            foreach (var charge in entity.LhsAdvances)
            {
                int parentId =
                    charge.DocNo?.Code != null && charge.DocNo.Code != "-1"
                    ? int.Parse(charge.DocNo.Code)
                    : -1;
                charge.TripId = entity.TripDetail.RowId;
                oSaveSqls.Add(
                    $"LhsAdvance_{idx++}",   // ✅ UNIQUE KEY
                    RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(LhsAdvance)),
                        new object[] { charge },
                        typeof(LhsAdvance).GetProperties(),
                        parentId
                    )
                );
            }

            int idx3 = 0;
            foreach (var charge in entity.DrsCharges)
            {
                int advChargeHeadId = GetChargeHeadRowId("@ADV");
                //268435588
                charge.ChargeHead = advChargeHeadId;
                oSaveSqls.Add(
                    $"DrsCharge_{idx3++}",
                    RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(DRSPurchaseCharge)),
                        new object[] { charge },   // SINGLE ROW
                        typeof(DRSPurchaseCharge).GetProperties(),
                        int.Parse(charge.DocNo.Code)   // per-row parent
                    )
                );
            }





            //aTableObjects = entity.LASIndents.ToArray();
            //oSaveSqls.Add("LASIndent",
            //    RafaiWFOrmImplementation.getSaveSql(
            //        RafaiWFOrmImplementation.getObjectInfo(typeof(LASIndentEntry)),
            //        aTableObjects,
            //        typeof(LASIndentEntry).GetProperties(),
            //        entity.TripDetail.RowId));
            //entity.LhsHeads = new List<LhsHead>();
            //foreach (var rec in aTableObjects)
            //{
            //    var record = (LASIndentEntry)rec;
            //    if(record.Exclude==true)
            //    {
            //        LhsHead lhshead = getLhsHeadByRowId(record.RowId);
            //        lhshead.Exclude = true;
            //        if (record.DataState.DBAction == DBActionState.Update)
            //        {
            //            lhshead.DataState.DBAction = DBActionState.Update;
            //        }
            //        entity.LhsHeads.Add(lhshead);
            //    }
            //    else
            //    {
            //        LhsHead lhshead = getLhsHeadByRowId(record.RowId);
            //        lhshead.Exclude = false;
            //        if (record.DataState.DBAction == DBActionState.Update)
            //        {
            //            lhshead.DataState.DBAction = DBActionState.Update;
            //        }
            //        entity.LhsHeads.Add(lhshead);

            //    }
            //}


            //          oSaveSqls.Add(
            //    "LhsHead",
            //    RafaiWFOrmImplementation.getSaveSql(
            //        RafaiWFOrmImplementation.getObjectInfo(typeof(LhsHead)),
            //          entity.LhsHeads .ToArray(),
            //        typeof(LhsHead).GetProperties(),
            //        -1
            //    )
            //);

            int idx2 = 0;

            foreach (var charge in entity.FirstMileCharges)
            {
                int advChargeHeadId = GetChargeHeadRowId("@ADV");

                charge.ChargeHead = advChargeHeadId;
                oSaveSqls.Add(
                    $"FirstMileCharge_{idx2++}",   // ✅ UNIQUE KEY
                    RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(FirstmileCharge)),
                        new object[] { charge },   // SINGLE ROW
                        typeof(FirstmileCharge).GetProperties(),
                        int.Parse(charge.DocNo.Code)   // per-row parent
                    )
                );
            }



            //// 6. Save Middle Mile Advances
            //oSaveSqls.Add("MiddleMileAdvance",
            //    RafaiWFOrmImplementation.getSaveSql(
            //        RafaiWFOrmImplementation.getObjectInfo(typeof(MiddleMileAdvance)),
            //        entity.MiddleMileAdvances.ToArray(),
            //        typeof(MiddleMileAdvance).GetProperties(),
            //        entity.TripDetail.RowId)
            //);
            // Diesel
            aTableObjects = entity.Diesels.ToArray();
            oSaveSqls.Add("Diesel",
                RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(FuelDataModel)),
                    aTableObjects,
                    typeof(FuelDataModel).GetProperties(),
                    entity.TripDetail.RowId));

            // LASIndent


            // ✅ Fastag reuse -> TollTaxDetail
            aTableObjects = entity.TollTaxDetails.ToArray();
            oSaveSqls.Add("Fastags",
                RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(TollTaxDetailModel)),
                    aTableObjects,
                    typeof(TollTaxDetailModel).GetProperties(),
                    entity.TripDetail.RowId));

            restoreMissingExpensePaymentReferences(entity.ExpenseDetails);
            aTableObjects = entity.ExpenseDetails.ToArray();
            oSaveSqls.Add("ExpenseDetails",
                RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(ExpenseHead)),
                    aTableObjects,
                    typeof(ExpenseHead).GetProperties(),
                    entity.TripDetail.RowId));



            // Merge SQLs
            foreach (var kvp in oSaveSqls)
            {
                sSaveSql += kvp.Value.DeleteSql;
                sSaveSql += kvp.Value.InsertSql;
                sSaveSql += kvp.Value.UpdateSql;
            }


            // The generic ORM omits nullable values from UPDATE statements.
            // Apply these two nullable header dates explicitly so clearing a
            // previously saved date persists as SQL NULL, not the old value.
            string sDocumentFromDateSql = entity.TripDetail.DocumentFromDate.HasValue
                ? $"CONVERT(date, '{entity.TripDetail.DocumentFromDate.Value:yyyy-MM-dd}', 23)"
                : "NULL";
            string sDocumentToDateSql = entity.TripDetail.DocumentToDate.HasValue
                ? $"CONVERT(date, '{entity.TripDetail.DocumentToDate.Value:yyyy-MM-dd}', 23)"
                : "NULL";

            sPostSaveSql = $@"
UPDATE dbo.tbl_trip
SET document_from_date = {sDocumentFromDateSql},
    document_to_date = {sDocumentToDateSql}
WHERE row_id = {entity.TripDetail.RowId};
";

            List<int> aFirstMileDocIds = new();
            foreach (var charge in entity.FirstMileCharges)
            {
                if (int.TryParse(charge.DocNo?.Code, out int nDocId) && nDocId > 0)
                    aFirstMileDocIds.Add(nDocId);
            }

            List<int> aDrsDocIds = new();
            foreach (var charge in entity.DrsCharges)
            {
                if (int.TryParse(charge.DocNo?.Code, out int nDocId) && nDocId > 0)
                    aDrsDocIds.Add(nDocId);
            }

            string sFirstMileDocIds = string.Join(",", aFirstMileDocIds.Distinct());
            string sDrsDocIds = string.Join(",", aDrsDocIds.Distinct());

            if (!string.IsNullOrWhiteSpace(sFirstMileDocIds))
            {
                sPostSaveSql += $@"
UPDATE ts
SET ts.ts_head2trip = {entity.TripDetail.RowId}
FROM TBL_TEMPOSHEET_HEAD ts
INNER JOIN TBL_FIRSTMILE_HEAD fm ON fm.temposheet_no = ts.temposheet_no
WHERE fm.row_id IN ({sFirstMileDocIds})
  AND ISNULL(ts.ts_head2trip, -1) IN (-1, 0);
";
            }

            if (!string.IsNullOrWhiteSpace(sDrsDocIds))
            {
                sPostSaveSql += $@"
UPDATE ts
SET ts.ts_head2trip = {entity.TripDetail.RowId}
FROM TBL_TEMPOSHEET_HEAD ts
WHERE ts.row_id IN ({sDrsDocIds})
  AND ISNULL(ts.ts_head2trip, -1) IN (-1, 0);
";
            }

            // 2️⃣ Execute TripClosing-specific SP only if trip is being finalized
            //            if (entity.TripDetail.IsFinalClose == true)
            //            {
            //                sPostSaveSql += $@"
            //EXEC lgt_sp_postSaveTripClosingEntity
            //    @nRowId = {entity.TripDetail.RowId},
            //    @lIsNewEntry = {(lIsNewEntry ? 1 : 0)},
            //    @nLoginBranchRowId = {oLogisticSessionData.LoginBranch.Code},
            //    @sFinancialYear = '2024-2025',
            //    @sAddedRowIds = '{preSaveData["AddedRowIds"]}',
            //    @sDeletedRowIds = '{preSaveData["DeletedRowIds"]}',
            //    @sJsonEntity = '{JsonConvert.SerializeObject(entity)}';
            //";
            //            }var entity = JsonConvert.DeserializeObject<TripClosingEntity>(dataEntityJson);

            var exc = entity.Exclusions ?? new TripClosingExclusions();

            // Build the authoritative DOC exclusion payload from the entity
            // rows received by the API. This keeps save/edit behaviour correct
            // even if a browser sends an incomplete Exclusions helper object.
            if (entity.lhsheadList?.Count > 0)
            {
                exc.AllLhsHead = entity.lhsheadList
                    .Where(row => row.RowId > 0)
                    .Select(row => row.RowId.ToString())
                    .Distinct()
                    .ToList();
                exc.LhsHead = entity.lhsheadList
                    .Where(row => row.RowId > 0 && row.Exclude)
                    .Select(row => row.RowId.ToString())
                    .Distinct()
                    .ToList();
            }

            if (entity.drsheadList?.Count > 0)
            {
                exc.AllDrsHead = entity.drsheadList
                    .Where(row => row.RowId > 0)
                    .Select(row => row.RowId.ToString())
                    .Distinct()
                    .ToList();
                exc.DrsHead = entity.drsheadList
                    .Where(row => row.RowId > 0 && row.Exclude)
                    .Select(row => row.RowId.ToString())
                    .Distinct()
                    .ToList();
            }

            entity.Exclusions = exc;

            string ToSqlString(string? value) => (value ?? string.Empty).Replace("'", "''");

            string sFinancialYear = oLogisticSessionData.FinancialYear ?? string.Empty;
            string sJsonEntity = ToSqlString(JsonConvert.SerializeObject(entity));

            //            sPostSaveSql += $@"
            //DECLARE @TripClosingJsonEntity NVARCHAR(MAX) = N'{sJsonEntity}';
            //DECLARE @TripClosingFinancialYear VARCHAR(20) = '{ToSqlString(sFinancialYear)}';
            //DECLARE @TripClosingAddedRowIds VARCHAR(3000) = '{ToSqlString(preSaveData["AddedRowIds"])}';
            //DECLARE @TripClosingDeletedRowIds VARCHAR(3000) = '{ToSqlString(preSaveData["DeletedRowIds"])}';
            //DECLARE @TripClosingExcLhsHead NVARCHAR(MAX) = '{ToSqlString(string.Join(",", exc.LhsHead))}';
            //DECLARE @TripClosingExcDrsHead NVARCHAR(MAX) = '{ToSqlString(string.Join(",", exc.DrsHead))}';
            //DECLARE @TripClosingExcToll NVARCHAR(MAX) = '{ToSqlString(string.Join(",", exc.Toll))}';
            //DECLARE @TripClosingExcFuel NVARCHAR(MAX) = '{ToSqlString(string.Join(",", exc.Fuel))}';
            //DECLARE @TripClosingExcAdvance NVARCHAR(MAX) = '{ToSqlString(string.Join(",", exc.Advance))}';
            //DECLARE @TripClosingExcEmptyRun NVARCHAR(MAX) = '{ToSqlString(string.Join(",", exc.EmptyRun))}';
            //DECLARE @TripClosingExcTripExpense NVARCHAR(MAX) = '{ToSqlString(string.Join(",", exc.TripExpenses))}';
            //DECLARE @TripClosingRowId INT = {entity.TripDetail.RowId};
            //DECLARE @TripClosingLoginBranchId INT = {oLogisticSessionData.LoginBranch.Code};
            //DECLARE @TripClosingIsNewEntry BIT = {(lIsNewEntry ? 1 : 0)};
            //DECLARE @TripClosingIsFinalClose BIT = {(entity.TripDetail.IsFinalClose == true ? 1 : 0)};

            //EXEC dbo.lgt_sp_postSaveTripClosingEntity
            //    @nRowId             = @TripClosingRowId,
            //    @lIsNewEntry        = @TripClosingIsNewEntry,
            //    @nLoginBranchRowId  = @TripClosingLoginBranchId,
            //    @sFinancialYear     = @TripClosingFinancialYear,
            //    @sAddedRowIds       = @TripClosingAddedRowIds,
            //    @sDeletedRowIds     = @TripClosingDeletedRowIds,
            //    @sJsonEntity        = @TripClosingJsonEntity,
            //    @lIsFinalClose      = @TripClosingIsFinalClose,
            //    @ExcLhsHead         = @TripClosingExcLhsHead,
            //    @ExcDrsHead         = @TripClosingExcDrsHead,
            //    @ExcToll            = @TripClosingExcToll,
            //    @ExcFuel            = @TripClosingExcFuel,
            //    @ExcAdvance         = @TripClosingExcAdvance,
            //    @ExcEmptyRun        = @TripClosingExcEmptyRun,
            //    @ExcTripExpense     = @TripClosingExcTripExpense;
            //";
            sPostSaveSql += $@"
            DECLARE @TripClosingJsonEntity NVARCHAR(MAX) = N'{sJsonEntity}';
            DECLARE @TripClosingFinancialYear VARCHAR(20) = '{ToSqlString(sFinancialYear)}';
            DECLARE @TripClosingAddedRowIds VARCHAR(3000) = '{ToSqlString(preSaveData["AddedRowIds"])}';
            DECLARE @TripClosingDeletedRowIds VARCHAR(3000) = '{ToSqlString(preSaveData["DeletedRowIds"])}';
            DECLARE @TripClosingExcLhsHead NVARCHAR(MAX) = '{ToSqlString(string.Join(",", exc.LhsHead))}';
            DECLARE @TripClosingExcDrsHead NVARCHAR(MAX) = '{ToSqlString(string.Join(",", exc.DrsHead))}';
            DECLARE @TripClosingAllLhsHead NVARCHAR(MAX) = '{ToSqlString(string.Join(",", exc.AllLhsHead))}';
            DECLARE @TripClosingAllDrsHead NVARCHAR(MAX) = '{ToSqlString(string.Join(",", exc.AllDrsHead))}';
            DECLARE @TripClosingExcToll NVARCHAR(MAX) = '{ToSqlString(string.Join(",", exc.Toll))}';
            DECLARE @TripClosingExcFuel NVARCHAR(MAX) = '{ToSqlString(string.Join(",", exc.Fuel))}';
            DECLARE @TripClosingExcAdvance NVARCHAR(MAX) = '{ToSqlString(string.Join(",", exc.Advance))}';
            DECLARE @TripClosingExcEmptyRun NVARCHAR(MAX) = '{ToSqlString(string.Join(",", exc.EmptyRun))}';
            DECLARE @TripClosingExcTripExpense NVARCHAR(MAX) = '{ToSqlString(string.Join(",", exc.TripExpenses))}';
            DECLARE @TripClosingRowId INT = {entity.TripDetail.RowId}
            ;
            DECLARE @TripClosingLoginBranchId INT = {oLogisticSessionData.LoginBranch.Code}
            ;
            DECLARE @TripClosingIsNewEntry BIT = {(lIsNewEntry ? 1 : 0)}
            ;
            DECLARE @TripClosingIsFinalClose BIT = {(entity.TripDetail.IsFinalClose == true ? 1 : 0)}
            ;
            DECLARE @TripClosingLoginAccount INT = {oLogisticSessionData.LoginAccount.Code}
            ;
            DECLARE @TripClosingLoginUser INT = {oLogisticSessionData.LoginUser.Code}
            ;
            DECLARE @TripClosingLoginDept INT = {oLogisticSessionData.LoginDept.Code}
            ;
            DECLARE @TripClosingfinyear INT = {oLogisticSessionData.FinancialYearObj.Code}
            ;




            EXEC dbo.lgt_sp_saveTripClosingDocumentExclusions
                @nTripRowId = @TripClosingRowId,
                @AllLhsHead = @TripClosingAllLhsHead,
                @AllDrsHead = @TripClosingAllDrsHead,
                @ExcLhsHead = @TripClosingExcLhsHead,
                @ExcDrsHead = @TripClosingExcDrsHead;

            EXEC dbo.lgt_sp_saveTripClosingAudit
                @nTripRowId = @TripClosingRowId,
                @nLoginUserRowId = @TripClosingLoginUser,
                @nLoginBranchRowId = @TripClosingLoginBranchId,
                @lIsNewEntry = @TripClosingIsNewEntry;

            EXEC dbo.lgt_sp_postSaveTripClosingEntity
                @nRowId = @TripClosingRowId,
                @lIsNewEntry = @TripClosingIsNewEntry,
                @nLoginBranchRowId = @TripClosingLoginBranchId,
                @sFinancialYear = @TripClosingFinancialYear,
                @sAddedRowIds = @TripClosingAddedRowIds,
                @sDeletedRowIds = @TripClosingDeletedRowIds,
                @sJsonEntity = @TripClosingJsonEntity,
                @lIsFinalClose = @TripClosingIsFinalClose,
                @ExcLhsHead = @TripClosingExcLhsHead,
                @ExcDrsHead = @TripClosingExcDrsHead,
                @ExcToll = @TripClosingExcToll,
                @ExcFuel = @TripClosingExcFuel,
                @ExcAdvance = @TripClosingExcAdvance,
                @ExcEmptyRun = @TripClosingExcEmptyRun,
                @ExcTripExpense = @TripClosingExcTripExpense,

                @nLoginBranch = @TripClosingLoginBranchId,
              @nLoginAccount = @TripClosingLoginAccount,
              @nLoginUser = @TripClosingLoginUser,
              @LoginDeptID = @TripClosingLoginDept,
              @finYearID = @TripClosingfinyear;

EXEC dbo.lgt_sp_call_all_posting_for_trip_closing
    @nRowId        = @TripClosingRowId,
    @nLoginBranch  = @TripClosingLoginBranchId,
    @nLoginAccount = @TripClosingLoginAccount,
    @nLoginUser    = @TripClosingLoginUser,
    @LoginDeptID   = @TripClosingLoginDept,
    @finYearID     = @TripClosingfinyear;";


            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "saveTripEntityGraphByOrm", $"Executing SaveBlock: {sSaveBlock}");

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);

            return getEntityGraph(entity.TripDetail.RowId);
        }

        private static void restoreMissingExpensePaymentReferences(IEnumerable<ExpenseHead>? aExpenseRows)
        {
            if (aExpenseRows == null)
                return;

            var aRowsToRestore = aExpenseRows
                .Where(oRow =>
                    oRow.RowId > 0 &&
                    (
                        !int.TryParse(oRow.PaymentMode?.Code, out int nPaymentModeRowId) ||
                        nPaymentModeRowId <= 0 ||
                        !int.TryParse(oRow.BankName?.Code, out int nBankLedgerRowId) ||
                        nBankLedgerRowId <= 0
                    ))
                .ToList();

            if (aRowsToRestore.Count == 0)
                return;

            var aParameters = aRowsToRestore
                .Select((oRow, nIndex) => new SqlParameter($"@ExpenseRowId{nIndex}", SqlDbType.Int)
                {
                    Value = oRow.RowId
                })
                .ToArray();
            string sRowIdParameters = string.Join(", ", aParameters.Select(oParameter => oParameter.ParameterName));
            string sSql = $@"
SELECT
    expense.row_id,
    expense.payment_mode2app_elm,
    payment_mode.name AS PaymentModeName,
    payment_mode.elm_ref AS PaymentModeRef,
    expense.bankledger2ledger,
    ledger.sub_name
FROM dbo.TBL_TRIP_EXPENSE_DETAILS AS expense
LEFT JOIN dbo.TBL_APP_LIST_ELM AS payment_mode
    ON payment_mode.row_id = expense.payment_mode2app_elm
LEFT JOIN dbo.TBL_LEDGERS AS ledger
    ON ledger.row_id = expense.bankledger2ledger
WHERE expense.row_id IN ({sRowIdParameters});";

            using var oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn);
            using var oSqlCmd = new SqlCommand(sSql, oSqlConn);
            oSqlCmd.Parameters.AddRange(aParameters);
            oSqlConn.Open();

            var oPersistedReferences = new Dictionary<int, (ObjectReference? PaymentMode, ObjectReference? BankName, string PaymentModeName)>();
            using (var oReader = oSqlCmd.ExecuteReader())
            {
                while (oReader.Read())
                {
                    int nExpenseRowId = Convert.ToInt32(oReader["row_id"]);
                    ObjectReference? oPaymentMode = null;
                    if (oReader["payment_mode2app_elm"] != DBNull.Value)
                    {
                        oPaymentMode = new ObjectReference
                        {
                            Code = Convert.ToString(oReader["payment_mode2app_elm"]) ?? "-1",
                            Text = oReader["PaymentModeName"] == DBNull.Value
                                ? string.Empty
                                : Convert.ToString(oReader["PaymentModeName"]) ?? string.Empty
                        };
                    }

                    ObjectReference? oBankName = null;
                    if (oReader["bankledger2ledger"] != DBNull.Value)
                    {
                        oBankName = new ObjectReference
                        {
                            Code = Convert.ToString(oReader["bankledger2ledger"]) ?? "-1",
                            Text = oReader["sub_name"] == DBNull.Value
                                ? string.Empty
                                : Convert.ToString(oReader["sub_name"]) ?? string.Empty
                        };
                    }

                    oPersistedReferences[nExpenseRowId] = (
                        oPaymentMode,
                        oBankName,
                        $"{Convert.ToString(oReader["PaymentModeRef"]) ?? string.Empty} {Convert.ToString(oReader["PaymentModeName"]) ?? string.Empty}"
                    );
                }
            }

            foreach (var oExpenseRow in aRowsToRestore)
            {
                if (!oPersistedReferences.TryGetValue(oExpenseRow.RowId, out var oPersisted))
                    continue;

                if ((!int.TryParse(oExpenseRow.PaymentMode?.Code, out int nPaymentModeRowId) || nPaymentModeRowId <= 0) &&
                    oPersisted.PaymentMode != null)
                {
                    oExpenseRow.PaymentMode = oPersisted.PaymentMode;
                }

                string sPaymentModeText = $"{oExpenseRow.PaymentMode?.Text} {oPersisted.PaymentModeName}"
                    .Trim()
                    .ToUpperInvariant();
                bool lBankPaymentRequired =
                    !sPaymentModeText.Contains("CASH", StringComparison.Ordinal) &&
                    !sPaymentModeText.Contains("CREDIT", StringComparison.Ordinal);
                bool lBankLedgerMissing =
                    !int.TryParse(oExpenseRow.BankName?.Code, out int nBankLedgerRowId) ||
                    nBankLedgerRowId <= 0;

                if (lBankPaymentRequired && lBankLedgerMissing && oPersisted.BankName != null)
                {
                    oExpenseRow.BankName = oPersisted.BankName;
                }
            }
        }

        private static int GetChargeHeadRowId(string chrgCode)
        {
            const string sql = "SELECT row_id FROM TBL_CHRG_HEAD WHERE chrg_code = @ChrgCode";

            using (var conn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            using (var cmd = new SqlCommand(sql, conn))
            {
                cmd.Parameters.AddWithValue("@ChrgCode", chrgCode);
                conn.Open();
                var result = cmd.ExecuteScalar();
                if (result == null || result == DBNull.Value)
                    throw new InvalidOperationException($"No TBL_CHRG_HEAD row found for chrg_code '{chrgCode}'");
                return Convert.ToInt32(result);
            }
        }
    }

}
