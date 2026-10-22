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
using LogisticsCoreApi.DataServices.Email;
using RafaiWFOrm;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Text.Json;
using System.Threading.Tasks;
using System.Web;
using System.Runtime.CompilerServices;
using RafaiWFCore.DataModel.ComboDialog;
using System.Data.Entity.Core.Common.CommandTrees.ExpressionBuilder;
using System.Runtime.Intrinsics.X86;
using System.Security.Policy;
using Microsoft.Identity.Client;
using System.IO;
using System.Security.Cryptography;

namespace LogisticsCoreApi.DataServices.Transactions.RFQ
{
    internal class RFQDataAccess
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);


            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            rfqEntity oEntity = new rfqEntity();

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oEntity = getEntityGraph(nEntityRowId);

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
            oRetValue.Add("EntryDetailEmptyRecord", JsonConvert.SerializeObject(getEntryDetailEmptyRecord()));
            oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));

            return oRetValue;
        }

        private static Rfq_Entry getEntryDetailEmptyRecord()
        {

            Rfq_Entry oRetValue = new Rfq_Entry();
            oRetValue.SubmitStatus = new ObjectReference();
            oRetValue.approveuser = new ObjectReference();
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }
        //private static Rfq_VendorEmail getVendorEmailEmptyRecord()
        //{
        //    Rfq_VendorEmail oRetValue = new Rfq_VendorEmail();
        //    oRetValue.DataState.DBAction = DBActionState.Create;
        //    return oRetValue;
        //}
        //private static Rfq_Charges getChargesEmptyRecord()
        //{
        //    Rfq_Charges oRetValue = new Rfq_Charges();
        //    oRetValue.DataState.DBAction = DBActionState.Create;
        //    return oRetValue;
        //}

        /* The method gets called (a) Page load method above (b) cancel button from UI (c) post save reload data back to UI */
        public static ApiOutputWrap getEntityGraph(string sEntityRowId, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            int nEntityRowId;
            try
            {
                int.TryParse(sEntityRowId, out nEntityRowId);

                rfqEntity oEntity = getEntityGraph(nEntityRowId);
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }

            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** RFQ saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("RFQ saveEntityGraphMain()", oException);
            }

            return oRetResponse;
        }

        private static rfqEntity getEntityGraph(int nEntityRowId)
        {
            rfqEntity oEntity = new rfqEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;


            try
            {
                if (nEntityRowId < 0)
                {
                    oEntity.rfqHead = (Rfq_Head)RafaiWFOrmImplementation.getNewDataObject(typeof(Rfq_Head));
                    oEntity.rfqHead.createdate = DateTime.Now;
                    oEntity.rfqHead.rfqdate = DateTime.Now.ToString("yyyy-MM-dd");


                    oEntity.rfqHead.DataState.DBAction = DBActionState.Create;
                    //oEntity.pocHead.create = DateTime.Now.ToString("yyyy/MM/dd");
                    //oEntity.pocHead.EntryDate = DateTime.Now;
                    oEntity.rfqEntry = new List<Rfq_Entry>();
                    // oEntity.rfqVendorEmail = new List<Rfq_VendorEmail>();
                    //oEntity.rfqCharges = new List<Rfq_Charges>();

                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getEntityGraph_ForRFQ", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(Rfq_Head), typeof(Rfq_Head).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                oEntity.rfqHead = (Rfq_Head)aDataObjects[0];

                                // Read 2nd result i.e. RFQ Entry
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(Rfq_Entry), typeof(Rfq_Entry).GetProperties(), oSqlReader);
                                oEntity.rfqEntry = aDataObjects.Cast<Rfq_Entry>().ToList();

                                ////// Read 3nd result i.e. RFQ Vendor Email
                                ////oSqlReader.NextResult();
                                ////aDataObjects = new List<object>();
                                ////aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(Rfq_VendorEmail), typeof(Rfq_VendorEmail).GetProperties(), oSqlReader);
                                ////oEntity.rfqVendorEmail = aDataObjects.Cast<Rfq_VendorEmail>().ToList();

                                //// Read 4nd result i.e. RFQ Charges
                                //oSqlReader.NextResult();
                                //aDataObjects = new List<object>();
                                //aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(Rfq_Charges), typeof(Rfq_Charges).GetProperties(), oSqlReader);
                                //oEntity.rfqCharges = aDataObjects.Cast<Rfq_Charges>().ToList();
                            }
                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getRfqEntityGraph()", oException);
            }
            return oEntity;
        }
        public static ApiOutputWrap getIndendInfoForRFQ(string sEntityRowId, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            int nEntityRowId;
            try
            {
                int.TryParse(sEntityRowId, out nEntityRowId);

                Rfq_Head oEntity = getIndendInfoForRFQ(nEntityRowId);
                oRetData.Add("IndendEntity", JsonConvert.SerializeObject(oEntity));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }

            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** RFQ getIndendInfoForRFQ() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("RFQ getIndendInfoForRFQ()", oException);
            }

            return oRetResponse;
        }
        private static Rfq_Head getIndendInfoForRFQ(int nEntityRowId)
        {
            Rfq_Head rfqHead = new Rfq_Head();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;


            try
            {

                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getIndendInfoForRFQ", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@nIndentRowId", nEntityRowId);


                        oSqlConn.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(Rfq_Head), typeof(Rfq_Head).GetProperties(), oSqlReader);

                        if (aDataObjects.Count > 0)
                        {
                            rfqHead = (Rfq_Head)aDataObjects[0];
                        }
                    }
                }

            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getRfqEntityGraph()", oException);
            }
            return rfqHead;
        }


        private string GetEmailBodyFromSP(int rowId)
        {
            string emailBody = string.Empty;
            SqlDataReader oSqlReader;
            List<object> aDataObjects;

            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            {
                using (SqlCommand oSqlCmd = new SqlCommand("sp_GetRFQEmailBody", oSqlConn))
                {
                    oSqlCmd.CommandType = CommandType.StoredProcedure;
                    oSqlCmd.Parameters.AddWithValue("@RowId", rowId);

                    oSqlConn.Open();
                    using (SqlDataReader reader = oSqlCmd.ExecuteReader())
                    {
                        if (reader.Read())
                        {
                            emailBody = reader["EmailBody"].ToString();
                        }
                    }
                }
            }

            return emailBody;
        }


        public static ApiOutputWrap saveEntityGraphMain(string sUserEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();

            rfqEntity? oUserEntryEntity = null;
            rfqEntity? oSavedEntity = null;
            string sStatusMsg = "";

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<rfqEntity>(sUserEntryEntityGraph);
                lIsNewEntry = (oUserEntryEntity.rfqHead.DataState.DBAction == DBActionState.Create) ? true : false;

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  
                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (oUserEntryEntity.rfqHead.DataState.DBAction == DBActionState.Create) ?
                        "New rfq head Entry created successfully with ID as '{0}'." : "Existing Receipt Entry with ID '{0}' saved successfully.";

                    oPreSaveData = managePreSaveData(ref oUserEntryEntity!, oLogisticSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);
                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.rfqHead.RowId));
                    oRetData.Add("DocEntityId", oSavedEntity.rfqHead.rfq_Id!);
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.rfqHead.rfq_Id!));

                    if (lIsNewEntry)
                    {
                        oRetData.Add("DataEntity", JsonConvert.SerializeObject(getEntityGraph(-1)));
                    }
                    else
                    {
                        oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedEntity));
                    }
                    oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
                    if (oRetResponse.Result == 1)
                    {
                        if (oUserEntryEntity.rfqHead.IsSaveAndMail == 1)
                        {
                            int previousRound = oUserEntryEntity.rfqHead.rfqround - 1;

                            var vendorEntriesToSend = oUserEntryEntity.rfqEntry
                                .Where(e => e.round == previousRound && !string.IsNullOrEmpty(e.VendorEmail))
                                .ToList();


                            var rfqDataAccess = new RFQDataAccess();

                            foreach (var entry in vendorEntriesToSend)
                            {
                                try
                                {

                                    string mailBody = rfqDataAccess.GetEmailBodyFromSP(entry.RowId);
                                    EmailService.SendMail(
                                        to: entry.VendorEmail,
                                        subject: $"Request For Quotation Of Indent:{oUserEntryEntity.rfqHead.IndentHead.Text}",
                                        body: mailBody
                                    );
                                }
                                catch (Exception ex)
                                {
                                    ApiLogService.writeApiLog(LogType.Exception, $"Failed to send email to {entry.VendorEmail}", ex.Message);
                                }
                            }
                        }


                    }

                }
            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** RFQ saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("RFQ saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }

        private static ApiOutputWrap managePreSaveValidations(rfqEntity oUserEntryEntity, Boolean lIsNewEntity, LogisticSessionData oLogisticSessionData)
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

        private static Dictionary<string, string> managePreSaveData(ref rfqEntity oUserEntryEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            Rfq_Head oRfqHead = oUserEntryEntity.rfqHead!;
            double? dWeigtht = 0;
            string sAddedGcRowIds = "", sDeletedGcRowIds = "";

            List<string> aAddedRowIds = new List<string>(); List<string> aDeletedRowIds = new List<string>();


            // Update manual fields 1st create specific 
            if (oRfqHead.DataState.DBAction == DBActionState.Create)
            {

                oUserEntryEntity.rfqHead.BusDept.Code = oLogisticSessionData.LoginDept.Code;
                oUserEntryEntity.rfqHead.BusDept.Text = oLogisticSessionData.LoginDept.Text;
                oUserEntryEntity.rfqHead.BusAcc.Code = oLogisticSessionData.LoginAccount.Code;
                oUserEntryEntity.rfqHead.BusAcc.Text = oLogisticSessionData.LoginAccount.Text;
                oUserEntryEntity.rfqHead.createuser2user = Int32.Parse((!String.IsNullOrEmpty(oLogisticSessionData.LoginUser.Code) ? oLogisticSessionData.LoginUser.Code.ToString() : "0"));
            }
            else if (oRfqHead.DataState.DBAction == DBActionState.Update)
            {
                oUserEntryEntity.rfqHead.updateuser2user = Int32.Parse((!String.IsNullOrEmpty(oLogisticSessionData.LoginUser.Code) ? oLogisticSessionData.LoginUser.Code.ToString() : "0"));
                oUserEntryEntity.rfqHead.updatedate = DateTime.Now;
            }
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
        private static rfqEntity saveEntityGraphByOrm(rfqEntity oPreProcessedEntity, Dictionary<string, string> oPreSaveData, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewEntry = (oPreProcessedEntity.rfqHead.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);
           // string sFinancialYear = "2024-2025";

            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "RFQ Save Block");

            object[] aTableObjects = { };
            rfqEntity oRetValue = new rfqEntity();

            ApiLogService.writeApiLog(LogType.Debug, "saverfqEntityGraphByOrm() 01", String.Format("Saved Begin. RFQ Entry mode is '{0}'", oPreProcessedEntity.rfqHead.DataState.DBAction));

            /* Name the save block for expection error handling, declare and pre not needed in RFQ */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "RFQ Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            sPostSaveSql = @"
                    exec lgt_sp_postSaveRFQEntity 
                        @nRowId = {0},
                        @lIsNewEntry = {1},
                        @nLoginBranchRowId = {2},
	                    @sFinancialYear = '{3}', 
                        @sJsonEntity ='{4}';
                        ";

            if (lIsNewEntry)
            {
                oPreProcessedEntity.rfqHead.rfq_Id = Path.GetRandomFileName().Replace(".", "");
            }
            aTableObjects = new List<Rfq_Head>() { oPreProcessedEntity.rfqHead! }.ToArray();
            oSaveSqls.Add("rfqHead",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(Rfq_Head)),
                        aTableObjects,
                        typeof(Rfq_Head).GetProperties(), -1)
                    );


            aTableObjects = oPreProcessedEntity.rfqEntry.ToArray();
            oSaveSqls.Add("rfqEntry",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(Rfq_Entry)),
                        aTableObjects,
                        typeof(Rfq_Entry).GetProperties(), oPreProcessedEntity.rfqHead.RowId)
                    );

            sSaveSql = sSaveSql + oSaveSqls["rfqHead"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["rfqHead"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["rfqHead"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["rfqEntry"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["rfqEntry"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["rfqEntry"].UpdateSql;

            sPostSaveSql = String.Format(sPostSaveSql,
                    oPreProcessedEntity.rfqHead.RowId, (lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    JsonConvert.SerializeObject(oPreProcessedEntity)

                );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);


            ApiLogService.writeApiLog(LogType.Debug, "saverfqEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);
            oRetValue = getEntityGraph(oPreProcessedEntity.rfqHead.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "saverfqEntityGraphByOrm() 03", String.Format("Save Done. Row Id, RFQ Id are {0} {1}", oRetValue.rfqHead.RowId, oRetValue.rfqHead.rfq_Id));

            return oRetValue;
        }

     
    }
}
