
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Settlement;
using LogisticsCoreApi.DataServices.Domain;
using LogisticsCoreApi.DomainDesign;
using Microsoft.Data.SqlClient;
using Newtonsoft.Json;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.CoreDesign;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Implementation;
using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataServices.Transactions.Settlement
{
    internal class SettlementListDataAccess
    {
        public static ApiOutputWrap GetSettlementList(string sGdmViewListSearchParms, CoreSessionData oCoreSessionData)
        {

            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            Dictionary<string, string>? oSetViewListSearchParms = new Dictionary<string, string>();
            string sUmbrellaSearchText = "";
            Boolean lIsShowOpenSetList=false;
            string sSettlementNo = "", sDrsNo = "", sLrNo = "", sCsNo = "", sPaymentMode = "";
            string sGodown = "", sPartyOrSupervisor = "", sTransactionNo = "";
            int nSettlementType = 0, nPageNumber = 1, nPageSize = 100;
            DateTime? dFromDate = null, dToDate = null;

            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            List<SettlementList> oResult = new List<SettlementList>();
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();

            try
            {
                oSetViewListSearchParms = JsonConvert.DeserializeObject<Dictionary<string, string>>(sGdmViewListSearchParms);
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                string GetText(string key)
                {
                    return oSetViewListSearchParms != null && oSetViewListSearchParms.TryGetValue(key, out string? value)
                        ? (value ?? "").Trim()
                        : "";
                }

                int GetInt(string key, int defaultValue)
                {
                    return Int32.TryParse(GetText(key), out int value) ? value : defaultValue;
                }

                ApiLogService.writeApiLog(LogType.Debug, "GetSettlementList() 01", JsonConvert.SerializeObject(oSetViewListSearchParms));
                sUmbrellaSearchText = GetText("sUmbrellaSearchText");
                sUmbrellaSearchText = String.IsNullOrWhiteSpace(sUmbrellaSearchText) ? "%" : String.Format("%{0}%", sUmbrellaSearchText);


                if (oSetViewListSearchParms.ContainsKey("lIsShowOpenSetList"))
                {
                    string rawValue = oSetViewListSearchParms["lIsShowOpenSetList"]?.ToLower();
                    lIsShowOpenSetList = (rawValue == "true" || rawValue == "1");
                }
                sSettlementNo = GetText("SettlementNo");
                sDrsNo = GetText("DrsNo");
                sLrNo = GetText("LrNo");
                sCsNo = GetText("CsNo");
                sPaymentMode = GetText("PaymentMode");
                sGodown = GetText("Godown");
                sPartyOrSupervisor = GetText("PartyOrSupervisor");
                sTransactionNo = GetText("TransactionNo");
                nSettlementType = GetInt("SettlementType", 0);
                nPageNumber = Math.Max(1, GetInt("PageNumber", 1));
                nPageSize = Math.Min(500, Math.Max(25, GetInt("PageSize", 100)));

                if (DateTime.TryParse(GetText("FromDate"), out DateTime parsedFromDate)) dFromDate = parsedFromDate.Date;
                if (DateTime.TryParse(GetText("ToDate"), out DateTime parsedToDate)) dToDate = parsedToDate.Date;

                ApiLogService.writeApiLog(LogType.Debug, "GetSettlementList() 02", String.Format("{0} {1} {2}", oLogisticSessionData.LoginBranch.Code, sUmbrellaSearchText, lIsShowOpenSetList));

                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_GetSettlementList", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@nLoginBranch", oLogisticSessionData.LoginBranch.Code);
                        oSqlCmd.Parameters.AddWithValue("@sUmbrellaSearchText", sUmbrellaSearchText);
                        oSqlCmd.Parameters.AddWithValue("@lIsShowOpenSetList", lIsShowOpenSetList);
                        oSqlCmd.Parameters.Add("@dFromDate", SqlDbType.Date).Value = (object?)dFromDate ?? DBNull.Value;
                        oSqlCmd.Parameters.Add("@dToDate", SqlDbType.Date).Value = (object?)dToDate ?? DBNull.Value;
                        oSqlCmd.Parameters.Add("@sSettlementNo", SqlDbType.VarChar, 50).Value = sSettlementNo;
                        oSqlCmd.Parameters.Add("@sDrsNo", SqlDbType.VarChar, 50).Value = sDrsNo;
                        oSqlCmd.Parameters.Add("@sLrNo", SqlDbType.VarChar, 50).Value = sLrNo;
                        oSqlCmd.Parameters.Add("@sCsNo", SqlDbType.VarChar, 50).Value = sCsNo;
                        oSqlCmd.Parameters.Add("@nSettlementType", SqlDbType.Int).Value = nSettlementType;
                        oSqlCmd.Parameters.Add("@sPaymentMode", SqlDbType.VarChar, 50).Value = sPaymentMode;
                        oSqlCmd.Parameters.Add("@sGodown", SqlDbType.VarChar, 100).Value = sGodown;
                        oSqlCmd.Parameters.Add("@sPartyOrSupervisor", SqlDbType.VarChar, 150).Value = sPartyOrSupervisor;
                        oSqlCmd.Parameters.Add("@sTransactionNo", SqlDbType.VarChar, 150).Value = sTransactionNo;
                        oSqlCmd.Parameters.Add("@nPageNumber", SqlDbType.Int).Value = nPageNumber;
                        oSqlCmd.Parameters.Add("@nPageSize", SqlDbType.Int).Value = nPageSize;

                        oSqlConn.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();
                        aDataObjects = new List<object>();
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(SettlementList), typeof(SettlementList).GetProperties(), oSqlReader);
                        oResult = aDataObjects.Cast<SettlementList>().ToList();
                    }
                }

                oApiOutputWrap.DataOutPackets.Add("SettlementList", JsonConvert.SerializeObject(oResult));
                ApiLogService.writeApiLog(LogType.Debug, "GetSettlementList() 03", String.Format("No of Gdm Entries selected {0}", oResult.Count));
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in Gdm API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add("GetSettlementList", sExceptionMsg);
            }

            return oApiOutputWrap;
        }
    }
  }
