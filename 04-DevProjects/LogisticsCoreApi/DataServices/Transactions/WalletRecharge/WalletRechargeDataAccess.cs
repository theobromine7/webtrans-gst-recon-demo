using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.CashMemo;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.WalletRecharge;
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
using System.Data;
using System.Security;
using System.Text;
using UPI_API_INTEGRATION;
namespace LogisticsCoreApi.DataServices.Transactions
{
    public class WalletRechargeDataAccess
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int oEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);
            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            WalletRechargeEntity oEntity = new WalletRechargeEntity();
            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oEntity = getEntityGraph(oEntityRowId);
            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
            return oRetValue;
        }
        public static ApiOutputWrap getEntityGraph(string oEntityRowId, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            int nEntityRowId;

            try
            {
                int.TryParse(oEntityRowId, out nEntityRowId);
                WalletRechargeEntity oEntity = getEntityGraph(nEntityRowId);
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }
            catch (Exception oException)
            {
                string oErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "*Charge Head saveEntityGraphMain() Exception Info *", oException.Message);
                oRetData.Add("StatusMsg", String.Format(oErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = oErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("Charge Head saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }
        private static WalletRechargeEntity getEntityGraph(int oEntityRowId)
        {
            WalletRechargeEntity oEntity = new WalletRechargeEntity();
            List<object> oDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;

            try
            {
                if (oEntityRowId < 0)
                {
                    oEntity.walletRechargeHead = (WalletRechargeHeadModel)RafaiWFOrmImplementation.getNewDataObject(typeof(WalletRechargeHeadModel));
                    oEntity.walletRechargeHead.DataState.DBAction = DBActionState.Create;
                    //    oEntity.walletRechargeHead.CreateDate = DateTime.Now;
                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand userSqlCmd = new SqlCommand("lgt_sp_getEntityGraphWalletRecharge", oSqlConn))
                        {
                            userSqlCmd.CommandType = CommandType.StoredProcedure;
                            userSqlCmd.Parameters.AddWithValue("@nEntityRowId", oEntityRowId);
                            oSqlConn.Open();
                            oSqlReader = userSqlCmd.ExecuteReader();
                            oDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(WalletRechargeHeadModel), typeof(WalletRechargeHeadModel).GetProperties(), oSqlReader);

                            if (oDataObjects.Count > 0)
                            {
                                oEntity.walletRechargeHead = (WalletRechargeHeadModel)oDataObjects[0];
                                oEntity.walletRechargeHead.DataState.DBAction = DBActionState.Update;
                            }
                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getEntityGraph()", oException);
            }

            return oEntity;
        }
        public static string BuildUPIXml(CashCallenHeadSales cashHead, LogisticSessionData session, bool isEdit = false)
        {
            var sb = new StringBuilder();

            // 🔹 Main section: VMASTERINSERT or VMASTERUPDATE
            sb.Append(isEdit ? "<VMASTERUPDATE>" : "<VMASTERINSERT>");

            sb.AppendFormat("<row_id>{0}</row_id>", cashHead.RowId);
            sb.AppendFormat("<is_edit>{0}</is_edit>", isEdit ? 1 : 0);

            sb.AppendFormat("<vch_remarks>{0}</vch_remarks>", SecurityElement.Escape(cashHead.Remarks ?? ""));
            sb.AppendFormat("<doc_num>{0}</doc_num>", SecurityElement.Escape(cashHead.InvoiceNo ?? ""));
            sb.AppendFormat("<vch_date>{0:yyyy-MM-dd}</vch_date>", cashHead.EntryDate);

            sb.AppendFormat("<VCH_BELONGS2FIN_YEAR>{0}</VCH_BELONGS2FIN_YEAR>", session.FinancialYear);
            sb.AppendFormat("<VCH_CREATEDBY2USER>{0}</VCH_CREATEDBY2USER>", session.LoginUser);
            sb.AppendFormat("<VCH_CREATEDFOR2BUS_ACC>{0}</VCH_CREATEDFOR2BUS_ACC>", session.LoginDept);
            sb.AppendFormat("<VMASTER2BUSDEPT>{0}</VMASTER2BUSDEPT>", session.LoginDept);
            sb.AppendFormat("<VMASTER2BRANCH>{0}</VMASTER2BRANCH>", session.LoginBranch);

            // 🔹 Voucher and status info (using ACTIVE = 122 as default)
            sb.AppendFormat("<VCH_STATUS2APP_ELM>{0}</VCH_STATUS2APP_ELM>", 122);
            sb.AppendFormat("<VMASTER2VOUCHERTYPE>{0}</VMASTER2VOUCHERTYPE>", 1);

            sb.Append(isEdit ? "</VMASTERUPDATE>" : "</VMASTERINSERT>");

            // 🔹 Payment details (BILLCHALLEN_DET section)
            sb.Append("<BILLCHALLEN_DET>");

            double totalAmt = cashHead.TotalAmount ?? 0;
            double tds = cashHead.TDS ?? 0;
            double received = cashHead.Total_Received_Amount ?? 0;
            double deduction = cashHead.Deduction ?? 0;

            sb.AppendFormat("<AMOUNT>{0}</AMOUNT>", totalAmt);
            sb.Append("<BALANCE>0</BALANCE>");
            sb.AppendFormat("<TDS>{0}</TDS>", tds);
            sb.AppendFormat("<RECD_AMT>{0}</RECD_AMT>", received);
            sb.AppendFormat("<EXCESS_AMT>{0}</EXCESS_AMT>", 0);
            sb.Append("<BILL_CHAL_DET2BILL_RECEIPT></BILL_CHAL_DET2BILL_RECEIPT>");
            sb.Append("</BILLCHALLEN_DET>");

            // 🔹 Optional: Mode of payment, Transaction info (for UPI, Cheque, etc.)
            if (cashHead.ModeOfPayment != null)
                sb.AppendFormat("<RECEIPT_MODE>{0}</RECEIPT_MODE>", SecurityElement.Escape(cashHead.ModeOfPayment.Code ?? ""));

            if (!string.IsNullOrEmpty(cashHead.TransactionID))
                sb.AppendFormat("<TRANSACTION_ID>{0}</TRANSACTION_ID>", SecurityElement.Escape(cashHead.TransactionID));

            if (cashHead.TransactionDate != null)
                sb.AppendFormat("<TRANSACTION_DATE>{0:yyyy-MM-dd}</TRANSACTION_DATE>", cashHead.TransactionDate);

            if (cashHead.Bank != null)
                sb.AppendFormat("<BANK_LEDGER>{0}</BANK_LEDGER>", cashHead.Bank.Code);

            return sb.ToString();
        }

        public static string BuildUPIXml(WalletRechargeHeadModel cashHead)
        {
            StringBuilder sb = new StringBuilder();

            double amount = cashHead.Amount ?? 0;

            sb.Append("<VMASTERINSERT>");

            sb.Append("<IS_EDIT>0</IS_EDIT>");

            sb.AppendFormat("<DOC_NUM>{0}</DOC_NUM>",
                SecurityElement.Escape(cashHead.TransactionId ?? ""));

            sb.AppendFormat("<VCH_DATE>{0:dd/MM/yyyy}</VCH_DATE>",
                cashHead.CreateOn ?? DateTime.Now);

            sb.AppendFormat("<VCH_CREATEDBY2USER>{0}</VCH_CREATEDBY2USER>",
                SecurityElement.Escape(cashHead.CreatedBy ?? ""));

            sb.AppendFormat("<VMASTER2BUSDEPT>{0}</VMASTER2BUSDEPT>",
                SecurityElement.Escape(cashHead.CreatedBy ?? ""));

            sb.Append("<VCH_STATUS2APP_ELM>268435547</VCH_STATUS2APP_ELM>");
            sb.Append("<VMASTER2VOUCHERTYPE>268435456</VMASTER2VOUCHERTYPE>");
            sb.Append("<VCH_DOC_TYPE2APP_ELM>268435779</VCH_DOC_TYPE2APP_ELM>");

            sb.Append("</VMASTERINSERT>");

            // Debit entry
            sb.Append("<VDETAILINSERT>");
            sb.AppendFormat("<AMOUNT>{0}</AMOUNT>", amount);
            sb.Append("<VOUCHERDETAIL2LEDGERS>268454872</VOUCHERDETAIL2LEDGERS>");
            sb.Append("<VCH_AMT_TYPE2APP_ELM>268435634</VCH_AMT_TYPE2APP_ELM>");
            sb.Append("</VDETAILINSERT>");

            // Credit entry
            sb.Append("<VDETAILINSERT>");
            sb.AppendFormat("<AMOUNT>{0}</AMOUNT>", amount);
            sb.Append("<VOUCHERDETAIL2LEDGERS>268453232</VOUCHERDETAIL2LEDGERS>");
            sb.Append("<VCH_AMT_TYPE2APP_ELM>268435687</VCH_AMT_TYPE2APP_ELM>");
            sb.Append("</VDETAILINSERT>");

            // Wallet recharge details
            sb.Append("<BILLCHALLEN_DET>");
            sb.AppendFormat("<AMOUNT>{0}</AMOUNT>", amount);
            sb.Append("<BALANCE>0</BALANCE>");
            sb.Append("<TDS>0</TDS>");
            sb.AppendFormat("<RECD_AMT>{0}</RECD_AMT>", amount);
            sb.Append("<EXCESS_AMT>0</EXCESS_AMT>");
            sb.Append("<BILL_CHAL_DET2BILL_RECEIPT></BILL_CHAL_DET2BILL_RECEIPT>");
            sb.Append("</BILLCHALLEN_DET>");

            return sb.ToString();
        }
        public static ApiOutputWrap saveEntityGraphMain(string oEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();
            WalletRechargeEntity? oEntryEntity = null;
            WalletRechargeEntity? oSavedEntity = null;
            string oStatusMsg = "";
            Boolean lIsNewEntry = false;

            try
            {
                oEntryEntity = JsonConvert.DeserializeObject<WalletRechargeEntity>(oEntryEntityGraph);
                lIsNewEntry = (oEntryEntity.walletRechargeHead.DataState.DBAction == DBActionState.Create) ? true : false;

                oRetResponse = managePreSaveValidations(oEntryEntity, lIsNewEntry, oCoreSessionData);

                if (oRetResponse.Result == 1)
                {
                    oStatusMsg = (oEntryEntity.walletRechargeHead.DataState.DBAction == DBActionState.Create) ?
                        "New Charge Head Entry created successfully with Id. as '{0}'." : "Existing Charge Head with ID '{0}' updated successfully.";

                    oPreSaveData = managePreSaveData(oEntryEntity!, oCoreSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oEntryEntity!, oPreSaveData, oCoreSessionData);
                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.walletRechargeHead.RowId));

                    oRetData.Add("StatusMsg", String.Format(oStatusMsg, oSavedEntity.walletRechargeHead.TransactionId!));

                    //if (lIsNewEntry)
                    //{
                    //    oRetData.Add("DataEntity", JsonConvert.SerializeObject(getEntityGraph(-1)));
                    //}
                    //else
                    //{
                    //    oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedEntity));
                    //}
                    UPI_CALL uPI_CALL = new UPI_CALL();

                    if (lIsNewEntry)
                    {
                        string upiXml = BuildUPIXml(oSavedEntity.walletRechargeHead);

                        if ((oSavedEntity.walletRechargeHead.PaymentMode.Text.ToUpper() == "UPI"
                            || oSavedEntity.walletRechargeHead.PaymentMode.Text.ToUpper() == "UPI CREDIT")
                           )
                        {
                            uPI_CALL.GenerateNewQR(
                                oSavedEntity.walletRechargeHead.TransactionId,
                                oSavedEntity.walletRechargeHead.Amount ?? 0,
                                oSavedEntity.walletRechargeHead.RowId,
                                122,
                                upiXml
                            );
                        }

                        oRetData.Add("DataEntity", JsonConvert.SerializeObject(getEntityGraph(-1)));
                    }
                    else
                    {
                        oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedEntity));
                    }

                    oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };

                }
                else
                {
                    oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = oRetResponse.ErrorMsg, DataOutPackets = oRetData };
                }

            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "* Charge Head saveEntityGraphMain() Exception Info *", oException.Message);
                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("Charge Head saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }
        private static ApiOutputWrap managePreSaveValidations(WalletRechargeEntity oEntryEntity, Boolean lIsNewEntity, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() };
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            try
            {
                string jsonString = JsonConvert.SerializeObject(oEntryEntity);

                using (SqlConnection con = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))

                using (SqlCommand cmd = new SqlCommand("lgt_sp_PreSave_Validation_WalletRecharge", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.Add("@JsonData", SqlDbType.NVarChar).Value = jsonString;

                    con.Open();

                    using (SqlDataReader dr = cmd.ExecuteReader())
                    {
                        if (dr.Read())
                        {
                            int isValid = Convert.ToInt32(dr["IsValid"]);
                            string message = Convert.ToString(dr["Message"]);

                            if (isValid == 0)
                            {
                                // Validation failed
                                oRetResponse.Result = -1;
                                oRetResponse.ErrorMsg = message;
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                string sErrorMsg = ex.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** managePreSaveValidations() Exception Info **", ex.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", ex.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("managePreSaveValidations()", ex);
            }

            return oRetResponse;
        }
        private static Dictionary<string, string> managePreSaveData(WalletRechargeEntity oEntryEntity, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            WalletRechargeHeadModel hsnhead = oEntryEntity.walletRechargeHead!;

            List<string> oAddedRowIds = new List<string>();
            List<string> oDeletedRowIds = new List<string>();

            if (hsnhead.DataState.DBAction == DBActionState.Create)
            {

            }

            string AddedIssueRowIds = string.Join(",", oAddedRowIds.ToArray());
            string DeletedIssueRowIds = string.Join(",", oDeletedRowIds.ToArray());
            oRetValues.Add("AddedRowIds", AddedIssueRowIds);
            oRetValues.Add("DeletedRowIds", DeletedIssueRowIds);
            return oRetValues;
        }
        //public object GenerateWalletQR(dynamic SearchParms)
        //{
        //    string amount = SearchParms.Amount;
        //    string upiId = "adeebs850-1@okicici";

        //    string transactionId = "WAL" + DateTime.Now.ToString("yyyyMMddHHmmss");

        //    string qrString =
        //        $"upi://pay?pa={upiId}&pn=WalletRecharge&am={amount}&tr={transactionId}&cu=INR";

        //    var result = new
        //    {
        //        transaction_id = transactionId,
        //        qr_string = qrString,
        //        status = "PENDING"
        //    };

        //    return result;
        //}

        //public static ApiOutputWrap CheckPaymentStatus(object SearchParms, CoreSessionData oCoreSessionData)
        //{
        //    ApiOutputWrap oRetResponse = new ApiOutputWrap();
        //    Dictionary<string, string> oRetData = new Dictionary<string, string>();
        //    LogisticSessionData oLogisticSessionData = new LogisticSessionData();

        //    try
        //    {
        //        // Retrieve session
        //        oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

        //        // Convert request
        //        var searchParmsJson = SearchParms.ToString();
        //        var searchParms = JsonConvert.DeserializeObject<Dictionary<string, string>>(searchParmsJson);

        //        // Get TransactionId safely
        //        string transactionId = "";

        //        if (searchParms.ContainsKey("TransactionId"))
        //        {
        //            transactionId = searchParms["TransactionId"];
        //        }

        //        if (string.IsNullOrEmpty(transactionId))
        //        {
        //            oRetData["StatusMsg"] = "TransactionId is missing.";
        //        }
        //        else
        //        {
        //            // Call UPI API
        //            UPI_CALL uPI_CALL = new UPI_CALL();

        //            string paymentStatus = uPI_CALL.CheckPaymentStatus(transactionId);

        //            ApiLogService.writeApiLog(LogType.Debug, "PaymentStatus", paymentStatus);

        //            if (!string.IsNullOrEmpty(paymentStatus))
        //            {
        //                paymentStatus = paymentStatus.ToUpper();

        //                switch (paymentStatus)
        //                {
        //                    case "COMPLETED":
        //                        oRetData["StatusMsg"] = "COMPLETED";
        //                        break;

        //                    case "PENDING":
        //                        oRetData["StatusMsg"] = "PENDING";
        //                        break;

        //                    case "FAILED":
        //                        oRetData["StatusMsg"] = "FAILED";
        //                        break;

        //                    case "CANCELLED":
        //                        oRetData["StatusMsg"] = "CANCELLED";
        //                        break;

        //                    case "NO_RESPONSE":
        //                        oRetData["StatusMsg"] = "NO_RESPONSE";
        //                        break;

        //                    default:
        //                        oRetData["StatusMsg"] = paymentStatus;
        //                        break;
        //                }
        //            }
        //            else
        //            {
        //                oRetData["StatusMsg"] = "NO_RESPONSE";
        //            }
        //        }

        //        oRetResponse = new ApiOutputWrap()
        //        {
        //            Result = 1,
        //            ErrorMsg = "",
        //            DataOutPackets = oRetData
        //        };
        //    }
        //    catch (Exception oException)
        //    {
        //        string sErrorMsg = oException.Message;

        //        ApiLogService.writeExceptionApiLog("CheckPaymentStatus()", oException);

        //        oRetData["StatusMsg"] = "Error: " + sErrorMsg;

        //        oRetResponse = new ApiOutputWrap()
        //        {
        //            Result = -1,
        //            ErrorMsg = sErrorMsg,
        //            DataOutPackets = oRetData
        //        };
        //    }

        //    return oRetResponse;
        //}
        public static ApiOutputWrap CheckPaymentStatus(object SearchParms, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            bool lIsNewCashEntry = true;

            try
            {
                // Retrieve logistic session
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);
                var searchParmsJson = SearchParms.ToString();
                var searchParms = JsonConvert.DeserializeObject<Dictionary<string, string>>(searchParmsJson);
                string transactionId = searchParms["TransactionId"];
                if (lIsNewCashEntry)
                {
                    UPI_CALL uPI_CALL = new UPI_CALL();
                    string paymentStatus = uPI_CALL.CheckPaymentStatus(transactionId); // now returns string

                    switch (paymentStatus?.ToUpper())
                    {
                        case "COMPLETED":
                            oRetData["StatusMsg"] = "COMPLETED";
                            break;

                        case "pending":
                            oRetData["StatusMsg"] = "pending";
                            break;

                        case "CANCELLED":
                            oRetData["StatusMsg"] = "CANCELLED";
                            break;

                        case "FAILED":
                            oRetData["StatusMsg"] = "FAILED";
                            break;

                        case "NO_RESPONSE":
                            oRetData["StatusMsg"] = "NO_RESPONSE";
                            break;

                        default:
                            oRetData["StatusMsg"] = $"{paymentStatus}";
                            break;
                    }
                }
                else
                {
                    oRetData["StatusMsg"] = "ℹ️ Existing cash entry — no QR check needed.";
                }

                oRetResponse = new ApiOutputWrap()
                {
                    Result = 1,
                    ErrorMsg = "",
                    DataOutPackets = oRetData
                };
            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** CheckPaymentStatus() Exception Info **", oException.Message);

                oRetData["StatusMsg"] = $"Error: {sErrorMsg}";
                oRetResponse = new ApiOutputWrap()
                {
                    Result = -1,
                    ErrorMsg = sErrorMsg,
                    DataOutPackets = oRetData
                };
                ApiLogService.writeExceptionApiLog("CheckPaymentStatus()", oException);
            }

            return oRetResponse;
        }


        public static Dictionary<string, string> getQRStringData(string sSearchParms, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string>? oSearchParms = new Dictionary<string, string>();
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            List<Dictionary<string, object>> aResult = new List<Dictionary<string, object>>();

            try
            {
                // Deserialize search params (should contain transactionId)
                oSearchParms = JsonConvert.DeserializeObject<Dictionary<string, string>>(sSearchParms);
                string sTransactionId = oSearchParms.ContainsKey("transactionId") ? oSearchParms["transactionId"] : "";

                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);
                ApiLogService.writeApiLog(LogType.Debug, "getQRStringData() 01", JsonConvert.SerializeObject(oSearchParms));

                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_showqrstringWallet", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.CommandTimeout = 300;
                        oSqlCmd.Parameters.AddWithValue("@transctionid", sTransactionId);

                        oSqlConn.Open();
                        using (SqlDataReader reader = oSqlCmd.ExecuteReader())
                        {
                            while (reader.Read())
                            {
                                var row = new Dictionary<string, object>();
                                for (int i = 0; i < reader.FieldCount; i++)
                                {
                                    row[reader.GetName(i)] = reader.GetValue(i);
                                }
                                aResult.Add(row);
                            }
                        }
                    }
                }

                // Convert to JSON
                // Convert to JSON
                string sResultJson = JsonConvert.SerializeObject(aResult);
                oRetValue.Add("QRResult", sResultJson);

                ApiLogService.writeApiLog(LogType.Debug, "getQRStringData() 02", "Data fetched successfully for transactionId: " + sSearchParms);
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in getQRStringData(): " + oException.Message;
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oRetValue.Add("Error", sExceptionMsg);
            }

            return oRetValue;
        }

        private static WalletRechargeEntity saveEntityGraphByOrm(WalletRechargeEntity oPreProcessedEntity, Dictionary<string, string> oPreSaveData, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();

            oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            Boolean lIsNewEntry = (oPreProcessedEntity.walletRechargeHead.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear = "";

            string oSaveSql = "", oPostSaveSql = "";
            string oSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "Charge Head Save Block");

            object[] oTableObjects = { };
            WalletRechargeEntity oRetValue = new WalletRechargeEntity();

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 01", String.Format("Saved Begin. Charge Head Entry mode is '{0}'", oPreProcessedEntity.walletRechargeHead.DataState.DBAction));

            oSaveBlock = oSaveBlock.Replace("%SAVE-BLOCK-ID%", "Charge Head Save Block");
            oSaveBlock = oSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            oSaveBlock = oSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");
            oPostSaveSql = @"

             exec lgt_sp_postSaveWalletRecharge 
                 @nRowId = {0},
                 @lIsNewEntry = {1},
                 @nLoginBranchRowId = {2},
                 @sFinancialYear = '{3}',   
                 @sAddedRowIds = '{4}', 
                 @sDeletedRowIds = '{5}',
                 @sJsonEntity ='{6}';
                 ";


            if (lIsNewEntry)
            {

            }
            else
            {

            }

            oTableObjects = new List<WalletRechargeHeadModel>() { oPreProcessedEntity.walletRechargeHead! }.ToArray();
            oSaveSqls.Add("walletRechargeHead",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(WalletRechargeHeadModel)),
                        oTableObjects,
                        typeof(WalletRechargeHeadModel).GetProperties(), -1)
                    );

            oSaveSql = oSaveSql + oSaveSqls["walletRechargeHead"].DeleteSql;
            oSaveSql = oSaveSql + oSaveSqls["walletRechargeHead"].InsertSql;
            oSaveSql = oSaveSql + oSaveSqls["walletRechargeHead"].UpdateSql;


            oPostSaveSql = String.Format(oPostSaveSql,
                    oPreProcessedEntity.walletRechargeHead.RowId, (lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,

                    oPreSaveData["AddedRowIds"], oPreSaveData["DeletedRowIds"],
                    JsonConvert.SerializeObject(oPreProcessedEntity)
                );

            oSaveBlock = oSaveBlock.Replace("%CUSTOM-POST-SQL%", oPostSaveSql);
            oSaveBlock = oSaveBlock.Replace("%SAVE-SQL%", oSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", oSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref oSaveBlock);
            oRetValue = getEntityGraph(oPreProcessedEntity.walletRechargeHead.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 03", String.Format("Save Done. Row Id are {0} {1}", oRetValue.walletRechargeHead.RowId, oRetValue.walletRechargeHead.RowId));

            return oRetValue;
        }

    }
}
