using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.RFQ;
using LogisticsCoreApi.DataServices.Domain;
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
using Microsoft.Data.SqlClient;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DomainDesign;


namespace LogisticsCoreApi.DataServices.Transactions.RFQ
{
    internal class RFQTransDataAccess
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"]; 
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            rfqTransEntity oEntity = new rfqTransEntity();

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oEntity = getEntityGraph(nEntityRowId);

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
             oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));

            return oRetValue;
        }

        private static rfqTransEntity getEntityGraph(int nEntityRowId)
        {
            rfqTransEntity oEntity = new rfqTransEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;


            try
            {
                if (nEntityRowId < 0)
                {
                    if (nEntityRowId < 0)
                    {
                        oEntity.rfqTrans = (RfqTrans)RafaiWFOrmImplementation.getNewDataObject(typeof(RfqTrans));
                        oEntity.rfqTrans.DataState.DBAction = DBActionState.Create;

                        //oEntity.rfqTrans.Status = new ObjectReference
                        //{
                        //    Code = "268435497",  // Empty string for Code
                        //    Text = "Initiated"   // Empty string for Text
                        //};

                        oEntity.rfqEntry = new List<Rfq_Entry>();
                        using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                        {
                            using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getRfqTransCharges", oSqlConn))
                            {
                                oSqlCmd.CommandType = CommandType.StoredProcedure;

                                oSqlConn.Open();
                                oSqlReader = oSqlCmd.ExecuteReader();


                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(
                                    typeof(Rfq_Charges),
                                    typeof(Rfq_Charges).GetProperties(),
                                    oSqlReader

                                );

                                oEntity.rfqCharges = aDataObjects.Cast<Rfq_Charges>().ToList();
                                oEntity.rfqCharges.ForEach(charge => charge.DataState.DBAction = DBActionState.Create);


                                if (nEntityRowId > 0)
                                {
                                    oEntity.rfqCharges.ForEach(charge => charge.DataState.DBAction = DBActionState.Update);

                                }

                            }


                        }
                    }


                }
                else
                {

                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getEntityGraphForRFQTrans", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@RfqEntryRowId", nEntityRowId);


                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(RfqTrans), typeof(RfqTrans).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                oEntity.rfqTrans = (RfqTrans)aDataObjects[0];

                                // Read 2nd result i.e. RFQ Entry
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(Rfq_Entry), typeof(Rfq_Entry).GetProperties(), oSqlReader);
                                oEntity.rfqEntry = aDataObjects.Cast<Rfq_Entry>().ToList();

                                //// Read 3rd result i.e. RFQ Charges
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(Rfq_Charges), typeof(Rfq_Charges).GetProperties(), oSqlReader);
                                oEntity.rfqCharges = aDataObjects.Cast<Rfq_Charges>().ToList();
                            }
                        }
                    }
                }

            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getRfqTtansEntityGraph()", oException);
            }
            return oEntity;
        }
        public static ApiOutputWrap saveEntityGraphMain(string sUserEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();

            rfqTransEntity? oUserEntryEntity = null;
            rfqTransEntity? oSavedEntity = null;
            string sStatusMsg = "";

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<rfqTransEntity>(sUserEntryEntityGraph);
                lIsNewEntry = (oUserEntryEntity.rfqEntry[0].DataState.DBAction == DBActionState.Create) ? true : false;

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  
                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (oUserEntryEntity.rfqEntry[0].DataState.DBAction == DBActionState.Update) ?
                        "rfq submitted successfully with ID as '{0}'." : "Existing Receipt Entry with ID '{0}' saved successfully.";

                    oPreSaveData = managePreSaveData(oUserEntryEntity!, oLogisticSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);

                    //oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.rfqHead.RowId));
                    //oRetData.Add("DocEntityId", oSavedEntity.rfqHead.rfq_Id!);
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.rfqTrans.RfqId!));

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
                ApiLogService.writeApiLog(LogType.Debug, "** RFQ Trans saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("RFQ saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }

        private static ApiOutputWrap managePreSaveValidations(rfqTransEntity oUserEntryEntity, Boolean lIsNewEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oParms = new Dictionary<string, string>();
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };
            //Boolean lLockGdmSaveForTurChecking = Int32.Parse(AppGlobalConfigData.CATCHED_APP_VAR_DATA["GDM-LOCK-IN-TRANSIT-VEHICLE"]) > 0 ? true : false;
            /* As of now  validation done before new RFQ save is proceeeded to CRUD save */
            if ((lIsNewEntity))
            {

            }
            else
            {

                ApiLogService.writeApiLog(LogType.Debug, "managePreSaveValidations() 01 Edit mode", "RFQ managePreSaveValidations edit mode");
            }
            /* Add more pre save validations as needed in future ... */

            return oRetResponse;
        }

        private static Dictionary<string, string> managePreSaveData(rfqTransEntity oUserEntryEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            double? dWeigtht = 0;
            string sAddedGcRowIds = "", sDeletedGcRowIds = "";
            List<string> aAddedRowIds = new List<string>(); List<string> aDeletedRowIds = new List<string>();
            foreach (Rfq_Entry oDetail in oUserEntryEntity.rfqEntry)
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

            string sAddedEntryRowIds = string.Join(",", aAddedRowIds.ToArray());
            string sDeletedEntryRowIds = string.Join(",", aDeletedRowIds.ToArray());

            oRetValues.Add("AddedRowIds", sAddedEntryRowIds);
            oRetValues.Add("DeletedRowIds", sDeletedEntryRowIds);


            return oRetValues;
        }
        private static rfqTransEntity saveEntityGraphByOrm(rfqTransEntity oPreProcessedEntity, Dictionary<string, string> oPreSaveData, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewEntry = (oPreProcessedEntity.rfqEntry[0].DataState.DBAction == DBActionState.Create) ? true : false;



            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "RFQ Save Block");

            object[] aTableObjects = { };
            rfqTransEntity oRetValue = new rfqTransEntity();

            ApiLogService.writeApiLog(LogType.Debug, "saverfqTransEntityGraphByOrm() 01", String.Format("Saved Begin. RFQ Entry mode is '{0}'", oPreProcessedEntity.rfqEntry[0].DataState.DBAction));

            /* Name the save block for expection error handling, declare and pre not needed in RFQ */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "RFQ Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            //sPostSaveSql = @"
            //        exec lgt_sp_postSaveRfqEntity 
            //            @nRowId = {0},
            //            @lIsNewEntry = {1},
            //            @nLoginBranchRowId = {2},
            //         @sFinancialYear = '{3}',   
            //            @sAddedRowIds = '{4}', 
            //            @sDeletedRowIds = '{5}',
            //            @sJsonEntity ='{6}';
            //            ";



            aTableObjects = oPreProcessedEntity.rfqEntry.ToArray();
            oSaveSqls.Add("rfqEntry",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(Rfq_Entry)),
                        aTableObjects,
                        typeof(Rfq_Entry).GetProperties(), oPreProcessedEntity.rfqEntry[0].ParentRowId)
                    );

            aTableObjects = oPreProcessedEntity.rfqCharges.ToArray();
            oSaveSqls.Add("rfqCharges",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(Rfq_Charges)),
                        aTableObjects,
                        typeof(Rfq_Charges).GetProperties(), oPreProcessedEntity.rfqEntry[0].RowId)
                    );

            sSaveSql = sSaveSql + oSaveSqls["rfqEntry"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["rfqEntry"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["rfqEntry"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["rfqCharges"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["rfqCharges"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["rfqCharges"].UpdateSql;

            //sPostSaveSql = String.Format(sPostSaveSql,
            //        oPreProcessedEntity.rfqHead.RowId, (lIsNewEntry ? "1" : "0"),
            //        oLogisticSessionData.LoginBranch.Code, sFinancialYear,
            //        oPreSaveData["AddedRowIds"], oPreSaveData["DeletedRowIds"],
            //        JsonConvert.SerializeObject(oPreProcessedEntity)

            //    );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);


            ApiLogService.writeApiLog(LogType.Debug, "saverfqEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", sSaveBlock));
            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);
            oRetValue = getEntityGraph(oPreProcessedEntity.rfqEntry[0].RowId);
            ApiLogService.writeApiLog(LogType.Debug, "saverfqTransEntityGraphByOrm() 03", String.Format("Save Done. Row Id, RFQ Id are {0} {1}", oRetValue.rfqTrans.Indent.Code, oRetValue.rfqTrans.RfqId));

            return oRetValue;
        }


    }
}
