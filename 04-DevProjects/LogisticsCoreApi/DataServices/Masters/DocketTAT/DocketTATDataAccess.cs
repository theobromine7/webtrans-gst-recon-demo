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
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.DocketTATModel;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.TDSNature;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Lr;

namespace LogisticsCoreApi.DataServices.Masters.DocketTAT
{
    public class DocketTATDataAccess
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> docketPageDataSpec, CoreSessionData docketCoreSessionData)
        {
            Dictionary<string, string> docketRetValue = new Dictionary<string, string>();
            string docketAppVariableNames = docketPageDataSpec["AppVariableNames"];
            string docketAppListRefNames = docketPageDataSpec["AppListRefNames"];
            int docketEntityRowId = Int32.Parse(docketPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> docketDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            Docket docketEntity = new Docket();
            docketDropdownListdata = UtilityDataAccess.getPageDropdownLists(docketAppListRefNames);
            docketEntity = getEntityGraph(docketEntityRowId);
            docketRetValue.Add("AppVariables", AppDataAccess.getAppVariables(docketAppVariableNames));
            docketRetValue.Add("DropdownList", JsonConvert.SerializeObject(docketDropdownListdata));
            docketRetValue.Add("DataEntity", JsonConvert.SerializeObject(docketEntity));
            docketRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(docketCoreSessionData)));
            return docketRetValue;
        }
        public static ApiOutputWrap getEntityGraph(string docketEntityRowId, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap docketRetResponse = new ApiOutputWrap();
            Dictionary<string, string> docketRetData = new Dictionary<string, string>();
            int nEntityRowId;
            try
            {
                int.TryParse(docketEntityRowId, out nEntityRowId);
                Docket docketEntity = getEntityGraph(nEntityRowId);
                docketRetData.Add("DataEntity", JsonConvert.SerializeObject(docketEntity));
                docketRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = docketRetData };
            }

            catch (Exception docketException)
            {
                string sErrorMsg = docketException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** Docket saveEntityGraphMain() Exception Info **", docketException.Message);
                docketRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", docketException.Message));
                docketRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = docketRetData };
                ApiLogService.writeExceptionApiLog("Docket saveEntityGraphMain()", docketException);
            }

            return docketRetResponse;
        }
        private static Docket getEntityGraph(int nEntityRowId)
        {
            Docket docketEntity = new Docket();
            List<object> docketDataObjects = new List<object>();
            SqlDataReader docketSqlReader = null!;
            try
            {
                if (nEntityRowId < 0)
                {
                    docketEntity = (Docket)RafaiWFOrmImplementation.getNewDataObject(typeof(Docket));
                    docketEntity.DataState.DBAction = DBActionState.Create;
                }
                else
                {
                    using (SqlConnection docketSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand docketSqlCmd = new SqlCommand("lgt_sp_getDockettatEntityGraph", docketSqlConn))
                        {
                            docketSqlCmd.CommandType = CommandType.StoredProcedure;
                            docketSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);
                            docketSqlConn.Open();
                            docketSqlReader = docketSqlCmd.ExecuteReader();
                            docketDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(Docket), typeof(Docket).GetProperties(), docketSqlReader);

                            if (docketDataObjects.Count > 0)
                            {
                                docketEntity = (Docket)docketDataObjects[0];
                                docketEntity.DataState.DBAction = DBActionState.Update;
                            }
                        }
                    }
                }
            }
            catch (Exception docketException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getEntityGraph()", docketException);
            }           
            return docketEntity;
        }
        public static ApiOutputWrap saveEntityGraphMain(string DocketEntityGraph, CoreSessionData docketCoreSessionData)
        {
            ApiOutputWrap docketRetResponse = new ApiOutputWrap();
            Dictionary<string, string> docketRetData = new Dictionary<string, string>();
            Dictionary<string, string> docketPreSaveData = new Dictionary<string, string>();
            Docket? DocketEntity = null;
            Docket? docketSavedEntity = null;
            string docketStatusMsg = "";
            LogisticSessionData docketLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                docketLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(docketCoreSessionData);
                DocketEntity = JsonConvert.DeserializeObject<Docket>(DocketEntityGraph);
                lIsNewEntry = (DocketEntity.DataState.DBAction == DBActionState.Create) ? true : false;
                docketRetResponse = managePreSaveValidations(DocketEntity, lIsNewEntry, docketLogisticSessionData);
                if (docketRetResponse.Result == 1)
                {
                    docketStatusMsg = (DocketEntity.DataState.DBAction == DBActionState.Create) ?
                    "New Docket Entry created successfully with ID as '{0}'." : "Existing Docket Entry with ID '{0}' saved successfully.";
                    docketPreSaveData = managePreSaveData(DocketEntity!, docketLogisticSessionData);
                    docketSavedEntity = saveEntityGraphByOrm(DocketEntity!, docketPreSaveData, docketLogisticSessionData);                 

                    docketRetData.Add("StatusMsg", String.Format(docketStatusMsg, docketSavedEntity.RowId!));
                    docketRetData.Add("DataEntity", JsonConvert.SerializeObject(docketSavedEntity));
                    docketRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = docketRetData };
                }
            }
            catch (Exception docketException)
            {
                string docketErrorMsg = docketException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** Docket saveEntityGraphMain() Exception Info **", docketException.Message);

                docketRetData.Add("StatusMsg", String.Format(docketErrorMsg + " '{0}'", docketException.Message));
                docketRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = docketErrorMsg, DataOutPackets = docketRetData };
                ApiLogService.writeExceptionApiLog("Docket saveEntityGraphMain()", docketException);
            }
            return docketRetResponse;
        }

        //private static ApiOutputWrap managePreSaveValidations(Docket docketUDocketTATEntryEntity, Boolean lIsNewEntity, LogisticSessionData docketLogisticSessionData)
        //{
        //    Dictionary<string, string> oParms = new Dictionary<string, string>();
        //    ApiOutputWrap docketRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };

        //    if ((lIsNewEntity))
        //    {

        //    }
        //    else
        //    {
        //        ApiLogService.writeApiLog(LogType.Debug, "managePreSaveValidations() 01 Edit mode", "Docket managePreSaveValidations edit mode");
        //    }

        //    return docketRetResponse;
        //}

        private static ApiOutputWrap managePreSaveValidations(Docket docketUDocketTATEntryEntity, Boolean lIsNewEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oParms = new Dictionary<string, string>();
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };

            //  if ((lIsNewEntity))
            //{
            // Call the duplicate validation method
            if (checkForDuplicateEntry(docketUDocketTATEntryEntity, oLogisticSessionData))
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

        private static bool checkForDuplicateEntry(Docket oEntity, LogisticSessionData oLogisticSessionData)
        {
            bool isDuplicate = false;

            try
            {
                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_checkDuplicateDocketTATEntry", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;


                        // Add parameters for duplicate check. These should match the unique constraints of the entity.
                        oSqlCmd.Parameters.AddWithValue("@flag", oEntity.DktFlag);
                        oSqlCmd.Parameters.AddWithValue("@RowId", oEntity.RowId);
                        oSqlCmd.Parameters.AddWithValue("@Customer", oEntity.Customer.Code);
                        oSqlCmd.Parameters.AddWithValue("@FromBranch", oEntity.FromBranch.Code);
                        oSqlCmd.Parameters.AddWithValue("@ToBranch", oEntity.ToBranch.Code);
                        oSqlCmd.Parameters.AddWithValue("@FromCity", oEntity.FromCity.Code);
                        oSqlCmd.Parameters.AddWithValue("@ToCity", oEntity.ToCity.Code);
                        oSqlCmd.Parameters.AddWithValue("@FromKM", oEntity.FromKM);
                        oSqlCmd.Parameters.AddWithValue("@ToKM", oEntity.ToKM);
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

        private static Dictionary<string, string> managePreSaveData(Docket docketEntryEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> docketRetValues = new Dictionary<string, string>();
            Docket docketDocketTat = docketEntryEntity!;         

            List<string> docketAddedRowIds = new List<string>(); List<string> docketDeletedRowIds = new List<string>();

            if (docketDocketTat.DataState.DBAction == DBActionState.Create)
            {

            }
            string sAddedDocketRowIds = string.Join(",", docketAddedRowIds.ToArray());
            string sDeletedDocketRowIds = string.Join(",", docketDeletedRowIds.ToArray());
            docketRetValues.Add("AddedRowIds", sAddedDocketRowIds);
            docketRetValues.Add("DeletedRowIds", sDeletedDocketRowIds);
            return docketRetValues;
        }
        private static Docket saveEntityGraphByOrm(Docket docketPreProcessedEntity, Dictionary<string, string> docketPreSaveData, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> docketSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewEntry = (docketPreProcessedEntity.DataState.DBAction == DBActionState.Create) ? true : false;
            // string sFinancialYear = docketLogisticSessionData.FinancialYear.Substring(docketLogisticSessionData.FinancialYear.Length - 2);
            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);
            //string sFinancialYear = "2024-2025";
            string docketSaveSql = "", docketPostSaveSql = "";
            string docketSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "Docket Save Block");
            object[] docketTableObjects = { };
            Docket docketRetValue = new Docket();
            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 01", String.Format("Saved Begin. Docket Entry mode is '{0}'", docketPreProcessedEntity.DataState.DBAction));

            /* Name the save block for expection error handling, declare and pre not needed in Docket */

            docketSaveBlock = docketSaveBlock.Replace("%SAVE-BLOCK-ID%", "Docket Save Block");
            docketSaveBlock = docketSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            docketSaveBlock = docketSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            docketPostSaveSql = @"
                    exec [lgt_sp_postSaveDocketTatEntity]   
                         @nRowId = {0},
                         @lIsNewEntry = {1},
                         @nLoginBranchRowId = {2},
                         @sFinancialYear = '{3}',
                         @sAddedRowIds = '{4}',
                         @sDeletedRowIds = '{5}',
                         @sJsonEntity = '{6}'";
            if (lIsNewEntry)
            {
                // docketPreProcessedEntity.dockettat.RowId = Path.GetRandomFileName().Replace(".", "");
                //  docketPreProcessedEntity.RowId = Convert.ToInt32(Path.GetRandomFileName().Replace(".", ""));
            }
            docketTableObjects = new List<Docket>() { docketPreProcessedEntity! }.ToArray();
            docketSaveSqls.Add("Docket",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(Docket)),
                        docketTableObjects,
                        typeof(Docket).GetProperties(), -1)
                    );

            docketSaveSql = docketSaveSql + docketSaveSqls["Docket"].DeleteSql;
            docketSaveSql = docketSaveSql + docketSaveSqls["Docket"].InsertSql;
            docketSaveSql = docketSaveSql + docketSaveSqls["Docket"].UpdateSql;

            docketPostSaveSql = String.Format(docketPostSaveSql,
                    docketPreProcessedEntity.RowId, (lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    docketPreSaveData["AddedRowIds"], docketPreSaveData["DeletedRowIds"],
                    JsonConvert.SerializeObject(docketPreProcessedEntity)
                );

            docketSaveBlock = docketSaveBlock.Replace("%CUSTOM-POST-SQL%", docketPostSaveSql);
            docketSaveBlock = docketSaveBlock.Replace("%SAVE-SQL%", docketSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", docketSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref docketSaveBlock);
            docketRetValue = getEntityGraph(docketPreProcessedEntity.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 03", String.Format("Save Done. Row Id, Docket Id are {0} {1}", docketRetValue.RowId, docketRetValue.RowId));

            return docketRetValue;
        }      
    }
}
