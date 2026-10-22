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
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.City;



namespace LogisticsCoreApi.DataServices.Masters.City
{
    public class CityDataAccess 
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            CityDataMaster vEntity = new CityDataMaster();

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            vEntity = getEntityGraph(nEntityRowId);

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(vEntity));

            oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));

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

                CityDataMaster vEntity = getEntityGraph(nEntityRowId);
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(vEntity));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }

            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** CITY saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("CITY saveEntityGraphMain()", oException);
            }

            return oRetResponse;
        }
        private static CityDataMaster getEntityGraph(int nEntityRowId)
        {
            CityDataMaster vEntity = new CityDataMaster();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;


            try
            {
                if (nEntityRowId < 0)
                {
                    vEntity = (CityDataMaster)RafaiWFOrmImplementation.getNewDataObject(typeof(CityDataMaster));
                    // vEntity.CreateDate = DateTime.Now.ToString("yyyy-MM-dd");

                    vEntity.DataState.DBAction = DBActionState.Create;
                    //vEntity.VEHICLEHead.create = DateTime.Now.ToString("yyyy/MM/dd");
                    //vEntity.VEHICLEHead.EntryDate = DateTime.Now;
                    // vEntity.VEHICLEDetails = new List<VEHICLEDetail>();
                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getCityEntityGraph", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(CityDataMaster), typeof(CityDataMaster).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                vEntity = (CityDataMaster)aDataObjects[0];
                                vEntity.DataState.DBAction = DBActionState.Update;

                            }
                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getVEntityGraph()", oException);
            }
            //ApiLogService.writeApiLog(LogType.Debug, "getVEntityGraph() 01", JsonConvert.SerializeObject(oGdmEntity));
            return vEntity;
        }

        public static ApiOutputWrap saveEntityGraphMain(string sUserEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();

            CityDataMaster? oUserEntryEntity = null;
            CityDataMaster? oSavedEntity = null;
            string sStatusMsg = "";

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<CityDataMaster>(sUserEntryEntityGraph);
                lIsNewEntry = (oUserEntryEntity.DataState.DBAction == DBActionState.Create) ? true : false;

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  
                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (oUserEntryEntity.DataState.DBAction == DBActionState.Create) ?
                        "New  City Entry created successfully." : "Existing  Entry updated successfully.";

                    oPreSaveData = managePreSaveData(oUserEntryEntity!, oLogisticSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);

                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.RowId));
                    //oRetData.Add("DocEntityId", oSavedEntity.DocId!);
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity));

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
                ApiLogService.writeApiLog(LogType.Debug, "** CITY saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("CITY saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }

        private static bool CheckIfCitynameisExists(string Cityname)
        {
            bool gstExists = false;

            try
            {
                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {

                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_CheckCityExit", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@Cityname", Cityname);

                        oSqlConn.Open();
                        //oSqlReader = oSqlCmd.ExecuteReader();

                        // oSqlCmd.Parameters.AddWithValue("@CurrentRowId", currentRowId); // Exclude current record if updating

                        int count = Convert.ToInt32(oSqlCmd.ExecuteScalar());
                        gstExists = count > 0;
                    }
                }
            }
            catch (Exception ex)
            {
                ApiLogService.writeExceptionApiLog("Check If City Exists()", ex);
            }

            return gstExists;
        }
        private static ApiOutputWrap managePreSaveValidations(CityDataMaster oUserEntryEntity, Boolean lIsNewEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oParms = new Dictionary<string, string>();
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };
            //Boolean lLockGdmSaveForTurChecking = Int32.Parse(AppGlobalConfigData.CATCHED_APP_VAR_DATA["GDM-LOCK-IN-TRANSIT-VEHICLE"]) > 0 ? true : false;
            /* As of now Lhs no and TUR validation done before new Gdm save is proceeeded to CRUD save */
            if (lIsNewEntity)
            {
                string Cityname = oUserEntryEntity.City;

                if (!string.IsNullOrEmpty(Cityname))
                {
                    bool CityExists = CheckIfCitynameisExists(Cityname);

                    if (CityExists)
                    {
                        oRetResponse.Result = -1;
                        oRetResponse.ErrorMsg = "The provided City name already exists. Please enter a different City name.";
                        return oRetResponse;
                    }
                }

            }
            else
            {

                ApiLogService.writeApiLog(LogType.Debug, "managePreSaveValidations() 01 Edit mode", "City managePreSaveValidations edit mode");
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
        private static Dictionary<string, string> managePreSaveData(CityDataMaster oUserEntryEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            // VEHICLEHead oVEHICLEHead = oUserEntryEntity.VEHICLEHead!;
            double? dWeigtht = 0;
            string sAddedGcRowIds = "", sDeletedGcRowIds = "";

            List<string> aAddedRowIds = new List<string>(); List<string> aDeletedRowIds = new List<string>();


            // Update manual fields 1st create specific 
            if (oUserEntryEntity.DataState.DBAction == DBActionState.Create)
            {
                // Pradeep 12-Jan-2024 Now one time script will migrate all branches at go live
                // migrateBranchToNewGdmIdScheme(oLogisticSessionData); 

                //oReceiptHead.BillRecForBranch.Code = oLogisticSessionData.LoginBranch.Code;


            }

            //foreach (vehicleDataModel vDetail in oUserEntryEntity)
            //{
            //    if (vDetail.DataState.DBAction == DBActionState.Create)
            //    {
            //        aAddedRowIds.Add(vDetail.RowId.ToString());
            //    }
            //    else if (vDetail.DataState.DBAction == DBActionState.Delete)
            //    {
            //        aDeletedRowIds.Add(vDetail.RowId.ToString());
            //    }


            //}


            string sAddedGdmRowIds = string.Join(",", aAddedRowIds.ToArray());
            string sDeletedGdmRowIds = string.Join(",", aDeletedRowIds.ToArray());

            oRetValues.Add("AddedRowIds", sAddedGdmRowIds);
            oRetValues.Add("DeletedRowIds", sDeletedGdmRowIds);


            return oRetValues;
        }


        private static CityDataMaster saveEntityGraphByOrm(CityDataMaster oPreProcessedEntity, Dictionary<string, string> oPreSaveData, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewEntry = (oPreProcessedEntity.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear =  oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);

            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "City Save Block");

            object[] aTableObjects = { };
            CityDataMaster oRetValue = new CityDataMaster();

            ApiLogService.writeApiLog(LogType.Debug, "saveCityDataModelGraphByOrm() 01", String.Format("Saved Begin. City Entry mode is '{0}'", oPreProcessedEntity.DataState.DBAction));

            /* Name the save block for expection error handling, declare and pre not needed in VEHICLE */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "City Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            sPostSaveSql = @"
                    exec lgt_sp_postSaveCityEntity 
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
                //oPreProcessedEntity.DocId = Path.GetRandomFileName().Replace(".", "");
                //oPreProcessedEntity.CreateDate = DateTime.UtcNow;              

            }
            else
            {
                //oPreProcessedEntity.UpdateDate = DateTime.UtcNow;

            }
            aTableObjects = new List<CityDataMaster>() { oPreProcessedEntity }.ToArray();
            oSaveSqls.Add("CityDataMaster",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(CityDataMaster)), aTableObjects,
                        typeof(CityDataMaster).GetProperties(), -1)
                    );


            sSaveSql = sSaveSql + oSaveSqls["CityDataMaster"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["CityDataMaster"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["CityDataMaster"].UpdateSql;

           // RafaiWFOrmImplementation.CleanjsonStringsInObject(oPreProcessedEntity);

            sPostSaveSql = String.Format(sPostSaveSql,
                    oPreProcessedEntity.RowId, (lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    oPreSaveData["AddedRowIds"], oPreSaveData["DeletedRowIds"],
                    JsonConvert.SerializeObject(oPreProcessedEntity)

                );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);


            ApiLogService.writeApiLog(LogType.Debug, "saveCityEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);
            oRetValue = getEntityGraph(oPreProcessedEntity.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "saveCityEntityGraphByOrm() 03", String.Format("Save Done"));

            return oRetValue;
        }
    }
}
