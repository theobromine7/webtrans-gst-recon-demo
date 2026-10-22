
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Settlement;
using LogisticsCoreApi.DataServices.Domain;
using LogisticsCoreApi.DomainDesign;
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
using LogisticsCoreApi.DataServices.Contract;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Contract;

namespace LogisticsCoreApi.DataServices.Transactions.Settlement
{
    public class SettlementDataAccess
    {
        public static Dictionary<string, string> getSettlementEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            SettlementEntity oSettlementEntity = new SettlementEntity();

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));

            LogisticSessionData oLogin = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oSettlementEntity = getSettlementEntityGraph(nEntityRowId);
            if (nEntityRowId < 0)
            {
                oSettlementEntity.SettlementHead.financialyer2finyear = Convert.ToInt32(oLogin.FinancialYearObj.Code);
            }

            oRetValue.Add("DropdownBankList", JsonConvert.SerializeObject(getPageBankDropdownLists(oLogin.LoginBranch.Code)));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("SettlementDataEntity", JsonConvert.SerializeObject(oSettlementEntity));
            oRetValue.Add("SettlementDetailEmptyRecord", JsonConvert.SerializeObject(getSettlementDetailEmptyRecord()));
            oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));

            return oRetValue;
        }

        public static List<BankEntity> getPageBankDropdownLists(string LoginBrachID)
        {
            Dictionary<string, List<AppDropdownListElement>> dictionary = new Dictionary<string, List<AppDropdownListElement>>();
            //string[] array = sAppListRefNames.Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);
            List<object> list = new List<object>();
            List<BankEntity> list2 = new List<BankEntity>();
            List<BankEntity> list3 = new List<BankEntity>();
            SqlDataReader sqlDataReader = null;
            try
            {
                using SqlConnection sqlConnection = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn);
                using SqlCommand sqlCommand = new SqlCommand("lgt_sp_SelectCommonBank", sqlConnection);
                sqlCommand.CommandType = CommandType.StoredProcedure;
                sqlCommand.Parameters.AddWithValue("@nTopRows", "200");
                sqlCommand.Parameters.AddWithValue("@sUserSearchText", "%");
                sqlCommand.Parameters.AddWithValue("@sUmbrellaSearchText", "");
                sqlCommand.Parameters.AddWithValue("@sExcludeRowIds", "");
                sqlCommand.Parameters.AddWithValue("@sLoginBranchRowId", LoginBrachID);
                sqlConnection.Open();
                sqlDataReader = sqlCommand.ExecuteReader();
                list = RafaiWFOrmImplementation.getSqlToObject(typeof(BankEntity), typeof(BankEntity).GetProperties(), sqlDataReader);
                sqlDataReader.Close();
                list2 = list.Cast<BankEntity>().ToList();

                list3.Add(new BankEntity
                {
                    Code = -1,
                    Text = "Please Select",

                });

                for (int j = 0; j < list2.Count; j++)
                {
                    BankEntity item = new BankEntity
                    {
                        Code = list2[j].Code,
                        Text = list2[j].Text,

                    };
                    list3.Add(item);
                }


            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getPageDropdownLists()", oException);
            }

            return list3;
        }


        private static SettlementDetail getSettlementDetailEmptyRecord()
        {
            SettlementDetail oRetValue = new SettlementDetail();
            ApiLogService.writeApiLog(LogType.Debug, "getSettlementDetailEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        /* The method gets called (a) Page load method above (b) cancel button from UI (c) post save reload data back to UI */
        private static SettlementEntity getSettlementEntityGraph(int nEntityRowId)
        {
            SettlementEntity oSettlementEntity = new SettlementEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            AppDropdownListElement oAppDropdownList = new AppDropdownListElement();
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = new Dictionary<string, List<AppDropdownListElement>>();

            try
            {
                oSettlementEntity.reasondata = GetReasonData();
                oSettlementEntity.returnreasondata = GetReturnReasonData();


                if (nEntityRowId < 0)
                {

                    oSettlementEntity.SettlementHead = (SettlementHead)RafaiWFOrmImplementation.getNewDataObject(typeof(SettlementHead));
                    oSettlementEntity.SettlementHead.CreateDate = DateTime.Now;
                    oSettlementEntity.SettlementHead.EntryDate = DateTime.Now;
                    oSettlementEntity.SettlementHead.isFinal = 0;
                    oSettlementEntity.SettlementHead.Bank.Code = "";
                    oSettlementEntity.SettlementHead.Bank.Text = "";
                    oSettlementEntity.SettlementHead.settlement_by = 1;


                    /* For building new entity need to fetch own copy of 3 dropdown lists */
                    if (nEntityRowId < 0)
                    {


                        oDropdownListData = UtilityDataAccess.getPageDropdownLists("BILL_RECEIPT_TYPES");
                        oAppDropdownList = UtilityDataAccess.getAppDropdownListElementByRefText(oDropdownListData, "BILL_RECEIPT_TYPES", "CASH");
                        oSettlementEntity.SettlementHead.ModeOfPayment.Code = oAppDropdownList.Code;
                        oSettlementEntity.SettlementHead.ModeOfPayment.Text = oAppDropdownList.Text;


                    }
                    oSettlementEntity.SettlementDetail = new List<SettlementDetail>();
                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getSettlementEntityGraph", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(SettlementHead), typeof(SettlementHead).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                oSettlementEntity.SettlementHead = (SettlementHead)aDataObjects[0];


                                // Read 2nd result i.e. SettlementDetails
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(SettlementDetail), typeof(SettlementDetail).GetProperties(), oSqlReader);
                                oSettlementEntity.SettlementDetail = aDataObjects.Cast<SettlementDetail>().ToList();
                                enrichSettlementBalanceAndOwnership(oSettlementEntity.SettlementDetail, nEntityRowId);
                            }
                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getSettlementEntityGraph()", oException);
            }
            //ApiLogService.writeApiLog(LogType.Debug, "getSettlementEntityGraph() 01", JsonConvert.SerializeObject(oSettlementEntity));
            return oSettlementEntity;
        }

        private static void enrichSettlementBalanceAndOwnership(List<SettlementDetail> details, int settlementHeadId)
        {
            if (details == null || details.Count == 0) return;

            using SqlConnection connection = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn);
            using SqlCommand command = new SqlCommand(@"
                SELECT sd.row_id,
                       CONVERT(float, COALESCE(
                           sd.total_pending_amount,
                           dbo.lgt_fn_challan_lr_pending_amount(
                               sd.challen2challen_head,
                               sd.lr2lr_head,
                               @SettlementHeadId))) AS pending_amount,
                       ISNULL(ch.latest_settlement_no, '') AS latest_settlement_no
                FROM dbo.TBL_SETTLEMENT_DETAIL sd
                LEFT JOIN dbo.TBL_CHALLEN_HEAD_SALES ch ON ch.row_id = sd.challen2challen_head
                WHERE sd.set_for2st_head = @SettlementHeadId;", connection);
            command.Parameters.AddWithValue("@SettlementHeadId", settlementHeadId);
            connection.Open();

            using SqlDataReader reader = command.ExecuteReader();
            Dictionary<int, (double Pending, string Latest)> values = new Dictionary<int, (double, string)>();
            while (reader.Read())
            {
                values[reader.GetInt32(0)] = (
                    reader.IsDBNull(1) ? 0d : Convert.ToDouble(reader.GetValue(1)),
                    reader.IsDBNull(2) ? string.Empty : reader.GetString(2));
            }

            foreach (SettlementDetail detail in details)
            {
                if (values.TryGetValue(detail.RowId, out var value))
                {
                    detail.total_pending_amount = value.Pending;
                    detail.LatestSettlementNo = value.Latest;
                }
            }
        }



        public static Dictionary<string, string> GetTemposheetChallenData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            TemposheetChallenDATAEntity oTemposheetChallenDATAEntity = new TemposheetChallenDATAEntity();

            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            Boolean lApplyDrsSettlementContract = false;

            try
            {


                int TemposheetID = Int32.Parse(oPageDataSpec["TemposheetID"]);
                int LoginID = Int32.Parse(oPageDataSpec["LoginID"]);

                if (TemposheetID != 0)
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_GetTemposheet", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@TemposheetId", TemposheetID);
                            oSqlCmd.Parameters.AddWithValue("@sLoginBranchRowId", LoginID);


                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(ChallenData), typeof(ChallenData).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                oTemposheetChallenDATAEntity.oChallenData = aDataObjects.Cast<ChallenData>().ToList();
                            }
                            else
                            {
                                oTemposheetChallenDATAEntity.oChallenData = new List<ChallenData>();
                            }
                        }
                    }
                }
                /* Pradeep 03-09-2024    
                 * Orginal result of challen data sent to contract module to fill newly added fields hamali, ddr amounts and charge row id 
                 * processed challen data result from contract module is sent to UI to fill grid.  If above SP returns empty result then
                 * contract module is not called so 3 new fields remains null or zero values
                 * Pradeep 10-04-2025 Contract rates for DDR & Hamali for DRS based settlement applied as per app var and FRT amount
                */
                lApplyDrsSettlementContract = ContractDataAccess.isApplyContractToDrsSettlement(TemposheetID);
                if ((lApplyDrsSettlementContract) && (oTemposheetChallenDATAEntity.oChallenData.Count > 0))
                {
                    List<ChallenData> aAppliedChallenData = ContractDataAccess.getDrsSettlementContractChargesMain(TemposheetID, LoginID, oTemposheetChallenDATAEntity.oChallenData!);
                    oTemposheetChallenDATAEntity.oChallenData = aAppliedChallenData;
                    ApiLogService.writeApiLog(LogType.Debug, "GetTemposheetChallenData() 01",
                        String.Format("Parameters to API {0} {1} Contract module is called {2}",
                        TemposheetID, LoginID, oTemposheetChallenDATAEntity.oChallenData.Count));
                }
                else
                {
                    ApiLogService.writeApiLog(LogType.Debug, "GetTemposheetChallenData() 02",
                        String.Format("Parameters to API {0} {1} {2} Contract module is NOT called {3}",
                        lApplyDrsSettlementContract, TemposheetID, LoginID, oTemposheetChallenDATAEntity.oChallenData.Count));
                }
                oRetValue.Add("TemposheetChallenData", JsonConvert.SerializeObject(oTemposheetChallenDATAEntity));

            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in GetTemposheetChallenData()", oException);
            }

            return oRetValue;
        }

        public static Dictionary<string, string> getGCChallenData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            GCChallenDATAEntity oGCChallenDATAEntity = new GCChallenDATAEntity();

            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            try
            {


                string ChallenID = Convert.ToString(oPageDataSpec["ChallenID"]);
                int LoginID = Int32.Parse(oPageDataSpec["LoginID"]);

                if (ChallenID != "")
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_SelectChallenHeadLRForSettlement", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@sChallenID", ChallenID);
                            oSqlCmd.Parameters.AddWithValue("@sLoginBranchRowId", LoginID);


                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(GCChallenData), typeof(GCChallenData).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {


                                oGCChallenDATAEntity.oGCChallenData = aDataObjects.Cast<GCChallenData>().ToList();




                            }


                        }
                    }
                }

                oRetValue.Add("GCChallenData", JsonConvert.SerializeObject(oGCChallenDATAEntity));
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in GetGCChallenData()", oException);
            }

            return oRetValue;
        }

        public static List<ReasonData> GetReturnReasonData()
        {
            List<ReasonData> oReasonData = new List<ReasonData>();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            try
            {


                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_GetReturnReason", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;


                        oSqlConn.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();


                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(ReasonData), typeof(ReasonData).GetProperties(), oSqlReader);
                        if (aDataObjects.Count > 0)
                        {


                            oReasonData = aDataObjects.Cast<ReasonData>().ToList();

                        }


                    }
                }

            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in GetReturnReasonData()", oException);
            }
            return oReasonData;
        }

        public static List<ReasonData> GetReasonData()
        {
            List<ReasonData> oReasonData = new List<ReasonData>();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            try
            {


                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_GetReason", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;


                        oSqlConn.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();


                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(ReasonData), typeof(ReasonData).GetProperties(), oSqlReader);
                        if (aDataObjects.Count > 0)
                        {


                            oReasonData = aDataObjects.Cast<ReasonData>().ToList();

                        }


                    }
                }

            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in GetReasonData()", oException);
            }
            return oReasonData;
        }

        private static Dictionary<string, string> managePreSaveSettlementData(SettlementEntity oUserEntrySettlementEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            List<string> aNonFinalRecords = new List<string>();

            SettlementHead oSettlementHead = oUserEntrySettlementEntity.SettlementHead!;
            double? dWeigtht = 0;
            string sLRLastStatusIDs = "", sDeletedGcRowIds = "", sAddedGCRowIds = "", sNonFinalLr = "",
            sDeletedChargesRowIds = "";

            //ApiLogService.writeApiLog(LogType.Debug, "managePreSaveSettlementData() 01",
            //    String.Format("{0} {1}", oSettlementcallenHead.DataState.DBAction, JsonConvert.SerializeObject(oSettlementcallenHead.LhsNoToLink)));

            // Settlement can be added to LHS only during new Settlement save else ignore value from UI by sending Lhs head row id = -1
            //oRetValues.Add("LhsHeadRowId", ((oSettlementcallenHead.DataState.DBAction == DBActionState.Create) ? oSettlementcallenHead.LhsNoToLink.Code! : "-1"));

            // Update manual fields 1st create specific 
            if (oSettlementHead.DataState.DBAction == DBActionState.Create)
            {
                // Pradeep 12-Jan-2024 Now one time script will migrate all branches at go live
                // migrateBranchToNewSettlementIdScheme(oLogisticSessionData); 

                oSettlementHead.CreatedByBranch.Code = oLogisticSessionData.LoginBranch.Code;

                oSettlementHead.CreatedByUser.Code = oLogisticSessionData.LoginUser.Code;
                oSettlementHead.CreatedForAccount.Code = oLogisticSessionData.LoginAccount.Code;
                oSettlementHead.CreatedByDept.Code = oLogisticSessionData.LoginDept.Code;
            }


            oSettlementHead.DataState.DBAction = (oSettlementHead.DataState.DBAction == DBActionState.Create) ? oSettlementHead.DataState.DBAction : DBActionState.Update;

            // get added and deleted GC nos as comma seprated list
            List<string> aLRLastStatusIDs = new List<string>(); List<string> aDeletedGcRowIds = new List<string>();
            List<string> aAddedGCRowIds = new List<string>();
            List<string> aDeletedChargesRowIds = new List<string>();

            AppDropdownListElement oAppDropdownList = new AppDropdownListElement();
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = new Dictionary<string, List<AppDropdownListElement>>();


            oDropdownListData = UtilityDataAccess.getPageDropdownLists("BILL_RECEIPT_TYPES");
            oAppDropdownList = UtilityDataAccess.getAppDropdownListElementByRefText(oDropdownListData, "BILL_RECEIPT_TYPES", "CREDIT");
            foreach (SettlementDetail oSettDetail1 in oUserEntrySettlementEntity.SettlementDetail)
            {
                if (oSettDetail1.RowId > 0 && oSettDetail1.IsFinal == 0)
                {



                    aNonFinalRecords.Add(oSettDetail1.RowId.ToString()!);

                    //aLRLastStatusIDs.Add(oSettDetail.last_lr_ops_status2app_elm.ToString()!);
                }
            }
            foreach (SettlementDetail oSettDetail in oUserEntrySettlementEntity.SettlementDetail)
            {
                if (oSettDetail.DataState.DBAction == DBActionState.Delete)
                {


                    if (aDeletedGcRowIds.IndexOf(oSettDetail.challen2challen_head.ToString()) < 0)
                    {
                        aDeletedGcRowIds.Add(oSettDetail.challen2challen_head.ToString()!);
                    }
                    //aLRLastStatusIDs.Add(oSettDetail.last_lr_ops_status2app_elm.ToString()!);
                }
                if (oSettDetail.DataState.DBAction == DBActionState.Create)
                {
                    if (oAppDropdownList.Code != oSettDetail.ModeOfPayment.Code)
                    {
                        if (aAddedGCRowIds.IndexOf(oSettDetail.challen2challen_head.ToString()) < 0)
                        {
                            aAddedGCRowIds.Add(oSettDetail.challen2challen_head.ToString()!);
                        }
                    }

                }
                if (oSettDetail.DataState.DBAction == DBActionState.Read)
                {
                    oSettDetail.DataState.DBAction = DBActionState.Update;

                }
            }


            //sLRLastStatusIDs = string.Join(",", aLRLastStatusIDs.ToArray());
            sDeletedGcRowIds = string.Join(",", aDeletedGcRowIds.ToArray());
            sNonFinalLr = string.Join(",", aNonFinalRecords.ToArray());

            sAddedGCRowIds = string.Join(",", aAddedGCRowIds.ToArray());
            sDeletedChargesRowIds = string.Join(",", aDeletedChargesRowIds.ToArray());

            //oRetValues.Add("LRLastStatusIDs", sLRLastStatusIDs);
            oRetValues.Add("DeletedGcRowIds", sDeletedGcRowIds);
            oRetValues.Add("AddedGCRowIds", sAddedGCRowIds);

            if (oUserEntrySettlementEntity.SettlementHead.settlement_by == 1 && oUserEntrySettlementEntity.SettlementHead.RowId < 1)
            {
                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_SP_CheckTemposheetAlredyInUsed", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@TemposheetNo", oUserEntrySettlementEntity.SettlementHead.Temposheet.Code);

                        try
                        {
                            oSqlConn.Open();

                            using (SqlDataReader reader = oSqlCmd.ExecuteReader())
                            {
                                List<string> usedLRs = new List<string>();


                                while (reader.Read())
                                {
                                    string lrNo = reader["temposheet_no"]?.ToString();

                                    if (!string.IsNullOrEmpty(lrNo))
                                    {
                                        usedLRs.Add(lrNo);
                                    }
                                }

                                if (usedLRs.Any())
                                {


                                    string resultMessage =
                                           "This Temposheet : " + string.Join(", ", usedLRs) + " are already Settled";

                                    oRetValues["LRAlreadyUsedError"] = resultMessage;
                                    return oRetValues;
                                }
                            }
                        }
                        catch (SqlException ex)
                        {
                            throw new Exception("Unexpected SQL error during Temposheet check: " + ex.Message);
                        }
                    }
                }
            }

            if (!string.IsNullOrWhiteSpace(sNonFinalLr))
            {
                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_SP_CheckSettlementDetailIsFinal", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@DetailRowIds", sNonFinalLr);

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


                                    string resultMessage =
                                           "These LR(s) : " + string.Join(", ", usedLRs) + " are already Final From Other User please Refresh page";

                                    oRetValues["LRAlreadyFinal"] = resultMessage;
                                    return oRetValues;
                                }
                            }
                        }
                        catch (SqlException ex)
                        {
                            throw new Exception("Unexpected SQL error during LR Status Check: " + ex.Message);
                        }
                    }
                }
            }


            return oRetValues;
        }


        public static ApiOutputWrap saveSettlementEntityGraphMain(string sUserEntrySettlementEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveSettlementData = new Dictionary<string, string>();

            SettlementEntity? oUserEntrySettlementEntity = null;
            SettlementEntity? oSavedSettlementEntity = null;
            string sStatusMsg = "";
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewSettlementEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntrySettlementEntity = JsonConvert.DeserializeObject<SettlementEntity>(sUserEntrySettlementEntityGraph);
                lIsNewSettlementEntry = (oUserEntrySettlementEntity.SettlementHead.DataState.DBAction == DBActionState.Create) ? true : false;

                //Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  



                sStatusMsg = (oUserEntrySettlementEntity.SettlementHead.DataState.DBAction == DBActionState.Create) ?
                    "New Settlement Invoice Entry created successfully with Settlement Invoice as '{0}'." : "Existing Settlement Invoice Entry with Id '{0}' saved successfully.";

                oPreSaveSettlementData = managePreSaveSettlementData(oUserEntrySettlementEntity!, oLogisticSessionData);
                if (oPreSaveSettlementData.ContainsKey("LRAlreadyUsedError"))
                {
                    oRetData.Add("StatusMsg", oPreSaveSettlementData["LRAlreadyUsedError"]);
                    return new ApiOutputWrap() { Result = -1, ErrorMsg = oPreSaveSettlementData["LRAlreadyUsedError"], DataOutPackets = oRetData };
                }
                if (oPreSaveSettlementData.ContainsKey("LRAlreadyFinal"))
                {
                    oRetData.Add("StatusMsg", oPreSaveSettlementData["LRAlreadyFinal"]);
                    return new ApiOutputWrap() { Result = -1, ErrorMsg = oPreSaveSettlementData["LRAlreadyFinal"], DataOutPackets = oRetData };
                }

                oSavedSettlementEntity = saveSettlementEntityGraphByOrm(oUserEntrySettlementEntity!, oPreSaveSettlementData, oLogisticSessionData);

                oRetData.Add("DocRowId", String.Format("{0}", oSavedSettlementEntity.SettlementHead.RowId));
                oRetData.Add("DocEntityId", String.Format("{0}", oSavedSettlementEntity.SettlementHead.SettlementNo));
                oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedSettlementEntity.SettlementHead.SettlementNo!));

                if (lIsNewSettlementEntry)
                {
                    oRetData.Add("DataEntity", JsonConvert.SerializeObject(getSettlementEntityGraph(-1)));
                }
                else
                {
                    oRetData.Add("DataEntity", JsonConvert.SerializeObject(getSettlementEntityGraph(oSavedSettlementEntity.SettlementHead.RowId)));
                }
                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };

            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** saveSettlementEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("saveSettlementEntityGraphMain()", oException);
            }
            return oRetResponse;
        }

        private static SettlementEntity saveSettlementEntityGraphByOrm(SettlementEntity oPreProcessedSettlementEntity, Dictionary<string, string> oPreSaveSettlementData, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewSettlementEntry = (oPreProcessedSettlementEntity.SettlementHead.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear = oLogisticSessionData.FinancialYearObj.Text.Substring(oLogisticSessionData.FinancialYearObj.Text.Length - 2);

            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "Settlement Save Block");

            object[] aTableObjects = { };
            SettlementEntity oRetValue = new SettlementEntity();

            ApiLogService.writeApiLog(LogType.Debug, "saveSettlementEntityGraphByOrm() 01", String.Format("Saved Begin. Settlement Entry mode is '{0}'", oPreProcessedSettlementEntity.SettlementHead.DataState.DBAction));

            /* Name the save block for expection error handling, declare and pre not needed in Settlement */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "Settlement Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            sPostSaveSql = @"
            exec lgt_sp_postSaveSettlementEntity 
                @settHead = {0},
                @LoginBranchID = {1},
                @LoginAccountID = {2},
                @LoginUserID = '{3}',   
                @LoginDeptID = '{4}', 
                @isNew = {5},
                @sDeletedGcRowIds = '{6}',
                @sAddedGCRowIds = '{7}',
                @finYearID ={8},
                @LoginGodownId={9}";





            if (lIsNewSettlementEntry)
            {
                oPreProcessedSettlementEntity.SettlementHead.SettlementNo = Path.GetRandomFileName().Replace(".", "");//GetSettlementNumber(Convert.ToString(oLogisticSessionData.LoginBranch.Code));//Path.GetRandomFileName().Replace(".", "");
            }

            aTableObjects = new List<SettlementHead>() { oPreProcessedSettlementEntity.SettlementHead! }.ToArray();
            oSaveSqls.Add("SettlementHead",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(SettlementHead)),
                        aTableObjects,
                        typeof(SettlementHead).GetProperties(), -1)
                    );



            aTableObjects = oPreProcessedSettlementEntity.SettlementDetail.ToArray();
            oSaveSqls.Add("SettlementDetail",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(SettlementDetail)),
                        aTableObjects,
                        typeof(SettlementDetail).GetProperties(), oPreProcessedSettlementEntity.SettlementHead.RowId)
                    );



            sSaveSql = sSaveSql + oSaveSqls["SettlementHead"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["SettlementHead"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["SettlementHead"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["SettlementDetail"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["SettlementDetail"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["SettlementDetail"].UpdateSql;





            sPostSaveSql = String.Format(sPostSaveSql, oPreProcessedSettlementEntity.SettlementHead.RowId,
                  oLogisticSessionData.LoginBranch.Code, oLogisticSessionData.LoginAccount.Code,
                  oLogisticSessionData.LoginUser.Code, oLogisticSessionData.LoginDept.Code,
                  (@lIsNewSettlementEntry ? "1" : "0"), oPreSaveSettlementData["DeletedGcRowIds"], oPreSaveSettlementData["AddedGCRowIds"],
                  oLogisticSessionData.FinancialYearObj.Code, oLogisticSessionData.LoginGodown.Code
              );


            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);

            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "saveSettlementEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);

            //SettlementHead ch = new SettlementHead();
            //ch.RowId = oPreProcessedSettlementEntity.SettlementHead.RowId;
            //ch.SettlementNo = oPreProcessedSettlementEntity.SettlementHead.SettlementNo;
            //oRetValue.SettlementHead = ch;

            oRetValue = getSettlementEntityGraph(oPreProcessedSettlementEntity.SettlementHead.RowId);
            ApiLogService.writeApiLog(LogType.Debug, "saveSettlementEntityGraphByOrm() 03", String.Format("Save Done. Row Id, Gdm Id are {0} {1}", oRetValue.SettlementHead.RowId, oRetValue.SettlementHead.SettlementNo));
            return oRetValue;
        }




    }
}
