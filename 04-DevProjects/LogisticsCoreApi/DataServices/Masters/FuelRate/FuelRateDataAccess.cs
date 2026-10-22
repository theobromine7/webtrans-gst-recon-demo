using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.FuelRate;
using LogisticsCoreApi.DataServices.Domain;
using Newtonsoft.Json;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.CoreDesign;
using RafaiWFCore.DataModel.Utility;
using RafaiWFCore.Utility;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Design;
using RafaiWFOrm.RafaiWFOrm.Implementation;
using Microsoft.Data.SqlClient;

namespace LogisticsCoreApi.DataServices.Masters.FuelRate
{
  
    public class FuelRateDataAccess
    {

        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            FuelRateEntity oEntity = new FuelRateEntity();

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
 
        private static FuelRateEntity getEntityGraph(int nEntityRowId)
        {
            FuelRateEntity oEntity = new FuelRateEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;

            try
            {
                if (nEntityRowId < 0)
                {
                    oEntity.fuelRateDataModel = (FuelRateDataModel)RafaiWFOrmImplementation.getNewDataObject(typeof(FuelRateDataModel));
                    oEntity.fuelRateDataModel.DataState.DBAction = DBActionState.Create;
                    oEntity.fuelRateDataModel.CreateDate = DateTime.Now;

                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getEntityGraphForFuelRate", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(FuelRateDataModel), typeof(FuelRateDataModel).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {

                                oEntity.fuelRateDataModel = (FuelRateDataModel)aDataObjects[0];
                                oEntity.fuelRateDataModel.DataState.DBAction = DBActionState.Update;
                                oEntity.fuelRateDataModel.ModifyDate = DateTime.Now;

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
                ApiLogService.writeExceptionApiLog("Exception in get fuel rate EntityGraph()", oException);
            }
            //ApiLogService.writeApiLog(LogType.Debug, "get fuel rate EntityGraph() 01", JsonConvert.SerializeObject(ofuelrateEntity));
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

                FuelRateEntity oEntity = getEntityGraph(nEntityRowId);
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));


                // oRetData.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDetailEmptyRecord()));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }

            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** Fuel Rate saveEntityGraphMain() Exception Info **", oException.Message);
                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("Fuel Rate saveEntityGraphMain()", oException);
            }

