using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.CashMemo;

using LogisticsCoreApi.DataServices.Domain;
using Newtonsoft.Json;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.CoreDesign;
using RafaiWFCore.DataModel.Utility;
using RafaiWFCore.Utility;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Implementation;
using System;
using System.Collections.Generic;
using System.Data;
using Microsoft.Data.SqlClient;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Collections;
using LogisticsCoreApi.DomainDesign;
using RafaiWFOrm.RafaiWFOrm.Design;
using LogisticsCoreApi.DataServices.Contract;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Contract;
using UPI_API_INTEGRATION;
using System.Security;

namespace LogisticsCoreApi.DataServices.Transactions.CashMemo
{
    public class CashMemoDataAccess
    {

        public static Dictionary<string, string> CalulateGST(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            GSTCalulationDATAEntity oGSTCalulationDATAEntity = new GSTCalulationDATAEntity();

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
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_CalculateGSTLRWise", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@JWF_GST_STATE_COMPARE", JWF_GST_STATE_COMPARE);
                            oSqlCmd.Parameters.AddWithValue("@JWF_BUS_ACC_STATE", JWF_BUS_ACC_STATE);
                            oSqlCmd.Parameters.AddWithValue("@LRSstr", LRSstr);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(GSTDATA), typeof(GSTDATA).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0) {
                                oGSTCalulationDATAEntity.oGSTDATA = aDataObjects.Cast<GSTDATA>().ToList();
                            }
                        }
                    }
                }
                oRetValue.Add("CalulateGST", JsonConvert.SerializeObject(oGSTCalulationDATAEntity));                
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in CalulateGST()", oException);
            }

            return oRetValue;
        }
        public static Dictionary<string, string> getBookingChargesByLR(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            CashBookingChargesEntity oCashBookingChargesEntity = new CashBookingChargesEntity();

            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            try
            {


                int lr_row_id = Int32.Parse(oPageDataSpec["lr_row_id"]);
                if (lr_row_id > 0)
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getBookingChargesListByLR", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@lr_row_id", lr_row_id);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();


                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(ChargesDetails), typeof(ChargesDetails).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {


                                oCashBookingChargesEntity.oChargesDetails = aDataObjects.Cast<ChargesDetails>().ToList();




                            }


                        }
                    }
                }

                oRetValue.Add("BookingChargesByLRDataEntity", JsonConvert.SerializeObject(oCashBookingChargesEntity));
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getBookingChargesByLR()", oException);
            }
            return oRetValue;
        }


        public static Dictionary<string, string> getCashEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            CashMemoEntity oCashEntity = new CashMemoEntity();

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            oCashEntity = getCashEntityGraph(nEntityRowId);

            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("CashDataEntity", JsonConvert.SerializeObject(oCashEntity));
            oRetValue.Add("CashDetailEmptyRecord", JsonConvert.SerializeObject(getCashDetailEmptyRecord()));
            oRetValue.Add("CashChargeDetailEmptyRecord", JsonConvert.SerializeObject(getcashchallenChargesEmptyRecord()));
            oRetValue.Add("LRDetailEmptyRecord", JsonConvert.SerializeObject(getLRDATAEmptyRecord()));
            oRetValue.Add("LRListDetailEmptyRecord", JsonConvert.SerializeObject(getListLRDATAEmptyRecord()));

            oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));

            return oRetValue;
        }



        private static CashChallenDetailSales getCashDetailEmptyRecord()
        {
            CashChallenDetailSales oRetValue = new CashChallenDetailSales();
            ApiLogService.writeApiLog(LogType.Debug, "getCashDetailEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }
        private static LRData getLRDATAEmptyRecord()
        {
            LRData oRetValue = new LRData();
            ApiLogService.writeApiLog(LogType.Debug, "getLRDATAEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }
        private static List<LRData> getListLRDATAEmptyRecord()
        {
            List<LRData> oRetValue = new List<LRData>();
            ApiLogService.writeApiLog(LogType.Debug, "getListLRDATAEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }
        private static CashChallenChargeSales getcashchallenChargesEmptyRecord()
        {
            CashChallenChargeSales oRetValue = new CashChallenChargeSales();
            ApiLogService.writeApiLog(LogType.Debug, "getcashchallenChargesEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        private static CashMemoEntity getCashEntityGraph(int nEntityRowId)
        {
            CashMemoEntity oCashEntity = new CashMemoEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            AppDropdownListElement oAppDropdownList = new AppDropdownListElement();
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = new Dictionary<string, List<AppDropdownListElement>>();


            try
            {
                List<object> aGSTDataObjects = new List<object>();
                aGSTDataObjects = GetGstDetails("lgt_sp_getGST");
                oCashEntity.gstDetails = (GstDetails)aGSTDataObjects[0];

                List<object> aChargeDataObjects = new List<object>();
                aChargeDataObjects = GetChargesDetails("lgt_sp_getChargesList");
                oCashEntity.chargesDetails = aChargeDataObjects.Cast<ChargesDetails>().ToList();

                if (nEntityRowId < 0)
                {
                    oCashEntity.cashchallenHead = (CashCallenHeadSales)RafaiWFOrmImplementation.getNewDataObject(typeof(CashCallenHeadSales));

                    oCashEntity.cashchallenHead.EntryDate = DateTime.Now;
                    oCashEntity.cashchallenHead.isFinal = 0;

                    //oCashEntity.cashchallenHead.CashType = Convert.ToInt32(GetCashType());
                    /* For building new entity need to fetch own copy of 3 dropdown lists */
                    if (nEntityRowId < 0)
                    {

                        oDropdownListData = UtilityDataAccess.getPageDropdownLists("NEW_LAR");
                        oAppDropdownList = UtilityDataAccess.getAppDropdownListElementByRefText(oDropdownListData, "NEW_LAR", "CASHINVOICE");
                        oCashEntity.cashchallenHead.CashType.Code = oAppDropdownList.Code;
                        oCashEntity.cashchallenHead.CashType.Text = oAppDropdownList.Text;

                        oDropdownListData = UtilityDataAccess.getPageDropdownLists("BILL_RECEIPT_TYPES");
                        oAppDropdownList = UtilityDataAccess.getAppDropdownListElementByRefText(oDropdownListData, "BILL_RECEIPT_TYPES", "CASH");
                        oCashEntity.cashchallenHead.ModeOfPayment.Code = oAppDropdownList.Code;
                        oCashEntity.cashchallenHead.ModeOfPayment.Text = oAppDropdownList.Text;

                        

                    }
                    oCashEntity.cashchallenCharges = new List<CashChallenChargeSales>();
                    oCashEntity.cashchallendetails = new List<CashChallenDetailSales>();
                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getCashMemoEntityGraph", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(CashCallenHeadSales), typeof(CashCallenHeadSales).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                oCashEntity.cashchallenHead = (CashCallenHeadSales)aDataObjects[0];


                                // Read 2nd result i.e. cashDetails
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(CashChallenDetailSales), typeof(CashChallenDetailSales).GetProperties(), oSqlReader);
                                oCashEntity.cashchallendetails = aDataObjects.Cast<CashChallenDetailSales>().ToList();


                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(CashChallenChargeSales), typeof(CashChallenChargeSales).GetProperties(), oSqlReader);
                                oCashEntity.cashchallenCharges = aDataObjects.Cast<CashChallenChargeSales>().ToList();

                            }

                           
                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getcashEntityGraph()", oException);
            }

            return oCashEntity;
        }


        private static List<object> GetGstDetails(string ProcName)
        {
            SqlDataReader oSqlReader = null!;
            List<object> aDataObjects = new List<object>();
            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            {
                using (SqlCommand oSqlCmd = new SqlCommand(ProcName, oSqlConn))
                {
                    oSqlCmd.CommandType = CommandType.StoredProcedure;

                    try
                    {
                        oSqlConn.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(GstDetails), typeof(GstDetails).GetProperties(), oSqlReader);
                    }
                    catch (Exception oException)
                    {
                        ApiLogService.writeExceptionApiLog("Exception in getcashEntityGraph()GetGstDetails", oException);


                    }

                }

            }
            return aDataObjects;
        }

      

       
        private static List<object> GetChargesDetails(string ProcName)
        {
            SqlDataReader oSqlReader = null!;
            List<object> aDataObjects = new List<object>();
            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            {
                using (SqlCommand oSqlCmd = new SqlCommand(ProcName, oSqlConn))
                {
                    oSqlCmd.CommandType = CommandType.StoredProcedure;

                    try
                    {
                        oSqlConn.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(ChargesDetails), typeof(ChargesDetails).GetProperties(), oSqlReader);
                    }
                    catch (Exception oException)
                    {
                        ApiLogService.writeExceptionApiLog("Exception in getcashEntityGraph() GetChargesDetails", oException);


                    }

                }

            }
            return aDataObjects;
        }

        private static Dictionary<string, string> managePreSaveCashData(CashMemoEntity oUserEntryCashEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            CashCallenHeadSales ocashchallenHead = oUserEntryCashEntity.cashchallenHead!;
            double? dWeigtht = 0;
            List<CASHLRSTATUS> oCASHLRSTATUS = new List<CASHLRSTATUS>();
            string sLRLastStatusIDs = "", sDeletedGcRowIds = "", sAddedGCRowIds = "",
            sDeletedChargesRowIds = "", sJSONData = ""; ;

            //ApiLogService.writeApiLog(LogType.Debug, "managePreSavecashData() 01",
            //    String.Format("{0} {1}", ocashcallenHead.DataState.DBAction, JsonConvert.SerializeObject(ocashcallenHead.LhsNoToLink)));

            // cash can be added to LHS only during new cash save else ignore value from UI by sending Lhs head row id = -1
            //oRetValues.Add("LhsHeadRowId", ((ocashcallenHead.DataState.DBAction == DBActionState.Create) ? ocashcallenHead.LhsNoToLink.Code! : "-1"));

            // Update manual fields 1st create specific 
            if (ocashchallenHead.DataState.DBAction == DBActionState.Create)
            {
                // Pradeep 12-Jan-2024 Now one time script will migrate all branches at go live
                // migrateBranchToNewcashIdScheme(oLogisticSessionData); 

                ocashchallenHead.CreatedByBranch.Code = oLogisticSessionData.LoginBranch.Code;

                ocashchallenHead.CreatedByUser.Code = oLogisticSessionData.LoginUser.Code;
                ocashchallenHead.CreatedForAccount.Code = oLogisticSessionData.LoginAccount.Code;
                ocashchallenHead.CreatedByDept.Code = oLogisticSessionData.LoginDept.Code;
            }


            ocashchallenHead.DataState.DBAction = (ocashchallenHead.DataState.DBAction == DBActionState.Create) ? ocashchallenHead.DataState.DBAction : DBActionState.Update;

            // get added and deleted GC nos as comma seprated list
            List<string> aLRLastStatusIDs = new List<string>(); List<string> aDeletedGcRowIds = new List<string>();
            List<string> aAddedGCRowIds = new List<string>();
            List<string> aDeletedChargesRowIds = new List<string>();

            foreach (CashChallenDetailSales oCashDetail in oUserEntryCashEntity.cashchallendetails)
            {
                if (oCashDetail.DataState.DBAction == DBActionState.Delete)
                {
                    CASHLRSTATUS ooCASHLRSTATUS = new CASHLRSTATUS();
                    ooCASHLRSTATUS.LrRowId = oCashDetail.LrID;
                    ooCASHLRSTATUS.StatusRowId = oCashDetail.last_lr_ops_status2app_elm;
                    ooCASHLRSTATUS.DbAction = "Delete";
                    oCASHLRSTATUS.Add(ooCASHLRSTATUS);
                    aDeletedGcRowIds.Add(oCashDetail.LrID.ToString()!);
                    aLRLastStatusIDs.Add(oCashDetail.last_lr_ops_status2app_elm.ToString()!);
                }
                if (oCashDetail.DataState.DBAction == DBActionState.Create)
                {

                    aAddedGCRowIds.Add(oCashDetail.LrID.ToString()!);

                }
            }


            if (oCASHLRSTATUS.Count > 0)
            {
                sJSONData = JsonConvert.SerializeObject(oCASHLRSTATUS);
            }
            sLRLastStatusIDs = string.Join(",", aLRLastStatusIDs.ToArray());
            sDeletedGcRowIds = string.Join(",", aDeletedGcRowIds.ToArray());

            sAddedGCRowIds = string.Join(",", aAddedGCRowIds.ToArray());
            sDeletedChargesRowIds = string.Join(",", aDeletedChargesRowIds.ToArray());

            oRetValues.Add("LRLastStatusIDs", sLRLastStatusIDs);
            oRetValues.Add("DeletedGcRowIds", sDeletedGcRowIds);
            oRetValues.Add("AddedGCRowIds", sAddedGCRowIds);
            oRetValues.Add("JsonData", sJSONData);
            //if (oUserEntryCashEntity.cashchallenHead.RowId == -1)
            //{
            if (!string.IsNullOrWhiteSpace(sAddedGCRowIds))
            { 
            
                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_checkDuplicateLrId", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("sAddedGCRowIds", sAddedGCRowIds);
                        
                        SqlParameter outputParam = new SqlParameter("outputparameter", SqlDbType.VarChar, -1); // -1 for MAX
                        outputParam.Direction = ParameterDirection.Output;
                        oSqlCmd.Parameters.Add(outputParam);

                        try
                        {
                            oSqlConn.Open();
                            oSqlCmd.ExecuteNonQuery();
                            string resultMessage = outputParam.Value?.ToString();
                            if (!string.IsNullOrEmpty(resultMessage))
                            {
                                oRetValues["DuplicateLrError"] = resultMessage;
                                return oRetValues;
                            }

                        }
                        catch (SqlException ex)
                        {
                            // Look for specific message from the stored procedure
                            if (ex.Message.Contains("Cash Invoice Already Created"))
                            {
                                oRetValues["DuplicateLrError"] = ex.Message;
                                return oRetValues;
                            }

                            throw new Exception("Unexpected SQL error: " + ex.Message);
                        }
                    }
                }
            }
            return oRetValues;
        }


        public static ApiOutputWrap DeleteCashMemo(string sParmsJson, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            SqlDataReader oSqlReader = null!;
            Dictionary<string, string>? oInputParms = new Dictionary<string, string>();

            try
            {
                oInputParms = JsonConvert.DeserializeObject<Dictionary<string, string>>(sParmsJson);

                int docTypeTbl_id = Convert.ToInt32(oInputParms["docTypeTbl_id"]);
                int docRowid = Convert.ToInt32(oInputParms["docRowid"]);

                ApiLogService.writeApiLog(LogType.Debug, "DeleteCashMemo() - Input", JsonConvert.SerializeObject(oInputParms));

                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("usp_cancel_Doc", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@docTypeTbl_id", docTypeTbl_id);
                        oSqlCmd.Parameters.AddWithValue("@docRowid", docRowid);

                        oSqlConn.Open();
                        oSqlCmd.ExecuteNonQuery();
                    }
                }

                oApiOutputWrap.Result = 1;
                oApiOutputWrap.DataOutPackets.Add("DeleteCashMemo", "Success");
                ApiLogService.writeApiLog(LogType.Debug, "DeleteCashMemo() - Success", $"Deleted docTypeTbl_id: {docTypeTbl_id}, docRowid: {docRowid}");
            }
            catch (Exception ex)
            {
                string sExceptionMsg = "Error in DeleteCashMemo API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, ex);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add("DeleteCashMemo", sExceptionMsg);
            }

            return oApiOutputWrap;
        }



        public static ApiOutputWrap saveCashEntityGraphMain(string sUserEntryCashEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSavecashData = new Dictionary<string, string>();

            CashMemoEntity? oUserEntryCashMemoEntity = null;
            CashMemoEntity? oSavedCashMemoEntity = null;
            string sStatusMsg = "";
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewCashEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryCashMemoEntity = JsonConvert.DeserializeObject<CashMemoEntity>(sUserEntryCashEntityGraph);
                lIsNewCashEntry = (oUserEntryCashMemoEntity.cashchallenHead.DataState.DBAction == DBActionState.Create) ? true : false;

                //Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  

                

                sStatusMsg = (oUserEntryCashMemoEntity.cashchallenHead.DataState.DBAction == DBActionState.Create) ?
                    "New Cash Invoice Entry created successfully with Cash Invoice as '{0}'." : "Existing Cash Invoice Entry with Id '{0}' saved successfully.";

                oPreSavecashData = managePreSaveCashData(oUserEntryCashMemoEntity!, oLogisticSessionData);
                if (oPreSavecashData.ContainsKey("DuplicateLrError"))
                {
                    oRetData.Add("StatusMsg", oPreSavecashData["DuplicateLrError"]);
                    return new ApiOutputWrap() { Result = -1, ErrorMsg = oPreSavecashData["DuplicateLrError"], DataOutPackets = oRetData };
                }
                oSavedCashMemoEntity = saveCashEntityGraphByOrm(oUserEntryCashMemoEntity!, oPreSavecashData, oLogisticSessionData);

                oRetData.Add("DocRowId", String.Format("{0}", oSavedCashMemoEntity.cashchallenHead.RowId));
                oRetData.Add("DocEntityId", String.Format("{0}", oSavedCashMemoEntity.cashchallenHead.InvoiceNo));
                // Handle duplicate LR error from SP before proceeding
              
                oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedCashMemoEntity.cashchallenHead.InvoiceNo!));

                UPI_CALL uPI_CALL = new UPI_CALL();

                if (lIsNewCashEntry)
                {
                    //string upiXml = BuildUPIXml(oSavedCashMemoEntity.cashchallenHead, oLogisticSessionData);
                    string upiXml = BuildUPIXml(oSavedCashMemoEntity.cashchallenHead);


                    oRetData.Add("DataEntity", JsonConvert.SerializeObject(getCashEntityGraph(-1)));
                    if (((oSavedCashMemoEntity.cashchallenHead.ModeOfPayment.Text).ToUpper() == "UPI" || (oSavedCashMemoEntity.cashchallenHead.ModeOfPayment.Text).ToUpper() == "UPI CREDIT") && oSavedCashMemoEntity.cashchallenHead.IsApplyPhonepayintergration==1)
                    {
                        uPI_CALL.GenerateNewQR(oSavedCashMemoEntity.cashchallenHead.InvoiceNo, oSavedCashMemoEntity.cashchallenHead.TotalAmount ?? 0,
                        oSavedCashMemoEntity.cashchallenHead.RowId, 122, upiXml);

                    }
                   
                }
                else
                {
                    oRetData.Add("DataEntity", JsonConvert.SerializeObject(getCashEntityGraph(oSavedCashMemoEntity.cashchallenHead.RowId)));
                }
                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };

            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** savecashEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("savecashEntityGraphMain()", oException);
            }
            return oRetResponse;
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

        public static string BuildUPIXml(CashCallenHeadSales cashHead)
        {
            StringBuilder sb = new StringBuilder();

            // VMASTERINSERT block
            sb.Append("<VMASTERINSERT>");
            sb.Append($"<IS_EDIT>0</IS_EDIT>");
            sb.Append($"<VCH_REMARKS>{cashHead.Remarks ?? ""}</VCH_REMARKS>");
            sb.Append($"<DOC_NUM>{cashHead.InvoiceNo ?? ""}</DOC_NUM>");
            sb.Append($"<VCH_DATE>{cashHead.EntryDate:dd/MM/yyyy}</VCH_DATE>");
            sb.Append($"<VCH_BELONGS2FIN_YEAR>{cashHead.CreatedByDept.Code}</VCH_BELONGS2FIN_YEAR>");
            sb.Append($"<VCH_CREATEDBY2USER>{cashHead.CreatedByUser?.Code}</VCH_CREATEDBY2USER>");
            sb.Append($"<VCH_CREATEDFOR2BUS_ACC>{cashHead.CreatedForAccount?.Code}</VCH_CREATEDFOR2BUS_ACC>");
            sb.Append($"<VMASTER2BUSDEPT>{cashHead.CreatedByDept.Code}</VMASTER2BUSDEPT>");
            sb.Append($"<VMASTER2BRANCH>{cashHead.CreatedByBranch.Code}</VMASTER2BRANCH>");
            sb.Append($"<VCH_STATUS2APP_ELM>268435547</VCH_STATUS2APP_ELM>"); // ACTIVE
            sb.Append($"<VMASTER2VOUCHERTYPE>268435456</VMASTER2VOUCHERTYPE>");
            sb.Append($"<VCH_DOC_TYPE2APP_ELM>268435779</VCH_DOC_TYPE2APP_ELM>");
            sb.Append("</VMASTERINSERT>");

            // Debit entry
            sb.Append("<VDETAILINSERT>");
            sb.Append($"<AMOUNT>{cashHead.TotalAmount ?? 0}</AMOUNT>");
            sb.Append($"<VOUCHERDETAIL2LEDGERS>268454872</VOUCHERDETAIL2LEDGERS>");
            sb.Append($"<VCH_AMT_TYPE2APP_ELM>268435634</VCH_AMT_TYPE2APP_ELM>");
            sb.Append("</VDETAILINSERT>");

            // Credit entry
            sb.Append("<VDETAILINSERT>");
            sb.Append($"<AMOUNT>{cashHead.TotalAmount ?? 0}</AMOUNT>");
            sb.Append($"<VOUCHERDETAIL2LEDGERS>268453232</VOUCHERDETAIL2LEDGERS>");
            sb.Append($"<VCH_AMT_TYPE2APP_ELM>268435687</VCH_AMT_TYPE2APP_ELM>");
            sb.Append("</VDETAILINSERT>");

            // Bill challen details
            sb.Append("<BILLCHALLEN_DET>");
            sb.Append($"<AMOUNT>{cashHead.TotalAmount ?? 0}</AMOUNT>");
            sb.Append("<BALANCE>0</BALANCE>");
            sb.Append($"<TDS>{cashHead.TDS ?? 0}</TDS>");
            sb.Append($"<RECD_AMT>{cashHead.Total_Received_Amount ?? cashHead.TotalAmount ?? 0}</RECD_AMT>");
            sb.Append("<EXCESS_AMT>0</EXCESS_AMT>");
            sb.Append("<BILL_CHAL_DET2BILL_RECEIPT></BILL_CHAL_DET2BILL_RECEIPT>");
            sb.Append("</BILLCHALLEN_DET>");

            return sb.ToString();
        }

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
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_showqrstring", oSqlConn))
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


        private static CashMemoEntity saveCashEntityGraphByOrm(CashMemoEntity oPreProcessedCashEntity, Dictionary<string, string> oPreSaveCashData, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewCashEntry = (oPreProcessedCashEntity.cashchallenHead.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear = oLogisticSessionData.FinancialYearObj.Text.Substring(oLogisticSessionData.FinancialYearObj.Text.Length - 2);

            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "cash Save Block");

            object[] aTableObjects = { };
            CashMemoEntity oRetValue = new CashMemoEntity();

            ApiLogService.writeApiLog(LogType.Debug, "savecashEntityGraphByOrm() 01", String.Format("Saved Begin. cash Entry mode is '{0}'", oPreProcessedCashEntity.cashchallenHead.DataState.DBAction));

            /* Name the save block for expection error handling, declare and pre not needed in cash */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "Cash Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            sPostSaveSql = @"
            exec lgt_sp_postSaveCashInvoiceEntity 
                @ChHDID = {0},
                @LoginBranchID = {1},
                @LoginAccountID = {2},
                @LoginUserID = '{3}',   
                @LoginDeptID = '{4}', 
                @isNew = {5},
                @sLRLastStatusIDs = '{6}', 
                @sDeletedGcRowIds = '{7}',
                @sAddedGCRowIds = '{8}',
                @JsonData = '{9}',
                @finYearID = '{10}',
                @LoginGodownId={11},
                @ApproveRowid={12}"
            ;





            if (lIsNewCashEntry)
            {
                oPreProcessedCashEntity.cashchallenHead.InvoiceNo = Path.GetRandomFileName().Replace(".", "");//GetInvoiceNumber(Convert.ToString(oLogisticSessionData.LoginBranch.Code));//
            }

            aTableObjects = new List<CashCallenHeadSales>() { oPreProcessedCashEntity.cashchallenHead! }.ToArray();
            oSaveSqls.Add("ChallenHeadSales",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(CashCallenHeadSales)),
                        aTableObjects,
                        typeof(CashCallenHeadSales).GetProperties(), -1)
                    );



            aTableObjects = oPreProcessedCashEntity.cashchallendetails.ToArray();
            oSaveSqls.Add("ChallenDetailsSales",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(CashChallenDetailSales)),
                        aTableObjects,
                        typeof(CashChallenDetailSales).GetProperties(), oPreProcessedCashEntity.cashchallenHead.RowId)
                    );

            aTableObjects = oPreProcessedCashEntity.cashchallenCharges.ToArray();

            oSaveSqls.Add("ChallenChargesSales",
                    RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(CashChallenChargeSales)),
                    aTableObjects,
                    typeof(CashChallenChargeSales).GetProperties(), oPreProcessedCashEntity.cashchallenHead.RowId)
                );

            sSaveSql = sSaveSql + oSaveSqls["ChallenHeadSales"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["ChallenHeadSales"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["ChallenHeadSales"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["ChallenDetailsSales"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["ChallenDetailsSales"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["ChallenDetailsSales"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["ChallenChargesSales"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["ChallenChargesSales"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["ChallenChargesSales"].UpdateSql;



            sPostSaveSql = String.Format(sPostSaveSql, oPreProcessedCashEntity.cashchallenHead.RowId,
                  oLogisticSessionData.LoginBranch.Code, oLogisticSessionData.LoginAccount.Code,
                  oLogisticSessionData.LoginUser.Code, oLogisticSessionData.LoginDept.Code,
                  (@lIsNewCashEntry ? "1" : "0"), oPreSaveCashData["LRLastStatusIDs"], oPreSaveCashData["DeletedGcRowIds"], oPreSaveCashData["AddedGCRowIds"], oPreSaveCashData["JsonData"], oLogisticSessionData.FinancialYearObj.Code
              , oLogisticSessionData.LoginGodown.Code, oPreProcessedCashEntity.cashchallenHead.RowId);


            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "savecashEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);

           

            oRetValue = getCashEntityGraph(oPreProcessedCashEntity.cashchallenHead.RowId);

            return oRetValue;
        }

        public static Dictionary<string, string> GetLRData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            List<LRData> oLRData = new List<LRData>();

            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            try
            {
                int LRID = Int32.Parse(oPageDataSpec["LRID"]);
                string sGCRowIds = oPageDataSpec["LRID"];
                int nLoginBranchRowId = Int32.Parse(oPageDataSpec["sLoginBranchRowId"]);
                int nPartyRowId = Int32.Parse(oPageDataSpec["sPartyRowId"]);                

                if (LRID != 0)
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_SelectedGcForCashInvoice", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@LRID", LRID);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LRData), typeof(LRData).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                if (aDataObjects.Count > 0) {
                                    oLRData = aDataObjects.Cast<LRData>().ToList();                            
                                }

                            }
                        }                        
                    }
                }
                oRetValue.Add("LRDetailsData", JsonConvert.SerializeObject(oLRData));

                Dictionary<string, BaseAppliedChargeTmpl> oRetResult = ContractDataAccess.getDrsContractChargesMain(sGCRowIds, nLoginBranchRowId, nPartyRowId);
                oRetValue.Add("CashMemoAppliedCharges", JsonConvert.SerializeObject(oRetResult));
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in GetLRData()", oException);
            }

            return oRetValue;
        }

        public static ApiOutputWrap CancelCashInvoiceData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            List<LRData> oLRData = new List<LRData>();
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            try
            {

                string sStatusMsg = "Existing Cash Invoice Entry with Id '{0}' deleted successfully.";
                //int LRID = Int32.Parse(oPageDataSpec["LRID"]);
                int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);
                string InvoiceNo = Convert.ToString(oPageDataSpec["InvoiceNo"]);
                string CancelNote = Convert.ToString(oPageDataSpec["CancelNote"]);

                if (nEntityRowId > 0)
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_DeleteCashInvoice", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);
                            oSqlCmd.Parameters.AddWithValue("@CancelNote", CancelNote);
                            // @ReturnVal could be any name
                            //var returnParameter = oSqlCmd.Parameters.Add("@ReturnVal", SqlDbType.Int);
                            //returnParameter.Direction = ParameterDirection.ReturnValue;

                            oSqlConn.Open();
                            oSqlCmd.ExecuteNonQuery();
                            //var result = returnParameter.Value;




                        }
                    }
                }

                oRetValue.Add("DocRowId", String.Format("{0}", nEntityRowId));
                oRetValue.Add("DocEntityId", String.Format("{0}", InvoiceNo));
                oRetValue.Add("StatusMsg", String.Format(sStatusMsg, InvoiceNo!));
               
                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetValue };

            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in CancelCashInvoiceData()", oException);

                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** CancelCashInvoiceData() Exception Info **", oException.Message);

                oRetValue.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetValue };
                ApiLogService.writeExceptionApiLog("CancelCashInvoiceData()", oException);

            }




            return oRetResponse;
        }
        public static ApiOutputWrap PostSaveCsApprove(List<int> selectedRowIds, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            try
            {
                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    oSqlConn.Open();

                    // A CS approval list can be left open while its settlement is changed in another tab.
                    // Validate every selected CS again inside the posting transaction so an old screen can
                    // never post a challan that is now Cash/Credit (or is no longer pending approval).
                    using (SqlTransaction oSqlTransaction = oSqlConn.BeginTransaction())
                    {
                        List<int> aInvalidRowIds = GetIneligibleCsApprovalRowIds(oSqlConn, oSqlTransaction, selectedRowIds);
                        if (aInvalidRowIds.Count > 0)
                        {
                            oSqlTransaction.Rollback();
                            oApiOutputWrap.Result = -1;
                            oApiOutputWrap.ErrorMsg = "Approval was not completed. One or more selected CS records have been changed to Cash/Credit or are no longer pending approval. Refresh the CS Approval list and select the remaining records again.";
                            oApiOutputWrap.DataOutPackets.Add("InvalidRowIds", JsonConvert.SerializeObject(aInvalidRowIds));
                            return oApiOutputWrap;
                        }

                        foreach (var rowId in selectedRowIds.Distinct())
                        {
                            using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_postSaveCashInvoiceEntity", oSqlConn, oSqlTransaction))
                            {
                                oSqlCmd.CommandType = CommandType.StoredProcedure;
                                oSqlCmd.Parameters.AddWithValue("@ChHDID", rowId);
                                oSqlCmd.Parameters.AddWithValue("@LoginBranchID", oLogisticSessionData.LoginBranch.Code);
                                oSqlCmd.Parameters.AddWithValue("@LoginAccountID", oLogisticSessionData.LoginAccount.Code);
                                oSqlCmd.Parameters.AddWithValue("@LoginUserID", oLogisticSessionData.LoginUser.Code);
                                oSqlCmd.Parameters.AddWithValue("@LoginDeptID", oLogisticSessionData.LoginDept.Code);
                                oSqlCmd.Parameters.AddWithValue("@isNew", 0);
                                oSqlCmd.Parameters.AddWithValue("@sLRLastStatusIDs", "");
                                oSqlCmd.Parameters.AddWithValue("@sDeletedGcRowIds", "");
                                oSqlCmd.Parameters.AddWithValue("@sAddedGCRowIds", "");
                                oSqlCmd.Parameters.AddWithValue("@JsonData", "");
                                oSqlCmd.Parameters.AddWithValue("@finYearID", 0);
                                oSqlCmd.Parameters.AddWithValue("@LoginGodownId", DBNull.Value);
                                oSqlCmd.Parameters.AddWithValue("@ApproveRowid", rowId);

                                oSqlCmd.CommandTimeout = 360;
                                oSqlCmd.ExecuteNonQuery();
                            }
                        }

                        oSqlTransaction.Commit();
                    }
                }

                oApiOutputWrap.Result = 1;
                oApiOutputWrap.DataOutPackets.Add("Message", $"{selectedRowIds.Count} records approved successfully.");
            }
            catch (Exception ex)
            {
                string sExceptionMsg = "Error in PostSaveCsApprove: " + ex.Message;
                ApiLogService.writeExceptionApiLog(sExceptionMsg, ex);
                oApiOutputWrap.Result = -1;
                oApiOutputWrap.ErrorMsg = sExceptionMsg;
            }

            return oApiOutputWrap;
        }

        public static ApiOutputWrap CheckCsApprovalEligibility(List<int> selectedRowIds, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();

            try
            {
                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    oSqlConn.Open();
                    List<int> aInvalidRowIds = GetIneligibleCsApprovalRowIds(oSqlConn, null, selectedRowIds);

                    oApiOutputWrap.Result = 1;
                    oApiOutputWrap.DataOutPackets.Add("InvalidRowIds", JsonConvert.SerializeObject(aInvalidRowIds));
                    oApiOutputWrap.DataOutPackets.Add("Message", aInvalidRowIds.Count > 0
                        ? "Selected CS record is no longer available for approval because it has been settled by Cash/Credit or changed in another session. The selection has been removed."
                        : "CS records are available for approval.");
                }
            }
            catch (Exception ex)
            {
                string sExceptionMsg = "Error in CheckCsApprovalEligibility: " + ex.Message;
                ApiLogService.writeExceptionApiLog(sExceptionMsg, ex);
                oApiOutputWrap.Result = -1;
                oApiOutputWrap.ErrorMsg = sExceptionMsg;
            }

            return oApiOutputWrap;
        }

        private static List<int> GetIneligibleCsApprovalRowIds(SqlConnection oSqlConn, SqlTransaction oSqlTransaction, IEnumerable<int> aSelectedRowIds)
        {
            List<int> aInvalidRowIds = new List<int>();

            foreach (int nRowId in aSelectedRowIds.Where(x => x > 0).Distinct())
            {
                const string sSql = @"
DECLARE @ApproveStatusId INT = dbo.rwf_fn_getAppListElmRowId('CS_APPROVE_STATUS', 'INITIATE');
DECLARE @CashModeId INT = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES', 'CASH');
DECLARE @CreditModeId INT = dbo.rwf_fn_getAppListElmRowId('BILL_RECEIPT_TYPES', 'CREDIT');

SELECT CASE WHEN EXISTS
(
    SELECT 1
    FROM TBL_CHALLEN_HEAD_SALES WITH (UPDLOCK, HOLDLOCK)
    WHERE row_id = @RowId
      AND chal_sale_sub_type = 'CS'
      AND ISNULL(isFinal, 0) = 1
      AND (approvestatus2applist = @ApproveStatusId OR approvestatus2applist IS NULL)
      AND ISNULL(receiptmode2AppElm, 0) NOT IN (@CashModeId, @CreditModeId)
) THEN 1 ELSE 0 END;";

                using (SqlCommand oSqlCmd = new SqlCommand(sSql, oSqlConn))
                {
                    if (oSqlTransaction != null)
                    {
                        oSqlCmd.Transaction = oSqlTransaction;
                    }

                    oSqlCmd.Parameters.AddWithValue("@RowId", nRowId);
                    bool lIsEligible = Convert.ToInt32(oSqlCmd.ExecuteScalar()) == 1;
                    if (!lIsEligible)
                    {
                        aInvalidRowIds.Add(nRowId);
                    }
                }
            }

            return aInvalidRowIds;
        }


        public static ApiOutputWrap UpdateCsApprovalReceiptDetails(string sUpdateParms, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();

            try
            {
                Dictionary<string, string>? oUpdateParms = JsonConvert.DeserializeObject<Dictionary<string, string>>(sUpdateParms);
                if (oUpdateParms == null)
                {
                    throw new Exception("Invalid update parameters.");
                }

                int nCashMemoRowId = Convert.ToInt32(oUpdateParms["RowId"]);
                int nReceiptMode = Convert.ToInt32(oUpdateParms["ModeofReceiptCode"]);
                string sTransactionNo = oUpdateParms.ContainsKey("ChequeTransactionNo") ? Convert.ToString(oUpdateParms["ChequeTransactionNo"]) ?? "" : "";
                string sTransactionDate = oUpdateParms.ContainsKey("ChequeTransactionDate") ? Convert.ToString(oUpdateParms["ChequeTransactionDate"]) ?? "" : "";
                int nBankLedger = oUpdateParms.ContainsKey("BankLedgerCode") && !String.IsNullOrWhiteSpace(oUpdateParms["BankLedgerCode"])
                    ? Convert.ToInt32(oUpdateParms["BankLedgerCode"])
                    : -1;
                double nTds = oUpdateParms.ContainsKey("TDS") && !String.IsNullOrWhiteSpace(oUpdateParms["TDS"])
                    ? Convert.ToDouble(oUpdateParms["TDS"])
                    : 0;
                double nDeduction = oUpdateParms.ContainsKey("Deduction") && !String.IsNullOrWhiteSpace(oUpdateParms["Deduction"])
                    ? Convert.ToDouble(oUpdateParms["Deduction"])
                    : 0;
                double nDoorDeliveryAmount = oUpdateParms.ContainsKey("DoorDeliveryAmount") && !String.IsNullOrWhiteSpace(oUpdateParms["DoorDeliveryAmount"])
                    ? Convert.ToDouble(oUpdateParms["DoorDeliveryAmount"])
                    : 0;
                double nHamaliAmount = oUpdateParms.ContainsKey("HamaliAmount") && !String.IsNullOrWhiteSpace(oUpdateParms["HamaliAmount"])
                    ? Convert.ToDouble(oUpdateParms["HamaliAmount"])
                    : 0;
                double nTotalReceivedAmount = oUpdateParms.ContainsKey("TotalReceivedAmount") && !String.IsNullOrWhiteSpace(oUpdateParms["TotalReceivedAmount"])
                    ? Convert.ToDouble(oUpdateParms["TotalReceivedAmount"])
                    : 0;
                LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);
                Int32.TryParse(oLogisticSessionData.LoginBranch.Code, out int nLoginBranchId);
                Int32.TryParse(oLogisticSessionData.FinancialYearObj.Code, out int nFinYearId);
                object oLoginGodownId = DBNull.Value;
                if (Int32.TryParse(oLogisticSessionData.LoginGodown.Code, out int nLoginGodownId) && nLoginGodownId > 0)
                {
                    oLoginGodownId = nLoginGodownId;
                }

                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_UpdateCashMemoReceiptDetailsForApproval", oSqlConn))
                {
                    oSqlCmd.CommandType = CommandType.StoredProcedure;
                    oSqlCmd.CommandTimeout = 120;
                    oSqlCmd.Parameters.AddWithValue("@nCashMemoRowId", nCashMemoRowId);
                    oSqlCmd.Parameters.AddWithValue("@nReceiptMode", nReceiptMode);
                    oSqlCmd.Parameters.AddWithValue("@sTransactionNo", sTransactionNo);
                    oSqlCmd.Parameters.AddWithValue("@dTransactionDate", String.IsNullOrWhiteSpace(sTransactionDate) ? DBNull.Value : Convert.ToDateTime(sTransactionDate));
                    oSqlCmd.Parameters.AddWithValue("@nBankLedger", nBankLedger);
                    oSqlCmd.Parameters.AddWithValue("@nTds", nTds);
                    oSqlCmd.Parameters.AddWithValue("@nDeduction", nDeduction);
                    oSqlCmd.Parameters.AddWithValue("@nDoorDeliveryAmount", nDoorDeliveryAmount);
                    oSqlCmd.Parameters.AddWithValue("@nHamaliAmount", nHamaliAmount);
                    oSqlCmd.Parameters.AddWithValue("@nTotalReceivedAmount", nTotalReceivedAmount);
                    oSqlCmd.Parameters.AddWithValue("@LoginBranchID", nLoginBranchId);
                    oSqlCmd.Parameters.AddWithValue("@finYearID", nFinYearId);
                    oSqlCmd.Parameters.AddWithValue("@LoginGodownId", oLoginGodownId);

                    oSqlConn.Open();
                    using (SqlDataReader oSqlReader = oSqlCmd.ExecuteReader())
                    {
                        if (oSqlReader.Read())
                        {
                            Dictionary<string, object> oUpdatedRow = new Dictionary<string, object>();
                            for (int nColIndex = 0; nColIndex < oSqlReader.FieldCount; nColIndex++)
                            {
                                oUpdatedRow[oSqlReader.GetName(nColIndex)] = oSqlReader.GetValue(nColIndex);
                            }
                            oRetData.Add("UpdatedReceiptDetails", JsonConvert.SerializeObject(oUpdatedRow));
                        }
                    }
                }

                oRetData.Add("Message", "Receipt details updated successfully.");
                oApiOutputWrap.Result = 1;
                oApiOutputWrap.DataOutPackets = oRetData;
            }
            catch (Exception ex)
            {
                string sExceptionMsg = "Error in UpdateCsApprovalReceiptDetails: " + ex.Message;
                ApiLogService.writeExceptionApiLog(sExceptionMsg, ex);
                oApiOutputWrap.Result = -1;
                oApiOutputWrap.ErrorMsg = sExceptionMsg;
                oApiOutputWrap.DataOutPackets = oRetData;
            }

            return oApiOutputWrap;
        }



    }
}
