using Microsoft.Data.SqlClient;
using RafaiWFOrm;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Design;
using RafaiWFOrm.RafaiWFOrm.Implementation;
using System;
using System.Collections;
using System.Collections.Generic;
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
using RafaiWFCore.DataModel.ComboDialog;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.CreditInvoice;
using System.Data;


namespace LogisticsCoreApi.DataServices.Transactions.CreditInvoice
{
    internal class CreditInvoiceListDataAccess
    { 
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
            List<CreditInvoiceList> oResult = new List<CreditInvoiceList>();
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
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getCreditInvoiceList", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@nLoginBranch", oLogisticSessionData.LoginBranch.Code);
                        oSqlCmd.Parameters.AddWithValue("@TransportMode", transportmode);
                        oSqlCmd.Parameters.AddWithValue("@party", partyrowid);
                        oSqlCmd.Parameters.AddWithValue("@fromDate", (object?)fromDate ?? DBNull.Value);
                        oSqlCmd.Parameters.AddWithValue("@toDate", (object?)toDate ?? DBNull.Value);


                        oSqlCmd.Parameters.AddWithValue("@sUmbrellaSearchText", sUmbrellaSearchText);
                        oSqlCmd.Parameters.AddWithValue("@lIsShowOpenCreditInvoiceList", lIsShowOpenCreditInvoiceList);

                        oSqlConn.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(CreditInvoiceList), typeof(CreditInvoiceList).GetProperties(), oSqlReader);
                        oResult = aDataObjects.Cast<CreditInvoiceList>().ToList();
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
