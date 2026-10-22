using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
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
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.CreditRecovery;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Gdm;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.Accounts;
using System.Reflection;
using Microsoft.AspNetCore.Http;
using Microsoft.SqlServer.Server;
using System.Globalization;
using Microsoft.AspNetCore.Components;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.LAR;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Lhs;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.DRS;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.CreditInvoice;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.LoadingSheet;

namespace LogisticsCoreApi.DataServices.Transactions.LoadingSheet
{
    public class LoadingSheetDataAccess
    {

        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            LoadingSheetEntity oEntity = new LoadingSheetEntity();

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oEntity = getEntityGraph(nEntityRowId);
            // oEntity.lhsDetails.Add(getDetailEmptyRecord());
            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
            oRetValue.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDetailEmptyRecord()));
           // oRetValue.Add("AdvanceEmptyRecord", JsonConvert.SerializeObject(getAdvanceEmptyRecord()));

            //oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));

            return oRetValue;
        }
        private static LoadingSheetDetail getDetailEmptyRecord()
        {
            LoadingSheetDetail oRetValue = new LoadingSheetDetail();

            oRetValue = (LoadingSheetDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(LoadingSheetDetail));
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }
        private static LoadingSheetEntity getEntityGraph(int nEntityRowId)
        {
            LoadingSheetEntity oEntity = new LoadingSheetEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;


            try
            {
                if (nEntityRowId < 0)
                {
                    oEntity.loadingSheetHead = (LoadingSheetHead)RafaiWFOrmImplementation.getNewDataObject(typeof(LoadingSheetHead));
                    oEntity.loadingSheetHead.DataState.DBAction = DBActionState.Create;
                    oEntity.loadingSheetDetail = new List<LoadingSheetDetail>();
                    oEntity.loadingSheetHead.LsCreateDateTime = DateTime.Now;


                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getLoadingSheetEntityGraph", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LoadingSheetHead), typeof(LoadingSheetHead).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {

                                oEntity.loadingSheetHead = (LoadingSheetHead)aDataObjects[0];
                                oEntity.loadingSheetHead.DataState.DBAction = DBActionState.Update;

                                // Read 2nd result i.e. routeDetail
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LoadingSheetDetail), typeof(LoadingSheetDetail).GetProperties(), oSqlReader);
                                oEntity.loadingSheetDetail = aDataObjects.Cast<LoadingSheetDetail>().ToList();
                                 oEntity.loadingSheetDetail.ForEach(detail => detail.DataState.DBAction = DBActionState.Update);

                            }
                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getGdmEntityGraph()", oException);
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

                LoadingSheetEntity oEntity = getEntityGraph(nEntityRowId);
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

            LoadingSheetEntity? oUserEntryEntity = null;
            LoadingSheetEntity? oSavedEntity = null;
            string sStatusMsg = "";

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                 oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<LoadingSheetEntity>(sUserEntryEntityGraph);
                lIsNewEntry = (oUserEntryEntity.loadingSheetHead.DataState.DBAction == DBActionState.Create) ? true : false;

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  
                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);

                // Perform Pre-Save Validations
                // oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);

                if (oRetResponse.Result == 0)
                {
                    // **If validation fails, return status message and stop further processing**
                    sStatusMsg = "Validation failed: " + oRetResponse.ErrorMsg;
                    oRetData.Add("StatusMsg", sStatusMsg);
                    return new ApiOutputWrap() { Result = 0, ErrorMsg = oRetResponse.ErrorMsg, DataOutPackets = oRetData };
                }
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (oUserEntryEntity.loadingSheetHead.DataState.DBAction == DBActionState.Create) ?

                        "New Loading sheet  Entry created successfully with ID as '{0}'." : "Existing Loading sheet Entry with ID '{0}' Update successfully.";


                    oPreSaveData = managePreSaveData(oUserEntryEntity!, oLogisticSessionData);
                    if (oPreSaveData.ContainsKey("DuplicateLrError"))
                    {
                        oRetData.Add("StatusMsg", oPreSaveData["DuplicateLrError"]);
                        return new ApiOutputWrap() { Result = -1, ErrorMsg = oPreSaveData["DuplicateLrError"], DataOutPackets = oRetData };
                    }
                    if (oPreSaveData.ContainsKey("LRAlreadyUsedError"))
                    {
                        oRetData.Add("StatusMsg", oPreSaveData["LRAlreadyUsedError"]);
                        return new ApiOutputWrap() { Result = -1, ErrorMsg = oPreSaveData["LRAlreadyUsedError"], DataOutPackets = oRetData };
                    }
                    //
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);

                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.loadingSheetHead.RowId));
                    oRetData.Add("DocEntityId", oSavedEntity.loadingSheetHead.LsNo!);
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.loadingSheetHead.LsNo!));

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
                ApiLogService.writeApiLog(LogType.Debug, "** POC saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("POC saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }
        private static ApiOutputWrap managePreSaveValidations(LoadingSheetEntity oUserEntryEntity, bool lIsNewEntity, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap()
            {
                Result = 1,
                ErrorMsg = "",
                DataOutPackets = new Dictionary<string, string>()
            };

            DateTime currentDate = DateTime.Now;

            if (oUserEntryEntity?.loadingSheetHead != null)
            {
                //if (oUserEntryEntity.lhsHead.VehplacementPlanDate > currentDate)
                //    return Error("Future date and time are not allowed for Placement Plan Time.");

                //if (oUserEntryEntity.lhsHead.VehicleplacementActualDate > currentDate)
                //    return Error("Future date and time are not allowed for Placement Actual Time.");

                //if (oUserEntryEntity.lhsHead.EmptyreturnLoadedDate > currentDate)
                //    return Error("Future date and time are not allowed for Empty Return Load Time.");
            }

           

            return oRetResponse;

            // --- Local function for returning early
            ApiOutputWrap Error(string message) => new ApiOutputWrap
            {
                Result = -1,
                ErrorMsg = message,
                DataOutPackets = new Dictionary<string, string>()
            };
        }

        private static Dictionary<string, string> managePreSaveData(LoadingSheetEntity oUserEntryEntity, LogisticSessionData oLogisticSessionData)

        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            LoadingSheetHead oLhsHead = oUserEntryEntity.loadingSheetHead!;
            double? dWeigtht = 0;
            string sAddedGcRowIds = "", sDeletedGcRowIds = "";

            List<string> aAddedRowIds = new List<string>(); List<string> aDeletedRowIds = new List<string>();
            List<string> aAddedLrRowIds = new List<string>();

           
            // Update manual fields 1st create specific 
            if (oLhsHead.DataState.DBAction == DBActionState.Create)
            {
               
            }

            foreach (LoadingSheetDetail oDetail in oUserEntryEntity.loadingSheetDetail)
            {
                if (oDetail.DataState.DBAction == DBActionState.Create)
                {
                    aAddedRowIds.Add(oDetail.RouteDet2LrHead.Code.ToString());
                   // aAddedLrRowIds.Add(oDetail.LrHeadRowId.Code.ToString());
                }
                else if (oDetail.DataState.DBAction == DBActionState.Delete)
                {
                    aDeletedRowIds.Add(oDetail.RouteDet2LrHead.Code.ToString());
                }


            }
            string sAddedLRRowIds = string.Join(",", aAddedLrRowIds.ToArray());
            string sAddedGdmRowIds = string.Join(",", aAddedRowIds.ToArray());
            string sDeletedGdmRowIds = string.Join(",", aDeletedRowIds.ToArray());

            oRetValues.Add("AddedLRRowIds", sAddedLRRowIds);
            oRetValues.Add("AddedRowIds", sAddedGdmRowIds);
            oRetValues.Add("DeletedRowIds", sDeletedGdmRowIds);


            if (!string.IsNullOrWhiteSpace(sAddedGdmRowIds))
            {
                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_SP_CheckLRAlreadyUsedIn_LoadingSheet", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@LR_ROWIDS", sAddedGdmRowIds);

                        try
                        {
                            oSqlConn.Open();

                            using (SqlDataReader reader = oSqlCmd.ExecuteReader())
                            {
                                List<string> usedLRs = new List<string>();

                               
                                while (reader.Read())
                                {
                                    string lrNo = reader["lr_id"]?.ToString();

                                    if (!string.IsNullOrEmpty(lrNo))
                                    {
                                        usedLRs.Add(lrNo);
                                    }
                                }

                                if (usedLRs.Any())
                                {

                                    //string resultMessage =
                                    //   "These LR(s) are already added in another TempoSheet: " +
                                    //         string.Join(", ", usedLRs);
                                    string resultMessage =
                                           "These LR(s) : " + string.Join(", ", usedLRs) + " are already added in another Loading Sheet";

                                    oRetValues["LRAlreadyUsedError"] = resultMessage;
                                    return oRetValues;
                                }
                            }
                        }
                        catch (SqlException ex)
                        {
                            throw new Exception("Unexpected SQL error during LR check: " + ex.Message);
                        }
                    }
                }
            }


            return oRetValues;
        }

        private static LoadingSheetEntity saveEntityGraphByOrm(LoadingSheetEntity oPreProcessedEntity, Dictionary<string, string> oPreSaveData, LogisticSessionData oLogisticSessionData)
        {


            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewEntry = (oPreProcessedEntity.loadingSheetHead.DataState.DBAction == DBActionState.Create) ? true : false;
            Boolean lIsNewEntryAdvance = false;
            

            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);
            //string sFinancialYear = "2024-2025";
            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "BillReceipt Save Block");

            object[] aTableObjects = { };
            LoadingSheetEntity oRetValue = new LoadingSheetEntity();

            ApiLogService.writeApiLog(LogType.Debug, "savepocEntityGraphByOrm() 01", String.Format("Saved Begin. BillReceipt Entry mode is '{0}'", oPreProcessedEntity.loadingSheetHead.DataState.DBAction));

            /* Name the save block for expection error handling, declare and pre not needed in BillReceipt */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "BillReceipt Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            sPostSaveSql = @"
                    exec lgt_sp_postSaveLoadingSheet
                        @nRowId = {0},
                        @lIsNewEntry = {1},
                        @nLoginBranchRowId = {2},
	                    @sFinancialYear = '{3}',   
                        @sAddedRowIds = '{4}', 
                        @sDeletedRowIds = '{5}',
                        @sJsonEntity ='{6}',
                        @lIsNewEntryAdvance ={7};
                        ";


            if (lIsNewEntry)
            {
                oPreProcessedEntity.loadingSheetHead.LsNo = Path.GetRandomFileName().Replace(".", "");


            }
            aTableObjects = new List<LoadingSheetHead>() { oPreProcessedEntity.loadingSheetHead! }.ToArray();
            oSaveSqls.Add("LoadingSheetHead",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(LoadingSheetHead)),
                        aTableObjects,
                        typeof(LoadingSheetHead).GetProperties(), -1)
                    );

           

            aTableObjects = oPreProcessedEntity.loadingSheetDetail.ToArray();
           

            oSaveSqls.Add("LoadingSheetDetail",
                          RafaiWFOrmImplementation.getSaveSql(
                          RafaiWFOrmImplementation.getObjectInfo(typeof(LoadingSheetDetail)),
                          aTableObjects,
                          typeof(LoadingSheetDetail).GetProperties(), oPreProcessedEntity.loadingSheetHead.RowId)
                      );




            sSaveSql = sSaveSql + oSaveSqls["LoadingSheetHead"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["LoadingSheetHead"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["LoadingSheetHead"].UpdateSql;


            sSaveSql = sSaveSql + oSaveSqls["LoadingSheetDetail"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["LoadingSheetDetail"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["LoadingSheetDetail"].UpdateSql;


            

            sPostSaveSql = String.Format(sPostSaveSql,
                    oPreProcessedEntity.loadingSheetHead.RowId, (lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    oPreSaveData["AddedRowIds"], oPreSaveData["DeletedRowIds"],

                    JsonConvert.SerializeObject(oPreProcessedEntity),
                     (lIsNewEntryAdvance ? "1" : "0")

                );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);


            ApiLogService.writeApiLog(LogType.Debug, "savepocEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);
            oRetValue = getEntityGraph(oPreProcessedEntity.loadingSheetHead.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "savepocEntityGraphByOrm() 03", String.Format("Save Done. Row Id, BillReceipt Id are {0} {1}", oRetValue.loadingSheetHead.RowId, oRetValue.loadingSheetHead.LsNo));

            return oRetValue;
        }
        public static ApiOutputWrap GetViewList(string sCreditInvoiceViewListSearchParms, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            Dictionary<string, string>? oCreditInvoiceViewListSearchParms = new Dictionary<string, string>();
            string sUmbrellaSearchText = ""; Boolean lIsShowOpenCreditInvoiceList = false;
            int transportmode = -1;
            int partyrowid = -1;
            DateTime? fromDate = null;
            DateTime? toDate = null;
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            List<CreditRecoveryList> oResult = new List<CreditRecoveryList>();
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();

            try
            {
                oCreditInvoiceViewListSearchParms = JsonConvert.DeserializeObject<Dictionary<string, string>>(sCreditInvoiceViewListSearchParms);
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                ApiLogService.writeApiLog(LogType.Debug, "GetViewList() 01", JsonConvert.SerializeObject(oCreditInvoiceViewListSearchParms));

                sUmbrellaSearchText = oCreditInvoiceViewListSearchParms["sUmbrellaSearchText"];
                if (oCreditInvoiceViewListSearchParms.ContainsKey("TransportMode"))
                {
                    int.TryParse(oCreditInvoiceViewListSearchParms["TransportMode"], out transportmode);
                }
                if (oCreditInvoiceViewListSearchParms.ContainsKey("party"))
                {
                    int.TryParse(oCreditInvoiceViewListSearchParms["party"], out partyrowid);
                }
                if (oCreditInvoiceViewListSearchParms.ContainsKey("fromDate"))
                {
                    DateTime temp;
                    if (DateTime.TryParse(oCreditInvoiceViewListSearchParms["fromDate"], out temp))
                    {
                        fromDate = temp;
                    }
                }
                if (oCreditInvoiceViewListSearchParms.ContainsKey("toDate"))
                {
                    DateTime temp;
                    if (DateTime.TryParse(oCreditInvoiceViewListSearchParms["toDate"], out temp))
                    {
                        toDate = temp;
                    }
                }
                sUmbrellaSearchText = String.IsNullOrWhiteSpace(sUmbrellaSearchText) ? "%" : String.Format("%{0}%", sUmbrellaSearchText);
                lIsShowOpenCreditInvoiceList = Boolean.Parse(oCreditInvoiceViewListSearchParms["lIsShowOpenCreditInvoiceList"]);

                ApiLogService.writeApiLog(LogType.Debug, "GetViewList() 02", String.Format("{0} {1} {2}", oLogisticSessionData.LoginBranch.Code, sUmbrellaSearchText, lIsShowOpenCreditInvoiceList));

                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getCreditRecoveryList", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@nLoginBranch", oLogisticSessionData.LoginBranch.Code);
                        //oSqlCmd.Parameters.AddWithValue("@TransportMode", transportmode);
                        oSqlCmd.Parameters.AddWithValue("@party", partyrowid);
                        oSqlCmd.Parameters.AddWithValue("@fromDate", (object?)fromDate ?? DBNull.Value);
                        oSqlCmd.Parameters.AddWithValue("@toDate", (object?)toDate ?? DBNull.Value);


                        oSqlCmd.Parameters.AddWithValue("@sUmbrellaSearchText", sUmbrellaSearchText);
                        oSqlCmd.Parameters.AddWithValue("@lIsShowOpenCreditInvoiceList", lIsShowOpenCreditInvoiceList);

                        oSqlConn.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(CreditRecoveryList), typeof(CreditRecoveryList).GetProperties(), oSqlReader);
                        oResult = aDataObjects.Cast<CreditRecoveryList>().ToList();
                    }
                }

                oApiOutputWrap.DataOutPackets.Add("CreditInvoiceList", JsonConvert.SerializeObject(oResult));
                ApiLogService.writeApiLog(LogType.Debug, "GetViewList() 03", String.Format("No of CreditInvoice Entries selected {0}", oResult.Count));
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in CreditInvoice API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add("GetViewList", sExceptionMsg);
            }
            return oApiOutputWrap;
        }

    }
}
