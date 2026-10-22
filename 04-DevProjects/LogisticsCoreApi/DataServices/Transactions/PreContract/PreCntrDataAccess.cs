using Microsoft.Data.SqlClient;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Design;
using RafaiWFOrm.RafaiWFOrm.Implementation; 
using System.Data; 
using Newtonsoft.Json; 
using RafaiWFCore.ApiLogger; 
using RafaiWFCore.CoreDesign;
using RafaiWFCore.Utility;
using RafaiWFCore.DataModel.Utility; 
using LogisticsCoreApi.DomainDesign;
using LogisticsCoreApi.DataServices.Domain; 
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.PerContract;

namespace LogisticsCoreApi.DataServices.Transactions.PreContract
{
    public class PreCntrDataAccess
    {

        public static Dictionary<string, string> getPreContractEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            PreCntrEntity oPreCntrEntity = new PreCntrEntity();

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oPreCntrEntity = getPreCntrEntityGraph(nEntityRowId);

            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("PreCntrDataEntity", JsonConvert.SerializeObject(oPreCntrEntity));
            oRetValue.Add("PreCntrDetailEmptyRecord", JsonConvert.SerializeObject(getPreCntrDetailEmptyRecord()));
            oRetValue.Add("PartyHistoryList", JsonConvert.SerializeObject(getPartyHistoryListEmptyRecord()));

            oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));

            return oRetValue;
        }

        private static PreContractDetails getPreCntrDetailEmptyRecord()
        {
            PreContractDetails oRetValue = new PreContractDetails();
            try
            {
                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_setanydefault", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@elmRef", "ANY_ITEM");

                        oSqlConn.Open();

                        using (SqlDataReader reader = oSqlCmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                oRetValue.Items2AppElm.Code = reader["Code"]?.ToString();
                                oRetValue.Items2AppElm.Text = reader["Text"]?.ToString();
                            }
                        }
                    }
                    using (SqlCommand oSqlCmdPkg = new SqlCommand("lgt_sp_setanydefault", oSqlConn))
                    {
                        oSqlCmdPkg.CommandType = CommandType.StoredProcedure;
                        oSqlCmdPkg.Parameters.AddWithValue("@elmRef", "ANY_PCK");

                        using (SqlDataReader readerPkg = oSqlCmdPkg.ExecuteReader())
                        {
                            if (readerPkg.Read())
                            {
                                oRetValue.PkgType2AppAlm.Code = readerPkg["Code"]?.ToString();
                                oRetValue.PkgType2AppAlm.Text = readerPkg["Text"]?.ToString();
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ApiLogService.writeApiLog(LogType.Exception, "getPreCntrDetailEmptyRecord() Error", ex.ToString());
            }

            ApiLogService.writeApiLog(LogType.Debug, "getPreCntrDetailEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        private static PartyHistoryList getPartyHistoryListEmptyRecord()
        {
            PartyHistoryList oRetValue = new PartyHistoryList();
            ApiLogService.writeApiLog(LogType.Debug, "getPartyHistoryListEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }
        /* The method gets called (a) Page load method above (b) cancel button from UI (c) post save reload data back to UI */
        private static PreCntrEntity getPreCntrEntityGraph(int nEntityRowId)
        {
            PreCntrEntity oPreCntrEntity = new PreCntrEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            AppDropdownListElement oAppDropdownList = new AppDropdownListElement();
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = new Dictionary<string, List<AppDropdownListElement>>();

            try
            {
                if (nEntityRowId < 0)
                {
                    oPreCntrEntity.preCntrHead = (PreContractHead)RafaiWFOrmImplementation.getNewDataObject(typeof(PreContractHead));
                    oPreCntrEntity.preCntrHead.CreatedDate = DateTime.Now;//.ToString("yyyy/MM/dd");
                    oPreCntrEntity.preCntrHead.ModifyDate = DateTime.Now;
                    //oPreCntrEntity.preCntrHead.CntrStartDate = DateTime.Now.ToString("yyyy-MM-dd");
                    //oPreCntrEntity.preCntrHead.CntrEndDate = DateTime.Now.ToString("yyyy-MM-dd");
                    DateTime today = DateTime.Now;
                    oPreCntrEntity.preCntrHead.CntrStartDate = today.ToString("yyyy-MM-dd");
                    oPreCntrEntity.preCntrHead.CntrEndDate = today.AddYears(1).ToString("yyyy-MM-dd");
                    oPreCntrEntity.preCntrHead.CntrEffectiveDate = DateTime.Now.ToString("yyyy-MM-dd");

                    /* For building new entity need to fetch own copy of 3 dropdown lists */
                    if (nEntityRowId < 0)
                    {
                        oDropdownListData = UtilityDataAccess.getPageDropdownLists("CONTRACT_STATUS");
                        oAppDropdownList = UtilityDataAccess.getAppDropdownListElementByRefText(oDropdownListData, "CONTRACT_STATUS", "CONTRACT_NEW");
                        oPreCntrEntity.preCntrHead.CntrStatus2AppElm.Code = oAppDropdownList.Code;
                        oPreCntrEntity.preCntrHead.CntrStatus2AppElm.Text = oAppDropdownList.Text;
                        
                    }
                    oPreCntrEntity.preContractDetails = new List<PreContractDetails>();
                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getPreCntrEntityGraph", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(PreContractHead), typeof(PreContractHead).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                oPreCntrEntity.preCntrHead = (PreContractHead)aDataObjects[0];
                                oPreCntrEntity.preCntrHead.CntrStartDate = Convert.ToDateTime(oPreCntrEntity.preCntrHead.CntrStartDate).ToString("yyyy-MM-dd");
                                oPreCntrEntity.preCntrHead.CntrEndDate = Convert.ToDateTime(oPreCntrEntity.preCntrHead.CntrEndDate).ToString("yyyy-MM-dd");
                                oPreCntrEntity.preCntrHead.CntrEffectiveDate = Convert.ToDateTime(oPreCntrEntity.preCntrHead.CntrEffectiveDate).ToString("yyyy-MM-dd");

                                // Read 2nd result i.e. PreCntrDetails
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(PreContractDetails), typeof(PreContractDetails).GetProperties(), oSqlReader);
                                oPreCntrEntity.preContractDetails = aDataObjects.Cast<PreContractDetails>().ToList();

                               

                            }
                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getPreCntrEntityGraph()", oException);
            }
            
            return oPreCntrEntity;
        }

        public static ApiOutputWrap savePreCntrEntityGraphMain(string sUserEntryPreCntrEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSavePreCntrData = new Dictionary<string, string>();

            PreCntrEntity? oUserEntryPreCntrEntity = null;
            PreCntrEntity? oSavedPreCntrEntity = null;
            string sStatusMsg = "";
            string sStatusMsgConsolidate = "";
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewPreCntrEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryPreCntrEntity = JsonConvert.DeserializeObject<PreCntrEntity>(sUserEntryPreCntrEntityGraph);
                lIsNewPreCntrEntry = (oUserEntryPreCntrEntity.preCntrHead.DataState.DBAction == DBActionState.Create) ? true : false;

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  
                //oRetResponse = managePreSaveValidations(oUserEntryPreCntrEntity, lIsNewPreCntrEntry, oLogisticSessionData);
                oRetResponse.Result = 1;
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (oUserEntryPreCntrEntity.preCntrHead.DataState.DBAction == DBActionState.Create) ?
                        "New Pre-Contract Entry Created Successfully With Pre Contract Id As '{0}'." : "Existing Pre-Contract Entry With Id '{0}' Saved Successfully.";

                    oPreSavePreCntrData = managePreSavePreCntrData(oUserEntryPreCntrEntity!, oLogisticSessionData);
                    oSavedPreCntrEntity = savePreCntrEntityGraphByOrm(oUserEntryPreCntrEntity!, oPreSavePreCntrData, oLogisticSessionData);


                    oRetData.Add("DocRowId", String.Format("{0}", oSavedPreCntrEntity.preCntrHead.RowId));
                    oRetData.Add("DocEntityId", oSavedPreCntrEntity.preCntrHead.PreContractNo!);
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedPreCntrEntity.preCntrHead.PreContractNo!));

                    //if (lIsNewPreCntrEntry)
                    //{
                        oRetData.Add("DataEntity", JsonConvert.SerializeObject(getPreCntrEntityGraph(-1)));
                    //}
                    //else
                    //{
                    //    oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedPreCntrEntity));
                    //}

                    oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
                    //oRetData.Add("DocRowId", String.Format("{0}", "-1"));
                    //oRetData.Add("DocEntityId", "");
                    //oRetData.Add("StatusMsg", String.Format(sStatusMsgConsolidate, oSavedPreCntrEntity.preCntrHead.PreContractNo!));
                    //oRetData.Add("DataEntity", JsonConvert.SerializeObject(oPreSavePreCntrData));
                    //oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sStatusMsgConsolidate, DataOutPackets = oRetData };



                }
            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** savePreCntrEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("savePreCntrEntityGraphMain()", oException);
            }
            return oRetResponse;
        }

        private static Dictionary<string, string> managePreSavePreCntrData(PreCntrEntity oUserEntryPreCntrEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            PreContractHead oPreCntrHead = oUserEntryPreCntrEntity.preCntrHead!;
            //double? dWeigtht = 0;
            string sAddedRowIds = "", sDeletedRowIds = "";
                     

            // Update manual fields 1st create specific 
            if (oPreCntrHead.DataState.DBAction == DBActionState.Create)
            {
                oPreCntrHead.CntrCreated2Branch.Code = oLogisticSessionData.LoginBranch.Code;                
                oPreCntrHead.CreatedBy = Convert.ToInt32(oLogisticSessionData.LoginUser.Code);
                oPreCntrHead.CntrCreated2BusAcc.Code = oLogisticSessionData.LoginAccount.Code;
                oPreCntrHead.CntrCreated2BusDept.Code = oLogisticSessionData.LoginDept.Code;
            }
            if (oPreCntrHead.DataState.DBAction == DBActionState.Update)
            {
                oPreCntrHead.ModifyDate = DateTime.UtcNow;
                oPreCntrHead.ModifyBy = Convert.ToInt32(oLogisticSessionData.LoginUser.Code);
            }
                if (oPreCntrHead.IsApproved==1)
            {
                oPreCntrHead.ApprovedDate = DateTime.UtcNow;
                oPreCntrHead.ApprovedBy = Convert.ToInt32(oLogisticSessionData.LoginUser.Code);

            }
            oPreCntrHead.DataState.DBAction = (oPreCntrHead.DataState.DBAction == DBActionState.Create) ? oPreCntrHead.DataState.DBAction : DBActionState.Update;            
            List<string> aAddedRowIds = new List<string>(); List<string> aDeletedRowIds = new List<string>();

            foreach (PreContractDetails oPreCntrDetail in oUserEntryPreCntrEntity.preContractDetails)
            {
                if (oPreCntrDetail.DataState.DBAction == DBActionState.Create)
                {
                    aAddedRowIds.Add(Convert.ToString(oPreCntrDetail.RowId!));
                }
                else if (oPreCntrDetail.DataState.DBAction == DBActionState.Delete)
                {
                    aDeletedRowIds.Add(Convert.ToString(oPreCntrDetail.RowId));
                }
            }
            sAddedRowIds = string.Join(",", aAddedRowIds.ToArray());
            sDeletedRowIds = string.Join(",", aDeletedRowIds.ToArray());

            oRetValues.Add("AddedRowIds", sAddedRowIds);
            oRetValues.Add("DeletedRowIds", sDeletedRowIds);


            return oRetValues;
        }

        private static PreCntrEntity savePreCntrEntityGraphByOrm(PreCntrEntity oPreProcessedPreCntrEntity, Dictionary<string, string> oPreSavePreCntrData, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewPreCntrEntry = (oPreProcessedPreCntrEntity.preCntrHead.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);

            string sSaveSql = "", sPostSaveSql = "", sAppPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "Pre Cntr Save Block");

            object[] aTableObjects = { };
            PreCntrEntity oRetValue = new PreCntrEntity();

            ApiLogService.writeApiLog(LogType.Debug, "savePreCntrEntityGraphByOrm() 01", String.Format("Saved Begin. Pre Cntr Entry mode is '{0}'", oPreProcessedPreCntrEntity.preCntrHead.DataState.DBAction));

            /* Name the save block for expection error handling, declare and pre not needed in Pre Cntr */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "Pre Cntr Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            sPostSaveSql = @"
                    exec lgt_sp_postSavePreCntrEntity 
                        @nPreCntrHeadRowId = {0},
                        @lIsNewPreCntrEntry = {1},
                        @nLoginBranchRowId = {2},
	                    @sFinancialYear = '{3}',   
                        @sAddedRowIds = '{4}', 
                        @sDeletedRowIds = '{5}';";

            aTableObjects = new List<PreContractHead>() { oPreProcessedPreCntrEntity.preCntrHead! }.ToArray();
            oSaveSqls.Add("PreContractHead",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(PreContractHead)),
                        aTableObjects,
                        typeof(PreContractHead).GetProperties(), -1)
                    );
            if (lIsNewPreCntrEntry)
            {
                oPreProcessedPreCntrEntity.preCntrHead.PreContractNo = Path.GetRandomFileName().Replace(".", "");
            }

            //populatePreContractDetailPocoList(oPreProcessedPreCntrEntity, oPreSavePreCntrData);
            aTableObjects = oPreProcessedPreCntrEntity.preContractDetails.ToArray();
            oSaveSqls.Add("PreContractDetails",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(PreContractDetails)),
                        aTableObjects,
                        typeof(PreContractDetails).GetProperties(), oPreProcessedPreCntrEntity.preCntrHead.RowId)
                    );

            sSaveSql = sSaveSql + oSaveSqls["PreContractHead"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["PreContractHead"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["PreContractHead"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["PreContractDetails"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["PreContractDetails"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["PreContractDetails"].UpdateSql;

            sPostSaveSql = String.Format(sPostSaveSql,
                    oPreProcessedPreCntrEntity.preCntrHead.RowId, (@lIsNewPreCntrEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    oPreSavePreCntrData["AddedRowIds"], oPreSavePreCntrData["DeletedRowIds"]                    
                );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            //ApiLogService.writeApiLog(LogType.Debug, "savePreCntrEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);

            // Aftre Approve Create New Contract
            if(oPreProcessedPreCntrEntity.preCntrHead.IsApproved==1)
            {
                sAppPostSaveSql = @"exec Sp_CreateCntrFromPreCntr @PreCntrHeaderRowId = {0};";
                sAppPostSaveSql = String.Format(sAppPostSaveSql, oPreProcessedPreCntrEntity.preCntrHead.RowId);
                RafaiWFOrmImplementation.execSaveSql(ref sAppPostSaveSql);

            }
            oRetValue = getPreCntrEntityGraph(oPreProcessedPreCntrEntity.preCntrHead.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "savePreCntrEntityGraphByOrm() 03", String.Format("Save Done. Row Id, Pre Contract Id are {0} {1}", oRetValue.preCntrHead.RowId, oRetValue.preCntrHead.PreContractNo));

            return oRetValue;
        }


        /* The method gets called (a) Page load method above (b) cancel button from UI (c) post save reload data back to UI */
        public static ApiOutputWrap GetPartyHistoryList(string sPreCntrPartyHistorySearchParms, CoreSessionData oCoreSessionData)
        {

            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            Dictionary<string, string>? oPreCntrPartyHistorySearchParms = new Dictionary<string, string>();
            string sPartyCode = "";  

            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            List<PartyHistoryList> oResult = new List<PartyHistoryList>();
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();

            try
            {
                oPreCntrPartyHistorySearchParms = JsonConvert.DeserializeObject<Dictionary<string, string>>(sPreCntrPartyHistorySearchParms);
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                ApiLogService.writeApiLog(LogType.Debug, "GetPartyHistoryList() 01", JsonConvert.SerializeObject(oPreCntrPartyHistorySearchParms));

                sPartyCode = oPreCntrPartyHistorySearchParms["sPartyCode"]; 

                ApiLogService.writeApiLog(LogType.Debug, "GetPartyHistoryList() 02", String.Format("{0} {1} {2}", oLogisticSessionData.LoginBranch.Code, sPartyCode, ""));

                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getPartyHistoryDetails", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@nLoginBranch", oLogisticSessionData.LoginBranch.Code);
                        oSqlCmd.Parameters.AddWithValue("@PartyId", sPartyCode); 

                        oSqlConn.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();
                        aDataObjects = new List<object>();
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(PartyHistoryList), typeof(PartyHistoryList).GetProperties(), oSqlReader);
                        oResult = aDataObjects.Cast<PartyHistoryList>().ToList();
                    }
                }

                oApiOutputWrap.DataOutPackets.Add("PartyHistoryList", JsonConvert.SerializeObject(oResult)); 
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in Pre Cntr API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add("PartyHistoryList", sExceptionMsg);
            }

            return oApiOutputWrap;
        }

    }
}
