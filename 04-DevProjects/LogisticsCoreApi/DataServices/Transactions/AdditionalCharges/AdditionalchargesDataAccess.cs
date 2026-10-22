using LogisticsCoreApi.DataModel.RafaiWFOrm.Lr;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.AdditionalCharges;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Gdm;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Lhs;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.PurchaseOrder;
using LogisticsCoreApi.DataServices.Domain;
using LogisticsCoreApi.DomainDesign;
using Microsoft.AspNetCore.Components;
using Microsoft.AspNetCore.Http;
using Microsoft.Data.SqlClient;
using Microsoft.SqlServer.Server;
using Newtonsoft.Json;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.CoreDesign;
using RafaiWFCore.DataModel.Utility;
using RafaiWFCore.Utility;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Design;
using RafaiWFOrm.RafaiWFOrm.Implementation;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Data;
using System.Globalization;
using System.Linq;
using System.Reflection;
using System.Runtime.CompilerServices;
using System.Text;
using System.Text.Json;
using System.Threading.Tasks;
using System.Web;

namespace LogisticsCoreApi.DataServices.Transactions.AdditionalCharges
{
    public class AdditionalchargesDataAccess
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            AdditionalEntity oEntity = new AdditionalEntity();
            oEntity = getEntityGraph(nEntityRowId);

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
            oRetValue.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDetailEmptyRecord()));
            oRetValue.Add("SubmissionUploadImageEmptyRecord", JsonConvert.SerializeObject(getSubmissionUploadImageEmptyRecord()));
            oRetValue.Add("SubmissionListUploadImageEmptyRecord", JsonConvert.SerializeObject(getSubmissionListUploadImageEmptyRecord()));
            oRetValue.Add("AttachmentDetailEmptyRecord", JsonConvert.SerializeObject(getAdditionalChargesAttachmentEmptyRecord()));


            return oRetValue;
        }

        private static UploadImage getSubmissionUploadImageEmptyRecord()
        {
            UploadImage oRetValue = new UploadImage();
            ApiLogService.writeApiLog(LogType.Debug, "getSubmissionUploadImageEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        private static List<UploadImage> getSubmissionListUploadImageEmptyRecord()
        {
            List<UploadImage> oRetValue = new List<UploadImage>();
            ApiLogService.writeApiLog(LogType.Debug, "getSubmissionListUploadImageEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        private static AdditionalDetail getDetailEmptyRecord()
        {
            AdditionalDetail oRetValue = new AdditionalDetail();
            oRetValue = (AdditionalDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(AdditionalDetail));
            ApiLogService.writeApiLog(LogType.Debug, "getDetailEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        private static AdditionalChargesAttachment getAdditionalChargesAttachmentEmptyRecord()
        {
            AdditionalChargesAttachment oRetValue = new AdditionalChargesAttachment();
            oRetValue.LinkedDate = DateTime.Now;
            ApiLogService.writeApiLog(LogType.Debug, "getAdditionalChargesAttachmentEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }
        private static AdditionalEntity getEntityGraph(int nEntityRowId)
        {
            AdditionalEntity oEntity = new AdditionalEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;

            try
            {
                if (nEntityRowId < 0)
                {
                    oEntity.additionalhead = (AdditionalHead)RafaiWFOrmImplementation.getNewDataObject(typeof(AdditionalHead));
                    oEntity.additionalhead.CreateDate = DateTime.Now;
                    oEntity.additionalhead.DocDate = DateTime.Now;

                    //oEntity.additionalhead.Status = new ObjectReference
                    //{
                    //    Code = "268435497",  
                    //    Text = "Initiated"   
                    //};
                    oEntity.additionalhead.DataState.DBAction = DBActionState.Create;
                    oEntity.additionalDetail = new List<AdditionalDetail>();
                    oEntity.additionalChargesAttachment = new List<AdditionalChargesAttachment>();

                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getEntityGraphAdditionalCharge", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();

                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(AdditionalHead), typeof(AdditionalHead).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                oEntity.additionalhead = (AdditionalHead)aDataObjects[0];
                                oEntity.additionalhead.UpdateDate = DateTime.Now;
                                oEntity.additionalhead.DataState.DBAction = DBActionState.Update;

                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(AdditionalDetail), typeof(AdditionalDetail).GetProperties(), oSqlReader);
                                oEntity.additionalDetail = aDataObjects.Cast<AdditionalDetail>().ToList();
                                oEntity.additionalDetail.ForEach(detail => detail.DataState.DBAction = DBActionState.Update);

                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(AdditionalChargesAttachment), typeof(AdditionalChargesAttachment).GetProperties(), oSqlReader);
                                oEntity.additionalChargesAttachment = aDataObjects.Cast<AdditionalChargesAttachment>().ToList();
                                // Set DBAction for each BusCustDept
                                oEntity.additionalChargesAttachment.ForEach(ad => ad.DataState.DBAction = DBActionState.Update);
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

                AdditionalEntity oEntity = getEntityGraph(nEntityRowId);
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

            AdditionalEntity? oUserEntryEntity = null;
            AdditionalEntity? oSavedEntity = null;
            string sStatusMsg = "";
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<AdditionalEntity>(sUserEntryEntityGraph);
                lIsNewEntry = (oUserEntryEntity.additionalhead.DataState.DBAction == DBActionState.Create) ? true : false;

                ApiLogService.writeApiLog(LogType.Debug, "saveLhsEntityGraphMain() 01", JsonConvert.SerializeObject(oUserEntryEntity));

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains
                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (lIsNewEntry) ?
                        "New AdditionalCharges Entry created successfully  '{0}'." :
                        "Existing AdditionalCharges Entry with No '{0}' saved successfully.";

                    oPreSaveData = managePreSaveData(oUserEntryEntity!, lIsNewEntry, oLogisticSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData, sUserEntryEntityGraph);

                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.additionalhead.DocNo));
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.additionalhead.DocNo!));
                    oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedEntity));
                    oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
                }
            }
            //catch (Exception oException)
            //{
            //    string sErrorMsg = oException.Message;
            //    ApiLogService.writeApiLog(LogType.Debug, "** saveEntityGraphMain() Exception Info **", oException.Message);

            //    oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
            //    oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
            //    ApiLogService.writeExceptionApiLog("saveEntityGraphMain()", oException);
            //}

            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;

                // Map duplicate SQL error to friendly message
                if (sErrorMsg.Contains("Duplicate entry"))
                {
                    sErrorMsg = "Duplicate entry detected: The same Charge Head, Doc Type, and LR already exists in this branch.";
                }

                ApiLogService.writeApiLog(LogType.Debug, "** saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Clear();
                oRetData.Add("StatusMsg", sErrorMsg);
                oRetData.Add("ErrorDetails", oException.Message); // optional, for logs or debugging
                oRetResponse = new ApiOutputWrap()
                {
                    Result = -1,
                    ErrorMsg = sErrorMsg,
                    DataOutPackets = oRetData
                };

                ApiLogService.writeExceptionApiLog("saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }

        private static ApiOutputWrap managePreSaveValidations(AdditionalEntity oUserEntryEntity, Boolean lIsNewEntity, LogisticSessionData oLogisticSessionData)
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

        private static Dictionary<string, string> managePreSaveData(AdditionalEntity oUserEntryEntity, Boolean lIsNewEntry, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            string sAddedRowIds = ""; string sDeletedRowIds = "";
            List<string> aAddedRowIds = new List<string>(); List<string> aDeletedRowIds = new List<string>();

            foreach (AdditionalDetail oDetail in oUserEntryEntity.additionalDetail)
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

        private static AdditionalEntity saveEntityGraphByOrm(AdditionalEntity oPreProcessedEntity, Dictionary<string, string> oPreSaveData, LogisticSessionData oLogisticSessionData, string sUserEntryEntityGraph)
        {
            AdditionalEntity oSavedEntity = new AdditionalEntity();
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewEntry = (oPreProcessedEntity.additionalhead.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);
           
            Dictionary<string, string> oBigParmValues = new Dictionary<string, string>();
            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "ADDITIONALCHARGE Save Block");

            object[] aTableObjects = { };

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 01", String.Format("Saved Begin. AdditionalCharge Entry mode is '{0}'", oPreProcessedEntity.additionalhead.DataState.DBAction));

            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "ADDITIONALCHARGE Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            aTableObjects = new List<AdditionalHead>() { oPreProcessedEntity.additionalhead }.ToArray();
            oSaveSqls.Add("AdditionalHead",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(AdditionalHead)),
                        aTableObjects,
                        typeof(AdditionalHead).GetProperties(), -1)
                    );

            aTableObjects = oPreProcessedEntity.additionalDetail.ToArray();
            oSaveSqls.Add("AdditionalDetail",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(AdditionalDetail)),
                        aTableObjects,
                        typeof(AdditionalDetail).GetProperties(), oPreProcessedEntity.additionalhead.RowId)
                    );

            aTableObjects = oPreProcessedEntity.additionalChargesAttachment.ToArray();
            oSaveSqls.Add("AdditionalChargesAttachment",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(AdditionalChargesAttachment)),
                        aTableObjects,
                        typeof(AdditionalChargesAttachment).GetProperties(), oPreProcessedEntity.additionalhead.RowId)
                    );

            sSaveSql = sSaveSql + oSaveSqls["AdditionalHead"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["AdditionalHead"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["AdditionalHead"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["AdditionalDetail"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["AdditionalDetail"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["AdditionalDetail"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["AdditionalChargesAttachment"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["AdditionalChargesAttachment"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["AdditionalChargesAttachment"].UpdateSql;

            sPostSaveSql = @"
                    exec lgt_sp_postSaveAdditionalChargesEntity 
                        @nAdditionalChargeHeadRowId = {0},
                        @lIsNewEntry = {1},
                        @nLoginBranchRowId = {2},
	                    @sFinancialYear = '{3}',   
                        @sAddedRowIds = '{4}', 
                        @sDeletedRowIds = '{5}',
                        @sJsonEntity = '{6}' ";

            string sPostSaveJsonEntity = String.IsNullOrWhiteSpace(sUserEntryEntityGraph)
                ? JsonConvert.SerializeObject(oPreProcessedEntity)
                : sUserEntryEntityGraph;

            sPostSaveSql = String.Format(sPostSaveSql,
                    oPreProcessedEntity.additionalhead.RowId, (@lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    oPreSaveData["AddedRowIds"], oPreSaveData["DeletedRowIds"], 
                    sPostSaveJsonEntity.Replace("'", "''")
                );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            oBigParmValues.Add("@sJsonEntity", sPostSaveJsonEntity);
            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 02",
                String.Format("About to exec SQL generated block: \n{0}\n{1}", oBigParmValues["@sJsonEntity"].Length, sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock, oBigParmValues);
            oSavedEntity = getEntityGraph(oPreProcessedEntity.additionalhead.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 03",
                String.Format("Save Done. Row Id, Additionalcharge No are {0} ", oSavedEntity.additionalhead.RowId));

            return oSavedEntity;
        }

    }
}
