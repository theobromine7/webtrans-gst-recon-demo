using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.AdditionalCharges;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.PurchaseContract;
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
using Microsoft.Data.SqlClient;
using Microsoft.AspNetCore.Mvc;

namespace LogisticsCoreApi.DataServices.Transactions.PurchaseContract
{
    public class PurchaseContractDataAccess
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            PurchasecontractEntity oEntity = new PurchasecontractEntity();
            oEntity = getEntityGraph(nEntityRowId);

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
            oRetValue.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDetailEmptyRecord()));
            return oRetValue;
        }

        private static PurchaseContractDetail getDetailEmptyRecord()
        {
            PurchaseContractDetail oRetValue = new PurchaseContractDetail();
            oRetValue = (PurchaseContractDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(PurchaseContractDetail));
            ApiLogService.writeApiLog(LogType.Debug, "getDetailEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        private static PurchasecontractEntity getEntityGraph(int nEntityRowId)
        {
            PurchasecontractEntity oEntity = new PurchasecontractEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;

            try
            {
                if (nEntityRowId < 0)
                {
                    oEntity.purchasecontracthead = (PurchaseContractHead)RafaiWFOrmImplementation.getNewDataObject(typeof(PurchaseContractHead));
                    oEntity.purchasecontracthead.CreateDate = DateTime.Now;
                    oEntity.purchasecontracthead.DataState.DBAction = DBActionState.Create;
                    oEntity.purchasecontractDetail = new List<PurchaseContractDetail>();
                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getEntityGraphPurchaseContract", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();

                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(PurchaseContractHead), typeof(PurchaseContractHead).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                oEntity.purchasecontracthead = (PurchaseContractHead)aDataObjects[0];
                                oEntity.purchasecontracthead.UpdateDate = DateTime.Now;
                                oEntity.purchasecontracthead.DataState.DBAction = DBActionState.Update;

                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(PurchaseContractDetail), typeof(PurchaseContractDetail).GetProperties(), oSqlReader);
                                oEntity.purchasecontractDetail = aDataObjects.Cast<PurchaseContractDetail>().ToList();
                                oEntity.purchasecontractDetail.ForEach(detail => detail.DataState.DBAction = DBActionState.Update);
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

                PurchasecontractEntity oEntity = getEntityGraph(nEntityRowId);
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

            PurchasecontractEntity? oUserEntryEntity = null;
            PurchasecontractEntity? oSavedEntity = null;
            string sStatusMsg = "";
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<PurchasecontractEntity>(sUserEntryEntityGraph);
                lIsNewEntry = (oUserEntryEntity.purchasecontracthead.DataState.DBAction == DBActionState.Create) ? true : false;

                ApiLogService.writeApiLog(LogType.Debug, "saveLhsEntityGraphMain() 01", JsonConvert.SerializeObject(oUserEntryEntity));

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains
                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (lIsNewEntry) ?
                        "New Purchase Contract Entry created successfully with Purchase Contract No as '{0}'." :
                        "Existing Purchase Contract Entry with No '{0}' saved successfully.";

                    oPreSaveData = managePreSaveData(oUserEntryEntity!, lIsNewEntry, oLogisticSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);

                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.purchasecontracthead.RowId));
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.purchasecontracthead.ContractId!));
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

        private static ApiOutputWrap managePreSaveValidations(PurchasecontractEntity oUserEntryEntity, Boolean lIsNewEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oParms = new Dictionary<string, string>();
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };

            if ((lIsNewEntity))
            {

            }
            else
            {
                ApiLogService.writeApiLog(LogType.Debug, "managePreSaveValidations() 01 Edit mode", "ROUTE managePreSaveValidations edit mode");
            }
            return oRetResponse;
        }

        private static Dictionary<string, string> managePreSaveData(PurchasecontractEntity oUserEntryEntity, Boolean lIsNewEntry, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            string sAddedRowIds = ""; string sDeletedRowIds = "";
            List<string> aAddedRowIds = new List<string>(); List<string> aDeletedRowIds = new List<string>();

            foreach (PurchaseContractDetail oDetail in oUserEntryEntity.purchasecontractDetail)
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

        private static PurchasecontractEntity saveEntityGraphByOrm(PurchasecontractEntity oPreProcessedEntity, Dictionary<string, string> oPreSaveData, LogisticSessionData oLogisticSessionData)
        {
            PurchasecontractEntity oSavedEntity = new PurchasecontractEntity();
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewEntry = (oPreProcessedEntity.purchasecontracthead.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);

            Dictionary<string, string> oBigParmValues = new Dictionary<string, string>();
            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "PURCHASECONTRACT Save Block");

            object[] aTableObjects = { };

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 01", String.Format("Saved Begin. PurchaseContract Entry mode is '{0}'", oPreProcessedEntity.purchasecontracthead.DataState.DBAction));

            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "PURCHASECONTRACT Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            aTableObjects = new List<PurchaseContractHead>() { oPreProcessedEntity.purchasecontracthead }.ToArray();
            oSaveSqls.Add("PurchaseContractHead",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(PurchaseContractHead)),
                        aTableObjects,
                        typeof(PurchaseContractHead).GetProperties(), -1)
                    );

            aTableObjects = oPreProcessedEntity.purchasecontractDetail.ToArray();
            oSaveSqls.Add("PurchaseContractDetail",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(PurchaseContractDetail)),
                        aTableObjects,
                        typeof(PurchaseContractDetail).GetProperties(), oPreProcessedEntity.purchasecontracthead.RowId)
                    );

            sSaveSql = sSaveSql + oSaveSqls["PurchaseContractHead"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["PurchaseContractHead"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["PurchaseContractHead"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["PurchaseContractDetail"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["PurchaseContractDetail"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["PurchaseContractDetail"].UpdateSql;

            sPostSaveSql = @" 
                        exec lgt_sp_postSavePurchaseContractEntity
                        @nPurchaseContractHeadRowId = {0},
                        @lIsNewEntry = {1},
                        @nLoginBranchRowId = {2},
	                    @sFinancialYear = '{3}',   
                        @sAddedRowIds = '{4}', 
                        @sDeletedRowIds = '{5}',
                        @sJsonEntity = '{6}' 
                         ";

            sPostSaveSql = String.Format(sPostSaveSql,
                    oPreProcessedEntity.purchasecontracthead.RowId, (@lIsNewEntry ? "1" : "0"),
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
            oSavedEntity = getEntityGraph(oPreProcessedEntity.purchasecontracthead.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 03",
                String.Format("Save Done. Row Id, SalesContract No are {0} ", oSavedEntity.purchasecontracthead.RowId));

            return oSavedEntity;
        }

        public static ApiOutputWrap ExcelImport(Dictionary<string, string> DataInPackets, CoreSessionData oLogisticSessionData)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            SqlConnection oSqlConn = null;
            SqlCommand oSqlCmd = null;
            SqlDataReader oSqlReader = null;

            try
            {

                // The JSON data (Excel data) received from frontend
                string jsonData = DataInPackets.ContainsKey("JsonData") ? DataInPackets["JsonData"] : string.Empty;

                if (string.IsNullOrWhiteSpace(jsonData))
                {
                    oApiOutputWrap.Result = -1;
                    oApiOutputWrap.ErrorMsg = "No Excel data received.";
                    return oApiOutputWrap;
                }

                using (oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (oSqlCmd = new SqlCommand("lgt_sp_getExcelPurchaseContractData", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@JsonData", jsonData);

                        oSqlConn.Open();
                        using (SqlDataAdapter da = new SqlDataAdapter(oSqlCmd))
                        {

                            DataTable dtResult = new DataTable();
                            da.Fill(dtResult);

                            // ✅ Convert DataTable → JSON string
                            string jsonResult = JsonConvert.SerializeObject(dtResult);

                            oApiOutputWrap.Result = 1;
                            oApiOutputWrap.ErrorMsg = string.Empty;

                            oApiOutputWrap.DataOutPackets = new Dictionary<string, string>
                            {
                                {
                                    "ResultData", jsonResult
                                }
                            };


                        }
                    }
                }
            }
            catch (Exception ex)
            {
                oApiOutputWrap.Result = -1;
                oApiOutputWrap.ErrorMsg = "Error while processing Excel import: " + ex.Message;
            }

            return oApiOutputWrap;
        }
    }
}
