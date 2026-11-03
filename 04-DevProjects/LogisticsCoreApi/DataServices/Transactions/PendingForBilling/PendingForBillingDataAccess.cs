
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.PendingForBilling;
using Microsoft.Data.SqlClient;
using LogisticsCoreApi.DataServices.Domain;
using LogisticsCoreApi.DomainDesign;
using Newtonsoft.Json;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.CoreDesign;
using RafaiWFCore.DataModel.Utility;
using RafaiWFOrm.RafaiWFOrm.Design;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RafaiWFCore.Utility;
using RafaiWFOrm.RafaiWFOrm.Implementation;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using System.Data;
using LogisticsCoreApi.DataServices.Transactions.CreditInvoice;
using System.Diagnostics.Metrics;
using Newtonsoft.Json.Linq;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Lr;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Lhs;





namespace LogisticsCoreApi.DataServices.Transactions.PendingForBilling
{
    public class PendingForBillingDataAccess
    {

        public static Dictionary<string, string> CalulateGST(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            GstCalulateDataEntity oGstCalulateDataEntity = new GstCalulateDataEntity();

            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            try
            {
                int JWF_GST_STATE_COMPARE = Int32.Parse(oPageDataSpec["JWF_GST_STATE_COMPARE"]);
                int JWF_BUS_ACC_STATE = Int32.Parse(oPageDataSpec["JWF_BUS_ACC_STATE"]);
                string LRSstr = Convert.ToString(oPageDataSpec["LRSstr"]);
                if (LRSstr != "")
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_CalculateGSTLRWiseForCreditInvoice_Rightway", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@JWF_GST_STATE_COMPARE", JWF_GST_STATE_COMPARE);
                            oSqlCmd.Parameters.AddWithValue("@JWF_BUS_ACC_STATE", JWF_BUS_ACC_STATE);
                            oSqlCmd.Parameters.AddWithValue("@LRSstr", LRSstr);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(BillingGstData), typeof(BillingGstData).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                oGstCalulateDataEntity.oBillingGstData = aDataObjects.Cast<BillingGstData>().ToList();
                            }
                        }
                    }
                }
                oRetValue.Add("CalulateGST", JsonConvert.SerializeObject(oGstCalulateDataEntity));
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in CalulateGST()", oException);
            }

            return oRetValue;
        }

        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            //int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            PendingForBillingEntity oPendingForBillingEntity = new PendingForBillingEntity();

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);


            oPendingForBillingEntity.pendingforbillinghead = (PendingForBillingHead)RafaiWFOrmImplementation.getNewDataObject(typeof(PendingForBillingHead));


            List<LrCharge> charges = new List<LrCharge>();
            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            {
                using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getLrCharges", oSqlConn))
                {
                    oSqlCmd.CommandType = CommandType.StoredProcedure;
                    oSqlConn.Open();
                    using (SqlDataReader oSqlReader = oSqlCmd.ExecuteReader())
                    {
                        charges = RafaiWFOrmImplementation.getSqlToObject(
                            typeof(LrCharge),
                            typeof(LrCharge).GetProperties(),
                            oSqlReader
                        ).Cast<LrCharge>().ToList();
                    }
                }
            }

            var chargeHeadKeys = charges.Select(charge => new
            {
                ChargeHead = charge.ChargeHead.Text,
                ChargeCode = charge.ChargeHead.Code
            }).ToList();
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("PendingBillDataEntity", JsonConvert.SerializeObject(oPendingForBillingEntity));

            oRetValue.Add("PendingBillsEmptyRecord", JsonConvert.SerializeObject(gePendingForBillingHeadEmptyRecord()));
            oRetValue.Add("PendingBillChargesEmptyRecord", JsonConvert.SerializeObject(gePendingBillChargesEmptyRecord()));
            oRetValue.Add("PendingBillChargesEmptyListRecord", JsonConvert.SerializeObject(getListPendingBillChargesEmptyRecord()));
            oRetValue.Add("ChargeHeadKeys", JsonConvert.SerializeObject(chargeHeadKeys));

            oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));

            return oRetValue;
        }

        private static PendingForBillingDetail gePendingForBillingHeadEmptyRecord()
        {
            PendingForBillingDetail oRetValue = new PendingForBillingDetail();
            oRetValue = (PendingForBillingDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(PendingForBillingDetail));
            ApiLogService.writeApiLog(LogType.Debug, "gePendingForBillingHeadEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }
        private static PendingBillChargesLR gePendingBillChargesEmptyRecord()
        {
            PendingBillChargesLR oRetValue = new PendingBillChargesLR();
            ApiLogService.writeApiLog(LogType.Debug, "gePendingBillChargesEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }
        private static List<PendingBillChargesLR> getListPendingBillChargesEmptyRecord()
        {
            List<PendingBillChargesLR> oRetValue = new List<PendingBillChargesLR>();
            ApiLogService.writeApiLog(LogType.Debug, "getListPendingBillChargesEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        public static Dictionary<string, string> getPendingBillList(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            PendingBillListDataEntity oPendingBillListDataEntity = new PendingBillListDataEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                // Safely parse dates - blank/invalid => null (will be passed as DBNull to SQL)
                DateTime? FromDate = null;
                DateTime? ToDate = null;

                if (oPageDataSpec.ContainsKey("FromDate") && !string.IsNullOrWhiteSpace(oPageDataSpec["FromDate"]))
                {
                    DateTime oParsedFromDate;
                    if (DateTime.TryParse(oPageDataSpec["FromDate"], out oParsedFromDate))
                    {
                        FromDate = oParsedFromDate;
                    }
                }

                if (oPageDataSpec.ContainsKey("ToDate") && !string.IsNullOrWhiteSpace(oPageDataSpec["ToDate"]))
                {
                    DateTime oParsedToDate;
                    if (DateTime.TryParse(oPageDataSpec["ToDate"], out oParsedToDate))
                    {
                        ToDate = oParsedToDate;
                    }
                }

                string Party = Convert.ToString(oPageDataSpec["Party"]);
                string SearchType = oPageDataSpec.ContainsKey("SearchType") ? Convert.ToString(oPageDataSpec["SearchType"]) : "";
                string IndentNo = oPageDataSpec.ContainsKey("IndentNo") ? Convert.ToString(oPageDataSpec["IndentNo"]) : "";
                string LrNo = oPageDataSpec.ContainsKey("LrNo") ? Convert.ToString(oPageDataSpec["LrNo"]) : "";

                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_SelectGcListAvailableForPendingforBill", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;

                        SqlParameter oFromDateParam = oSqlCmd.Parameters.Add("@FromDate", SqlDbType.Date);
                        oFromDateParam.Value = (object)FromDate ?? DBNull.Value;

                        SqlParameter oToDateParam = oSqlCmd.Parameters.Add("@ToDate", SqlDbType.Date);
                        oToDateParam.Value = (object)ToDate ?? DBNull.Value;

                        oSqlCmd.Parameters.AddWithValue("@sLoginBranchRowId", oLogisticSessionData.LoginBranch.Code);
                        oSqlCmd.Parameters.AddWithValue("@sCustRowId", Party);
                        oSqlCmd.Parameters.AddWithValue("@sSearchType", SearchType);
                        oSqlCmd.Parameters.AddWithValue("@sIndentNo", IndentNo);
                        oSqlCmd.Parameters.AddWithValue("@sLrNo", LrNo);
                        oSqlConn.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LRData), typeof(LRData).GetProperties(), oSqlReader);
                        if (aDataObjects.Count > 0)
                        {
                            oPendingBillListDataEntity.oLRData = aDataObjects.Cast<LRData>().ToList();
                        }
                    }
                }
                oRetValue.Add("PendingBillLRDataEntity", JsonConvert.SerializeObject(oPendingBillListDataEntity));
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getPendingBillList()", oException);
            }
            return oRetValue;
        }
        public static Dictionary<string, string> getBookingChargestLRWise(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            PendingBillChargesDataEntity oPendingBillChargesDataEntity = new PendingBillChargesDataEntity();

            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);
                int LRRowID = Convert.ToInt32(oPageDataSpec["LRRowID"]);

                if (LRRowID != 0)
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getChargesListPendingForBilling", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@lr_row_id", LRRowID);


                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();

                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(PendingBillCharges), typeof(PendingBillCharges).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                oPendingBillChargesDataEntity.oPendingBillCharges = aDataObjects.Cast<PendingBillCharges>().ToList();
                            }
                        }
                    }
                }
                oRetValue.Add("PendingBillLRChargeDataEntity", JsonConvert.SerializeObject(oPendingBillChargesDataEntity));
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getBookingChargestLRWise()", oException);
            }
            return oRetValue;

        }

        public static ApiOutputWrap SaveBookingChargestLRWise(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            int Ret = 1;
            PendingBillChargesDataEntity oPendingBillChargesDataEntity = new PendingBillChargesDataEntity();

            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);
                string LRJson = Convert.ToString(oPageDataSpec["LRJson"]);

                if (LRJson != "")
                {
                    string sSaveSql = "", sPostSaveSql = "";
                    string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "PendingForBilling Save Block");

                    sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "PendingForBilling Save Block");
                    sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
                    sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

                    sPostSaveSql = @"
                 exec lgt_sp_LRChargesSaveForPendingBill 
                @LRJson = '{0}',
                @LoginBranchId = {1}";


                    sPostSaveSql = String.Format(sPostSaveSql, LRJson,
                oLogisticSessionData.LoginBranch.Code
              );

                    sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
                    sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

                    ApiLogService.writeApiLog(LogType.Debug, "SaveBookingChargestLRWise() 02", String.Format("About to exec SQL generated block: \n{0}", sSaveBlock));

                    RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);

                    oRetData.Add("DataEntity", "1");
                    oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };

                }
            }
            catch (Exception oException)
            {
                Ret = 0;
                ApiLogService.writeExceptionApiLog("Exception in SaveBookingChargestLRWise()", oException);
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** SaveBookingChargestLRWise() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("SaveBookingChargestLRWise()", oException);
            }

            return oRetResponse;
        }

        public static ApiOutputWrap GenerateBulkBill(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            string ErrorMessage = "";
            string InvoiceIds = "";
            PendingBillListDataEntity? oUserEntryPendingBillListDataEntity = null;
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);
                string LRJson = Convert.ToString(oPageDataSpec["LRJson"]);
                string PartyIds = Convert.ToString(oPageDataSpec["PartyIds"]);
                string BillMode = oPageDataSpec.ContainsKey("BillMode") ? Convert.ToString(oPageDataSpec["BillMode"]) : "bulk";
                string sTransportModeCode = oPageDataSpec.ContainsKey("TransportModeCode") ? Convert.ToString(oPageDataSpec["TransportModeCode"]) : "-1";
                string sTransportModeText = oPageDataSpec.ContainsKey("TransportModeText") ? Convert.ToString(oPageDataSpec["TransportModeText"]) : "";
                int nTransportModeCode = -1;
                Int32.TryParse(sTransportModeCode, out nTransportModeCode);

                if (isPendingBillTransportModeMandatory() && nTransportModeCode <= 0)
                {
                    oRetData.Add("StatusMsg", "Please select Transport Mode.");
                    return new ApiOutputWrap() { Result = -1, ErrorMsg = "Please select Transport Mode.", DataOutPackets = oRetData };
                }

                if (LRJson != "")
                {
                    oUserEntryPendingBillListDataEntity = JsonConvert.DeserializeObject<PendingBillListDataEntity>(LRJson);
                    List<LRData> oAllLRdata = oUserEntryPendingBillListDataEntity?.oLRData ?? new List<LRData>();
                    List<PendingBillGenerateGroup> oBillGroups = getPendingBillGenerateGroups(BillMode, PartyIds, oAllLRdata);

                    foreach (PendingBillGenerateGroup oBillGroup in oBillGroups)
                    {
                        try
                        {
                            if (oBillGroup.LRData.Count < 1)
                            {
                                continue;
                            }

                            PendingBillEntity oSavedPendingBillEntity = createPendingBillEntity(
                                oLogisticSessionData,
                                oBillGroup.BillingPartyID,
                                nTransportModeCode,
                                sTransportModeText);
                            fillPendingBillEntityDetails(oSavedPendingBillEntity, oBillGroup.LRData);

                            if (oSavedPendingBillEntity.creditinvoicechallendetailSales != null && oSavedPendingBillEntity.creditinvoicechallendetailSales.Count > 0)
                            {
                                string Reqjson = System.Text.Json.JsonSerializer.Serialize(oSavedPendingBillEntity!);
                                ApiOutputWrap oChhdRetResponse = CreditInvoiceDataAccess.saveEntityGraph(Reqjson, oCoreSessionData!);
                                if (oChhdRetResponse.Result == 1)
                                {
                                    InvoiceIds = InvoiceIds + " (Party Name :  " + oSavedPendingBillEntity.creditinvoicechallenHead!.Customer!.Text + "," + " Party Invoice : " + oChhdRetResponse.DataOutPackets["DocEntityId"].ToString() + ") ";
                                }
                                else
                                {
                                    string sStatusMsg = getPacketValue(oChhdRetResponse, "StatusMsg");
                                    ErrorMessage = ErrorMessage + " (" + oBillGroup.Label + " Party Name :  " + oSavedPendingBillEntity.creditinvoicechallenHead!.Customer!.Text + " Party Error : " + sStatusMsg + ") ";
                                    ApiLogService.writeApiLog(LogType.Exception, "** generate bill saveEntityGraph() Error Info **", ErrorMessage);
                                }
                            }
                        }
                        catch (Exception oGroupException)
                        {
                            string sGroupError = " (" + oBillGroup.Label + " Error : " + oGroupException.Message + ") ";
                            ErrorMessage = ErrorMessage + sGroupError;
                            ApiLogService.writeExceptionApiLog("GenerateBulkBill() group processing", oGroupException);
                        }
                    }
                }

                oRetData.Add("DocEntityId", String.Format("{0}", InvoiceIds));
                oRetData.Add("StatusMsg", ErrorMessage);
                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** GenerateBulkBill() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("GenerateBulkBill()", oException);
            }
            return oRetResponse;
        }

        private class PendingBillGenerateGroup
        {
            public string Label { get; set; } = "";
            public int BillingPartyID { get; set; }
            public List<LRData> LRData { get; set; } = new List<LRData>();
        }

        private static List<PendingBillGenerateGroup> getPendingBillGenerateGroups(string? sBillMode, string? sPartyIds, List<LRData> aAllLRdata)
        {
            string sMode = (sBillMode ?? "bulk").Trim().ToLower();

            if (sMode == "indent")
            {
                return aAllLRdata
                    .Where(x => x.IndentHeadId.HasValue && x.IndentHeadId.Value > 0)
                    .GroupBy(x => x.IndentHeadId!.Value)
                    .Select(g => new PendingBillGenerateGroup
                    {
                        Label = "Indent : " + g.Key,
                        BillingPartyID = g.First().BillingPartyID,
                        LRData = g.ToList()
                    })
                    .ToList();
            }

            if (sMode == "bulk")
            {
                return aAllLRdata
                    .GroupBy(x => x.LRRowID)
                    .Select(g => new PendingBillGenerateGroup
                    {
                        Label = "LR : " + g.First().LrId,
                        BillingPartyID = g.First().BillingPartyID,
                        LRData = g.ToList()
                    })
                    .ToList();
            }

            List<PendingBillGenerateGroup> aRetValue = new List<PendingBillGenerateGroup>();
            if (!String.IsNullOrWhiteSpace(sPartyIds))
            {
                foreach (string sPartyId in sPartyIds.Split(",", StringSplitOptions.RemoveEmptyEntries))
                {
                    int nPartyId = Convert.ToInt32(sPartyId.Trim());
                    List<LRData> aPartyLrs = aAllLRdata.Where(x => x.BillingPartyID == nPartyId).ToList();
                    if (aPartyLrs.Count > 0)
                    {
                        aRetValue.Add(new PendingBillGenerateGroup
                        {
                            Label = "Party : " + aPartyLrs.First().BillingParty,
                            BillingPartyID = nPartyId,
                            LRData = aPartyLrs
                        });
                    }
                }
            }

            return aRetValue;
        }

        private static PendingBillEntity createPendingBillEntity(
            LogisticSessionData oLogisticSessionData,
            int nPartyId,
            int nTransportModeCode,
            string sTransportModeText)
        {
            PendingBillEntity oSavedPendingBillEntity = new PendingBillEntity();
            AppDropdownListElement oAppDropdownList = new AppDropdownListElement();
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = new Dictionary<string, List<AppDropdownListElement>>();

            oSavedPendingBillEntity.creditinvoicechallenHead = (PendingBillChallenHeadSales)RafaiWFOrmImplementation.getNewDataObject(typeof(PendingBillChallenHeadSales));
            oSavedPendingBillEntity.creditinvoicechallenHead.EntryDate = DateTime.Now;
            oSavedPendingBillEntity.creditinvoicechallenHead.isFinal = 1;
            oSavedPendingBillEntity.creditinvoicechallenHead.Customer.Code = nPartyId.ToString();
            oSavedPendingBillEntity.creditinvoicechallenHead.TransportMode = new ObjectReference
            {
                Code = nTransportModeCode > 0 ? nTransportModeCode.ToString() : "-1",
                Text = nTransportModeCode > 0 ? sTransportModeText : ""
            };

            int BsId = 0; string StateName = "";
            GetBillingState(Convert.ToInt32(oLogisticSessionData.LoginBranch.Code), out BsId, out StateName);
            oSavedPendingBillEntity.creditinvoicechallenHead.BillingState.Code = BsId.ToString();
            oSavedPendingBillEntity.creditinvoicechallenHead.BillingState.Text = StateName.ToString();



            int partyBsId = 0; string partyStateName = "";
            int nPartyAddressId = 0; string sPartyAddress = "";
            if (GetBillingPartyAddressAndState(nPartyId, out nPartyAddressId, out sPartyAddress, out partyBsId, out partyStateName))
            {
                oSavedPendingBillEntity.creditinvoicechallenHead.PartyAdress ??= new ObjectReference();
                oSavedPendingBillEntity.creditinvoicechallenHead.PartyAdress.Code = nPartyAddressId.ToString();
                oSavedPendingBillEntity.creditinvoicechallenHead.PartyAdress.Text = sPartyAddress;


                oSavedPendingBillEntity.creditinvoicechallenHead.PartyState ??= new ObjectReference();
                oSavedPendingBillEntity.creditinvoicechallenHead.PartyState.Code = partyBsId.ToString();
                oSavedPendingBillEntity.creditinvoicechallenHead.PartyState.Text = partyStateName;
            }


            oDropdownListData = UtilityDataAccess.getPageDropdownLists("CHALLEN_TYPE");
            oAppDropdownList = UtilityDataAccess.getAppDropdownListElementByRefText(oDropdownListData, "CHALLEN_TYPE", "CREDITINVOICE");
            oSavedPendingBillEntity.creditinvoicechallenHead.CashType.Code = oAppDropdownList.Code;
            oSavedPendingBillEntity.creditinvoicechallenHead.CashType.Text = oAppDropdownList.Text;

            oSavedPendingBillEntity.creditinvoicechallenHead.CreatedForAccount.Code = oLogisticSessionData.LoginAccount.Code;
            oSavedPendingBillEntity.creditinvoicechallenHead.CreatedForAccount.Text = oLogisticSessionData.LoginAccount.Text;
            oSavedPendingBillEntity.creditinvoicechallenHead.CreatedByBranch.Code = oLogisticSessionData.LoginBranch.Code;
            oSavedPendingBillEntity.creditinvoicechallenHead.CreatedByBranch.Text = oLogisticSessionData.LoginBranch.Text;
            oSavedPendingBillEntity.creditinvoicechallenHead.CreatedByDept.Code = oLogisticSessionData.LoginDept.Code;
            oSavedPendingBillEntity.creditinvoicechallenHead.CreatedByDept.Text = oLogisticSessionData.LoginDept.Text;
            oSavedPendingBillEntity.creditinvoicechallenHead.CreatedByUser.Code = oLogisticSessionData.LoginUser.Code;
            oSavedPendingBillEntity.creditinvoicechallenHead.CreatedByUser.Text = oLogisticSessionData.LoginUser.Text;
            oSavedPendingBillEntity.creditinvoicechallenCharges = new List<PendingBillChallenCharges>();
            oSavedPendingBillEntity.creditinvoicechallendetailSales = new List<PendingBillChallenDetailSales>();

            return oSavedPendingBillEntity;
        }

        private static bool isPendingBillTransportModeMandatory()
        {
            try
            {
                string sAppVariables = AppDataAccess.getAppVariables("LGT_IS_TRANSPORT_MODE_PB_COM");
                JObject oVariables = JObject.Parse(sAppVariables);
                return String.Equals(Convert.ToString(oVariables["LGT_IS_TRANSPORT_MODE_PB_COM"]), "1", StringComparison.OrdinalIgnoreCase);
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("isPendingBillTransportModeMandatory()", oException);
                return false;
            }
        }
        private static bool GetBillingPartyAddressAndState(int nPartyId, out int nAddressId, out string sAddressText, out int nStateId, out string sStateName)
        {
            nAddressId = 0;
            sAddressText = "";
            nStateId = 0;
            sStateName = "";

            if (nPartyId <= 0)
            {
                return false;
            }

            try
            {
                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_GetBillingPartyAddressAndState", oSqlConn))
                {
                    oSqlCmd.CommandType = CommandType.StoredProcedure;
                    oSqlCmd.Parameters.AddWithValue("@BillingPartyId", nPartyId);
                    oSqlConn.Open();

                    using (SqlDataReader oSqlReader = oSqlCmd.ExecuteReader())
                    {
                        if (oSqlReader.Read())
                        {
                            nAddressId = oSqlReader["AddressId"] == DBNull.Value ? 0 : Convert.ToInt32(oSqlReader["AddressId"]);
                            sAddressText = Convert.ToString(oSqlReader["AddressText"]) ?? "";
                            nStateId = oSqlReader["StateId"] == DBNull.Value ? 0 : Convert.ToInt32(oSqlReader["StateId"]);
                            sStateName = Convert.ToString(oSqlReader["StateName"]) ?? "";
                            return nAddressId > 0;
                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in GenerateBulkBill()GetBillingPartyAddressAndState", oException);
            }

            return false;
        }


        //private static bool GetBillingPartyAddressAndState(int nPartyId, out int nAddressId, out string sAddressText, out int nStateId, out string sStateName)
        //{
        //    nAddressId = 0;
        //    sAddressText = "";
        //    nStateId = 0;
        //    sStateName = "";

        //    if (nPartyId <= 0)
        //    {
        //        return false;
        //    }

        //    try
        //    {
        //        using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
        //        using (SqlCommand oSqlCmd = new SqlCommand(@"
        //            select top 1
        //                addr.row_id as AddressId,
        //                isnull(addr.line1, '') as AddressText,
        //                isnull(st.row_id, 0) as StateId,
        //                isnull(st.state_name, '') as StateName
        //            from TBL_MULTI_ADDRESS addr with(nolock)
        //            left join TBL_STATE st with(nolock) on st.row_id = addr.address2state
        //            where addr.address2bus_cust = @BillingPartyId
        //            order by addr.row_id", oSqlConn))
        //        {
        //            oSqlCmd.CommandType = CommandType.Text;
        //            oSqlCmd.Parameters.AddWithValue("@BillingPartyId", nPartyId);
        //            oSqlConn.Open();

        //            using (SqlDataReader oSqlReader = oSqlCmd.ExecuteReader())
        //            {
        //                if (oSqlReader.Read())
        //                {
        //                    nAddressId = oSqlReader["AddressId"] == DBNull.Value ? 0 : Convert.ToInt32(oSqlReader["AddressId"]);
        //                    sAddressText = Convert.ToString(oSqlReader["AddressText"]) ?? "";
        //                    nStateId = oSqlReader["StateId"] == DBNull.Value ? 0 : Convert.ToInt32(oSqlReader["StateId"]);
        //                    sStateName = Convert.ToString(oSqlReader["StateName"]) ?? "";
        //                    return nAddressId > 0;
        //                }
        //            }
        //        }
        //    }
        //    catch (Exception oException)
        //    {
        //        ApiLogService.writeExceptionApiLog("Exception in GenerateBulkBill()GetBillingPartyAddressAndState", oException);
        //    }

        //    return false;
        //}


        private static void fillPendingBillEntityDetails(PendingBillEntity oSavedPendingBillEntity, List<LRData> oSelectedLRdata)
        {
            double oTaxableamt = 0; double oTotalamt = 0; double oCGST = 0; double oSGST = 0; double oIGST = 0;

            for (int j = 0; j < oSelectedLRdata.Count; j++)
            {
                oSavedPendingBillEntity.creditinvoicechallenHead!.Customer!.Text = oSelectedLRdata[j].BillingParty;
                Random r = new Random();
                PendingBillChallenDetailSales oPendingBillChallenDetailSales = new PendingBillChallenDetailSales();
                oPendingBillChallenDetailSales.RowId = r.Next();
                oPendingBillChallenDetailSales.ParentRowId = -1;
                oPendingBillChallenDetailSales.LrID = oSelectedLRdata[j].LRRowID;
                oPendingBillChallenDetailSales.Discount = 0;
                oPendingBillChallenDetailSales.CSAmount = oSelectedLRdata[j].CSAmount;
                oTaxableamt = oTaxableamt + Convert.ToDouble(oSelectedLRdata[j].CSAmount);
                oPendingBillChallenDetailSales.BookingAmount = oSelectedLRdata[j].CSAmount;
                oPendingBillChallenDetailSales.CGST = oSelectedLRdata[j].CGST;
                oCGST = oCGST + Convert.ToDouble(oSelectedLRdata[j].CGST);
                oPendingBillChallenDetailSales.SGST = oSelectedLRdata[j].SGST;
                oSGST = oSGST + Convert.ToDouble(oSelectedLRdata[j].SGST);
                oPendingBillChallenDetailSales.IGST = oSelectedLRdata[j].IGST;
                oIGST = oIGST + Convert.ToDouble(oSelectedLRdata[j].IGST);
                oPendingBillChallenDetailSales.RecievedAmount = Convert.ToDouble(Convert.ToDouble(oSelectedLRdata[j].RecievedAmount) + Convert.ToDouble(oSelectedLRdata[j].CGST) + Convert.ToDouble(oSelectedLRdata[j].SGST) + Convert.ToDouble(oSelectedLRdata[j].IGST));
                oTotalamt = oTotalamt + Convert.ToDouble(oSelectedLRdata[j].RecievedAmount) + Convert.ToDouble(oSelectedLRdata[j].CGST) + Convert.ToDouble(oSelectedLRdata[j].SGST) + Convert.ToDouble(oSelectedLRdata[j].IGST);
                oPendingBillChallenDetailSales.LastLrOpsStatus2AppElm = oSelectedLRdata[j].LastLrOpsStatus2AppElm;
                oPendingBillChallenDetailSales.AdditionalCharges = 0;
                oSavedPendingBillEntity.creditinvoicechallendetailSales!.Add(oPendingBillChallenDetailSales);
                addPendingBillCharges(oSavedPendingBillEntity, oSelectedLRdata[j].LRRowID);
            }

            oSavedPendingBillEntity.creditinvoicechallenHead!.TotalAmount = oTaxableamt;
            oSavedPendingBillEntity.creditinvoicechallenHead.Total_Received_Amount = oTotalamt;
            oSavedPendingBillEntity.creditinvoicechallenHead.CGST = oCGST;
            oSavedPendingBillEntity.creditinvoicechallenHead.SGST = oSGST;
            oSavedPendingBillEntity.creditinvoicechallenHead.IGST = oIGST;
            oSavedPendingBillEntity.creditinvoicechallenHead.DataState.DBAction = DBActionState.Create;
        }

        private static void addPendingBillCharges(PendingBillEntity oSavedPendingBillEntity, int LRRowID)
        {
            if (LRRowID == 0) return;

            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            List<PendingBillCharges>? oPendingBillCharges = new List<PendingBillCharges>();

            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getChargesListPendingForBilling", oSqlConn))
            {
                oSqlCmd.CommandType = CommandType.StoredProcedure;
                oSqlCmd.Parameters.AddWithValue("@lr_row_id", LRRowID);
                oSqlConn.Open();
                oSqlReader = oSqlCmd.ExecuteReader();
                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(PendingBillCharges), typeof(PendingBillCharges).GetProperties(), oSqlReader);
            }

            if (aDataObjects.Count > 0)
            {
                oPendingBillCharges = aDataObjects.Cast<PendingBillCharges>().ToList();
                for (int k = 0; k < oPendingBillCharges.Count; k++)
                {
                    if (Convert.ToDouble(oPendingBillCharges[k].ChrgValue) > 0)
                    {
                        Random r1 = new Random();
                        PendingBillChallenCharges oPendingBillChallenCharges = new PendingBillChallenCharges();
                        oPendingBillChallenCharges.LrID = LRRowID;
                        oPendingBillChallenCharges.RowId = r1.Next();
                        oPendingBillChallenCharges.ParentRowId = -1;
                        oPendingBillChallenCharges.ChargesHeadID = Convert.ToInt32(oPendingBillCharges[k].ChargeType.Code);
                        oPendingBillChallenCharges.ChargesAmount = Convert.ToDouble(oPendingBillCharges[k].ChrgValue);
                        oPendingBillChallenCharges.ChargesType = oPendingBillCharges[k].RowId;
                        oSavedPendingBillEntity.creditinvoicechallenCharges!.Add(oPendingBillChallenCharges);
                    }
                }
            }
        }

        private static string getPacketValue(ApiOutputWrap oApiOutputWrap, string sPacketName)
        {
            if (oApiOutputWrap.DataOutPackets != null && oApiOutputWrap.DataOutPackets.ContainsKey(sPacketName))
            {
                return Convert.ToString(oApiOutputWrap.DataOutPackets[sPacketName]);
            }
            return oApiOutputWrap.ErrorMsg ?? "";
        }
        private static void GetBillingState(int LoginBrachID, out int bsID, out string statName)
        {
            bsID = 0;
            statName = "";
            SqlDataReader oSqlReader = null!;
            List<object> aDataObjects = new List<object>();
            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            {
                using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_CheckHoBranchForGenerateBill", oSqlConn))
                {
                    oSqlCmd.CommandType = CommandType.StoredProcedure;

                    try
                    {
                        oSqlCmd.Parameters.Add("@LoginBranchId", SqlDbType.Int);
                        oSqlCmd.Parameters.Add("@BiilingStateId", SqlDbType.Int).Direction = ParameterDirection.Output;
                        oSqlCmd.Parameters.Add("@BiilingStateName", SqlDbType.VarChar, 500).Direction = ParameterDirection.Output;

                        // set parameter values
                        oSqlCmd.Parameters["@LoginBranchId"].Value = LoginBrachID;
                        oSqlConn.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();
                        bsID = Convert.ToInt32(oSqlCmd.Parameters["@BiilingStateId"].Value);
                        statName = Convert.ToString(oSqlCmd.Parameters["@BiilingStateName"].Value);
                    }
                    catch (Exception oException)
                    {
                        ApiLogService.writeExceptionApiLog("Exception in GenerateBulkBill()GetBillingState", oException);

                    }
                }
            }
        }

    }
}

