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
using LogisticsCoreApi.DataModel.RafaiWFOrm.Lr;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Gdm;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.CityZone;

namespace LogisticsCoreApi.DataServices.Masters.CityZone
{
    internal class CityZoneDataAccess
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = int.Parse(oPageDataSpec["EntityRowId"]);
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            CityZoneEntity oEntity = new CityZoneEntity();
            oEntity = getEntityGraph(nEntityRowId);

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
            oRetValue.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDetailEmptyRecord()));
            return oRetValue;
        }

        private static CityZoneDetail getDetailEmptyRecord()
        {
            CityZoneDetail oRetValue = new CityZoneDetail();
            oRetValue = (CityZoneDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(CityZoneDetail));
            ApiLogService.writeApiLog(LogType.Debug, "getDetailEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        private static CityZoneEntity getEntityGraph(int nEntityRowId)
        {
            CityZoneEntity oEntity = new CityZoneEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;

            try
            {
                if (nEntityRowId < 0)
                {
                    oEntity.CityZoneHead = (CityZoneHead)RafaiWFOrmImplementation.getNewDataObject(typeof(CityZoneHead));
                    //oEntity.CityZoneHead.CreateDate = DateTime.Now.ToString("yyyy/MM/dd");
                 
                    //{
                    //    Code = "268435497",
                    //    Text = "Initiated"
                    //};
                    oEntity.CityZoneHead.DataState.DBAction = DBActionState.Create;
                    oEntity.CityZoneHead.CreatedDate = DateTime.Now;
                    oEntity.CityZoneDetail = new List<CityZoneDetail>();
                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getEntityGraphCityZone", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();

                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(CityZoneHead), typeof(CityZoneHead).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                oEntity.CityZoneHead = (CityZoneHead)aDataObjects[0];
                                oEntity.CityZoneHead.UpdatedDate = DateTime.Now ;
                                oEntity.CityZoneHead.DataState.DBAction = DBActionState.Update;

                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(CityZoneDetail), typeof(CityZoneDetail).GetProperties(), oSqlReader);
                                oEntity.CityZoneDetail = aDataObjects.Cast<CityZoneDetail>().ToList();
                                oEntity.CityZoneDetail.ForEach(detail => detail.DataState.DBAction = DBActionState.Update);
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

                CityZoneEntity oEntity = getEntityGraph(nEntityRowId);
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));


                // oRetData.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDetailEmptyRecord()));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }

            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** POC saveEntityGraphMain() Exception Info **", oException.Message);
                oRetData.Add("StatusMsg", string.Format(sErrorMsg + " '{0}'", oException.Message));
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

            CityZoneEntity? oUserEntryEntity = null;
            CityZoneEntity? oSavedEntity = null;
            string sStatusMsg = "";
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            bool lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<CityZoneEntity>(sUserEntryEntityGraph);
                lIsNewEntry = oUserEntryEntity.CityZoneHead.DataState.DBAction == DBActionState.Create ? true : false;

                ApiLogService.writeApiLog(LogType.Debug, "saveLhsEntityGraphMain() 01", JsonConvert.SerializeObject(oUserEntryEntity));

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains
                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = lIsNewEntry ?
                        "New City Entry created successfully No as '{0}' " :
                        "saved successfully.";

                    oPreSaveData = managePreSaveData(oUserEntryEntity!, lIsNewEntry, oLogisticSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);

                    oRetData.Add("DocRowId", string.Format("{0}", oSavedEntity.CityZoneHead.RowId));
                    oRetData.Add("StatusMsg", string.Format(sStatusMsg, oSavedEntity.CityZoneHead.RowId!));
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

        private static ApiOutputWrap managePreSaveValidations(CityZoneEntity oUserEntryEntity, bool lIsNewEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oParms = new Dictionary<string, string>();
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };

            if (lIsNewEntity)
            {

            }
            else
            {
                ApiLogService.writeApiLog(LogType.Debug, "managePreSaveValidations() 01 Edit mode", "ROUTE managePreSaveValidations edit mode");
            }
            return oRetResponse;
        }

        private static Dictionary<string, string> managePreSaveData(CityZoneEntity oUserEntryEntity, bool lIsNewEntry, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            string sAddedRowIds = ""; string sDeletedRowIds = "";
            List<string> aAddedRowIds = new List<string>(); List<string> aDeletedRowIds = new List<string>();

            foreach (CityZoneDetail oDetail in oUserEntryEntity.CityZoneDetail)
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

        private static CityZoneEntity saveEntityGraphByOrm(CityZoneEntity oPreProcessedEntity, Dictionary<string, string> oPreSaveData, LogisticSessionData oLogisticSessionData)
        {
            CityZoneEntity oSavedEntity = new CityZoneEntity();
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            bool lIsNewEntry = oPreProcessedEntity.CityZoneHead.DataState.DBAction == DBActionState.Create ? true : false;
            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);

            Dictionary<string, string> oBigParmValues = new Dictionary<string, string>();
            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "city zone Save Block");

            object[] aTableObjects = { };

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 01", string.Format("Saved Begin. city zone Entry mode is '{0}'", oPreProcessedEntity.CityZoneHead.DataState.DBAction));

            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "ADDITIONALCHARGE Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            aTableObjects = new List<CityZoneHead>() { oPreProcessedEntity.CityZoneHead }.ToArray();
            oSaveSqls.Add("CityZoneHead",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(CityZoneHead)),
                        aTableObjects,
                        typeof(CityZoneHead).GetProperties(), -1)
                    );

            aTableObjects = oPreProcessedEntity.CityZoneDetail.ToArray();
            oSaveSqls.Add("CityZoneDetail",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(CityZoneDetail)),
                        aTableObjects,
                        typeof(CityZoneDetail).GetProperties(), oPreProcessedEntity.CityZoneHead.RowId)
                    );

            sSaveSql = sSaveSql + oSaveSqls["CityZoneHead"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["CityZoneHead"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["CityZoneHead"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["CityZoneDetail"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["CityZoneDetail"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["CityZoneDetail"].UpdateSql;

            sPostSaveSql = @"
                    exec lgt_sp_postSaveCityZoneEntity 
                        @RowId = {0},
                        @lIsNewEntry = {1},
                        @nLoginBranchRowId = {2},
	                    @sFinancialYear = '{3}',   
                        @sAddedRowIds = '{4}', 
                        @sDeletedRowIds = '{5}',
                        @sJsonEntity = '{6}' ";

            sPostSaveSql = string.Format(sPostSaveSql,
                    oPreProcessedEntity.CityZoneHead.RowId, @lIsNewEntry ? "1" : "0",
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
            oSavedEntity = getEntityGraph(oPreProcessedEntity.CityZoneHead.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 03",
                string.Format("Save Done. Row Id, city zone No are {0} ", oSavedEntity.CityZoneHead.RowId));

            return oSavedEntity;
        }
    }
}
