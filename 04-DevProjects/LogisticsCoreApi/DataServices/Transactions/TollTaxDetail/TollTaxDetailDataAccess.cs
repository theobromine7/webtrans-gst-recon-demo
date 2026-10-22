using LogisticsCoreApi.DataModel.RafaiWFOrm.Lr;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.DriverMaster;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Submission;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.TollTaxDetail;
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

namespace LogisticsCoreApi.DataServices.Transactions.TollTaxDetail
{
    public class TollTaxDetailDataAccess
    {

        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            TollTaxDetailModel oTollTaxDetailEntity = new TollTaxDetailModel();

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            oTollTaxDetailEntity = getEntityGraph(nEntityRowId);

            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oTollTaxDetailEntity));


            oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));

            return oRetValue;

        }



        public static ApiOutputWrap getEntityGraph(string sEntityRowId, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();

            try
            {
                int nEntityRowId = Int32.Parse(sEntityRowId);
                TollTaxDetailModel oEntity = getEntityGraph(nEntityRowId);

                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "*  getEntityGraph Exception *", oException.Message);

                oRetData.Add("StatusMsg", sErrorMsg);
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog(" getEntityGraph", oException);
            }

            return oRetResponse;
        }






        public static TollTaxDetailModel getEntityGraph(int nEntityRowId)
        {
            TollTaxDetailModel oTollTaxDetailEntity = new TollTaxDetailModel();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            AppDropdownListElement oAppDropdownList = new AppDropdownListElement();
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = new Dictionary<string, List<AppDropdownListElement>>();

            try
            {
                if (nEntityRowId < 0)
                {
                    oTollTaxDetailEntity = (
            TollTaxDetailModel)RafaiWFOrmImplementation.getNewDataObject(typeof(
            TollTaxDetailModel));
                    oTollTaxDetailEntity.DataState.DBAction = DBActionState.Create;



                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getTollTaxDetailEntityGraph", oSqlConn))
                        {

                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(TollTaxDetailModel), typeof(TollTaxDetailModel).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                oTollTaxDetailEntity = (TollTaxDetailModel)aDataObjects[0];
                                oTollTaxDetailEntity.DataState.DBAction = DBActionState.Update;
                                oSqlReader.NextResult();

                            }
                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getEntityGraph", oException);
            }
            return oTollTaxDetailEntity;

        }


        //private static Dictionary<string, string> managePreSaveData(TollTaxDetailModel oUserEntryEntity, LogisticSessionData oLogisticSessionData)
        //{
        //    Dictionary<string, string> oRetValues = new Dictionary<string, string>();
        //   TollTaxDetailModel oTollTaxDetailEntity = oUserEntryEntity!;
        //    double? dWeigth = 0;

        //    string sLRLastStatusIDs = "", sDeletedInvRowIds = "", sAddedInvRowIds = "",
        //   sDeletedChargesRowIds = "", sJSONData = ""; ;


        //    if (obillsubmissionHead.DataState.DBAction == DBActionState.Create)
        //    {
        //        obillsubmissionHead.CreatedByBranch.Code = oLogisticSessionData.LoginBranch.Code;
        //    }

        //    obillsubmissionHead.DataState.DBAction = (obillsubmissionHead.DataState.DBAction == DBActionState.Create) ? obillsubmissionHead.DataState.DBAction : DBActionState.Update;

        //    // get added and deleted GC nos as comma seprated list
        //    List<string> aLRLastStatusIDs = new List<string>(); List<string> aDeletedInvRowIds = new List<string>();
        //    List<string> aAddedinvRowIds = new List<string>();
        //    List<string> aDeletedChargesRowIds = new List<string>();


        //    foreach (BillSubmRemark oSubmissionDetail in oUserEntrySubmissionEntity.billsubmissionRemark)
        //    {
        //        if (oSubmissionDetail.DataState.DBAction == DBActionState.Delete)
        //        {
        //            SUBMISSIONLRSTATUS ooSUBMISSIONLRSTATUS = new SUBMISSIONLRSTATUS();
        //            ooSUBMISSIONLRSTATUS.ChallenRowId = Convert.ToInt32(oSubmissionDetail.InvoiceNo.Code);
        //            ooSUBMISSIONLRSTATUS.DbAction = "Delete";
        //            oSUBMISSIONLRSTATUS.Add(ooSUBMISSIONLRSTATUS);
        //            aDeletedInvRowIds.Add(oSubmissionDetail.InvoiceNo.Code!);

        //        }
        //        if (oSubmissionDetail.DataState.DBAction == DBActionState.Create)
        //        {
        //            aAddedinvRowIds.Add(oSubmissionDetail.InvoiceNo.Code.ToString()!);

        //        }
        //        if (oSubmissionDetail.DataState.DBAction == DBActionState.Read)
        //        {
        //            oSubmissionDetail.DataState.DBAction = DBActionState.Update;

        //        }
        //    }

        //    if (oSUBMISSIONLRSTATUS.Count > 0)
        //    {
        //        sJSONData = JsonConvert.SerializeObject(oSUBMISSIONLRSTATUS);
        //    }
        //    sLRLastStatusIDs = string.Join(",", aLRLastStatusIDs.ToArray());
        //    sDeletedInvRowIds = string.Join(",", aDeletedInvRowIds.ToArray());

        //    sAddedInvRowIds = string.Join(",", aAddedinvRowIds.ToArray());
        //    sDeletedChargesRowIds = string.Join(",", aDeletedChargesRowIds.ToArray());


        //    oRetValues.Add("DeletedInvRowIds", sDeletedInvRowIds);
        //    oRetValues.Add("AddedInvRowIds", sAddedInvRowIds);

        //    return oRetValues;

        //}
        private static Dictionary<string, string> managePreSaveData(TollTaxDetailModel oUserEntryEntity, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> TollTaxDetailRetValues = new Dictionary<string, string>();

            List<string> AddedRowIds = new List<string>();
            List<string> DeletedRowIds = new List<string>();

            string pAddedRowIds = string.Join(",", AddedRowIds);
            string pDeletedRowIds = string.Join(",", DeletedRowIds);

            TollTaxDetailRetValues.Add("AddedRowIds", pAddedRowIds);
            TollTaxDetailRetValues.Add("DeletedRowIds", pDeletedRowIds);

            return TollTaxDetailRetValues;
        }
        public static ApiOutputWrap saveEntityGraphMain(string sUserEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();

            TollTaxDetailModel? oUserEntryEntity = null;
            TollTaxDetailModel? oSavedEntity = null;
            string sStatusMsg = "";
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<TollTaxDetailModel>(sUserEntryEntityGraph);
                lIsNewEntry = (oUserEntryEntity.DataState.DBAction == DBActionState.Create) ? true : false;

                // Keep the duplicate check and ORM save in one serializable
                // transaction so simultaneous imports cannot both pass the check.
                using var oTransaction = new System.Transactions.TransactionScope(
                    System.Transactions.TransactionScopeOption.Required,
                    new System.Transactions.TransactionOptions
                    {
                        IsolationLevel = System.Transactions.IsolationLevel.Serializable,
                        Timeout = TimeSpan.FromMinutes(2)
                    });
                if ((lIsNewEntry || oUserEntryEntity.DataState.DBAction == DBActionState.Update)
                    && !oUserEntryEntity.Exclude)
                {
                    int nDuplicateRowId = findDuplicateEntry(oUserEntryEntity);
                    if (nDuplicateRowId > 0)
                    {
                        string sMessage = $"Duplicate FASTag entry. Existing row ID: {nDuplicateRowId}.";
                        return new ApiOutputWrap
                        {
                            Result = -1,
                            ErrorMsg = sMessage,
                            DataOutPackets = new Dictionary<string, string> {
                                { "ValidationCode", "DUPLICATE_FASTAG" },
                                { "DuplicateRowId", nDuplicateRowId.ToString() },
                                { "StatusMsg", sMessage }
                            }
                        };
                    }
                }

                //Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains

                sStatusMsg = (oUserEntryEntity.DataState.DBAction == DBActionState.Create) ?
                    " New Entry created successfully with submission  as '{0}'." : "Existing Entry with Id '{0}' saved successfully.";


                oPreSaveData = managePreSaveData(oUserEntryEntity!, oLogisticSessionData);
                oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);

                oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.RowId));
                oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.RowId!));




                if (lIsNewEntry)
                {
                    oRetData.Add("DataEntity", JsonConvert.SerializeObject(getEntityGraph(-1)));
                }
                else
                {
                    oRetData.Add("DataEntity", JsonConvert.SerializeObject(getEntityGraph(oSavedEntity.RowId)));
                }

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };

                oTransaction.Complete();

            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + "'{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }

        private static int findDuplicateEntry(TollTaxDetailModel oEntity)
        {
            using var oConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn);
            using var oCmd = new SqlCommand(@"
                SELECT TOP (1) row_id
                FROM tbl_toll_tax_detail WITH (UPDLOCK, HOLDLOCK)
                WHERE row_id <> @RowId AND ISNULL(IsExcluded, 0) = 0
                  AND vehicle2vehicle_master = @VehicleId
                  AND (
                    (@ReferenceNo <> '' AND UPPER(LTRIM(RTRIM(ISNULL(reference_no, '')))) = @ReferenceNo)
                    OR (@ReferenceNo = '' AND LTRIM(RTRIM(ISNULL(reference_no, ''))) = ''
                        AND trip_id2trip_head = @TripId
                        AND fastag_date >= @FastagDate AND fastag_date < DATEADD(day, 1, @FastagDate)
                        AND place = @PlaceId AND amount = @Amount)
                  )
                ORDER BY row_id", oConn);
            oCmd.Parameters.Add("@RowId", SqlDbType.Int).Value =
                oEntity.DataState.DBAction == DBActionState.Create ? -1 : oEntity.RowId;
            oCmd.Parameters.Add("@VehicleId", SqlDbType.Int).Value = Int32.Parse(oEntity.Vehicle2VehicleMaster!.Code!);
            oCmd.Parameters.Add("@TripId", SqlDbType.Int).Value = Int32.Parse(oEntity.TripId2TripHead!.Code!);
            oCmd.Parameters.Add("@PlaceId", SqlDbType.Int).Value = Int32.Parse(oEntity.Place!.Code!);
            oCmd.Parameters.Add("@ReferenceNo", SqlDbType.NVarChar, -1).Value = (oEntity.ReferenceNo ?? "").Trim().ToUpperInvariant();
            oCmd.Parameters.Add("@FastagDate", SqlDbType.Date).Value = (object?)oEntity.FastagDate?.Date ?? DBNull.Value;
            oCmd.Parameters.Add("@Amount", SqlDbType.Float).Value = (object?)oEntity.Amount ?? DBNull.Value;
            oConn.Open();
            var oRowId = oCmd.ExecuteScalar();
            return oRowId == null ? 0 : Convert.ToInt32(oRowId);
        }

        private static TollTaxDetailModel saveEntityGraphByOrm(TollTaxDetailModel oPreProcessedEntity, Dictionary<string, string> oPreSaveData, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewEntry = (oPreProcessedEntity.DataState.DBAction == DBActionState.Create) ? true : false;
            //      string sFinancialYear = oLogisticSessionData.FinancialYearObj.Text.Substring(oLogisticSessionData.FinancialYearObj.Text.Length - 2);

            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "submission Save Block");


            object[] aTableObjects = { };
            TollTaxDetailModel oRetValue = new TollTaxDetailModel();

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 01", String.Format("Saved Begin. Submission Entry mode is '{0}'", oPreProcessedEntity.DataState.DBAction));


            /* Name the save block for expection error handling, declare and pre not needed in submission */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "TollTaxDetail Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");


            /* Setup template for post save once all dynamics insert,update, delete are generated */
            //sPostSaveSql = @"
            //exec lgt_sp_postSaveSubmissionEntity
            //    @SubHDID = {0},
            //    @LoginBranchID = {1},
            //    @isNew = {2},
            //    @sDeletedInvRowIds = '{3}',
            //    @sAddedInvRowIds = '{4}',
            //    @finYearID = '{5}'";


            //if (lIsNewEntry)
            //{
            //    oPreProcessedEntity. = Path.GetRandomFileName().Replace(".", "");

            //}

            aTableObjects = new List<TollTaxDetailModel>() { oPreProcessedEntity }.ToArray();
            oSaveSqls.Add("TollTaxDetail",
                RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(TollTaxDetailModel)),
                    aTableObjects,
                    typeof(TollTaxDetailModel).GetProperties(),
                    -1
                )
            );


            sSaveSql = sSaveSql + oSaveSqls["TollTaxDetail"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["TollTaxDetail"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["TollTaxDetail"].UpdateSql;





            //sPostSaveSql = String.Format(sPostSaveSql, oPreProcessedEntity.RowId,
            //    oLogisticSessionData.LoginBranch.Code,
            //    (lIsNewEntry ? "1" : "0"), oPreSaveData["DeletedInvRowIds"], oPreSaveData["AddedInvRowIds"], oLogisticSessionData.FinancialYearObj.Code
            //    );

            TollTaxDetailModel modal = new TollTaxDetailModel();
            if (oPreProcessedEntity.TripId2TripHead != null &&
      int.TryParse(oPreProcessedEntity.TripId2TripHead.Code, out int tripId) &&
      tripId > 0)
            {
                sPostSaveSql += $@"
EXEC lgt_sp_posting_fast_track_trip_closing
    @nRowId         = {tripId},
    @nLoginBranch   = {oLogisticSessionData.LoginBranch.Code},
    @nLoginAccount  = {oLogisticSessionData.LoginBranch.Code},
    @nLoginUser     = {oLogisticSessionData.LoginUser.Code},
    @LoginDeptID    = {oLogisticSessionData.LoginDept.Code},
    @finYearID      = {oLogisticSessionData.FinancialYearObj.Code};
";
            }

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "saveSubmissionEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);



            oRetValue = getEntityGraph(oPreProcessedEntity.RowId);


            return oRetValue;
        }

    }
}
