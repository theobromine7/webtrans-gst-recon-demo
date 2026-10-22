using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using Microsoft.Data.SqlClient;

using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.Fuel;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.VehicleMaster;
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

namespace LogisticsCoreApi.DataServices.Masters.Fuel
{
    public class FuelDataAccess
    {

        public static ApiOutputWrap getUploadVehicle(Dictionary<string, string> oPackets)
        {
            if (!oPackets.TryGetValue("Vehicle", out string? sVehicle) || String.IsNullOrWhiteSpace(sVehicle))
                return new ApiOutputWrap { Result = -1, ErrorMsg = "Vehicle is required." };

            using var oConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn);
            using var oCmd = new SqlCommand(@"
                SELECT TOP (2) vm.row_id, vm.rto_no
                FROM TBL_VEHICLE_MASTER vm
                WHERE LTRIM(RTRIM(vm.rto_no)) = @Vehicle
                  AND EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM ownership
                    WHERE ownership.row_id = vm.vehicle_ownership2app_elm
                      AND UPPER(LTRIM(RTRIM(ownership.name))) IN ('OWNED', 'COMPANY'))", oConn);
            oCmd.Parameters.Add("@Vehicle", SqlDbType.NVarChar, -1).Value = sVehicle.Trim();
            oConn.Open();
            using var oReader = oCmd.ExecuteReader();
            if (!oReader.Read())
                return new ApiOutputWrap { Result = -1, ErrorMsg = $"Vehicle '{sVehicle}' was not found among COMPANY or Owned vehicles." };
            string sCode = Convert.ToString(oReader["row_id"])!;
            string sText = Convert.ToString(oReader["rto_no"])!;
            if (oReader.Read())
                return new ApiOutputWrap { Result = -1, ErrorMsg = $"Vehicle '{sVehicle}' matches multiple database IDs." };
            return new ApiOutputWrap
            {
                Result = 1,
                ErrorMsg = "",
                DataOutPackets = new Dictionary<string, string> {
                { "Vehicle", JsonConvert.SerializeObject(new { Code = sCode, Text = sText }) }
            }
            };
        }

        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            FuelEntity oEntity = new FuelEntity();

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oEntity = getEntityGraph(nEntityRowId);
            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
           // oRetValue.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDetailEmptyRecord()));
            // oRetValue.Add("AdvanceEmptyRecord", JsonConvert.SerializeObject(getAdvanceEmptyRecord()));

            //oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));

