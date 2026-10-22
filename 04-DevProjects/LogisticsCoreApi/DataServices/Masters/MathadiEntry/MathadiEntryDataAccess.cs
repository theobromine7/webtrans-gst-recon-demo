using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.MathadiEntry;
using LogisticsCoreApi.DataServices.Domain;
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

namespace LogisticsCoreApi.DataServices.Masters.MathadiEntry
{
    public class MathadiEntryDataAccess
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = int.Parse(oPageDataSpec["EntityRowId"]);
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            MathadiEntryEntity oEntity = new MathadiEntryEntity();
            oEntity = getEntityGraph(nEntityRowId);

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
            oRetValue.Add("MathadiEntryDetails", JsonConvert.SerializeObject(getDetailsRecord()));
            return oRetValue;
        }

        private static MathadiEntryDetails getDetailsRecord()
        {
            MathadiEntryDetails oRetValue = new MathadiEntryDetails();
            oRetValue = (MathadiEntryDetails)RafaiWFOrmImplementation.getNewDataObject(typeof(MathadiEntryDetails));
            ApiLogService.writeApiLog(LogType.Debug, "getDetailEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        private static MathadiEntryEntity getEntityGraph(int nEntityRowId)
        {
            MathadiEntryEntity oEntity = new MathadiEntryEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;

            try
            {
                if (nEntityRowId < 0)
                {
                    oEntity.mathadiEntryHead = (MathadiEntryHead)RafaiWFOrmImplementation.getNewDataObject(typeof(MathadiEntryHead));
                    oEntity.mathadiEntryHead.DataState.DBAction = DBActionState.Create;
                    oEntity.mathadiEntryDetails = new List<MathadiEntryDetails>();
                    oEntity.mathadiEntryHead.CreateDate = DateTime.Now;

                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getEntityGraphMathadi_Entry", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();

                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(MathadiEntryHead), typeof(MathadiEntryHead).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                oEntity.mathadiEntryHead = (MathadiEntryHead)aDataObjects[0];
                                oEntity.mathadiEntryHead.DataState.DBAction = DBActionState.Update;

                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(MathadiEntryDetails), typeof(MathadiEntryDetails).GetProperties(), oSqlReader);
                                oEntity.mathadiEntryDetails = aDataObjects.Cast<MathadiEntryDetails>().ToList();
                                oEntity.mathadiEntryDetails.ForEach(detail => detail.DataState.DBAction = DBActionState.Update);

                            }
                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getEntityGraph()", oException);
            }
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

                MathadiEntryEntity oEntity = getEntityGraph(nEntityRowId);
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }

            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** Mathadi Entry saveEntityGraphMain() Exception Info **", oException.Message);
                oRetData.Add("StatusMsg", string.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("Mathadi Entry saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }


        public static ApiOutputWrap saveEntityGraphMain(string sUserEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();

            MathadiEntryEntity? oUserEntryEntity = null;
            MathadiEntryEntity? oSavedEntity = null;
            string sStatusMsg = "";
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            bool lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<MathadiEntryEntity>(sUserEntryEntityGraph);
                lIsNewEntry = oUserEntryEntity.mathadiEntryHead.DataState.DBAction == DBActionState.Create ? true : false;

                ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphMain() 01", JsonConvert.SerializeObject(oUserEntryEntity));

                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (oUserEntryEntity.mathadiEntryHead.DataState.DBAction == DBActionState.Create) ?

                   "New Main Mathadi Entry created successfully with ID. as '{0}'." : "Existing Mathadi Entry with ID. '{0}' updated successfully.";

                    oPreSaveData = managePreSaveData(oUserEntryEntity!, lIsNewEntry, oLogisticSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);

                    oRetData.Add("DocRowId", string.Format("{0}", oSavedEntity.mathadiEntryHead.RowId));
                    oRetData.Add("StatusMsg", string.Format(sStatusMsg, oSavedEntity.mathadiEntryHead.MathadiId!));
                    oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedEntity));
                    oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
                }
            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", string.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }


        private static ApiOutputWrap managePreSaveValidations(MathadiEntryEntity oUserEntryEntity, bool lIsNewEntity, LogisticSessionData oLogisticSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() };
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            try
            {
              
            }
            catch (Exception ex)
            {
                string sErrorMsg = ex.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** managePreSaveValidations() Exception Info **", ex.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", ex.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("managePreSaveValidations()", ex);
            }

            return oRetResponse;
        }

        private static Dictionary<string, string> managePreSaveData(MathadiEntryEntity oUserEntryEntity, bool lIsNewEntry, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            string sAddedRowIds = ""; string sDeletedRowIds = "";
            List<string> aAddedRowIds = new List<string>(); List<string> aDeletedRowIds = new List<string>();

            foreach (MathadiEntryDetails oDetail in oUserEntryEntity.mathadiEntryDetails)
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

            sAddedRowIds = string.Join(",", aAddedRowIds.ToArray());
            sDeletedRowIds = string.Join(",", aDeletedRowIds.ToArray());

            oRetValues.Add("AddedRowIds", sAddedRowIds);
            oRetValues.Add("DeletedRowIds", sDeletedRowIds);

            return oRetValues;

        }

        private static MathadiEntryEntity saveEntityGraphByOrm(MathadiEntryEntity oPreProcessedEntity, Dictionary<string, string> oPreSaveData, LogisticSessionData oLogisticSessionData)
        {
            MathadiEntryEntity oSavedEntity = new MathadiEntryEntity();
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            bool lIsNewEntry = oPreProcessedEntity.mathadiEntryHead.DataState.DBAction == DBActionState.Create ? true : false;
            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);

            Dictionary<string, string> oBigParmValues = new Dictionary<string, string>();
            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "Mathadi Entry Save Block");

            object[] aTableObjects = { };
            
            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 01", string.Format("Saved Begin. Mathadi Entry Entry mode is '{0}'", oPreProcessedEntity.mathadiEntryHead.DataState.DBAction));

            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "Mathadi Entry Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");
            if (lIsNewEntry && string.IsNullOrWhiteSpace(oPreProcessedEntity.mathadiEntryHead.MathadiId))
            {
                oPreProcessedEntity.mathadiEntryHead.MathadiId = Path.GetRandomFileName().Replace(".", "");
            }
            aTableObjects = new List<MathadiEntryHead>() { oPreProcessedEntity.mathadiEntryHead }.ToArray();
            oSaveSqls.Add("mathadiEntryHead",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(MathadiEntryHead)),
                        aTableObjects,
                        typeof(MathadiEntryHead).GetProperties(), -1)
                    );

            aTableObjects = oPreProcessedEntity.mathadiEntryDetails.ToArray();
            oSaveSqls.Add("mathadiEntryDetails",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(MathadiEntryDetails)),
                        aTableObjects,
                        typeof(MathadiEntryDetails).GetProperties(), oPreProcessedEntity.mathadiEntryHead.RowId)
                    );


            sSaveSql = sSaveSql + oSaveSqls["mathadiEntryHead"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["mathadiEntryHead"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["mathadiEntryHead"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["mathadiEntryDetails"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["mathadiEntryDetails"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["mathadiEntryDetails"].UpdateSql;

            sPostSaveSql = @"
                    exec lgt_sp_postSaveMathadi_Entry
                        @nRowId = {0},
                        @lIsNewEntry = {1},
                        @nLoginBranchRowId = {2},
	                    @sFinancialYear = '{3}',   
                        @sAddedRowIds = '{4}', 
                        @sDeletedRowIds = '{5}',
                        @sJsonEntity = '{6}' ";


          

            sPostSaveSql = string.Format(sPostSaveSql,
                    oPreProcessedEntity.mathadiEntryHead.RowId, @lIsNewEntry ? "1" : "0",
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    oPreSaveData["AddedRowIds"], oPreSaveData["DeletedRowIds"],
                    JsonConvert.SerializeObject(oPreProcessedEntity)
                );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            oBigParmValues.Add("@sJsonEntity", JsonConvert.SerializeObject(oPreProcessedEntity));
            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 02",
                string.Format("About to exec SQL generated block: \n{0}\n{1}", oBigParmValues["@sJsonEntity"].Length, sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock, oBigParmValues);
            oSavedEntity = getEntityGraph(oPreProcessedEntity.mathadiEntryHead.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 03",
                string.Format("Save Done. Row Id, Mathadi Entry No are {0} ", oSavedEntity.mathadiEntryHead.RowId));
            return oSavedEntity;
        }
    }
}
