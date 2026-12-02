using Microsoft.Data.SqlClient;
using RafaiWFOrm;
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
using RafaiWFCore.DataModel.ComboDialog;
using System.Data.Entity.Core.Common.CommandTrees.ExpressionBuilder;
using System.Runtime.Intrinsics.X86;
using System.Security.Policy;
using Microsoft.Identity.Client;
using System.IO;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Lr;

using Microsoft.Extensions.Configuration;

namespace LogisticsCoreApi.DataServices.Transactions.Lr
{
    internal class LrDataAccess
    {

        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            LrEntity oEntity = new LrEntity();

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oEntity = getEntityGraph(nEntityRowId);
            int? stateRowId = GetStateRowIdForBranch(oLogisticSessionData);

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
            oRetValue.Add("StateRowId", stateRowId?.ToString() ?? "0");
            oRetValue.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDetailEmptyRecord()));
            oRetValue.Add("ChargesEmptyRecord", JsonConvert.SerializeObject(getChargesEmptyRecord()));
            oRetValue.Add("UiFieldConfiguration", UiFieldConfigurationDataAccess.getUiFieldConfiguration("LGT_LR"));
            //oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));

            return oRetValue;
        }
        public static int? GetStateRowIdForBranch(LogisticSessionData oLogisticSessionData)
        {
            if (oLogisticSessionData == null) return null;

            try
            {
                // 1) Try the straightforward property first
                string branchCode = oLogisticSessionData.LoginBranch?.Code;

                //  Call stored procedure to get the StateRowId
                using (var conn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                using (var cmd = new SqlCommand("dbo.lgt_sp_getBranchStateRowId", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@nLoginBranchRowId", branchCode);

                    conn.Open();
                    object result = cmd.ExecuteScalar();

                    if (result == null || result == DBNull.Value)
                        return null;

                    return int.TryParse(result.ToString(), out int stateRowId) ? stateRowId : (int?)null;
                }
            }
            catch (Exception ex)
            {
                ApiLogService.writeExceptionApiLog("GetStateRowIdForBranch(LogisticSessionData)", ex);
                return null;
            }
        }

        private static LrDetail getDetailEmptyRecord()
        {
            LrDetail oRetValue = new LrDetail();
            oRetValue = (LrDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(LrDetail));
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }
        private static LrCharge getChargesEmptyRecord()
        {
            LrCharge oRetValue = new LrCharge();
            oRetValue = (LrCharge)RafaiWFOrmImplementation.getNewDataObject(typeof(LrCharge));
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }
        /* The method gets called (a) Page load method above (b) cancel button from UI (c) post save reload data back to UI */
        public static ApiOutputWrap getEntityGraph(string sEntityRowId, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            int nEntityRowId;
            try
            {
                int.TryParse(sEntityRowId, out nEntityRowId);

                LrEntity oEntity = getEntityGraph(nEntityRowId);
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }

            catch (Exception oException)
            {
                oRetResponse = ApiResult.Failed(oException, "Indent saveEntityGraphMain()", oRetData);
            }

            return oRetResponse;
        }
        private static LrEntity getEntityGraph(int nEntityRowId)
        {
            LrEntity oEntity = new LrEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            DateTime now = DateTime.Now;

            try
            {
                if (nEntityRowId < 0)
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getLrEntityGraph", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LrHead), typeof(LrHead).GetProperties(), oSqlReader);

                            //if (aDataObjects.Count > 0)
                            //{
                            // oEntity.LrHead = (LrHead)aDataObjects[0];
                            oEntity.lrHead = (LrHead)RafaiWFOrmImplementation.getNewDataObject(typeof(LrHead));
                            oEntity.lrHead.CreationDate = now;
                            oEntity.lrHead.EntryDate = now;
                            oEntity.lrHead.createdDate = now;
                            oEntity.lrHead.FranchiseChallanDate = now;
                            oEntity.lrHead.ReportingDate = now;
                            oEntity.lrHead.ExpectedCollectionDate = now;
                            oEntity.lrHead.OperationalStatus.Text = "CN Initiated";
                            oEntity.lrHead.DataState.DBAction = DBActionState.Create;
                            // Read 2nd result i.e. lrcharges

                            oSqlReader.NextResult();
                            aDataObjects = new List<object>();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LrCharge), typeof(LrCharge).GetProperties(), oSqlReader);
                            oEntity.lrCharges = aDataObjects.Cast<LrCharge>().ToList();
                            //// Read 3rd result i.e. lrDetails
                            //oSqlReader.NextResult();
                            //aDataObjects = new List<object>();
                            //aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LrDetail), typeof(LrDetail).GetProperties(), oSqlReader);
                            //oEntity.LrDetails = aDataObjects.Cast<LrDetail>().ToList();
                            oEntity.lrDetails = new List<LrDetail>();
                            // }
                        }
                    }

                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getLrEntityGraph", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LrHead), typeof(LrHead).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                oEntity.lrHead = (LrHead)aDataObjects[0];
                                oEntity.lrHead.UpdateDate = now;
                                oEntity.lrHead.DataState.DBAction = DBActionState.Update;

                                // Read 2nd result i.e. lrcharges

                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LrCharge), typeof(LrCharge).GetProperties(), oSqlReader);
                                oEntity.lrCharges = aDataObjects.Cast<LrCharge>().ToList();
                                // Read 3rd result i.e. lrDetails
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LrDetail), typeof(LrDetail).GetProperties(), oSqlReader);
                                oEntity.lrDetails = aDataObjects.Cast<LrDetail>().ToList();

                            }
                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getlrEntityGraph()", oException);
            }
            //ApiLogService.writeApiLog(LogType.Debug, "getGdmEntityGraph() 01", JsonConvert.SerializeObject(oGdmEntity));
            return oEntity;
        }

        public static ApiOutputWrap getEntityGraph_indent_for_lr(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            int nEntityRowId;
            try
            {
                Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
                string sAppVariableNames = oPageDataSpec["AppVariableNames"];
                string sAppListRefNames = oPageDataSpec["AppListRefNames"];
                nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

                LrEntity oEntity = getEntityGraph_indent_for_lr(nEntityRowId);

                oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
                oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
                oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
                oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
                oRetValue.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDetailEmptyRecord()));
                oRetValue.Add("ChargesEmptyRecord", JsonConvert.SerializeObject(getChargesEmptyRecord()));
                oRetValue.Add("UiFieldConfiguration", UiFieldConfigurationDataAccess.getUiFieldConfiguration("LGT_LR"));
                //oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));

                // return oRetValue;

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetValue };
            }

            catch (Exception oException)
            {
                oRetResponse = ApiResult.Failed(oException, "Indent saveEntityGraphMain()", oRetValue);
            }

            return oRetResponse;
        }
        private static LrEntity getEntityGraph_indent_for_lr(int nEntityRowId)
        {
            LrEntity oEntity = new LrEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;


            try
            {
                if (nEntityRowId < 0)
                {
                    oEntity.lrHead = (LrHead)RafaiWFOrmImplementation.getNewDataObject(typeof(LrHead));
                    oEntity.lrHead.CreationDate = DateTime.Now;
                    oEntity.lrHead.DataState.DBAction = DBActionState.Create;
                    //oEntity.LrHead.create = DateTime.Now.ToString("yyyy/MM/dd");
                    //oEntity.LrHead.EntryDate = DateTime.Now;
                    oEntity.lrDetails = new List<LrDetail>();
                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getIndentEntityGraph_for_lr", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LrHead), typeof(LrHead).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                oEntity.lrHead = (LrHead)aDataObjects[0];

                                // Read 2nd result i.e. lrcharges

                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LrCharge), typeof(LrCharge).GetProperties(), oSqlReader);
                                oEntity.lrCharges = aDataObjects.Cast<LrCharge>().ToList();
                                // Read 2nd result i.e. lrDetails
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LrDetail), typeof(LrDetail).GetProperties(), oSqlReader);
                                oEntity.lrDetails = aDataObjects.Cast<LrDetail>().ToList();

                            }
                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getlrEntityGraph()", oException);
            }
            //ApiLogService.writeApiLog(LogType.Debug, "getGdmEntityGraph() 01", JsonConvert.SerializeObject(oGdmEntity));
            return oEntity;
        }


        public static ApiOutputWrap saveEntityGraphMain(string sUserEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();

            LrEntity? oUserEntryEntity = null;
            LrEntity? oSavedEntity = null;
            string sStatusMsg = "";

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<LrEntity>(sUserEntryEntityGraph);
                lIsNewEntry = (oUserEntryEntity.lrHead.DataState.DBAction == DBActionState.Create) ? true : false;

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  
                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (oUserEntryEntity.lrHead.DataState.DBAction == DBActionState.Create) ?
                        "New CN head Entry created successfully with ID as '{0}'." : "Existing Receipt Entry with ID '{0}' saved successfully.";

                    oPreSaveData = managePreSaveData(oUserEntryEntity!, oCoreSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);



                    if (lIsNewEntry)
                    {
                        if (oSavedEntity.lrHead.IndentRowId != 0)
                        {
                            oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedEntity));
                            oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.lrHead.RowId));
                            oRetData.Add("DocEntityId", oSavedEntity.lrHead.LrId!);
                            oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.lrHead.LrId!));

                        }
                        else
                        {
                            oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedEntity));
                            oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.lrHead.RowId));
                            oRetData.Add("DocEntityId", oSavedEntity.lrHead.LrId!);
                            oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.lrHead.LrId!));
                        }
                    }
                    else
                    {
                        oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedEntity));
                        oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.lrHead.RowId));
                        oRetData.Add("DocEntityId", oSavedEntity.lrHead.LrId!);
                        oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.lrHead.LrId!));
                    }
                    oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };

                }
            }
            catch (Exception oException)
            {
                oRetResponse = ApiResult.Failed(oException, "Indent saveEntityGraphMain()", oRetData);
            }
            return oRetResponse;
        }

        /* True when a CN with this lr_id already exists (manual CN duplicate check). */
        private static Boolean isLrIdInUse(string? sLrId)
        {
            if (String.IsNullOrWhiteSpace(sLrId)) { return false; }
            using (SqlConnection oDBConnection = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            using (SqlCommand oSqlCmd = new SqlCommand("select count(*) from tbl_lr_head with (nolock) where lr_id = @sLrId", oDBConnection))
            {
                oSqlCmd.Parameters.AddWithValue("@sLrId", sLrId.Trim());
                oDBConnection.Open();
                return Convert.ToInt32(oSqlCmd.ExecuteScalar()) > 0;
            }
        }

        private static ApiOutputWrap managePreSaveValidations(LrEntity oUserEntryEntity, Boolean lIsNewEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oParms = new Dictionary<string, string>();
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };
            //Boolean lLockGdmSaveForTurChecking = Int32.Parse(AppGlobalConfigData.CATCHED_APP_VAR_DATA["GDM-LOCK-IN-TRANSIT-VEHICLE"]) > 0 ? true : false;
            /* As of now Lhs no and TUR validation done before new Gdm save is proceeeded to CRUD save */
            DateTime CURRENTDATETIME = DateTime.Now;

            if ((lIsNewEntity))
            {
                if (oUserEntryEntity.lrHead.CreationDate > CURRENTDATETIME)
                {
                    oRetResponse.Result = -1;
                    oRetResponse.ErrorMsg = "Future Date is not Allowed";
                }
               // else if (oUserEntryEntity.lrHead.IsManualCN && isLrIdInUse(oUserEntryEntity.lrHead.LrId))
                //{
                    // tbl_lr_head.lr_id is UNIQUE, so the insert would fail anyway with a raw SQL
                    // error; tell the user which typed CN number is already taken instead.
                  //  oRetResponse.Result = -1;
                  //  oRetResponse.ErrorMsg = String.Format("CN No {0} already exists. Enter a different CN number.", oUserEntryEntity.lrHead.LrId?.Trim());
               // }

                //else if (oUserEntryEntity.LrHead.CargoReadyDate < oUserEntryEntity.LrHead.CreationDate)
                //{
                //    oRetResponse.Result = -1;
                //    oRetResponse.ErrorMsg = "Cargo Readiness Date must be greater than or equal to Indent Receive Date.";
                //}
                //else if (oUserEntryEntity.LrHead.ExpectedCollectionDate < oUserEntryEntity.LrHead.CargoReadyDate)
                //{
                //    oRetResponse.Result = -1;
                //    oRetResponse.ErrorMsg = "Expected Collection Date must be greater than or equal to Cargo Readiness Date.";
                //}
                //else if (oUserEntryEntity.LrHead.RevisedScheduleDate < oUserEntryEntity.LrHead.ExpectedCollectionDate)
                //{
                //    oRetResponse.Result = -1;
                //    oRetResponse.ErrorMsg = "Revised-Expected Collection Date must be greater than Expected Collection Date.";
                //}
                //else if (oUserEntryEntity.LrHead.ReportingDate < oUserEntryEntity.LrHead.RevisedScheduleDate)
                //{
                //    oRetResponse.Result = -1;
                //    oRetResponse.ErrorMsg = "Expected Delivery Date must be greater than or equal to Revised-Expected Collection Date.";
                //}
            }
            else if ((!lIsNewEntity))
            {

                //if (oUserEntryEntity.LrHead.CargoReadyDate < oUserEntryEntity.LrHead.CreationDate)
                //{
                //    oRetResponse.Result = -1;
                //    oRetResponse.ErrorMsg = "Cargo Readiness Date must be greater than or equal to Indent Receive Date.";
                //}
                //else if (oUserEntryEntity.LrHead.ExpectedCollectionDate < oUserEntryEntity.LrHead.CargoReadyDate)
                //{
                //    oRetResponse.Result = -1;
                //    oRetResponse.ErrorMsg = "Expected Collection Date must be greater than or equal to Cargo Readiness Date.";
                //}
                //else if (oUserEntryEntity.LrHead.RevisedScheduleDate < oUserEntryEntity.LrHead.ExpectedCollectionDate)
                //{
                //    oRetResponse.Result = -1;
                //    oRetResponse.ErrorMsg = "Revised-Expected Collection Date must be greater than Expected Collection Date.";
                //}
                //else if (oUserEntryEntity.LrHead.ReportingDate < oUserEntryEntity.LrHead.RevisedScheduleDate)
                //{
                //    oRetResponse.Result = -1;
                //    oRetResponse.ErrorMsg = "Expected Delivery Date must be greater than or equal to Revised-Expected Collection Date.";
                //}

            }
            else
            {

                ApiLogService.writeApiLog(LogType.Debug, "managePreSaveValidations() 01 Edit mode", "Indent managePreSaveValidations edit mode");
            }
            /* Add more pre save validations as needed in future ... */

            return oRetResponse;
        }

        /* 
         * This function manage pre save data issues like and returns 
         * (a) (return value) pre save data like list of added and deleted lrs  
         * (b) (by ref update to entity instance) manual updates like sum weight, gdm id etc 
         * (c) If new GDM calls new num scheme setup for each new save and GDM id field is set to new GDM id
        */
        private static Dictionary<string, string> managePreSaveData(LrEntity oUserEntryEntity, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            LrHead oLrHead = oUserEntryEntity.lrHead!;
            double? dWeigtht = 0;
            string sAddedGcRowIds = "", sDeletedGcRowIds = "";

            List<string> aAddedRowIds = new List<string>(); List<string> aDeletedRowIds = new List<string>();


            /*  The phone's CN screen has one destination input - the delivery area - and no
                city field, so it left lr_tocity empty. Everything downstream wants the city:
                the LHS approval screen refuses a GC without one ("This GC has no destination
                city"), and the FTL LHS posting narrative reads it. Every row in tbl_area
                carries its city, so derive it from the area the user already picked rather
                than asking for the same place twice.

                Only filled when it is missing - a screen that does set the city keeps it.  */
            if (isUnsetReference(oLrHead.ToCity) && !isUnsetReference(oLrHead.DeliveryArea))
            {
                ObjectReference? oAreaCity = readAreaCity(oLrHead.DeliveryArea!.Code!);
                if (oAreaCity != null) { oLrHead.ToCity = oAreaCity; }
            }

            // Update manual fields 1st create specific 
            if (oLrHead.DataState.DBAction == DBActionState.Create)
            {
                // Pradeep 12-Jan-2024 Now one time script will migrate all branches at go live
                // migrateBranchToNewGdmIdScheme(oLogisticSessionData); 

                //oReceiptHead.BillRecForBranch.Code = oLogisticSessionData.LoginBranch.Code;


            }
            foreach (LrDetail oDetail in oUserEntryEntity.lrDetails)
            {
                if (oDetail.DataState.DBAction == DBActionState.Create)
                {
                    aAddedRowIds.Add(oDetail.RowId.ToString());
                }
                else if (oDetail.DataState.DBAction == DBActionState.Delete)
                {
                    aDeletedRowIds.Add(oDetail.RowId.ToString());
                }


            }
            foreach (LrCharge oDetail in oUserEntryEntity.lrCharges)
            {
                if (oDetail.DataState.DBAction == DBActionState.Create)
                {
                    aAddedRowIds.Add(oDetail.RowId.ToString());
                }
                else if (oDetail.DataState.DBAction == DBActionState.Delete)
                {
                    aDeletedRowIds.Add(oDetail.RowId.ToString());
                }


            }

            string sAddedGdmRowIds = string.Join(",", aAddedRowIds.ToArray());
            string sDeletedGdmRowIds = string.Join(",", aDeletedRowIds.ToArray());

            oRetValues.Add("AddedRowIds", sAddedGdmRowIds);
            oRetValues.Add("DeletedRowIds", sDeletedGdmRowIds);


            return oRetValues;
        }


        /* An ObjectReference the user has not chosen: null, empty, 0 or the -1 the screens use. */
        private static bool isUnsetReference(ObjectReference? oReference)
        {
            if (oReference == null || String.IsNullOrWhiteSpace(oReference.Code)) { return true; }
            return !Int32.TryParse(oReference.Code, out int nCode) || nCode < 1;
        }

        /* The city an area belongs to. Returns null when the area is unknown or has none,
           and the caller then leaves the city as it was. */
        private static ObjectReference? readAreaCity(string sAreaRowId)
        {
            if (!Int32.TryParse(sAreaRowId, out int nAreaRowId) || nAreaRowId < 1) { return null; }

            using SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn);
            using SqlCommand oSqlCmd = new SqlCommand(@"
                SELECT c.row_id, c.city_name
                FROM   dbo.tbl_area a WITH (NOLOCK)
                JOIN   dbo.tbl_city c WITH (NOLOCK) ON c.row_id = a.area_belongs2city
                WHERE  a.row_id = @nAreaRowId;", oSqlConn);
            oSqlCmd.Parameters.Add("@nAreaRowId", SqlDbType.Int).Value = nAreaRowId;

            oSqlConn.Open();
            using SqlDataReader oReader = oSqlCmd.ExecuteReader();

            return oReader.Read()
                ? new ObjectReference { Code = Convert.ToString(oReader["row_id"]), Text = Convert.ToString(oReader["city_name"]) }
                : null;
        }

        private static LrEntity saveEntityGraphByOrm(LrEntity oPreProcessedEntity, Dictionary<string, string> oPreSaveData, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewEntry = (oPreProcessedEntity.lrHead.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);

            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "Indent Save Block");

            object[] aTableObjects = { };
            LrEntity oRetValue = new LrEntity();

            ApiLogService.writeApiLog(LogType.Debug, "saveLrEntityGraphByOrm() 01", String.Format("Saved Begin. Indent Entry mode is '{0}'", oPreProcessedEntity.lrHead.DataState.DBAction));

            /* Name the save block for expection error handling, declare and pre not needed in Indent */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "Indent Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            sPostSaveSql = @"
                    exec lgt_sp_postSaveLrEntity 
                        @nRowId = {0},
                        @lIsNewEntry = {1},
                        @nLoginBranchRowId = {2},
	                    @sFinancialYear = '{3}',   
                        @sAddedRowIds = '{4}', 
                        @sDeletedRowIds = '{5}',
                        @sJsonEntity ='{6}',
                        @sIsManualCN = {7};
                        ";

            if (lIsNewEntry && !oPreProcessedEntity.lrHead.IsManualCN)
            {
                oPreProcessedEntity.lrHead.LrId = Path.GetRandomFileName().Replace(".", "");
            }
            aTableObjects = new List<LrHead>() { oPreProcessedEntity.lrHead! }.ToArray();
            oSaveSqls.Add("LrHead",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(LrHead)),
                        aTableObjects,
                        typeof(LrHead).GetProperties(), -1)
                    );


            aTableObjects = oPreProcessedEntity.lrDetails.ToArray();
            oSaveSqls.Add("LrDetail",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(LrDetail)),
                        aTableObjects,
                        typeof(LrDetail).GetProperties(), oPreProcessedEntity.lrHead.RowId)
                    );

            aTableObjects = oPreProcessedEntity.lrCharges.ToArray();
            oSaveSqls.Add("LrCharges",
            RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(LrCharge)),
                        aTableObjects,
                        typeof(LrCharge).GetProperties(), oPreProcessedEntity.lrHead.RowId)
                    );

            sSaveSql = sSaveSql + oSaveSqls["LrHead"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["LrHead"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["LrHead"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["LrDetail"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["LrDetail"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["LrDetail"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["LrCharges"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["LrCharges"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["LrCharges"].UpdateSql;

            sPostSaveSql = String.Format(sPostSaveSql,
                    oPreProcessedEntity.lrHead.RowId, (lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    oPreSaveData["AddedRowIds"], oPreSaveData["DeletedRowIds"],
                      JsonConvert.SerializeObject(oPreProcessedEntity), oPreProcessedEntity.lrHead.IsManualCN );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);


            ApiLogService.writeApiLog(LogType.Debug, "saveLrEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);
            oRetValue = getEntityGraph(oPreProcessedEntity.lrHead.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "saveLrEntityGraphByOrm() 03", String.Format("Save Done. Row Id, Indent Id are {0} ", oRetValue.lrHead.RowId));

            return oRetValue;
        }

        private static string getNewIndentId(LogisticSessionData oLogisticSessionData)
        {
            int nLoginBranchRowId = 0;
            string sFinancialYear = "";
            string sNewIndentId = "";
            string sFailedMessage = "";

            try
            {
                Int32.TryParse(oLogisticSessionData.LoginBranch.Code, out nLoginBranchRowId);
                sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);

                using (SqlConnection oDBConnection = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getNewIndentId", oDBConnection))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@nLoginBranchRowId", nLoginBranchRowId);
                        oSqlCmd.Parameters.AddWithValue("@sFinancialYear", sFinancialYear);

                        SqlParameter oNewId = oSqlCmd.Parameters.Add("@sNewId", SqlDbType.VarChar, 20);
                        oNewId.Direction = ParameterDirection.Output;

                        if (oDBConnection.State == ConnectionState.Open) { oDBConnection.Close(); }
                        oDBConnection.Open();
                        oSqlCmd.ExecuteNonQuery();

                        sNewIndentId = (string)(oNewId.Value);

                        oDBConnection.Close();

                        if (sFailedMessage.Trim().Length > 0)
                        {
                            throw new Exception(sFailedMessage);
                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception getNewIndentId()", oException);
            }
            return sNewIndentId;
        }

        //public static async Task<ApiOutputWrap> UploadPOD(Dictionary<string, string> filedata)
        //{
        //    using (HttpClient client = new HttpClient())
        //    {
        //        var apiUrl = "http://localhost:53355/api/UiFlowDispatcher/Main";

        //        var payload = new
        //        {
        //            ComponentId = "LGT_POD",
        //            FlowContext = "UploadImage",
        //            DataInPackets = filedata,
        //            CoreSessionData = new
        //            {
        //                NewSessionId = "new-session-id-value",
        //                LegacySessionId = "pune",
        //                SecurityToken = "security-token-value",
        //                UniqueDataSubmitId = "unique-data-submit-id-value"
        //            }
        //        };

        //        var jsonContent = new StringContent(JsonConvert.SerializeObject(payload), Encoding.UTF8, "application/json");
        //        HttpResponseMessage response = await client.PostAsync(apiUrl, jsonContent);

        //        if (!response.IsSuccessStatusCode)
        //        {
        //            throw new Exception($"API call failed: {response.StatusCode}");
        //        }

        //        // Deserialize response into ApiOutputWrap
        //        var responseString = await response.Content.ReadAsStringAsync();
        //        var apiOutputWrap = JsonConvert.DeserializeObject<ApiOutputWrap>(responseString);

        //        return apiOutputWrap ?? throw new Exception("Failed to parse API response.");
        //    }
        //}
        public static async Task<ApiOutputWrap> UploadPOD(Dictionary<string, string> filedata, CoreSessionData oCoreSessionData)
        {
            using (HttpClient client = new HttpClient())
            {
                LogisticSessionData oLogisticSessionData = new LogisticSessionData();
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);
                var configuration = new ConfigurationBuilder()
                .SetBasePath(Directory.GetCurrentDirectory())
                .AddJsonFile("appsettings.json").Build();

                string apiUrl = configuration["PODURL"];
                // var apiUrl = "http://localhost:53336/api/UiFlowDispatcher/Main";

                var payload = new
                {
                    ComponentId = "LGT_POD",
                    FlowContext = "UploadImages",
                    DataInPackets = filedata,
                    LogisticSessionData = oLogisticSessionData
                    //= new 
                    //{
                    //    NewSessionId = "new-session-id-value",
                    //    LegacySessionId = "pune",
                    //    SecurityToken = "security-token-value",
                    //    UniqueDataSubmitId = "unique-data-submit-id-value"
                    //}
                };

                string jsonRequest = JsonConvert.SerializeObject(payload);
                Console.WriteLine($"🔵 Sending request to: {apiUrl}");
                Console.WriteLine($"🔵 Request Body: {jsonRequest}");

                var jsonContent = new StringContent(jsonRequest, Encoding.UTF8, "application/json");

                HttpResponseMessage response;
                try
                {
                    response = await client.PostAsync(apiUrl, jsonContent);
                }
                catch (Exception ex)
                {
                    Console.WriteLine($" HTTP Request Failed: {ex.Message}");
                    throw;
                }

                Console.WriteLine($"🟢 Response Status Code: {response.StatusCode}");

                if (!response.IsSuccessStatusCode)
                {
                    string errorResponse = await response.Content.ReadAsStringAsync();
                    Console.WriteLine($" API call failed: {response.StatusCode}, Response: {errorResponse}");
                    throw new Exception($"API call failed: {response.StatusCode}");
                }

                var responseString = await response.Content.ReadAsStringAsync();
                Console.WriteLine($"🟢 Response from API: {responseString}");

                var apiOutputWrap = JsonConvert.DeserializeObject<ApiOutputWrap>(responseString);

                return apiOutputWrap ?? throw new Exception("Failed to parse API response.");
            }
        }


        public static async Task<ApiOutputWrap> GetUploadPOD(Dictionary<string, string> filedata, CoreSessionData oCoreSessionData)
        {
            using (HttpClient client = new HttpClient())
            {
                LogisticSessionData oLogisticSessionData = new LogisticSessionData();
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);
                var configuration = new ConfigurationBuilder()
                .SetBasePath(Directory.GetCurrentDirectory())
                .AddJsonFile("appsettings.json").Build();

                string apiUrl = configuration["PODURL"];

                var payload = new
                {
                    ComponentId = "LGT_POD",
                    FlowContext = "GetUploadedImages",
                    DataInPackets = filedata,
                    LogisticSessionData = oLogisticSessionData
                    //= new 
                    //{
                    //    NewSessionId = "new-session-id-value",
                    //    LegacySessionId = "pune",
                    //    SecurityToken = "security-token-value",
                    //    UniqueDataSubmitId = "unique-data-submit-id-value"
                    //}
                };

                string jsonRequest = JsonConvert.SerializeObject(payload);
                Console.WriteLine($"🔵 Sending request to: {apiUrl}");
                Console.WriteLine($"🔵 Request Body: {jsonRequest}");

                var jsonContent = new StringContent(jsonRequest, Encoding.UTF8, "application/json");

                HttpResponseMessage response;
                try
                {
                    response = await client.PostAsync(apiUrl, jsonContent);
                }
                catch (Exception ex)
                {
                    Console.WriteLine($" HTTP Request Failed: {ex.Message}");
                    throw;
                }

                Console.WriteLine($"🟢 Response Status Code: {response.StatusCode}");

                if (!response.IsSuccessStatusCode)
                {
                    string errorResponse = await response.Content.ReadAsStringAsync();
                    Console.WriteLine($" API call failed: {response.StatusCode}, Response: {errorResponse}");
                    throw new Exception($"API call failed: {response.StatusCode}");
                }

                var responseString = await response.Content.ReadAsStringAsync();
                Console.WriteLine($"🟢 Response from API: {responseString}");

                var apiOutputWrap = JsonConvert.DeserializeObject<ApiOutputWrap>(responseString);

                return apiOutputWrap ?? throw new Exception("Failed to parse API response.");
            }
        }

        public static async Task<ApiOutputWrap> DeleteUploadPOD(Dictionary<string, string> filedata, CoreSessionData oCoreSessionData)
        {
            using (HttpClient client = new HttpClient())
            {
                LogisticSessionData oLogisticSessionData = new LogisticSessionData();
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);
                var configuration = new ConfigurationBuilder()
                .SetBasePath(Directory.GetCurrentDirectory())
                .AddJsonFile("appsettings.json").Build();

                string apiUrl = configuration["PODURL"];

                var payload = new
                {
                    ComponentId = "LGT_POD",
                    FlowContext = "DeleteUploadImage",
                    DataInPackets = filedata,
                    LogisticSessionData = oLogisticSessionData

                };

                string jsonRequest = JsonConvert.SerializeObject(payload);
                Console.WriteLine($"Sending request to: {apiUrl}");
                Console.WriteLine($"Request Body: {jsonRequest}");

                var jsonContent = new StringContent(jsonRequest, Encoding.UTF8, "application/json");

                HttpResponseMessage response;
                try
                {
                    response = await client.PostAsync(apiUrl, jsonContent);
                }
                catch (Exception ex)
                {
                    Console.WriteLine($" HTTP Request Failed: {ex.Message}");
                    throw;
                }

                Console.WriteLine($"🟢 Response Status Code: {response.StatusCode}");

                if (!response.IsSuccessStatusCode)
                {
                    string errorResponse = await response.Content.ReadAsStringAsync();
                    Console.WriteLine($" API call failed: {response.StatusCode}, Response: {errorResponse}");
                    throw new Exception($"API call failed: {response.StatusCode}");
                }

                var responseString = await response.Content.ReadAsStringAsync();
                Console.WriteLine($"🟢 Response from API: {responseString}");

                var apiOutputWrap = JsonConvert.DeserializeObject<ApiOutputWrap>(responseString);

                return apiOutputWrap ?? throw new Exception("Failed to parse API response.");
            }
        }



    }
}