            return oRetValue;
        }
        //private static VehicleDocuments getDetailEmptyRecord()
        //{
        //    VehicleDocuments oRetValue = new VehicleDocuments();

        //    oRetValue = (VehicleDocuments)RafaiWFOrmImplementation.getNewDataObject(typeof(VehicleDocuments));
        //    oRetValue.DataState.DBAction = DBActionState.Create;
        //    return oRetValue;
        //}
        private static FuelEntity getEntityGraph(int nEntityRowId)
        {
            FuelEntity oEntity = new FuelEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;


            try
            {
                if (nEntityRowId < 0)
                {
                    oEntity.fuelDataModel = (FuelDataModel)RafaiWFOrmImplementation.getNewDataObject(typeof(FuelDataModel));
                    oEntity.fuelDataModel.DataState.DBAction = DBActionState.Create;

                     oEntity.fuelDataModel.CreateDate = DateTime.Now;
                    oEntity.fuelDataModel.FuelDate = DateTime.Now;

                    //


                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getFuelEntityGraph", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(FuelDataModel), typeof(FuelDataModel).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {

                                oEntity.fuelDataModel = (FuelDataModel)aDataObjects[0];
                                oEntity.fuelDataModel.DataState.DBAction = DBActionState.Update;
                                oEntity.fuelDataModel.ModifyDate = DateTime.Now;

                                // Read 2nd result i.e. routeDetail
                                //oSqlReader.NextResult();
                                //aDataObjects = new List<object>();
                                //DataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(VehicleDocuments), typeof(VehicleDocuments).GetProperties(), oSqlReader);
                                // oEntity.vehicleDocuments = aDataObjects.Cast<VehicleDocuments>().ToList();
                                // oEntity.lhsDetails.ForEach(detail => detail.DataState.DBAction = DBActionState.Update);

                            }
                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getGdmEntityGraph()", oException);
            }
            //ApiLogService.writeApiLog(LogType.Debug, "getGdmEntityGraph() 01", JsonConvert.SerializeObject(oGdmEntity));
            return oEntity;
        }
        public static ApiOutputWrap getEntityGraph(string sEntityRowId, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            int nEntityRowId;
            try
            {
                int.TryParse(sEntityRowId, out nEntityRowId);

                FuelEntity oEntity = getEntityGraph(nEntityRowId);
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));


                // oRetData.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDetailEmptyRecord()));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }

            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** POC saveEntityGraphMain() Exception Info **", oException.Message);
                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("ROUT saveEntityGraphMain()", oException);
            }

            return oRetResponse;
        }

        public static ApiOutputWrap saveEntityGraphMain(string sUserEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();

            FuelEntity? oUserEntryEntity = null;
            FuelEntity? oSavedEntity = null;
            string sStatusMsg = "";

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<FuelEntity>(sUserEntryEntityGraph);
                lIsNewEntry = (oUserEntryEntity.fuelDataModel.DataState.DBAction == DBActionState.Create) ? true : false;

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  
                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);

                // Perform Pre-Save Validations
                // oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);

                if (oRetResponse.Result == 0)
                {
                    // **If validation fails, return status message and stop further processing**
                    sStatusMsg = "Validation failed: " + oRetResponse.ErrorMsg;
                    oRetData.Add("StatusMsg", sStatusMsg);
                    return new ApiOutputWrap() { Result = 0, ErrorMsg = oRetResponse.ErrorMsg, DataOutPackets = oRetData };
                }
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (oUserEntryEntity.fuelDataModel.DataState.DBAction == DBActionState.Create) ?

                        "New Fuel  Entry created successfully with Vehicle as '{0}'." : "Existing Fuel Entry with Vehicle '{0}' Update successfully.";


                    oPreSaveData = managePreSaveData(oUserEntryEntity!, oLogisticSessionData);
                    if (oPreSaveData.ContainsKey("DuplicateLrError"))
                    {
                        oRetData.Add("StatusMsg", oPreSaveData["DuplicateLrError"]);
                        return new ApiOutputWrap() { Result = -1, ErrorMsg = oPreSaveData["DuplicateLrError"], DataOutPackets = oRetData };
                    }
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);

                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.fuelDataModel.RowId));
                    oRetData.Add("DocEntityId", oSavedEntity.fuelDataModel.Vehicle.Text!);
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.fuelDataModel.Vehicle.Text!));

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
                ApiLogService.writeApiLog(LogType.Debug, "** POC saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("POC saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }
        private static ApiOutputWrap managePreSaveValidations(FuelEntity oFuelEntity, Boolean lIsNewEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oParms = new Dictionary<string, string>();
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };


            // Call the duplicate validation method
            if (checkForDuplicateEntry(oFuelEntity, oLogisticSessionData))
            {
                string errorMessage = "Duplicate entry detected. Please check the data and try again.";
                oRetResponse = new ApiOutputWrap
                {
                    Result = -1,
                    ErrorMsg = errorMessage,
                    DataOutPackets = new Dictionary<string, string> { { "StatusMsg", errorMessage } }
                };
                return oRetResponse;
            }


            else
            {

                ApiLogService.writeApiLog(LogType.Debug, "managePreSaveValidations() 01 Edit mode", "Fuel managePreSaveValidations edit mode");
            }
            /* Add more pre save validations as needed in future ... */

            return oRetResponse;
        }

        private static bool checkForDuplicateEntry(FuelEntity oFuelEntity, LogisticSessionData oLogisticSessionData)
        {
            bool isDuplicate = false;

            try
            {
                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_checkDuplicateFuelEntry", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;

                        // Add parameters for duplicate check. These should match the unique constraints of the entity.

                        oSqlCmd.Parameters.AddWithValue("@RowId", oFuelEntity.fuelDataModel.RowId);
                        oSqlCmd.Parameters.AddWithValue("@OdoMeterOpening", oFuelEntity.fuelDataModel.OdoMeterOpening);
                        oSqlCmd.Parameters.AddWithValue("@OdoMeterClosing", oFuelEntity.fuelDataModel.OdoMeterClosing);

                        oSqlConn.Open();
                        var result = oSqlCmd.ExecuteScalar();

                        // If the stored procedure returns a count > 0, it's a duplicate.
                        if (result != null && Convert.ToInt32(result) > 0)
                        {
                            isDuplicate = true;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ApiLogService.writeExceptionApiLog("checkForDuplicateEntry", ex);
            }

            return isDuplicate;
        }

        private static Dictionary<string, string> managePreSaveData(FuelEntity oUserEntryEntity, LogisticSessionData oLogisticSessionData)

        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            FuelDataModel oLhsHead = oUserEntryEntity.fuelDataModel!;
            double? dWeigtht = 0;
            string sAddedGcRowIds = "", sDeletedGcRowIds = "";

            List<string> aAddedRowIds = new List<string>(); List<string> aDeletedRowIds = new List<string>();
            List<string> aAddedLrRowIds = new List<string>();


            // Update manual fields 1st create specific 
            if (oLhsHead.DataState.DBAction == DBActionState.Create)
            {

            }

            //foreach (VehicleDocuments oDetail in oUserEntryEntity.vehicleDocuments)
            //{
            //    if (oDetail.DataState.DBAction == DBActionState.Create)
            //    {
            //        // aAddedRowIds.Add(oDetail.veh.Code.ToString());
            //        // aAddedLrRowIds.Add(oDetail.LrHeadRowId.Code.ToString());
            //    }
            //    else if (oDetail.DataState.DBAction == DBActionState.Delete)
            //    {
            //        // aDeletedRowIds.Add(oDetail.Callen2ChallenHeadSale.Code.ToString());
            //    }


            //}
            
            string sAddedLRRowIds = string.Join(",", aAddedLrRowIds.ToArray());
            string sAddedGdmRowIds = string.Join(",", aAddedRowIds.ToArray());
            string sDeletedGdmRowIds = string.Join(",", aDeletedRowIds.ToArray());

            oRetValues.Add("AddedLRRowIds", sAddedLRRowIds);
            oRetValues.Add("AddedRowIds", sAddedGdmRowIds);
            oRetValues.Add("DeletedRowIds", sDeletedGdmRowIds);

            return oRetValues;
        }

        private static FuelEntity saveEntityGraphByOrm(FuelEntity oPreProcessedEntity, Dictionary<string, string> oPreSaveData, LogisticSessionData oLogisticSessionData)
        {


            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewEntry = (oPreProcessedEntity.fuelDataModel.DataState.DBAction == DBActionState.Create) ? true : false;
            Boolean lIsNewEntryAdvance = false;


            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);
            //string sFinancialYear = "2024-2025";
            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "BillReceipt Save Block");

            object[] aTableObjects = { };
            FuelEntity oRetValue = new FuelEntity();

            ApiLogService.writeApiLog(LogType.Debug, "savepocEntityGraphByOrm() 01", String.Format("Saved Begin. BillReceipt Entry mode is '{0}'", oPreProcessedEntity.fuelDataModel.DataState.DBAction));

            /* Name the save block for expection error handling, declare and pre not needed in BillReceipt */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "BillReceipt Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            sPostSaveSql = @"
                    exec lgt_sp_postSaveFuelEntity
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
                        @sJsonEntity ='{10}';
                        ";
                        //@lIsNewEntryAdvance ={ 7}

            if (lIsNewEntry)
            {
                /// oPreProcessedEntity.creditRecoveryHead.RecoveryId = Path.GetRandomFileName().Replace(".", "");


            }
            aTableObjects = new List<FuelDataModel>() { oPreProcessedEntity.fuelDataModel! }.ToArray();
            oSaveSqls.Add("FuelDataModel",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(FuelDataModel)),
                        aTableObjects,
                        typeof(FuelDataModel).GetProperties(), -1)
                    );



            sSaveSql = sSaveSql + oSaveSqls["FuelDataModel"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["FuelDataModel"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["FuelDataModel"].UpdateSql;


            sPostSaveSql = String.Format(sPostSaveSql,
                    oPreProcessedEntity.fuelDataModel.RowId, (lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code,
                    oLogisticSessionData.LoginAccount.Code,
                    oLogisticSessionData.LoginUser.Code,
                    oLogisticSessionData.LoginDept.Code,
                    oLogisticSessionData.FinancialYearObj.Code,
                    sFinancialYear,
                    oPreSaveData["AddedRowIds"], oPreSaveData["DeletedRowIds"],

                    JsonConvert.SerializeObject(oPreProcessedEntity)
                     //(lIsNewEntryAdvance ? "1" : "0")

                );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);


            ApiLogService.writeApiLog(LogType.Debug, "savepocEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);
            oRetValue = getEntityGraph(oPreProcessedEntity.fuelDataModel.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "save Fuel EntityGraphByOrm() 03", String.Format("Save Done"));

            //ApiLogService.writeApiLog(LogType.Debug, "savepocEntityGraphByOrm() 03", String.Format("Save Done. Row Id, BillReceipt Id are {0} {1}", oRetValue.fuelDataModel.RowId, oRetValue.fuelDataModel.FuelId));

            return oRetValue;
        }

    }
}
