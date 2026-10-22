using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.TranshipmentRoute;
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

namespace LogisticsCoreApi.DataServices.Masters.TranshipmentRoute
{
    public class TranshipmentRouteDataAccess
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = int.Parse(oPageDataSpec["EntityRowId"]);
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            TranshipmentRouteEntity oEntity = new TranshipmentRouteEntity();
            oEntity = getEntityGraph(nEntityRowId);

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
            oRetValue.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDetailEmptyRecord()));
            return oRetValue;
        }

        private static TranshipmentRouteDetails getDetailEmptyRecord()
        {
            TranshipmentRouteDetails oRetValue = new TranshipmentRouteDetails();
            oRetValue = (TranshipmentRouteDetails)RafaiWFOrmImplementation.getNewDataObject(typeof(TranshipmentRouteDetails));
            ApiLogService.writeApiLog(LogType.Debug, "getDetailEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        private static TranshipmentRouteEntity getEntityGraph(int nEntityRowId)
        {
            TranshipmentRouteEntity oEntity = new TranshipmentRouteEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;

            try
            {
                if (nEntityRowId < 0)
                {
                    oEntity.head = (TranshipmentRouteHead)RafaiWFOrmImplementation.getNewDataObject(typeof(TranshipmentRouteHead));
                    oEntity.head.DataState.DBAction = DBActionState.Create;
               
                    oEntity.details = new List<TranshipmentRouteDetails>();

                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getEntityGraphTranshipment_Route", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();

                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(TranshipmentRouteHead), typeof(TranshipmentRouteHead).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                oEntity.head = (TranshipmentRouteHead)aDataObjects[0];
                                oEntity.head.DataState.DBAction = DBActionState.Update;

                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(TranshipmentRouteDetails), typeof(TranshipmentRouteDetails).GetProperties(), oSqlReader);
                                oEntity.details = aDataObjects.Cast<TranshipmentRouteDetails>().ToList();
                                oEntity.details.ForEach(detail => detail.DataState.DBAction = DBActionState.Update);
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

                TranshipmentRouteEntity oEntity = getEntityGraph(nEntityRowId);
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }

            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** Transhipment Route saveEntityGraphMain() Exception Info **", oException.Message);
                oRetData.Add("StatusMsg", string.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("Transhipment Route saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }


        public static ApiOutputWrap saveEntityGraphMain(string sUserEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();

            TranshipmentRouteEntity? oUserEntryEntity = null;
            TranshipmentRouteEntity? oSavedEntity = null;
            string sStatusMsg = "";
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            bool lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<TranshipmentRouteEntity>(sUserEntryEntityGraph);
                lIsNewEntry = oUserEntryEntity.head.DataState.DBAction == DBActionState.Create ? true : false;

                ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphMain() 01", JsonConvert.SerializeObject(oUserEntryEntity));

                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (oUserEntryEntity.head.DataState.DBAction == DBActionState.Create) ?

                   "New Main Transhipment Route Entry created successfully with ID. as '{0}'." : "Existing Transhipment Route with ID. '{0}' updated successfully.";

                    oPreSaveData = managePreSaveData(oUserEntryEntity!, lIsNewEntry, oLogisticSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);

                    oRetData.Add("DocRowId", string.Format("{0}", oSavedEntity.head.RowId));
                    oRetData.Add("StatusMsg", string.Format(sStatusMsg, oSavedEntity.head.RowId!));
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

        private static ApiOutputWrap managePreSaveValidations(TranshipmentRouteEntity oUserEntryEntity, bool lIsNewEntity, LogisticSessionData oLogisticSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() };
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            try
            {
                //string jsonString = JsonConvert.SerializeObject(oUserEntryEntity);

                //using (SqlConnection con = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))

                //using (SqlCommand cmd = new SqlCommand("lgt_sp_PreSave_Validation_Charge_Template", con))
                //{
                //    cmd.CommandType = CommandType.StoredProcedure;
                //    cmd.Parameters.Add("@JsonData", SqlDbType.NVarChar).Value = jsonString;

                //    con.Open();

                //    using (SqlDataReader dr = cmd.ExecuteReader())
                //    {
                //        if (dr.Read())
                //        {
                //            int isValid = Convert.ToInt32(dr["IsValid"]);
                //            string message = Convert.ToString(dr["Message"]);

                //            if (isValid == 0)
                //            {
                //                // Validation failed
                //                oRetResponse.Result = -1;
                //                oRetResponse.ErrorMsg = message;
                //            }
                //        }
                //    }
                //}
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

        private static Dictionary<string, string> managePreSaveData(TranshipmentRouteEntity oUserEntryEntity, bool lIsNewEntry, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            string sAddedRowIds = ""; string sDeletedRowIds = "";
            List<string> aAddedRowIds = new List<string>(); List<string> aDeletedRowIds = new List<string>();

            foreach (TranshipmentRouteDetails oDetail in oUserEntryEntity.details)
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

        private static TranshipmentRouteEntity saveEntityGraphByOrm(TranshipmentRouteEntity oPreProcessedEntity, Dictionary<string, string> oPreSaveData, LogisticSessionData oLogisticSessionData)
        {
            TranshipmentRouteEntity oSavedEntity = new TranshipmentRouteEntity();
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            bool lIsNewEntry = oPreProcessedEntity.head.DataState.DBAction == DBActionState.Create ? true : false;
            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);

            Dictionary<string, string> oBigParmValues = new Dictionary<string, string>();
            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "Transhipment Route Save Block");

            object[] aTableObjects = { };

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 01", string.Format("Saved Begin. Transhipment Route Entry mode is '{0}'", oPreProcessedEntity.head.DataState.DBAction));

            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "Transhipment Route Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            aTableObjects = new List<TranshipmentRouteHead>() { oPreProcessedEntity.head }.ToArray();
            oSaveSqls.Add("head",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(TranshipmentRouteHead)),
                        aTableObjects,
                        typeof(TranshipmentRouteHead).GetProperties(), -1)
                    );

            aTableObjects = oPreProcessedEntity.details.ToArray();
            oSaveSqls.Add("details",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(TranshipmentRouteDetails)),
                        aTableObjects,
                        typeof(TranshipmentRouteDetails).GetProperties(), oPreProcessedEntity.head.RowId)
                    );

            sSaveSql = sSaveSql + oSaveSqls["head"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["head"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["head"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["details"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["details"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["details"].UpdateSql;

            sPostSaveSql = @"
                    exec lgt_sp_postSaveTranshipment_Route 
                        @nRowId = {0},
                        @lIsNewEntry = {1},
                        @nLoginBranchRowId = {2},
	                    @sFinancialYear = '{3}',   
                        @sAddedRowIds = '{4}', 
                        @sDeletedRowIds = '{5}',
                        @sJsonEntity = '{6}' ";

            sPostSaveSql = string.Format(sPostSaveSql,
                    oPreProcessedEntity.head.RowId, @lIsNewEntry ? "1" : "0",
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
            oSavedEntity = getEntityGraph(oPreProcessedEntity.head.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 03",
                string.Format("Save Done. Row Id, Transhipment Route No are {0} ", oSavedEntity.head.RowId));
            return oSavedEntity;
        }
    }
}
