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
using System;
using System.Collections.Generic;
using System.Data;
using Microsoft.Data.SqlClient;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.VehicleTATModel;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.DocketTATModel;

namespace LogisticsCoreApi.DataServices.Masters.VehicleTAT
{
    public class VehiclemasterDataAccess
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> vehiclePageDataSpec, CoreSessionData vehicleCoreSessionData)
        {

            Dictionary<string, string> vehicleRetValue = new Dictionary<string, string>();
            string vehicleAppVariableNames = vehiclePageDataSpec["AppVariableNames"];
            string vehicleAppListRefNames = vehiclePageDataSpec["AppListRefNames"];
            int vehicleEntityRowId = Int32.Parse(vehiclePageDataSpec["EntityRowId"]);
            Dictionary<string, List<AppDropdownListElement>> vehicleDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            VehicleMaster vehicleEntity = new VehicleMaster();
            vehicleDropdownListdata = UtilityDataAccess.getPageDropdownLists(vehicleAppListRefNames);
            vehicleEntity = getEntityGraph(vehicleEntityRowId);
            vehicleRetValue.Add("AppVariables", AppDataAccess.getAppVariables(vehicleAppVariableNames));
            vehicleRetValue.Add("DropdownList", JsonConvert.SerializeObject(vehicleDropdownListdata));
            vehicleRetValue.Add("DataEntity", JsonConvert.SerializeObject(vehicleEntity));
            vehicleRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(vehicleCoreSessionData)));
            return vehicleRetValue;
        }
        public static ApiOutputWrap getEntityGraph(string vehicleEntityRowId, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap vehicleRetResponse = new ApiOutputWrap();
            Dictionary<string, string> vehicleRetData = new Dictionary<string, string>();
            int nEntityRowId;
            try
            {
                int.TryParse(vehicleEntityRowId, out nEntityRowId);
                VehicleMaster vehicleEntity = getEntityGraph(nEntityRowId);
                vehicleRetData.Add("DataEntity", JsonConvert.SerializeObject(vehicleEntity));
                vehicleRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = vehicleRetData };
            }

            catch (Exception vehicleException)
            {
                string vehicleErrorMsg = vehicleException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** Vehicle saveEntityGraphMain() Exception Info **", vehicleException.Message);
                vehicleRetData.Add("StatusMsg", String.Format(vehicleErrorMsg + " '{0}'", vehicleException.Message));
                vehicleRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = vehicleErrorMsg, DataOutPackets = vehicleRetData };
                ApiLogService.writeExceptionApiLog("Vehicle saveEntityGraphMain()", vehicleException);
            }
            return vehicleRetResponse;
        }
        private static VehicleMaster getEntityGraph(int vehicleEntityRowId)
        {
            VehicleMaster vehicleEntity = new VehicleMaster();
            List<object> vehicleDataObjects = new List<object>();
            SqlDataReader vehicleSqlReader = null!;
            try
            {
                if (vehicleEntityRowId < 0)
                {
                    vehicleEntity = (VehicleMaster)RafaiWFOrmImplementation.getNewDataObject(typeof(VehicleMaster));
                    vehicleEntity.DataState.DBAction = DBActionState.Create;
                }
                else
                {
                    using (SqlConnection vehicleSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand vehicleSqlCmd = new SqlCommand("lgt_sp_getVehicleTatEntityGraph", vehicleSqlConn))
                        {
                            vehicleSqlCmd.CommandType = CommandType.StoredProcedure;
                            vehicleSqlCmd.Parameters.AddWithValue("@nEntityRowId", vehicleEntityRowId);
                            vehicleSqlConn.Open();
                            vehicleSqlReader = vehicleSqlCmd.ExecuteReader();
                            vehicleDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(VehicleMaster), typeof(VehicleMaster).GetProperties(), vehicleSqlReader);

                            if (vehicleDataObjects.Count > 0)
                            {
                                vehicleEntity = (VehicleMaster)vehicleDataObjects[0];
                                vehicleEntity.DataState.DBAction = DBActionState.Update;
                            }
                        }
                    }
                }
            }
            catch (Exception vehicleException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getEntityGraph()", vehicleException);
            }            
            return vehicleEntity;
        }
        public static ApiOutputWrap saveEntityGraphMain(string VehicleEntityGraph, CoreSessionData vehicleCoreSessionData)
        {
            ApiOutputWrap vehicleRetResponse = new ApiOutputWrap();
            Dictionary<string, string> vehicleRetData = new Dictionary<string, string>();
            Dictionary<string, string> vehiclePreSaveData = new Dictionary<string, string>();
            VehicleMaster? VehicleEntity = null;
            VehicleMaster? vehicleSavedEntity = null;
            string vehicleStatusMsg = "";
            LogisticSessionData vehicleLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                vehicleLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(vehicleCoreSessionData);
                VehicleEntity = JsonConvert.DeserializeObject<VehicleMaster>(VehicleEntityGraph);
                lIsNewEntry = (VehicleEntity.DataState.DBAction == DBActionState.Create) ? true : false;
                vehicleRetResponse = managePreSaveValidations(VehicleEntity, lIsNewEntry, vehicleLogisticSessionData);
                if (vehicleRetResponse.Result == 1)
                {
                    vehicleStatusMsg = (VehicleEntity.DataState.DBAction == DBActionState.Create) ?
                    "New Vehicle Entry created successfully." : "Existing Vehicle saved successfully.";
                    vehiclePreSaveData = managePreSaveData(VehicleEntity!, vehicleLogisticSessionData);
                    vehicleSavedEntity = saveEntityGraphByOrm(VehicleEntity!, vehiclePreSaveData, vehicleLogisticSessionData);
                   
                    vehicleRetData.Add("StatusMsg", String.Format(vehicleStatusMsg, vehicleSavedEntity.RowId!));

                    if (lIsNewEntry)
                    {
                        vehicleRetData.Add("DataEntity", JsonConvert.SerializeObject(vehicleSavedEntity));
                    }
                    else
                    {
                        vehicleRetData.Add("DataEntity", JsonConvert.SerializeObject(vehicleSavedEntity));
                    }
                    vehicleRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = vehicleRetData };
                }
            }
            catch (Exception vehicleException)
            {
                string vehicleErrorMsg = vehicleException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** Vehicle saveEntityGraphMain() Exception Info **", vehicleException.Message);

                vehicleRetData.Add("StatusMsg", String.Format(vehicleErrorMsg + " '{0}'", vehicleException.Message));
                vehicleRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = vehicleErrorMsg, DataOutPackets = vehicleRetData };
                ApiLogService.writeExceptionApiLog("Vehicle saveEntityGraphMain()", vehicleException);
            }
            return vehicleRetResponse;
        }

        //private static ApiOutputWrap managePreSaveValidations(VehicleMaster VehicleEntryEntity, Boolean lIsNewEntity, LogisticSessionData vehicleLogisticSessionData)
        //{
        //    Dictionary<string, string> oParms = new Dictionary<string, string>();
        //    ApiOutputWrap vehicleRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };

        //    if ((lIsNewEntity))
        //    {

        //    }
        //    else
        //    {
        //        ApiLogService.writeApiLog(LogType.Debug, "managePreSaveValidations() 01 Edit mode", "Vehicle managePreSaveValidations edit mode");
        //    }

        //    return vehicleRetResponse;
        //}
        private static Dictionary<string, string> managePreSaveData(VehicleMaster vehicleTATEntryEntity, LogisticSessionData vehicleLogisticSessionData)
        {
            Dictionary<string, string> vehicleRetValues = new Dictionary<string, string>();
            VehicleMaster vehicleVehicleTat = vehicleTATEntryEntity!;

            List<string> vehicleAddedRowIds = new List<string>(); List<string> vehicleDeletedRowIds = new List<string>();

            if (vehicleVehicleTat.DataState.DBAction == DBActionState.Create)
            {

            }

            string vehicleAddedVehicleRowIds = string.Join(",", vehicleAddedRowIds.ToArray());
            string vehicleDeletedVehicleRowIds = string.Join(",", vehicleDeletedRowIds.ToArray());
            vehicleRetValues.Add("AddedRowIds", vehicleAddedVehicleRowIds);
            vehicleRetValues.Add("DeletedRowIds", vehicleDeletedVehicleRowIds);
            return vehicleRetValues;
        }


        private static ApiOutputWrap managePreSaveValidations(VehicleMaster VehicleEntryEntity, Boolean lIsNewEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oParms = new Dictionary<string, string>();
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };

            //  if ((lIsNewEntity))
            //{
            // Call the duplicate validation method
            if (checkForDuplicateEntry(VehicleEntryEntity, oLogisticSessionData))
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

            // }
            else
            {

                ApiLogService.writeApiLog(LogType.Debug, "managePreSaveValidations() 01 Edit mode", "Distance managePreSaveValidations edit mode");
            }
            /* Add more pre save validations as needed in future ... */

            return oRetResponse;
        }

        private static bool checkForDuplicateEntry(VehicleMaster VehicleTATEntity, LogisticSessionData oLogisticSessionData)
        {
            bool isDuplicate = false;

            try
            {
                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_checkDuplicateVehicleTATEntry", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;


                        // Add parameters for duplicate check. These should match the unique constraints of the entity.
                        oSqlCmd.Parameters.AddWithValue("@flag", VehicleTATEntity.Dktflag);
                        oSqlCmd.Parameters.AddWithValue("@RowId", VehicleTATEntity.RowId);
                        oSqlCmd.Parameters.AddWithValue("@Customer", VehicleTATEntity.Customer.Code);
                        oSqlCmd.Parameters.AddWithValue("@FromBranch", VehicleTATEntity.FromBranch.Code);
                        oSqlCmd.Parameters.AddWithValue("@ToBranch", VehicleTATEntity.ToBranch.Code);
                        oSqlCmd.Parameters.AddWithValue("@FromCity", VehicleTATEntity.FromCity.Code);
                        oSqlCmd.Parameters.AddWithValue("@ToCity", VehicleTATEntity.ToCity.Code);
                        oSqlCmd.Parameters.AddWithValue("@FromKM", VehicleTATEntity.FromKM);
                        oSqlCmd.Parameters.AddWithValue("@ToKM", VehicleTATEntity.ToKM);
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

        private static VehicleMaster saveEntityGraphByOrm(VehicleMaster vehiclePreProcessedEntity, Dictionary<string, string> vehiclePreSaveData, LogisticSessionData vehicleLogisticSessionData )
        {
            Dictionary<string, SaveSql> vehicleSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewEntry = (vehiclePreProcessedEntity.DataState.DBAction == DBActionState.Create) ? true : false;
            // getting error start index 
             string sFinancialYear = vehicleLogisticSessionData.FinancialYear.Substring(vehicleLogisticSessionData.FinancialYear.Length - 2);
           // string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);

            //string sFinancialYear = "2025-2026";
            string vehicleSaveSql = "", vehiclePostSaveSql = "";
            string vehicleSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "Vehicle Save Block");

            object[] vehicleTableObjects = { };
            VehicleMaster vehicleRetValue = new VehicleMaster();
            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 01", String.Format("Saved Begin. Vehicle Entry mode is '{0}'", vehiclePreProcessedEntity.DataState.DBAction));

            /* Name the save block for expection error handling, declare and pre not needed in BillReceipt */
            vehicleSaveBlock = vehicleSaveBlock.Replace("%SAVE-BLOCK-ID%", "Vehicle Save Block");
            vehicleSaveBlock = vehicleSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            vehicleSaveBlock = vehicleSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            vehiclePostSaveSql = @"
                   exec [lgt_sp_postSaveVehicleTatEntity]   
                        @nRowId = {0},
                        @lIsNewEntry = {1},
                        @nLoginBranchRowId = {2},
                        @sFinancialYear = '{3}',
                        @sAddedRowIds = '{4}',
                        @sDeletedRowIds = '{5}',
                        @sJsonEntity = '{6}'";


            if (lIsNewEntry)
            {
               
            }
            vehicleTableObjects = new List<VehicleMaster>() { vehiclePreProcessedEntity! }.ToArray();
            vehicleSaveSqls.Add("VehicleMaster",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(VehicleMaster)),
                        vehicleTableObjects,
                        typeof(VehicleMaster).GetProperties(), -1)
                    );

            vehicleSaveSql = vehicleSaveSql + vehicleSaveSqls["VehicleMaster"].DeleteSql;
            vehicleSaveSql = vehicleSaveSql + vehicleSaveSqls["VehicleMaster"].InsertSql;
            vehicleSaveSql = vehicleSaveSql + vehicleSaveSqls["VehicleMaster"].UpdateSql;

                    vehiclePostSaveSql = String.Format(vehiclePostSaveSql,
                    vehiclePreProcessedEntity.RowId, (lIsNewEntry ? "1" : "0"),
                    vehicleLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    vehiclePreSaveData["AddedRowIds"], vehiclePreSaveData["DeletedRowIds"],
                    JsonConvert.SerializeObject(vehiclePreProcessedEntity)
                );

            vehicleSaveBlock = vehicleSaveBlock.Replace("%CUSTOM-POST-SQL%", vehiclePostSaveSql);
            vehicleSaveBlock = vehicleSaveBlock.Replace("%SAVE-SQL%", vehicleSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", vehicleSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref vehicleSaveBlock);
            vehicleRetValue = getEntityGraph(vehiclePreProcessedEntity.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 03", String.Format("Save Done. Row Id, Vehicle Id are {0} {1}", vehicleRetValue.RowId, vehicleRetValue.RowId));

            return vehicleRetValue;
        } 
    }
}
