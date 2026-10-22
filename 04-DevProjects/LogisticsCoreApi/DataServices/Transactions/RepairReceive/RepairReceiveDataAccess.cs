using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.GRN;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.PurchaseOrder;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.RepairReceive;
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



namespace LogisticsCoreApi.DataServices.Transactions.RepairReceive
{
    internal class RepairReceiveDataAccess
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            RepairReceiveEntity oRepairReceiveEntity = new RepairReceiveEntity();

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oRepairReceiveEntity = getEntityGraph(nEntityRowId);

            // oRepairReceiveEntity.repairReceiveDetail.Add(getRepairReceiveDetailEmptyRecord());
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oRepairReceiveEntity));
            oRetValue.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getRepairReceiveDetailEmptyRecord()));
            oRetValue.Add("AttachmentDetailEmptyRecord", JsonConvert.SerializeObject(getRepairReceiveAttachmentEmptyRecord()));

            oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));

            return oRetValue;
        }

        private static RepairReceiveDetail getRepairReceiveDetailEmptyRecord()
        {
            RepairReceiveDetail oRetValue = new RepairReceiveDetail();
            oRetValue = (RepairReceiveDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(RepairReceiveDetail));
            oRetValue.DataState.DBAction = DBActionState.Create;
            ApiLogService.writeApiLog(LogType.Debug, "getRepairReceiveDetailEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        private static RepairReceiveAttachment getRepairReceiveAttachmentEmptyRecord()
        {
            RepairReceiveAttachment oRetValue = new RepairReceiveAttachment();
            oRetValue.LinkedDate = DateTime.Now;
            ApiLogService.writeApiLog(LogType.Debug, "getRepairReceiveAttachmentEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }
        public static ApiOutputWrap getEntityGraph(string sEntityRowId, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            int nEntityRowId;
            try
            {
                int.TryParse(sEntityRowId, out nEntityRowId);

                RepairReceiveEntity oEntity = getEntityGraph(nEntityRowId);
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }

            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** RepairReceive saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("RepairReceive saveEntityGraphMain()", oException);
            }

            return oRetResponse;
        }
        private static RepairReceiveEntity getEntityGraph(int nEntityRowId)
        {
            RepairReceiveEntity oRepairReceiveEntity = new RepairReceiveEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            AppDropdownListElement oAppDropdownListElement = new AppDropdownListElement();
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = new Dictionary<string, List<AppDropdownListElement>>();

            try
            {
                if (nEntityRowId < 0)
                {

                    oRepairReceiveEntity.repairReceiveHead = (RepairReceiveHead)RafaiWFOrmImplementation.getNewDataObject(typeof(RepairReceiveHead));
                    oRepairReceiveEntity.repairReceiveHead.CreatedDate = DateTime.UtcNow;

                    oRepairReceiveEntity.repairReceiveHead.DataState.DBAction = DBActionState.Create;

                    oRepairReceiveEntity.repairReceiveDetail = new List<RepairReceiveDetail>();
                    // oRepairReceiveEntity.repairReceiveDetail.Add((RepairReceiveDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(PurchaseOrderDetail)));
                    oRepairReceiveEntity.repairReceiveAttachment = new List<RepairReceiveAttachment>();

                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getEntityGraphForRepairReceive", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);
                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(RepairReceiveHead), typeof(RepairReceiveHead).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {

                                oRepairReceiveEntity.repairReceiveHead = (RepairReceiveHead)aDataObjects[0];
                                oRepairReceiveEntity.repairReceiveHead.DataState.DBAction = DBActionState.Update;
                                oRepairReceiveEntity.repairReceiveHead.UpdatedDate = DateTime.UtcNow;


                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(RepairReceiveDetail), typeof(RepairReceiveDetail).GetProperties(), oSqlReader);
                                oRepairReceiveEntity.repairReceiveDetail = aDataObjects.Cast<RepairReceiveDetail>().ToList();
                                // Set DBAction for each BusCustDept
                                oRepairReceiveEntity.repairReceiveDetail.ForEach(ad => ad.DataState.DBAction = DBActionState.Update);


                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(RepairReceiveAttachment), typeof(RepairReceiveAttachment).GetProperties(), oSqlReader);
                                oRepairReceiveEntity.repairReceiveAttachment = aDataObjects.Cast<RepairReceiveAttachment>().ToList();
                                // Set DBAction for each BusCustDept
                                oRepairReceiveEntity.repairReceiveAttachment.ForEach(ad => ad.DataState.DBAction = DBActionState.Update);

                            }
                        }
                    }
                }
            }
            catch (Exception pException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getEntityGraph()", pException);
            }
            return oRepairReceiveEntity;
        }


        public static ApiOutputWrap saveEntityGraphMain(string sUserEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();

            RepairReceiveEntity? oUserEntryEntity = null;
            RepairReceiveEntity? oSavedEntity = null;
            string sStatusMsg = "";

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<RepairReceiveEntity>(sUserEntryEntityGraph);

                lIsNewEntry = (oUserEntryEntity.repairReceiveHead.DataState.DBAction == DBActionState.Create) ? true : false;

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  
                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (oUserEntryEntity.repairReceiveHead.DataState.DBAction == DBActionState.Create) ?
                    // "New  Entry created successfully." : "Existing  Entry updated successfully.";
                    "New Repair Receive Entry created successfully with  No. as '{0}'." : "Existing Entity with Name '{0}' updated successfully.";

                    oPreSaveData = managePreSaveData(oUserEntryEntity!, oLogisticSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);

                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.repairReceiveHead.RowId));
                    //oRetData.Add("DocEntityId", oSavedEntity.DocId!);
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.repairReceiveHead.RepairReceiveId));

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
                ApiLogService.writeApiLog(LogType.Debug, "** Repair Receive saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("Repair Receive saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }
        private static ApiOutputWrap managePreSaveValidations(RepairReceiveEntity repairReceiveEntryEntity, Boolean lIsNewEntity, LogisticSessionData repairRCVLogisticSessionData)
        {
            Dictionary<string, string> pParms = new Dictionary<string, string>();
            ApiOutputWrap oRetData = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };

            if ((lIsNewEntity))
            {

            }
            else
            {
                ApiLogService.writeApiLog(LogType.Debug, "managePreSaveValidations() 01 Edit mode", "Repai Receive managePreSaveValidations edit mode");
            }
            return oRetData;
        }


        private static Dictionary<string, string> managePreSaveData(RepairReceiveEntity repairRCVEntryEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> repairRetValues = new Dictionary<string, string>();
            RepairReceiveEntity oRepairReceiveEntity = repairRCVEntryEntity!;

            List<string> repairRCVAddedRowIds = new List<string>(); List<string> repairRCDeletedRowIds = new List<string>();

            if (oRepairReceiveEntity.repairReceiveHead.DataState.DBAction == DBActionState.Create)
            {

            }
            string pAddedRowIds = string.Join(",", repairRCVAddedRowIds.ToArray());
            string pDeletedRowIds = string.Join(",", repairRCDeletedRowIds.ToArray());
            repairRetValues.Add("AddedRowIds", pAddedRowIds);
            repairRetValues.Add("DeletedRowIds", pDeletedRowIds);
            return repairRetValues;
        }

        private static RepairReceiveEntity saveEntityGraphByOrm(RepairReceiveEntity oPreProcessedRepairReceiveEntity, Dictionary<string, string> oPreSaveRepairReceiveData, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewEntry = (oPreProcessedRepairReceiveEntity.repairReceiveHead.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);

            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "RepairReceive Save Block");

            object[] aTableObjects = { };
            RepairReceiveEntity oRetValue = new RepairReceiveEntity();

            //  oPreProcessedRepairReceiveEntity.partyMaster.CustBusAcc =  ;

            ApiLogService.writeApiLog(LogType.Debug, "saveRepairReceiveEntityGraphByOrm() 01", String.Format("Saved Begin. Repair Receive Entry mode is '{0}'", oPreProcessedRepairReceiveEntity.repairReceiveHead.DataState.DBAction));

            /* Name the save block for expection error handling, declare and pre not needed in RepairReceive */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "RepairReceive Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            sPostSaveSql = @"
                    exec lgt_sp_postSaveForRepairReceive 
                        @nRowId = {0},
                        @lIsNewEntry = {1},
                        @nLoginBranchRowId = {2},
                        @sFinancialYear = '{3}',
                        @sAddedRowIds = '{4}',
                        @sDeletedRowIds = '{5}',
                        @sJsonEntity = '{6}'";

            if (lIsNewEntry)
            {
                oPreProcessedRepairReceiveEntity.repairReceiveHead.RepairReceiveId = Path.GetRandomFileName().Replace(".", "");
                oPreProcessedRepairReceiveEntity.repairReceiveHead.CreatedDate = DateTime.UtcNow;
            }
            else
            {
                oPreProcessedRepairReceiveEntity.repairReceiveHead.UpdatedDate = DateTime.UtcNow;

            }
            aTableObjects = new List<RepairReceiveHead>() { oPreProcessedRepairReceiveEntity.repairReceiveHead! }.ToArray();
            oSaveSqls.Add("RepairReceiveHead",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(RepairReceiveHead)),
                        aTableObjects,
                        typeof(RepairReceiveHead).GetProperties(), -1)
                    );

            aTableObjects = oPreProcessedRepairReceiveEntity.repairReceiveDetail.ToArray();
            oSaveSqls.Add("RepairReceiveDetail",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(RepairReceiveDetail)),
                        aTableObjects,
                        typeof(RepairReceiveDetail).GetProperties(), oPreProcessedRepairReceiveEntity.repairReceiveHead.RowId)
                    );


            aTableObjects = oPreProcessedRepairReceiveEntity.repairReceiveAttachment.ToArray();
            oSaveSqls.Add("RepairReceiveAttachment",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(RepairReceiveAttachment)),
                        aTableObjects,
                        typeof(RepairReceiveAttachment).GetProperties(), oPreProcessedRepairReceiveEntity.repairReceiveHead.RowId)
                    );

            sSaveSql = sSaveSql + oSaveSqls["RepairReceiveHead"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["RepairReceiveHead"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["RepairReceiveHead"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["RepairReceiveDetail"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["RepairReceiveDetail"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["RepairReceiveDetail"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["RepairReceiveAttachment"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["RepairReceiveAttachment"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["RepairReceiveAttachment"].UpdateSql;


            sPostSaveSql = String.Format(sPostSaveSql,
                    oPreProcessedRepairReceiveEntity.repairReceiveHead.RowId, (@lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    oPreSaveRepairReceiveData["AddedRowIds"], oPreSaveRepairReceiveData["DeletedRowIds"],
                    JsonConvert.SerializeObject(oPreProcessedRepairReceiveEntity)
                // oPreSavePartyData["HeadRowId"]
                );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "saveRepairReceiveEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: {0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);
            oRetValue = getEntityGraph(oPreProcessedRepairReceiveEntity.repairReceiveHead.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "saveRepairReceiveEntityGraphByOrm() 03", String.Format("Save Done"));

            return oRetValue;
        }

        public static ApiOutputWrap getRADetailsForRepairReceive(string sInputData, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            SqlDataReader oSqlReader = null!;
            List<object> aDataObjects = new List<object>();
            List<RepairReceiveDetail> aRepairReceiveDetails = new List<RepairReceiveDetail>();
            try
            {
                // =========================
                // ✅ Parse Input JSON
                // =========================
                dynamic oInput = JsonConvert.DeserializeObject<dynamic>(sInputData);

                int nTopRows = oInput?.nTopRows != null ? (int)oInput.nTopRows : 200;
                string sUserSearchText = oInput?.sUserSearchText != null ? (string)oInput.sUserSearchText : "";
                string sExcludeRowIds = oInput?.sExcludeRowIds != null ? (string)oInput.sExcludeRowIds : "";
                int? nARHeadRowId = oInput?.nARHeadRowId != null ? (int?)oInput.nARHeadRowId : null;

                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_SelectAssetRepairNo_Details_RR", oSqlConn))
                {
                    oSqlCmd.CommandType = CommandType.StoredProcedure;

                    oSqlCmd.Parameters.AddWithValue("@nTopRows", nTopRows);
                    oSqlCmd.Parameters.AddWithValue("@sUserSearchText", sUserSearchText);
                    oSqlCmd.Parameters.AddWithValue("@sExcludeRowIds", sExcludeRowIds);
                    oSqlCmd.Parameters.AddWithValue("@nARHeadRowId",
                        nARHeadRowId.HasValue ? nARHeadRowId.Value : DBNull.Value);

                    oSqlConn.Open();
                    oSqlReader = oSqlCmd.ExecuteReader();

                    // =========================
                    // 🔥 1. PO DETAILS (FIRST RESULT SET)
                    // =========================
                    aDataObjects = RafaiWFOrmImplementation.getSqlToObject(
                        typeof(RepairReceiveDetail),
                        typeof(RepairReceiveDetail).GetProperties(),
                        oSqlReader
                    );

                    aRepairReceiveDetails = aDataObjects.Cast<RepairReceiveDetail>().ToList();

                    aRepairReceiveDetails.ForEach(x =>
                    {
                        x.DataState ??= new DataState();
                        x.DataState.DBAction = DBActionState.Create;
                    });


                }

                // =========================
                // ✅ RESPONSE PACKET
                // =========================
                oRetData.Add("AssetRepairDetails", JsonConvert.SerializeObject(aRepairReceiveDetails));

                oRetResponse = new ApiOutputWrap()
                {
                    Result = 1,
                    ErrorMsg = "",
                    DataOutPackets = oRetData
                };
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog(
                    "Exception in getRADetailsForRepairReceive()", oException
                );

                oRetResponse = new ApiOutputWrap()
                {
                    Result = -1,
                    ErrorMsg = oException.Message,
                    DataOutPackets = new Dictionary<string, string>()
                };
            }

            return oRetResponse;
        }

    }
}
