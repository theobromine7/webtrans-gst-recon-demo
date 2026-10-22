using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.LAR;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.PODEntry;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.PodFwd;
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

namespace LogisticsCoreApi.DataServices.Transactions.PODEntry
{
    public class PODEntryDataAccess

    {
        public static Dictionary<string, string> getPODEntryEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            PODEntryEntity oPODEntryEntity = new PODEntryEntity();

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oPODEntryEntity = getEntityGraph(nEntityRowId);

            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("PODEntryDataEntity", JsonConvert.SerializeObject(oPODEntryEntity));
            oRetValue.Add("PODEntryDetailEmptyRecord", JsonConvert.SerializeObject(getPODEntryDetailEmptyRecord()));
            oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));

            return oRetValue;
        }
        private static PODEntryDetail getPODEntryDetailEmptyRecord()
        {
            PODEntryDetail oRetValue = new PODEntryDetail();
            oRetValue = (PODEntryDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(PODEntryDetail));
            oRetValue.DataState.DBAction = DBActionState.Create;
            ApiLogService.writeApiLog(LogType.Debug, "getPODEntryDetailEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }
        public static ApiOutputWrap getPODEntryEntityGraph(string sEntityRowId, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            int nEntityRowId;
            try
            {
                int.TryParse(sEntityRowId, out nEntityRowId);

                PODEntryEntity oEntity = getEntityGraph(nEntityRowId);
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }

            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** PODEntryInventory saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("PODEntryInventory saveEntityGraphMain()", oException);
            }

            return oRetResponse;
        }
        private static PODEntryEntity getEntityGraph(int nEntityRowId)
        {
            PODEntryEntity oPODEntryEntity = new PODEntryEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            AppDropdownListElement oAppDropdownListElement = new AppDropdownListElement();
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = new Dictionary<string, List<AppDropdownListElement>>();

            try
            {
                if (nEntityRowId < 0)
                {

                    oPODEntryEntity.PodEntryHead = (PODEntryHead)RafaiWFOrmImplementation.getNewDataObject(typeof(PODEntryHead));
                  //  oPODEntryEntity.PodEntryHead.CreateDate = DateTime.UtcNow;

                    oPODEntryEntity.PodEntryHead.DataState.DBAction = DBActionState.Create;

                    oPODEntryEntity.PodEntryDetail = new List<PODEntryDetail>();
                    // oPODEntryEntity.PODEntryDetail.Add((PODEntryDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(PODEntryDetail)));

                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getEntityGraphForPODEntry", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);
                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(PODEntryHead), typeof(PODEntryHead).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {

                                oPODEntryEntity.PodEntryHead = (PODEntryHead)aDataObjects[0];
                                oPODEntryEntity.PodEntryHead.DataState.DBAction = DBActionState.Update;
                               // oPODEntryEntity.PodEntryHead.ModifyDate = DateTime.UtcNow;
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(PODEntryDetail), typeof(PODEntryDetail).GetProperties(), oSqlReader);
                                oPODEntryEntity.PodEntryDetail = aDataObjects.Cast<PODEntryDetail>().ToList();
                                // Set DBAction for each BusCustDept
                                oPODEntryEntity.PodEntryDetail.ForEach(ad => ad.DataState.DBAction = DBActionState.Update);

                            }
                        }
                    }
                }
            }
            catch (Exception pException)
            {
                ApiLogService.writeExceptionApiLog("Exception in PODEntry getEntityGraph()", pException);
            }
            return oPODEntryEntity;
        }
        public static ApiOutputWrap savePODEntryEntityGraphMain(string sUserEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();

            PODEntryEntity? oUserEntryEntity = null;
            PODEntryEntity? oSavedEntity = null;
            string sStatusMsg = "";

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<PODEntryEntity>(sUserEntryEntityGraph);

                lIsNewEntry = (oUserEntryEntity.PodEntryHead.DataState.DBAction == DBActionState.Create) ? true : false;

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  
                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (oUserEntryEntity.PodEntryHead.DataState.DBAction == DBActionState.Create) ?
                    "New  Entry created successfully with ID  as '{0}'." : "Existing Entity  updated successfully.";

                    oPreSaveData = managePreSaveData(oUserEntryEntity!, oLogisticSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);

                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.PodEntryHead.RowId));
                    oRetData.Add("DocEntityId", oSavedEntity.PodEntryHead.DsId!);
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.PodEntryHead.DsId));

                    //oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.grnHead.RowId));
                    //oRetData.Add("DocEntityId", oSavedEntity.grnHead.GRNNumber!);
                    //oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.grnHead.GRNNumber!));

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
                ApiLogService.writeApiLog(LogType.Debug, "** PODEntry Inventory saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog(" PODEntry saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }

        //   new code added for pod auto entry from the pod upload page

        public static void AutoCreatePodEntryForLr(string sLrCode, int nLrRowId, LogisticSessionData oLogisticSessionData)
        {
            PODEntryEntity oEntity = new PODEntryEntity();

            oEntity.PodEntryHead = (PODEntryHead)RafaiWFOrmImplementation.getNewDataObject(typeof(PODEntryHead));
            oEntity.PodEntryHead.DataState.DBAction = DBActionState.Create;

            PODEntryDetail oDetail = (PODEntryDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(PODEntryDetail));
            oDetail.DataState.DBAction = DBActionState.Create;

            // Use nLrRowId if available; fall back to sLrCode
            oDetail.PODlrTolrHead = new ObjectReference
            {
                Code = nLrRowId > 0 ? nLrRowId.ToString() : sLrCode,
                Text = sLrCode
            };
            oDetail.IsPODUpload = true;

            oEntity.PodEntryDetail = new List<PODEntryDetail> { oDetail };

            Dictionary<string, string> oPreSaveData = managePreSaveData(oEntity, oLogisticSessionData);
            saveEntityGraphByOrm(oEntity, oPreSaveData, oLogisticSessionData);
        }

        private static ApiOutputWrap managePreSaveValidations(PODEntryEntity PODEntryEntryEntity, Boolean lIsNewEntity, LogisticSessionData PODEntryLogisticSessionData)
        {
            Dictionary<string, string> pParms = new Dictionary<string, string>();
            ApiOutputWrap oRetData = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };

            if ((lIsNewEntity))
            {

            }
            else
            {
                ApiLogService.writeApiLog(LogType.Debug, "managePreSaveValidations() 01 Edit mode", "PODEntry managePreSaveValidations edit mode");
            }
            return oRetData;
        }
        private static Dictionary<string, string> managePreSaveData1(PODEntryEntity PODEntryEntryEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> PODEntryRetValues = new Dictionary<string, string>();
            PODEntryEntity oPODEntryEntity = PODEntryEntryEntity!;

            List<string> PODEntryAddedRowIds = new List<string>(); List<string> PODEntryDeletedRowIds = new List<string>();

            if (oPODEntryEntity.PodEntryHead.DataState.DBAction == DBActionState.Create)
            {
            }
            string pAddedRowIds = string.Join(",", PODEntryAddedRowIds.ToArray());
            string pDeletedRowIds = string.Join(",", PODEntryDeletedRowIds.ToArray());
            PODEntryRetValues.Add("AddedRowIds", pAddedRowIds);
            PODEntryRetValues.Add("DeletedRowIds", pDeletedRowIds);
            return PODEntryRetValues;
        }

        private static Dictionary<string, string> managePreSaveData(PODEntryEntity oUserPODEntryEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            ////   LarHead oLARHead = oUserPODEntryEntity.PodEntryHead!;
             PODEntryHead oPODHead = oUserPODEntryEntity.PodEntryHead!;
            //ApiLogService.writeApiLog(LogType.Debug, "managePreSaveLARData() 01",        

            ////   oLARHead.DataState.DBAction = (oLARHead.DataState.DBAction == DBActionState.Create) ? oLARHead.DataState.DBAction : DBActionState.Update;

            string sDeletedRowIds = "", sAddedRowIds = "";
            // get added and deleted GC nos as comma seprated list
            List<string> aDeletedRowIds = new List<string>();
            List<string> aAddedRowIds = new List<string>();
       


            foreach (PODEntryDetail oPodEntryDetails in oUserPODEntryEntity.PodEntryDetail)
            {
                if (oPodEntryDetails.DataState.DBAction == DBActionState.Delete)
                {

                    aDeletedRowIds.Add(oPodEntryDetails.PODlrTolrHead.Code!);

                }
                if (oPodEntryDetails.DataState.DBAction == DBActionState.Create)
                {

                    aAddedRowIds.Add(oPodEntryDetails.PODlrTolrHead.Code!);

                }
                if (oPodEntryDetails.DataState.DBAction == DBActionState.Read)
                {

                    oPodEntryDetails.DataState.DBAction = DBActionState.Update;

                }
            }

            sDeletedRowIds = string.Join(",", aDeletedRowIds.ToArray());

            sAddedRowIds = string.Join(",", aAddedRowIds.ToArray());
            oRetValues.Add("DeletedRowIds", sDeletedRowIds);
            oRetValues.Add("AddedRowIds", sAddedRowIds);

            //oRetValues.Add("DeletedChargesRowIds", sDeletedChargesRowIds);

            return oRetValues;

        }

        private static PODEntryEntity saveEntityGraphByOrm(PODEntryEntity oPreProcessedPODEntryEntity, Dictionary<string, string> oPreSavePODEntryOrderData, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewEntry = (oPreProcessedPODEntryEntity.PodEntryHead.DataState.DBAction == DBActionState.Create) ? true : false;
             string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);
           // string sFinancialYear = "2025-2026";
            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "PODEntryOrder Save Block");

            object[] aTableObjects = { };
            PODEntryEntity oRetValue = new PODEntryEntity();

            //  oPreProcessedPODEntryEntity.partyMaster.CustBusAcc =  ;

            ApiLogService.writeApiLog(LogType.Debug, "savePODEntryEntityGraphByOrm() 01", String.Format("Saved Begin. PODEntry Entry mode is '{0}'", oPreProcessedPODEntryEntity.PodEntryHead.DataState.DBAction));

            /* Name the save block for expection error handling, declare and pre not needed in PODEntryOrder */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "PODEntryOrder Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            sPostSaveSql = @"
                    exec lgt_sp_postSavePODEntryEntity 
                        @nRowId = {0},
                        @lIsNewEntry = {1},
                        @nLoginBranchRowId = {2},
                        @sFinancialYear = '{3}',
                        @sAddedRowIds = '{4}',
                        @sDeletedRowIds = '{5}',
                        @sJsonEntity = '{6}'";

            if (lIsNewEntry)
            {
                // oPreProcessedPODEntryEntity.PodEntryHead.PODEntryId = Path.GetRandomFileName().Replace(".", "");
                //oPreProcessedPODEntryEntity.PodEntryHead.CreateDate = DateTime.UtcNow;
            }
            else
            {
               // oPreProcessedPODEntryEntity.PodEntryHead.ModifyDate = DateTime.UtcNow;

            }
            aTableObjects = new List<PODEntryHead>() { oPreProcessedPODEntryEntity.PodEntryHead! }.ToArray();
            oSaveSqls.Add("PODEntryHead",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(PODEntryHead)),
                        aTableObjects,
                        typeof(PODEntryHead).GetProperties(), -1)
                    );

            aTableObjects = oPreProcessedPODEntryEntity.PodEntryDetail.ToArray();
            oSaveSqls.Add("PODEntryDetail",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(PODEntryDetail)),
                        aTableObjects,
                        typeof(PODEntryDetail).GetProperties(), oPreProcessedPODEntryEntity.PodEntryHead.RowId)
                    );


            sSaveSql = sSaveSql + oSaveSqls["PODEntryHead"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["PODEntryHead"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["PODEntryHead"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["PODEntryDetail"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["PODEntryDetail"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["PODEntryDetail"].UpdateSql;

            sPostSaveSql = String.Format(sPostSaveSql,
                    oPreProcessedPODEntryEntity.PodEntryHead.RowId, (@lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    oPreSavePODEntryOrderData["AddedRowIds"], oPreSavePODEntryOrderData["DeletedRowIds"],
                    JsonConvert.SerializeObject(oPreProcessedPODEntryEntity)
                // oPreSavePartyData["HeadRowId"]
                );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "savePODEntryEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: {0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);
            oRetValue = getEntityGraph(oPreProcessedPODEntryEntity.PodEntryHead.RowId);

            //ApiLogService.writeApiLog(LogType.Debug, "savePODEntryEntityGraphByOrm() 03", String.Format("Save Done"));
            ApiLogService.writeApiLog(LogType.Debug, "save EntityGraphByOrm() 03", String.Format("Save Done. Row Id, BillReceipt Id are {0} {1}", oRetValue.PodEntryHead.RowId, oRetValue.PodEntryHead));

            return oRetValue;
        }

               
    }
}
