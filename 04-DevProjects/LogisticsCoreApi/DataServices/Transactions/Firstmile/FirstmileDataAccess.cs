using LogisticsCoreApi.DataModel.RafaiWFOrm.Contract;

using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Firstmile;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Gdm;
using LogisticsCoreApi.DataServices.Contract;
using LogisticsCoreApi.DataServices.Domain;
using LogisticsCoreApi.DomainDesign;
using Microsoft.Data.SqlClient;
using Newtonsoft.Json;
using Newtonsoft.Json.Linq;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.CoreDesign;
using RafaiWFCore.DataModel.Utility;
using RafaiWFCore.Utility;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Design;
using RafaiWFOrm.RafaiWFOrm.Implementation;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Data;
using System.Data.Entity.ModelConfiguration.Configuration;
using System.Linq;
using System.Reflection;
using System.Text;
using System.Threading.Tasks;
using System.Xml.Linq;
using static System.Net.Mime.MediaTypeNames;
namespace LogisticsCoreApi.DataServices.Transactions.Firstmile
{
    public class FirstmileDataAccess
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            FirstmileDataEntity oEntity = new FirstmileDataEntity();

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);


            oEntity = getEntityGraph(nEntityRowId);

            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
            oRetValue.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDetailEmptyRecord()));

            oRetValue.Add("SaleChargeEmptyRecord", JsonConvert.SerializeObject(getSaleChargeEmptyRecord()));           
            oRetValue.Add("ListSaleChargeEmptyRecord", JsonConvert.SerializeObject(getListSaleChargeEmptyRecord()));

            // oRetValue.Add("PurchaseChargeEmptyRecord", JsonConvert.SerializeObject(getPurchaseChargeEmptyRecord())); 
            oRetValue.Add("FirstmileChargeEmptyRecord", JsonConvert.SerializeObject(getFirstmileChargeEmptyRecord()));
            oRetValue.Add("LRDetailEmptyRecord", JsonConvert.SerializeObject(getLRDATAEmptyRecord()));
            oRetValue.Add("LRListDetailEmptyRecord", JsonConvert.SerializeObject(getListLRDATAEmptyRecord()));
            oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));

            return oRetValue;
        }

        private static FirstmileDetail getDetailEmptyRecord()
        {
            FirstmileDetail oRetValue = new FirstmileDetail();
            oRetValue = (FirstmileDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(FirstmileDetail));
            oRetValue.DataState.DBAction = DBActionState.Create;
            ApiLogService.writeApiLog(LogType.Debug, "getDetailEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        private static LRData getLRDATAEmptyRecord()
        {
            LRData oRetValue = new LRData();
            oRetValue = (LRData)RafaiWFOrmImplementation.getNewDataObject(typeof(LRData));
           // oRetValue.DataState.DBAction = DBActionState.Create;
            ApiLogService.writeApiLog(LogType.Debug, "getLRDATAEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }
        private static List<LRData> getListLRDATAEmptyRecord()
        {
            List<LRData> oRetValue = new List<LRData>();
            ApiLogService.writeApiLog(LogType.Debug, "getListLRDATAEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        private static List<FirstmileSalesCharge> getListSaleChargeEmptyRecord()
        {
            List<FirstmileSalesCharge> oRetValue = new List<FirstmileSalesCharge>();
            ApiLogService.writeApiLog(LogType.Debug, "getDetailSaleChargeEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }
        
        private static FirstmileSalesCharge getSaleChargeEmptyRecord()
        {
            FirstmileSalesCharge oRetValue = new FirstmileSalesCharge();
            oRetValue = (FirstmileSalesCharge)RafaiWFOrmImplementation.getNewDataObject(typeof(FirstmileSalesCharge));
            oRetValue.DataState.DBAction = DBActionState.Create;
            ApiLogService.writeApiLog(LogType.Debug, "getSaleChargeEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        private static FirstmileCharge getFirstmileChargeEmptyRecord()
        {
            FirstmileCharge oRetValue = new FirstmileCharge();
            ApiLogService.writeApiLog(LogType.Debug, "getFirstmileChargeEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }
        private static FirstmileDataEntity getEntityGraph(int nEntityRowId)
        {
            FirstmileDataEntity oEntity = new FirstmileDataEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            AppDropdownListElement oAppDropdownList = new AppDropdownListElement();
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = new Dictionary<string, List<AppDropdownListElement>>();


            try
            {

                List<object> aChargeDataObjects = new List<object>();
                aChargeDataObjects = GetChargesDetails("lgt_sp_getChargesListForFirstmile");
                oEntity.chargesDetails = aChargeDataObjects.Cast<ChargeDetail>().ToList();

                List<object> aChargePurchaseDataObjects = new List<object>();
                aChargePurchaseDataObjects = GetChargesDetails("lgt_sp_getPurchaseChargesListForFirstmile");
                oEntity.chargePurchaseDetails = aChargePurchaseDataObjects.Cast<ChargeDetail>().ToList();

                if (nEntityRowId < 0)
                {
                    oEntity.firstmileHead = (FirstmileHead)RafaiWFOrmImplementation.getNewDataObject(typeof(FirstmileHead));

                    DateTime ent = DateTime.Now;

                    oEntity.firstmileHead.DataState.DBAction = DBActionState.Create;

                    oEntity.firstmileHead.EntryDate = ent;
                    DateTime dt = new DateTime(DateTime.Now.Year, DateTime.Now.Month, DateTime.Now.Day);
                    oEntity.firstmileHead.FMdate = ent;
                    oEntity.firstmileHead.FMdate = dt;

                    oDropdownListData = UtilityDataAccess.getPageDropdownLists("TEMPO_SHEET_STATUS");
                    oAppDropdownList = UtilityDataAccess.getAppDropdownListElementByRefText(oDropdownListData, "TEMPO_SHEET_STATUS", "CREATED");
                    oEntity.firstmileHead.FirstmileStatus.Code = oAppDropdownList.Code;
                    oEntity.firstmileHead.FirstmileStatus.Text = oAppDropdownList.Text;

                    oEntity.firstmileDetails = new List<FirstmileDetail>();
                    oEntity.firstmileCharges = new List<FirstmileCharge>();
                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getFirstmileEntityGraph", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@FirstmileID", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(FirstmileHead), typeof(FirstmileHead).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                oEntity.firstmileHead = (FirstmileHead)aDataObjects[0];
                                oEntity.firstmileHead.DataState.DBAction = DBActionState.Update;
                              //  oEntity.firstmileHead.date = DateTime.UtcNow;

                                // Read 2nd result i.e. firstmileDetails
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(FirstmileDetail), typeof(FirstmileDetail).GetProperties(), oSqlReader);
                                oEntity.firstmileDetails = aDataObjects.Cast<FirstmileDetail>().ToList();
                                oEntity.firstmileDetails.ForEach(ad => ad.DataState.DBAction = DBActionState.Update);


                                // Read 3rd result i.e. firstmileSaleCharge
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(FirstmileSalesCharge), typeof(FirstmileSalesCharge).GetProperties(), oSqlReader);
                                List<FirstmileSalesCharge> oListSalesCharge = aDataObjects.Cast<FirstmileSalesCharge>().ToList();
                                oListSalesCharge.ForEach(ad => ad.DataState.DBAction = DBActionState.Update);

                                if (oListSalesCharge.Count > 0)
                                {
                                    for (int i = 0; i < oEntity.firstmileDetails.Count; i++)
                                    {
                                        int LRID = Convert.ToInt32(oEntity.firstmileDetails[i].DocumentID);
                                        oEntity.firstmileDetails[i].firstmileSalesCharge = new List<FirstmileSalesCharge>();
                                        oEntity.firstmileDetails[i].firstmileSalesCharge.AddRange(oListSalesCharge.Where(e => e.LrID == LRID));
                                    }
                                }

                                // Read 4th result i.e. firstmilePurchaseCharge
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(FirstmileCharge), typeof(FirstmileCharge).GetProperties(), oSqlReader);
                                oEntity.firstmileCharges = aDataObjects.Cast<FirstmileCharge>().ToList();
                                oEntity.firstmileCharges.ForEach(ad => ad.DataState.DBAction = DBActionState.Update);

                            }


                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getfirstmileEntityGraph()", oException);
            }

            return oEntity;
        }

        public static ApiOutputWrap getExtendedInfoForScannedGcs(Dictionary<string, string> oUiParms, CoreSessionData oCoreSessionData)
        {
            List<Dictionary<string, string>>? aValidResultDataRows = new List<Dictionary<string, string>>();
            List<QueryParameter> aQueryParameter = new List<QueryParameter>();
            Dictionary<string, string> oSqlParms = JsonConvert.DeserializeObject<Dictionary<string, string>>(oUiParms["getExtendedInfoForScannedGcs"])!;
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };

            string sStatusMsg = ""; int nRejectedGcCount = 0; int nTotalGcCount = 0; List<string> aRejectedGcNos = new List<string>();

            ApiLogService.writeApiLog(LogType.Debug, "getExtendedInfoForScannedGcs() 01", JsonConvert.SerializeObject(oSqlParms));

            try
            {
                using (SqlConnection oConnection = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_SelectGcListAvailableForFirstmileCommon", oConnection))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@nTopRows", Int32.Parse(oSqlParms["nTopRows"]));
                        oSqlCmd.Parameters.AddWithValue("@sUserSearchText", "%");
                        oSqlCmd.Parameters.AddWithValue("@sExcludeRowIds", "");
                        oSqlCmd.Parameters.AddWithValue("@sUmbrellaSearchText", "");
                        oSqlCmd.Parameters.AddWithValue("@sLoginBranchRowId", oSqlParms["sLoginBranchRowId"]);
                        oSqlCmd.Parameters.AddWithValue("@sCustRowId", oSqlParms["sCustRowId"]);
                        oSqlCmd.Parameters.AddWithValue("@sScannedGcNos", oSqlParms["sScannedGcNos"]);

                        oConnection.Open();
                        SqlDataReader oSqlReader = oSqlCmd.ExecuteReader();
                        string[] aSqlColumns = Enumerable.Range(0, oSqlReader.FieldCount).Select(i => oSqlReader.GetName(i)).ToArray();

                        while (oSqlReader.Read())
                        {
                            Dictionary<string, string> oResultRow = new Dictionary<string, string>();
                            for (int i = 0; i < oSqlReader.FieldCount; i++)
                            {
                                oResultRow.Add(aSqlColumns[i], String.Format("{0}", oSqlReader.GetValue(i))); // framework filter passed 
                            }
                            nTotalGcCount++;
                            ApiLogService.writeApiLog(LogType.Debug, "getExtendedInfoForScannedGcs() 02",
                                String.Format("Gc No = '{0}' Verify flag '{1}'", oResultRow["ScannedGcNo"], oResultRow["IsGcVerified"]));

                            if (oResultRow["IsGcVerified"] == "False")
                            {
                                nRejectedGcCount++;
                                aRejectedGcNos.Add(oResultRow["ScannedGcNo"]);
                            }
                            else
                            {
                                aValidResultDataRows.Add(oResultRow);
                            }
                            sStatusMsg = String.Format("Out of {0} scanned GCs {1} ({2}) are not valid to add to firstmile, Do you want to add {3} valid GCs to firstmile?",
                                    nTotalGcCount, nRejectedGcCount,
                                    String.Join(',', aRejectedGcNos), aValidResultDataRows.Count);
                        }
                        oConnection.Close();
                    }
                }
            }
            catch (Exception oException)
            {
                oRetResponse = new ApiOutputWrap()
                {
                    Result = -1,
                    ErrorMsg = "Error while fetching additonal information for scanned GC to add into GDM",
                    DataOutPackets = new Dictionary<string, string>()
                };
                ApiLogService.writeExceptionApiLog("getExtendedInfoForScannedGcs()", oException);
            }

            oRetResponse.DataOutPackets.Add("StatusMsg", sStatusMsg);
            oRetResponse.DataOutPackets.Add("RejectedGcCount", String.Format("{0}", nRejectedGcCount));
            oRetResponse.DataOutPackets.Add("Data", JsonConvert.SerializeObject(aValidResultDataRows));

            ApiLogService.writeApiLog(LogType.Debug, "getExtendedInfoForScannedGcs()", JsonConvert.SerializeObject(oUiParms));

            return oRetResponse;
        }

        public static Dictionary<string, string> getBookingChargesByLR(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            FirstmileBookingChargesEntity oBookingChargesEntity = new FirstmileBookingChargesEntity();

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


                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(ChargeDetail), typeof(ChargeDetail).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                oBookingChargesEntity.oChargesDetails = aDataObjects.Cast<ChargeDetail>().ToList();

                            }


                        }
                    }
                }

                oRetValue.Add("BookingChargesByLRDataEntity", JsonConvert.SerializeObject(oBookingChargesEntity));
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in firstmile getBookingChargesByLR()", oException);
            }
            return oRetValue;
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
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(ChargeDetail), typeof(ChargeDetail).GetProperties(), oSqlReader);
                    }
                    catch (Exception oException)
                    {
                        ApiLogService.writeExceptionApiLog("Exception in getEntityGraph() GetChargesDetails", oException);


                    }

                }

            }
            return aDataObjects;
        }

        private static Dictionary<string, string> managePreSaveFirstmileData(FirstmileDataEntity oUserEntryEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            FirstmileHead oHead = oUserEntryEntity.firstmileHead!;




            //ApiLogService.writeApiLog(LogType.Debug, "managePreSavedrsData() 01",


            // drs can be added to LHS only during new drs save else ignore value from UI by sending Lhs head row id = -1
            // Update manual fields 1st create specific 
            if (oHead.DataState.DBAction == DBActionState.Create)
            {
                // Pradeep 12-Jan-2024 Now one time script will migrate all branches at go live
                // migrateBranchToNewdrsIdScheme(oLogisticSessionData); 

                oHead.CreatedByBranch.Code = oLogisticSessionData.LoginBranch.Code;
                //oCashHea. = oLogisticSessionData.LoginBranch.Code;
                oHead.CreatedByUser.Code = oLogisticSessionData.LoginUser.Code;
                //oHead.CreatedForAccount.Code = oLogisticSessionData.LoginAccount.Code;
                //oHead.CreatedByDept.Code = oLogisticSessionData.LoginDept.Code;



            }

            List<FirstmileCharge> oListFirstmileCharge = new List<FirstmileCharge>();
            if (oUserEntryEntity.firstmileCharges.Count > 0)
            {
                foreach (FirstmileCharge oPurchaseCharge in oUserEntryEntity.firstmileCharges)
                {
                    if (oPurchaseCharge.DataState.DBAction == DBActionState.Create)
                    {
                        if (oPurchaseCharge.Amount != 0)
                        {

                            oListFirstmileCharge.Add(oPurchaseCharge);
                        }
                    }
                    else
                    {
                        oPurchaseCharge.DataState.DBAction = DBActionState.Update;
                        oListFirstmileCharge.Add(oPurchaseCharge);
                    }
                }

            }

            oUserEntryEntity.firstmileCharges = oListFirstmileCharge;


            string sLRLastStatusIDs = "", sDeletedGcRowIds = "", sAddedGCRowIds = "", sAddedConsineeRowId = "",
           sDeletedChargesRowIds = "", sJSONData = "", sUpdatedGCRowIds = "";
            // get added and deleted GC nos as comma seprated list
            List<string> aLRLastStatusIDs = new List<string>(); List<string> aDeletedGcRowIds = new List<string>();
            List<string> aAddedGCRowIds = new List<string>();
            List<string> aAddedConsineeIds = new List<string>();
            List<string> aUpdatedGCRowIds = new List<string>();
            List<string> aDeletedChargesRowIds = new List<string>();
            List<FirstmileLRSTATUS> oLRSTATUS = new List<FirstmileLRSTATUS>();

            foreach (FirstmileDetail oDetails in oUserEntryEntity.firstmileDetails)
            {
                if (oDetails.DataState.DBAction == DBActionState.Delete)
                {
                    FirstmileLRSTATUS ooLRSTATUS = new FirstmileLRSTATUS();
                    ooLRSTATUS.LrRowId = oDetails.DocumentID;
                    ooLRSTATUS.StatusRowId = oDetails.last_lr_ops_status2app_elm;
                    ooLRSTATUS.DbAction = "Delete";
                    oLRSTATUS.Add(ooLRSTATUS);
                    aDeletedGcRowIds.Add(oDetails.DocumentID.ToString()!);
                    aLRLastStatusIDs.Add(oDetails.last_lr_ops_status2app_elm.ToString()!);
                }
                if (oDetails.DataState.DBAction == DBActionState.Create)
                {

                    aAddedGCRowIds.Add(oDetails.DocumentID.ToString()!);
                    aAddedConsineeIds.Add(oDetails.LrConsignee.ToString()!);

                }
                if (oDetails.DataState.DBAction == DBActionState.Update)
                {
                    aUpdatedGCRowIds.Add(oDetails.DocumentID.ToString()!);
                }
                /* Pradeep 28-01-2025 Specific fix for special character ', not needed once ORM is enhanced to remove it before generate SQL code */
                if ((oDetails.DataState.DBAction == DBActionState.Create) || (oDetails.DataState.DBAction == DBActionState.Update))
                {
                    oDetails.Receiver = oDetails.Receiver.Replace("'", "");
                }
            }


            if (oLRSTATUS.Count > 0)
            {
                sJSONData = JsonConvert.SerializeObject(oLRSTATUS);
            }
            sLRLastStatusIDs = string.Join(",", aLRLastStatusIDs.ToArray());
            sDeletedGcRowIds = string.Join(",", aDeletedGcRowIds.ToArray());

            sAddedGCRowIds = string.Join(",", aAddedGCRowIds.ToArray());
            sAddedConsineeRowId = string.Join(",", aAddedConsineeIds.ToArray());
            sDeletedChargesRowIds = string.Join(",", aDeletedChargesRowIds.ToArray());
            sUpdatedGCRowIds = string.Join(",", aUpdatedGCRowIds.ToArray());
            oRetValues.Add("LRLastStatusIDs", sLRLastStatusIDs);
            oRetValues.Add("DeletedGcRowIds", sDeletedGcRowIds);
            oRetValues.Add("AddedGCRowIds", sAddedGCRowIds);
            oRetValues.Add("JsonData", sJSONData);
            oRetValues.Add("UpdatededGCRowIds", sUpdatedGCRowIds);
            //oRetValues.Add("DeletedChargesRowIds", sDeletedChargesRowIds);
            //if (!string.IsNullOrWhiteSpace(sAddedConsineeRowId))
            //{
            //    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            //    {
            //        using (SqlCommand oSqlCmd = new SqlCommand("SP_Balance_pay_Lock_ontemposheet", oSqlConn))
            //        {
            //            oSqlCmd.CommandType = CommandType.StoredProcedure;
            //            oSqlCmd.Parameters.AddWithValue("@cust_nm", sAddedConsineeRowId); // comma-separated customer names

            //            try
            //            {
            //                oSqlConn.Open();
            //                using (SqlDataReader reader = oSqlCmd.ExecuteReader())
            //                {
            //                    List<string> notSettledCustomers = new List<string>();

            //                    while (reader.Read())
            //                    {
            //                        string custName = reader["cust_name"]?.ToString();
            //                        string custId = reader["cust_rowid"]?.ToString();

            //                        if (!string.IsNullOrEmpty(custName))
            //                        {
            //                            notSettledCustomers.Add($"{custName} (ID: {custId})");
            //                        }
            //                    }

            //                    if (notSettledCustomers.Any())
            //                    {
            //                        string resultMessage = "Please check unsettled challan(s) for customer(s): " +
            //                                               string.Join(", ", notSettledCustomers);
            //                        oRetValues["ChallanNotFinalError"] = resultMessage;
            //                        return oRetValues;
            //                    }
            //                }
            //            }
            //            catch (SqlException ex)
            //            {
            //                throw new Exception("Unexpected SQL error during challan check: " + ex.Message);
            //            }
            //        }
            //    }
            //}

            return oRetValues;

        }

        public static ApiOutputWrap saveEntityGraphMain(string sUserEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();

            FirstmileDataEntity? oUserEntryEntity = null;
            FirstmileDataEntity? oSavedFirstmileEntity = null;
            string sStatusMsg = "";
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;
            Boolean lIsEwayBillApplicable = Int32.Parse(AppGlobalConfigData.CATCHED_APP_VAR_DATA["CHECKEWAYBINNNO_TS_HEAD"]) > 0 ? true : false;
            string sStatusMsgConsolidate = ""; int nEwayBillResultFlag = 0;
            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<FirstmileDataEntity>(sUserEntryEntityGraph);
                lIsNewEntry = (oUserEntryEntity.firstmileHead.DataState.DBAction == DBActionState.Create) ? true : false;

                //Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  

                sStatusMsg = (oUserEntryEntity.firstmileHead.DataState.DBAction == DBActionState.Create) ?
                    "New Firstmile  Entry created successfully with Firstmile Invoice as '{0}'." : "Existing Firstmile  Entry with Id '{0}' saved successfully.";

                ApiLogService.writeApiLog(LogType.Debug, "Firstmile Save Perf 01", String.Format("Is New = {0},Eway Applicable = {1}", lIsNewEntry, lIsEwayBillApplicable));

                oPreSaveData = managePreSaveFirstmileData(oUserEntryEntity!, oLogisticSessionData);

                if (oPreSaveData.ContainsKey("ChallanNotFinalError"))
                {
                    oRetData.Add("StatusMsg", oPreSaveData["ChallanNotFinalError"]);
                    return new ApiOutputWrap() { Result = -1, ErrorMsg = oPreSaveData["ChallanNotFinalError"], DataOutPackets = oRetData };
                }
                oSavedFirstmileEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);

               // ApiLogService.writeApiLog(LogType.Debug, "Firstmile Save Perf 02", String.Format("Eway Applicable = {0},Firstmile RowId = {1}", lIsEwayBillApplicable, oSavedFirstmileEntity.firstmileHead.RowId));

                if (lIsEwayBillApplicable)
                {
                    nEwayBillResultFlag = ConsolidateEwaybillMain(oPreSaveData["AddedGCRowIds"], oSavedFirstmileEntity, lIsNewEntry, oLogisticSessionData, ref sStatusMsgConsolidate);
                }
                ApiLogService.writeApiLog(LogType.Debug, "Firstmile Save Perf 03", String.Format("Eway Applicable = {0},nEwayBillResultFlag = {1}", lIsEwayBillApplicable, nEwayBillResultFlag));

                if (nEwayBillResultFlag > 1)  // It means save success and consolidate ewaybill failed
                {
                    oRetData.Add("DocRowId", String.Format("{0}", "-1"));
                    oRetData.Add("DocEntityId", "");
                    oRetData.Add("StatusMsg", String.Format(sStatusMsgConsolidate, oSavedFirstmileEntity.firstmileHead.FirstmileNo!));
                    oRetData.Add("DataEntity", JsonConvert.SerializeObject(oPreSaveData));
                    oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sStatusMsgConsolidate, DataOutPackets = oRetData };
                    ApiLogService.writeApiLog(LogType.Debug, "Firstmile Save Perf 04-01", String.Format("EWayBill Failed Msg = {0}", sStatusMsgConsolidate));
                }
                else                        // else it means save and eway bill generation both success 
                {

                    oRetData.Add("DocRowId", String.Format("{0}", oSavedFirstmileEntity.firstmileHead.RowId));
                    oRetData.Add("DocEntityId", String.Format("{0}", oSavedFirstmileEntity.firstmileHead.FirstmileNo));
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedFirstmileEntity.firstmileHead.FirstmileNo!) + "  " + sStatusMsgConsolidate);

                    if (lIsNewEntry)
                    {
                        oRetData.Add("DataEntity", JsonConvert.SerializeObject(getEntityGraph(-1)));
                    }
                    else
                    {
                        oRetData.Add("DataEntity", JsonConvert.SerializeObject(getEntityGraph(oSavedFirstmileEntity.firstmileHead.RowId)));
                    }
                    ApiLogService.writeApiLog(LogType.Debug, "Firstmile Save Perf 04-02",
                        String.Format("Is Firstmile New = {0}, Eway Applicable = {1}, Firstmile RowId = {2} ", lIsNewEntry, lIsEwayBillApplicable, oSavedFirstmileEntity.firstmileHead.RowId));
                }
                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };

            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** saveFirstmileEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("saveFirstmileEntityGraphMain()", oException);
            }
            return oRetResponse;
        }

        private static FirstmileDataEntity saveEntityGraphByOrm(FirstmileDataEntity oPreProcessedEntity, Dictionary<string, string> oPreSaveFirstmileData, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewFirstmileEntry = (oPreProcessedEntity.firstmileHead.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear = oLogisticSessionData.FinancialYearObj.Text.Substring(oLogisticSessionData.FinancialYearObj.Text.Length - 2);

            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "Firstmile Save Block");

            object[] aTableObjects = { };
            FirstmileDataEntity oRetValue = new FirstmileDataEntity();

            ApiLogService.writeApiLog(LogType.Debug, "saveFirstmileEntityGraphByOrm() 01", String.Format("Saved Begin. Firstmile Entry mode is '{0}'", oPreProcessedEntity.firstmileHead.DataState.DBAction));

            /* Name the save block for expection error handling, declare and pre not needed in Firstmile */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "Firstmile Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            sPostSaveSql = @"
            exec lgt_sp_postSaveFirstmileEntity 
                @FmileHeadID = {0},
                @LoginBranchID = {1},
                @LoginAccountID = {2},
                @LoginUserID = '{3}',   
                @LoginDeptID = '{4}', 
                @isNew = '{5}',
                @sLRLastStatusIDs = '{6}', 
                @sDeletedGcRowIds = '{7}',
                @sAddedGCRowIds = '{8}',
                @JsonData = '{9}',
                @finYearID= '{10}',
                @sUpdatedGCRowIds= '{11}',
                @LoginGodownId= {12}";

            if (lIsNewFirstmileEntry)
            {
                oPreProcessedEntity.firstmileHead.FirstmileNo = Path.GetRandomFileName().Replace(".", "");//GetTemposheetNumber(Convert.ToString(oLogisticSessionData.LoginBranch.Code!));
            }

            aTableObjects = new List<FirstmileHead>() { oPreProcessedEntity.firstmileHead! }.ToArray();
            oSaveSqls.Add("FirstmileHead",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(FirstmileHead)),
                        aTableObjects,
                        typeof(FirstmileHead).GetProperties(), -1)
                    );


            aTableObjects = oPreProcessedEntity.firstmileDetails.ToArray();
            oSaveSqls.Add("FirstmileDetail",
                          RafaiWFOrmImplementation.getSaveSql(
                          RafaiWFOrmImplementation.getObjectInfo(typeof(FirstmileDetail)),
                          aTableObjects,
                          typeof(FirstmileDetail).GetProperties(), oPreProcessedEntity.firstmileHead.RowId)
                      );

            List<FirstmileSalesCharge> oSalesCharges = new List<FirstmileSalesCharge>();

            if (oPreProcessedEntity.firstmileDetails.Count > 0)
            {
                for (int i = 0; i < oPreProcessedEntity.firstmileDetails.Count; i++)
                {
                    if (oPreProcessedEntity.firstmileDetails[i].firstmileSalesCharge != null)
                    {
                        if (oPreProcessedEntity.firstmileDetails[i].firstmileSalesCharge.Count > 0)
                        {                            
                            oSalesCharges.AddRange(oPreProcessedEntity.firstmileDetails[i].firstmileSalesCharge!.ToList());
                        }
                    }
                }
                aTableObjects = oSalesCharges.ToArray();
                oSaveSqls.Add("ChallenChargesSales",
                          RafaiWFOrmImplementation.getSaveSql(
                          RafaiWFOrmImplementation.getObjectInfo(typeof(FirstmileSalesCharge)),
                          aTableObjects,
                          typeof(FirstmileSalesCharge).GetProperties(), oPreProcessedEntity.firstmileHead.RowId)
                      );
            }


            aTableObjects = oPreProcessedEntity.firstmileCharges.ToArray();
            oSaveSqls.Add("FirstmileCharge",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(FirstmileCharge)),
                        aTableObjects,
                        typeof(FirstmileCharge).GetProperties(), oPreProcessedEntity.firstmileHead.RowId)
                    );



            sSaveSql = sSaveSql + oSaveSqls["FirstmileHead"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["FirstmileHead"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["FirstmileHead"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["FirstmileDetail"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["FirstmileDetail"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["FirstmileDetail"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["ChallenChargesSales"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["ChallenChargesSales"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["ChallenChargesSales"].UpdateSql;


            sSaveSql = sSaveSql + oSaveSqls["FirstmileCharge"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["FirstmileCharge"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["FirstmileCharge"].UpdateSql;

            sPostSaveSql = String.Format(sPostSaveSql, oPreProcessedEntity.firstmileHead.RowId,
                  oLogisticSessionData.LoginBranch.Code, oLogisticSessionData.LoginAccount.Code,
                  oLogisticSessionData.LoginUser.Code, oLogisticSessionData.LoginDept.Code,
                  (@lIsNewFirstmileEntry ? "1" : "0"), oPreSaveFirstmileData["LRLastStatusIDs"], oPreSaveFirstmileData["DeletedGcRowIds"],
                  oPreSaveFirstmileData["AddedGCRowIds"], oPreSaveFirstmileData["JsonData"], oLogisticSessionData.FinancialYearObj.Code,
                  oPreSaveFirstmileData["UpdatededGCRowIds"]
                  , oLogisticSessionData.LoginGodown.Code);


            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "saveFirstmileEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);
            //oRetValue = getCashEntityGraph(oPreProcessedCashEntity.CashHead.RowId);

            //ApiLogService.writeApiLog(LogType.Debug, "savedrsEntityGraphByOrm() 03", String.Format("Save Done. Row Id, Firstmile Id are {0} {1}", oRetValue.firstmileHead.RowId, oRetValue.firstmileHead.FirstmileNo));

            oRetValue = getEntityGraph(oPreProcessedEntity.firstmileHead.RowId);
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
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_SelectedGcForCashInvoiceForFirstmile", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@LRID", LRID);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LRData), typeof(LRData).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                if (aDataObjects.Count > 0)
                                {
                                    oLRData = aDataObjects.Cast<LRData>().ToList();
                                }

                            }
                        }
                    }
                }

                oRetValue.Add("LRDetailsData", JsonConvert.SerializeObject(oLRData));
                Dictionary<string, BaseAppliedChargeTmpl> oRetResult = ContractDataAccess.getDrsContractChargesMain(sGCRowIds, nLoginBranchRowId, nPartyRowId);
                oRetValue.Add("FirstmileAppliedCharges", JsonConvert.SerializeObject(oRetResult));
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in GetLRData()", oException);
            }

            return oRetValue;
        }

        private static int ConsolidateEwaybillMain(string sAddedRowIds, FirstmileDataEntity oSavedEntity, Boolean lIsNewGdmEntry, LogisticSessionData oLogisticSessionData, ref string sEwayBillResultMsg)
        {
            int nRetResultFlag = 0;
            string sLrRowIds = sAddedRowIds;
            //foreach (GdmScreenDetail oLr in oSavedGdmEntity.gdmScreenDetail)
            //{
            //    if (oLr.DataState.DBAction == DBActionState.Create)
            //    {
            //        if (sLrRowIds == "") { sLrRowIds += oLr.DispatchedLr.Code; } else { sLrRowIds += "," + oLr.DispatchedLr.Code; }
            //    }
            //}
            string sConsolidateEwaybillResult = " ";
            if (sLrRowIds.Length > 4)
            {
                sConsolidateEwaybillResult = GenerateConsolidateEwaybill(oSavedEntity.firstmileHead.RowId, oLogisticSessionData.LoginBranch.Code!, "TEMPOSHEET");
            }
            sConsolidateEwaybillResult = sConsolidateEwaybillResult.Replace("\"", "");
            if (sConsolidateEwaybillResult != " ")
            {
                if (sConsolidateEwaybillResult.Contains("Generated Succussfully"))
                {
                    nRetResultFlag = 1;
                    sEwayBillResultMsg += "  - " + sConsolidateEwaybillResult;

                }
                else
                {
                    nRetResultFlag = 2;

                    if (!RevertFirstmile_details(oSavedEntity.firstmileHead.RowId, sLrRowIds, lIsNewGdmEntry ? "Insert" : "Update"))
                    {
                        sEwayBillResultMsg += "'Generating Consoledate Ewaybill is failed, Reverting  details is failed'  " + sConsolidateEwaybillResult;
                    }
                    else
                    {
                        sEwayBillResultMsg += "Please Remove lr and save again.!!! 'Problem in Generating consoledate Ewaybill no. ' " + sConsolidateEwaybillResult;
                    }
                }
            }
            return nRetResultFlag;
        }

        private static string GenerateConsolidateEwaybill(int RowId, string sLoginBranchRowid, string DocType)
        {
            ApiLogService.writeApiLog(LogType.Debug, "GenerateConsolidateEwaybill() 01", String.Format("Consolidate Ewb Start. Firstmile Row Id - {0}, Branch - {1} , DocType {2}", RowId, sLoginBranchRowid, DocType));

            ConsolidateEwaybillRequest oRequest = new ConsolidateEwaybillRequest();
            oRequest.DocRowId = RowId.ToString();
            oRequest.LoginBranchRowId = sLoginBranchRowid;
            oRequest.DocType = DocType;
            string sResult = "";
            //string apiUrl = AppConfig.ConsolidateEwaybillApiUrl;
            string apiUrl = AppGlobalConfigData.ConsolidateEwaybillApiUrl;

            // JSON payload to send in the request body (replace with your actual payload)
            string jsonPayload = JsonConvert.SerializeObject(oRequest);// "{ \"key\": \"value\" }";

            // Create an instance of HttpClient
            using (HttpClient client = new HttpClient())
            {
                try
                {
                    // Set the content type of the request
                    client.DefaultRequestHeaders.Accept.Add(new System.Net.Http.Headers.MediaTypeWithQualityHeaderValue("application/json"));

                    // Create the HTTP content with JSON payload
                    HttpContent content = new StringContent(jsonPayload, Encoding.UTF8, "application/json");

                    // Make the POST request and get the Task
                    Task<HttpResponseMessage> task = client.PostAsync(apiUrl, content);

                    // Block and get the result synchronously
                    HttpResponseMessage response = task.Result;

                    // Check if the request was successful (status code 2xx)
                    if (response.IsSuccessStatusCode)
                    {
                        // Read and print the response content
                        sResult = response.Content.ReadAsStringAsync().Result;
                    }
                    else
                    {
                        sResult = response.StatusCode.ToString();
                        // Print the error status code
                        //Console.WriteLine("Error: " + response.StatusCode);
                    }
                }
                catch (Exception ex)
                {
                    sResult = "Exception: " + ex.Message;
                    ApiLogService.writeExceptionApiLog("Exception GenerateConsolidateEwaybill()", ex);
                }
            }
            ApiLogService.writeApiLog(LogType.Debug, "GenerateConsolidateEwaybill() 02", String.Format("Consolidate Ewb Done. Firstmile Row Id - {0}, Branch - {1} , DocType {2}, Resut = {3}", RowId, sLoginBranchRowid, DocType, sResult));

            return sResult;
        }

        public static bool RevertFirstmile_details(int FirstmileRowId, string lrrow_id, string sMode)
        {
            try
            {
                using (SqlConnection oDBConnection = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("Revert_Firstmile_Failuer_Consoledate", oDBConnection))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@row_id", FirstmileRowId);
                        oSqlCmd.Parameters.AddWithValue("@mode", sMode);
                        oSqlCmd.Parameters.AddWithValue("@lr_row_id", lrrow_id);

                        if (oDBConnection.State == ConnectionState.Closed) { oDBConnection.Open(); }

                        oSqlCmd.ExecuteNonQuery();

                        oDBConnection.Close();
                    }
                }
                return true;
            }
            catch (Exception ex)
            {
                ApiLogService.writeExceptionApiLog("Exception RevertFirstmile_details()", ex);

                return false;
            }
        }

    }
}
