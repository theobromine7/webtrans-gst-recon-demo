using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.ContainerOffloading;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.SalesContract;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.ServiceEntry;
using LogisticsCoreApi.DataServices.Domain;
using LogisticsCoreApi.DomainDesign;
using Microsoft.AspNetCore.Mvc;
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

namespace LogisticsCoreApi.DataServices.Masters.ContainerOffloading
{
    public class ContainerOffloadingDataAccess
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            //LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            ContainerOffloadingModel oEntity = new ContainerOffloadingModel();
            oEntity = getEntityGraph(nEntityRowId);

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
            oRetValue.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDetailEmptyRecord()));

            return oRetValue;
        }

        private static ContainerDocument getDetailEmptyRecord()
        {
            ContainerDocument oRetValue = new ContainerDocument();
            oRetValue = (ContainerDocument)RafaiWFOrmImplementation.getNewDataObject(typeof(ContainerDocument));
            ApiLogService.writeApiLog(LogType.Debug, "getDetailEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        private static ContainerOffloadingModel getEntityGraph(int nEntityRowId)
        {
            ContainerOffloadingModel oEntity = new ContainerOffloadingModel();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;

            try
            {
                if (nEntityRowId < 0)
                {
                    oEntity.ContainerHead = (ContainerHead)RafaiWFOrmImplementation.getNewDataObject(typeof(ContainerHead));
                    oEntity.ContainerDocuments = new List<ContainerDocument>();


                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getEntityGraphContainerOffloading", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();

                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(ContainerHead), typeof(ContainerHead).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                oEntity.ContainerHead = (ContainerHead)aDataObjects[0];
                                oEntity.ContainerHead.DataState.DBAction = DBActionState.Update;

                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(ContainerDocument), typeof(ContainerDocument).GetProperties(), oSqlReader);
                                oEntity.ContainerDocuments = aDataObjects.Cast<ContainerDocument>().ToList();
                                oEntity.ContainerDocuments.ForEach(detail => detail.DataState.DBAction = DBActionState.Update);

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

                ContainerOffloadingModel oEntity = getEntityGraph(nEntityRowId);
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));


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

            ContainerOffloadingModel? oUserEntryEntity = null;
            ContainerOffloadingModel? oSavedEntity = null;
            string sStatusMsg = "";
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<ContainerOffloadingModel>(sUserEntryEntityGraph);
                lIsNewEntry = (oUserEntryEntity.ContainerHead.DataState.DBAction == DBActionState.Create) ? true : false;

                ApiLogService.writeApiLog(LogType.Debug, "saveLhsEntityGraphMain() 01", JsonConvert.SerializeObject(oUserEntryEntity));

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains
                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (lIsNewEntry) ?
                        "New Container Offloading Entry created successfully with SalesContract No as '{0}'." :
                        "Existing Container Offloading Entry with No '{0}' saved successfully.";

                    oPreSaveData = managePreSaveData(oUserEntryEntity!, lIsNewEntry, oLogisticSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);

                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.ContainerHead.RowId));
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.ContainerHead.FileName!));
                    oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedEntity));
                    oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
                }
            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** ServiceEntry SaveContainerOffloadingEntryEntityGraph() Exception **", sErrorMsg);

                oRetData.Add("StatusMsg", string.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("ContainerOffloadingEntry SaveContainerOffloadingEntryEntityGraph()", oException);
            }
            return oRetResponse;
        }

        private static ApiOutputWrap managePreSaveValidations(ContainerOffloadingModel oUserEntryEntity, Boolean lIsNewEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oParms = new Dictionary<string, string>();
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };            /* As of now Lhs no and TUR validation done before new Gdm save is proceeeded to CRUD save */
            DateTime CURRENTDATETIME = DateTime.Now;

            if ((lIsNewEntity))
            {

            }
            else if ((!lIsNewEntity))
            {


            }
            else
            {

                ApiLogService.writeApiLog(LogType.Debug, "managePreSaveValidations() 01 Edit mode", "Indent managePreSaveValidations edit mode");
            }
            /* Add more pre save validations as needed in future ... */

            return oRetResponse;
        }

        private static Dictionary<string, string> managePreSaveData(ContainerOffloadingModel oUserEntryEntity, Boolean lIsNewEntry, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            ContainerHead oHead = oUserEntryEntity.ContainerHead!;

            List<string> aAddedRowIds = new List<string>();
            List<string> aDeletedRowIds = new List<string>();

            // Track Head creation
            if (oHead.DataState.DBAction == DBActionState.Create)
            {

            }
            if (oUserEntryEntity.ContainerDocuments != null)
            {
                foreach (var detail in oUserEntryEntity.ContainerDocuments)
                {
                    if (detail.DataState.DBAction == DBActionState.Create)
                        aAddedRowIds.Add(detail.RowId.ToString());
                    else if (detail.DataState.DBAction == DBActionState.Delete)
                        aDeletedRowIds.Add(detail.RowId.ToString());
                }
            }

            if (oUserEntryEntity.ContainerDocuments != null)
            {

            }
            string sAddedRowIds = string.Join(",", aAddedRowIds);
            string sDeletedRowIds = string.Join(",", aDeletedRowIds);

            oRetValues.Add("AddedRowIds", sAddedRowIds);
            oRetValues.Add("DeletedRowIds", sDeletedRowIds);

            return oRetValues;
        }

        private static ContainerOffloadingModel saveEntityGraphByOrm(ContainerOffloadingModel oPreProcessedEntity, Dictionary<string, string> oPreSaveData, LogisticSessionData oLogisticSessionData)
        {
            ContainerOffloadingModel oSavedEntity = new ContainerOffloadingModel();
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewEntry = (oPreProcessedEntity.ContainerHead.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);

            if (!string.IsNullOrEmpty(oLogisticSessionData.FinancialYear)
                && oLogisticSessionData.FinancialYear.Length >= 2)
            {
                sFinancialYear = oLogisticSessionData.FinancialYear
                    .Substring(oLogisticSessionData.FinancialYear.Length - 2);
            }

            Dictionary<string, string> oBigParmValues = new Dictionary<string, string>();
            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "SALESCONTRACT Save Block");

            object[] aTableObjects = { };

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 01", String.Format("Saved Begin. SalesContract Entry mode is '{0}'", oPreProcessedEntity.ContainerHead.DataState.DBAction));

            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "SALESCONTRACT Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            aTableObjects = new List<ContainerHead>() { oPreProcessedEntity.ContainerHead }.ToArray();
            oSaveSqls.Add("ContainerHead",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(ContainerHead)),
                        aTableObjects,
                        typeof(ContainerHead).GetProperties(), -1)
                    );

            aTableObjects = oPreProcessedEntity.ContainerDocuments.ToArray();
            oSaveSqls.Add("ContainerDocumentsDetail",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(ContainerDocument)),
                        aTableObjects,
                        typeof(ContainerDocument).GetProperties(), oPreProcessedEntity.ContainerHead.RowId)
                    );

            sSaveSql = sSaveSql + oSaveSqls["ContainerHead"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["ContainerHead"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["ContainerHead"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["ContainerDocumentsDetail"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["ContainerDocumentsDetail"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["ContainerDocumentsDetail"].UpdateSql;



            sPostSaveSql = @" 
                        exec lgt_sp_postSaveContainerOffloadingEntity
                        @nContainerOffloadingHeadRowId = {0},
                        @lIsNewEntry = {1},
                        @nLoginBranchRowId = {2},
                        @sFinancialYear = '{3}',   
                        @sAddedRowIds = '{4}', 
                        @sDeletedRowIds = '{5}',
                        @sJsonEntity = '{6}' 
                         ";



            sPostSaveSql = String.Format(sPostSaveSql,
                    oPreProcessedEntity.ContainerHead.RowId, (@lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    oPreSaveData["AddedRowIds"], oPreSaveData["DeletedRowIds"],
                    JsonConvert.SerializeObject(oPreProcessedEntity)
                );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            oBigParmValues.Add("@sJsonEntity", JsonConvert.SerializeObject(oPreProcessedEntity));
            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 02",
                String.Format("About to exec SQL generated block: \n{0}\n{1}", oBigParmValues["@sJsonEntity"].Length, sSaveBlock));

            // RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock, oBigParmValues);
            //RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);

            //oSavedEntity = getEntityGraph(oPreProcessedEntity.salescontracthead.RowId, oLogisticSessionData);

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock, oBigParmValues);
            oSavedEntity = getEntityGraph(oPreProcessedEntity.ContainerHead.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 03",
                String.Format("Save Done. Row Id, SalesContract No are {0} ", oSavedEntity.ContainerHead.RowId));

            return oSavedEntity;
        }
    }
}
