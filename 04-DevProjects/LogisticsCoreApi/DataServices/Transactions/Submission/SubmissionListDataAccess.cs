
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Submission;
using LogisticsCoreApi.DataServices.Domain;
using LogisticsCoreApi.DomainDesign;
using Newtonsoft.Json;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.CoreDesign;
using System;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using Microsoft.Data.SqlClient;
using System.Text;
using System.Threading.Tasks;
using System.Data;
using RafaiWFOrm.RafaiWFOrm.Implementation;

namespace LogisticsCoreApi.DataServices.Transactions.Submission
{
    internal class SubmissionListDataAccess
    {
    
        public static ApiOutputWrap GetSubmissionList(string sSubmissionViewListSearchParms, CoreSessionData oCoreSessionData) 
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap(); 
            Dictionary<string, string>? oSubmissionViewListSearchParams = new Dictionary<string, string>(); 
            string sUmbrellaSearchText = ""; Boolean lIsShowOpenSubmissionList = false; 
            List<object> aDataObjects = new List<object>(); 
            SqlDataReader oSqlReader = null!; 
            List<SubmissionList> oResult = new List<SubmissionList>();
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
             
            try
            {
                oSubmissionViewListSearchParams = JsonConvert.DeserializeObject<Dictionary<string, string>>(sSubmissionViewListSearchParms); 
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);
                
                ApiLogService.writeApiLog(LogType.Debug, "GetSubmissionList() 01", JsonConvert.SerializeObject(oSubmissionViewListSearchParams)); 
                sUmbrellaSearchText = oSubmissionViewListSearchParams["sUmbrellaSearchText"];
                sUmbrellaSearchText = String.IsNullOrWhiteSpace(sUmbrellaSearchText) ? "%" : String.Format("%{0}", sUmbrellaSearchText); 
                lIsShowOpenSubmissionList = Boolean.Parse(oSubmissionViewListSearchParams["lIsShowOpenSubmissionList"]); 
                 
                ApiLogService.writeApiLog(LogType.Debug, "GetSubmissionList() 02", String.Format("{0} {1} {2}", oLogisticSessionData.LoginBranch.Code, sUmbrellaSearchText, lIsShowOpenSubmissionList)); 
                
                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn)) 
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getSubmissionList", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;

                        oSqlCmd.Parameters.AddWithValue("@nLoginBranch", oLogisticSessionData.LoginBranch.Code);
                        oSqlCmd.Parameters.AddWithValue("@sUmbrellaSearchText", sUmbrellaSearchText);
                        oSqlCmd.Parameters.AddWithValue("@lIsShowOpenSubmissionList", lIsShowOpenSubmissionList);


                        oSqlConn.Open(); 
                        oSqlReader = oSqlCmd.ExecuteReader(); 
                        aDataObjects = new List<object>(); 
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(SubmissionList), typeof(SubmissionList).GetProperties(), oSqlReader); 
                        oResult = aDataObjects.Cast<SubmissionList>().ToList(); 
                    }
                }
                oApiOutputWrap.DataOutPackets.Add("SubmissionList", JsonConvert.SerializeObject(oResult)); 
                ApiLogService.writeApiLog(LogType.Debug, "GetSubmissionList() 03", String.Format("No of Submission Entries selected {0}", oResult.Count));
                
            }
            catch (Exception oException)
            { 
                string sExceptionMsg = "Error in Submission API Handler";  
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add("GetSubmissionList", sExceptionMsg); 
              
            }
            return oApiOutputWrap; 
        }
    }
}