            return oRetResponse;
        }

        public static ApiOutputWrap saveEntityGraphMain(string sUserEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();

            FuelRateEntity? oUserEntryEntity = null;
            FuelRateEntity? oSavedEntity = null;
            string sStatusMsg = "";

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<FuelRateEntity>(sUserEntryEntityGraph);
                lIsNewEntry = (oUserEntryEntity.fuelRateDataModel.DataState.DBAction == DBActionState.Create) ? true : false;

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
                    sStatusMsg = (oUserEntryEntity.fuelRateDataModel.DataState.DBAction == DBActionState.Create) ?

                        "New Fuel Rate Entry created successfully." : "Existing Fuel Rate  Entry  Update successfully.";

                    oPreSaveData = managePreSaveData(oUserEntryEntity!, oLogisticSessionData);             
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);

                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.fuelRateDataModel.RowId));
                    //oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.ledgersDataModel.RowId));
                    // oRetData.Add("DocEntityId", oSavedEntity.fuelRateDataModel.Vehicle.Text!);
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.fuelRateDataModel.Rate!));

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
                ApiLogService.writeApiLog(LogType.Debug, "** Fuel Rate  saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("Fuel rate saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }
        private static ApiOutputWrap managePreSaveValidations(FuelRateEntity oUserEntryEntity, bool lIsNewEntity, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap()
            {
                Result = 1,
                ErrorMsg = "",
                DataOutPackets = new Dictionary<string, string>()
            };

            DateTime currentDate = DateTime.Now;

            if (oUserEntryEntity?.fuelRateDataModel != null)
            {

            }


            return oRetResponse;

            // --- Local function for returning early
            ApiOutputWrap Error(string message) => new ApiOutputWrap
            {
                Result = -1,
                ErrorMsg = message,
                DataOutPackets = new Dictionary<string, string>()
            };
        }

        private static Dictionary<string, string> managePreSaveData(FuelRateEntity oUserEntryEntity, LogisticSessionData oLogisticSessionData)

        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            FuelRateDataModel oLhsHead = oUserEntryEntity.fuelRateDataModel!;
            double? dWeigtht = 0;
            string sAddedRowIds = "", sDeletedRowIds = "";

            List<string> aAddedRowIds = new List<string>(); List<string> aDeletedRowIds = new List<string>();
          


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

             sAddedRowIds = string.Join(",", aAddedRowIds.ToArray());           
             sDeletedRowIds = string.Join(",", aDeletedRowIds.ToArray());

            oRetValues.Add("AddedRowIds", sAddedRowIds);
            oRetValues.Add("DeletedRowIds", sDeletedRowIds);

            return oRetValues;
        }

        private static FuelRateEntity saveEntityGraphByOrm(FuelRateEntity oPreProcessedEntity, Dictionary<string, string> oPreSaveData, LogisticSessionData oLogisticSessionData)
        {


            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewEntry = (oPreProcessedEntity.fuelRateDataModel.DataState.DBAction == DBActionState.Create) ? true : false;
            Boolean lIsNewEntryAdvance = false;


            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);
            //string sFinancialYear = "2024-2025";
            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "FuelRate Save Block");

            object[] aTableObjects = { };
            FuelRateEntity oRetValue = new FuelRateEntity();

            ApiLogService.writeApiLog(LogType.Debug, "save  Fuel rate EntityGraphByOrm() 01", String.Format("Saved Begin. FuelRate Entry mode is '{0}'", oPreProcessedEntity.fuelRateDataModel.DataState.DBAction));

            /* Name the save block for expection error handling, declare and pre not needed in FuelRate */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "FuelRate Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            sPostSaveSql = @"
                    exec lgt_sp_postSaveFuelRateEntity
                        @nRowId = {0},
                        @lIsNewEntry = {1},
                        @nLoginBranchRowId = {2},
	                    @sFinancialYear = '{3}',   
                        @sAddedRowIds = '{4}', 
                        @sDeletedRowIds = '{5}',
                        @sJsonEntity ='{6}';
                        ";


            if (lIsNewEntry)
            {
                /// oPreProcessedEntity.creditRecoveryHead.RecoveryId = Path.GetRandomFileName().Replace(".", "");


            }
            aTableObjects = new List<FuelRateDataModel>() { oPreProcessedEntity.fuelRateDataModel! }.ToArray();
            oSaveSqls.Add("FuelRateDataModel",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(FuelRateDataModel)),
                        aTableObjects,
                        typeof(FuelRateDataModel).GetProperties(), -1)
                    );


            sSaveSql = sSaveSql + oSaveSqls["FuelRateDataModel"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["FuelRateDataModel"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["FuelRateDataModel"].UpdateSql;


            sPostSaveSql = String.Format(sPostSaveSql,
                    oPreProcessedEntity.fuelRateDataModel.RowId, (lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    oPreSaveData["AddedRowIds"], oPreSaveData["DeletedRowIds"],

                    JsonConvert.SerializeObject(oPreProcessedEntity),
                     (lIsNewEntryAdvance ? "1" : "0")
                );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "save Fuel rate EntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);
            oRetValue = getEntityGraph(oPreProcessedEntity.fuelRateDataModel.RowId);
            //ApiLogService.writeApiLog(LogType.Debug, "save fuel rate EntityGraphByOrm() 03", String.Format("Save Done. Row Id, FuelRate Id are {0} {1}", oRetValue.fuelRateDataModel.RowId, oRetValue.fuelRateDataModel.FuelId));

            return oRetValue;
        }

    }
}
