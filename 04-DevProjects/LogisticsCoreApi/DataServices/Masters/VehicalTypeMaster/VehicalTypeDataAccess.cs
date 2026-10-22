using Microsoft.Data.SqlClient;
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
using System.Reflection;
using Microsoft.AspNetCore.Http;
using Microsoft.SqlServer.Server;
using System.Globalization;
using Microsoft.AspNetCore.Components;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Lhs;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.VehicalType;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Lr;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.VehicalType;
namespace LogisticsCoreApi.DataServices.Masters.VehicalTypeMaster
{
    public class VehicalTypeDataAccess 
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            VehicalTypeEntity oEntity = new VehicalTypeEntity();
            oEntity = getEntityGraph(nEntityRowId);

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));

            return oRetValue;
        }
        private static VehicalTypeEntity getEntityGraph(int nEntityRowId)
        {
            VehicalTypeEntity oEntity = new VehicalTypeEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;

            try
            {
                if (nEntityRowId < 0)
                {
                    oEntity.VehicalType = (VehicalType)RafaiWFOrmImplementation.getNewDataObject(typeof(VehicalType));

                    oEntity.VehicalType.DataState.DBAction = DBActionState.Create;

                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getVehicalTypeEntityGraph", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();

                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(VehicalType), typeof(VehicalType).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                oEntity.VehicalType = (VehicalType)aDataObjects[0];
                                //oEntity.VehicalType.UpdateDate = DateTime.Now.ToString("yyyy/MM/dd");
                                oEntity.VehicalType.DataState.DBAction = DBActionState.Update;

                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();

                            }
                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getEntityGraph()", oException);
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

                VehicalTypeEntity oEntity = getEntityGraph(nEntityRowId);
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
                ApiLogService.writeExceptionApiLog("VEHICAL TYPE saveEntityGraphMain()", oException);
            }

            return oRetResponse;
        }


        public static ApiOutputWrap saveEntityGraphMain(string sUserEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();

            VehicalTypeEntity? oUserEntryEntity = null;
            VehicalTypeEntity? oSavedEntity = null;
            string sStatusMsg = "";
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<VehicalTypeEntity>(sUserEntryEntityGraph);
                lIsNewEntry = (oUserEntryEntity.VehicalType.DataState.DBAction == DBActionState.Create) ? true : false;

                ApiLogService.writeApiLog(LogType.Debug, "saveLhsEntityGraphMain() 01", JsonConvert.SerializeObject(oUserEntryEntity));

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains
                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (lIsNewEntry) ?
                        "New Vehical type  Entry created successfully with ID as '{0}'." : "Existing Part Entry with ID '{0}' saved successfully.";

                    oPreSaveData = managePreSaveData(oUserEntryEntity!, lIsNewEntry, oLogisticSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);

                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.VehicalType.RowId));
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.VehicalType.RowId!));
                    oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedEntity));
                    oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
                }
            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }

        private static ApiOutputWrap managePreSaveValidations(VehicalTypeEntity oUserEntryEntity, Boolean lIsNewEntity, LogisticSessionData oLogisticSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() };
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            try
            {
                string jsonString = JsonConvert.SerializeObject(oUserEntryEntity);

                using (SqlConnection con = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))

                using (SqlCommand cmd = new SqlCommand("lgt_sp_PreSave_Validation_Vehicle_Type", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.Add("@JsonData", SqlDbType.NVarChar).Value = jsonString;

                    con.Open();

                    using (SqlDataReader dr = cmd.ExecuteReader())
                    {
                        if (dr.Read())
                        {
                            int isValid = Convert.ToInt32(dr["IsValid"]);
                            string message = Convert.ToString(dr["Message"]);

                            if (isValid == 0)
                            {
                                // Validation failed
                                oRetResponse.Result = -1;
                                oRetResponse.ErrorMsg = message;
                            }
                        }
                    }
                }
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

        private static Dictionary<string, string> managePreSaveData(VehicalTypeEntity oUserEntryEntity, Boolean lIsNewEntry, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            string sAddedRowIds = ""; string sDeletedRowIds = "";
            List<string> aAddedRowIds = new List<string>(); List<string> aDeletedRowIds = new List<string>();



            sAddedRowIds = string.Join(",", aAddedRowIds.ToArray());
            sDeletedRowIds = string.Join(",", aDeletedRowIds.ToArray());

            oRetValues.Add("AddedRowIds", sAddedRowIds);
            oRetValues.Add("DeletedRowIds", sDeletedRowIds);

            return oRetValues;

        }

        private static VehicalTypeEntity saveEntityGraphByOrm(VehicalTypeEntity oPreProcessedEntity, Dictionary<string, string> oPreSaveData, LogisticSessionData oLogisticSessionData)
        {
            VehicalTypeEntity oSavedEntity = new VehicalTypeEntity();
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewEntry = (oPreProcessedEntity.VehicalType.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);

            Dictionary<string, string> oBigParmValues = new Dictionary<string, string>();
            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "part  Save Block");

            object[] aTableObjects = { };

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 01", String.Format("Saved Begin. part  Entry mode is '{0}'", oPreProcessedEntity.VehicalType.DataState.DBAction));

            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "part Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            aTableObjects = new List<VehicalType>() { oPreProcessedEntity.VehicalType }.ToArray();
            oSaveSqls.Add("VehicalType",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(VehicalType)),
                        aTableObjects,
                        typeof(VehicalType).GetProperties(), -1)
                    );

            //aTableObjects = oPreProcessedEntity.PartDetail.ToArray();
            //oSaveSqls.Add("PartDetail",
            //            RafaiWFOrmImplementation.getSaveSql(
            //            RafaiWFOrmImplementation.getObjectInfo(typeof(PartDetail)),
            //            aTableObjects,
            //            typeof(PartDetail).GetProperties(), oPreProcessedEntity.VehicalType.RowId)
            //        );

            sSaveSql = sSaveSql + oSaveSqls["VehicalType"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["VehicalType"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["VehicalType"].UpdateSql;

            //sSaveSql = sSaveSql + oSaveSqls["PartDetail"].DeleteSql;
            //sSaveSql = sSaveSql + oSaveSqls["PartDetail"].InsertSql;
            //sSaveSql = sSaveSql + oSaveSqls["PartDetail"].UpdateSql;

            sPostSaveSql = @"
                    exec lgt_sp_postSaveVehicalTypeEntity 
                        @RowId = {0},
                        @lIsNewEntry = {1},
                        @nLoginBranchRowId = {2},
	                    @sFinancialYear = '{3}',   
                        @sAddedRowIds = '{4}', 
                        @sDeletedRowIds = '{5}',
                        @sJsonEntity = '{6}' ";

            sPostSaveSql = String.Format(sPostSaveSql,
                    oPreProcessedEntity.VehicalType.RowId, (@lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    oPreSaveData["AddedRowIds"], oPreSaveData["DeletedRowIds"],
                    JsonConvert.SerializeObject(oPreProcessedEntity)
                );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            oBigParmValues.Add("@sJsonEntity", JsonConvert.SerializeObject(oPreProcessedEntity));
            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 02",
                String.Format("About to exec SQL generated block: \n{0}\n{1}", oBigParmValues["@sJsonEntity"].Length, sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock, oBigParmValues);
            oSavedEntity = getEntityGraph(oPreProcessedEntity.VehicalType.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 03",
                String.Format("Save Done. Row Id, city zone No are {0} ", oSavedEntity.VehicalType.RowId));

            return oSavedEntity;
        }
    }
}
