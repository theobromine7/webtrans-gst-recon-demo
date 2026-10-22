
using LogisticsCoreApi.DataModel.RafaiWFOrm.Contract;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.DRS;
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

namespace LogisticsCoreApi.DataServices.Transactions.DRS
{
    public class DRSDataAccess
    {
        public static Dictionary<string, string> getDRSEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            DRSDataEntity oDRSEntity = new DRSDataEntity();

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);


            oDRSEntity = getDRSEntityGraph(nEntityRowId);

            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("DRSDataEntity", JsonConvert.SerializeObject(oDRSEntity));
            oRetValue.Add("DRSDetailEmptyRecord", JsonConvert.SerializeObject(getDRSDetailEmptyRecord()));
            oRetValue.Add("DRSRouteEmptyRecord", JsonConvert.SerializeObject(getDRSRouteEmptyRecord()));
            oRetValue.Add("DRSSaleChargeEmptyRecord", JsonConvert.SerializeObject(getDRSSaleChargeEmptyRecord()));
            oRetValue.Add("DRSPurchaseChargeEmptyRecord", JsonConvert.SerializeObject(getDRSPurchaseChargeEmptyRecord()));
            oRetValue.Add("DRSDetailSaleChargeEmptyRecord", JsonConvert.SerializeObject(getDRSDetailSaleChargeEmptyRecord()));
            oRetValue.Add("LRDetailEmptyRecord", JsonConvert.SerializeObject(getLRDATAEmptyRecord()));
            oRetValue.Add("LRListDetailEmptyRecord", JsonConvert.SerializeObject(getListLRDATAEmptyRecord()));
            oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));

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

        private static List<DRSSalesCharge> getDRSDetailSaleChargeEmptyRecord()
        {
            List<DRSSalesCharge> oRetValue = new List<DRSSalesCharge>();
            ApiLogService.writeApiLog(LogType.Debug, "getDRSDetailEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }
        private static DRSDetail getDRSDetailEmptyRecord()
        {
            DRSDetail oRetValue = new DRSDetail();
            ApiLogService.writeApiLog(LogType.Debug, "getDRSDetailEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        private static DRSRoute getDRSRouteEmptyRecord()
        {
            DRSRoute oRetValue = new DRSRoute();
            ApiLogService.writeApiLog(LogType.Debug, "getDRSRouteEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        private static DRSSalesCharge getDRSSaleChargeEmptyRecord()
        {
            DRSSalesCharge oRetValue = new DRSSalesCharge();
            ApiLogService.writeApiLog(LogType.Debug, "getDRSSaleChargeEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        private static DRSPurchaseCharge getDRSPurchaseChargeEmptyRecord()
        {
            DRSPurchaseCharge oRetValue = new DRSPurchaseCharge();
            ApiLogService.writeApiLog(LogType.Debug, "getDRSPurchaseChargeEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }
        private static DRSDataEntity getDRSEntityGraph(int nEntityRowId)
        {
            DRSDataEntity oDRSEntity = new DRSDataEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            AppDropdownListElement oAppDropdownList = new AppDropdownListElement();
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = new Dictionary<string, List<AppDropdownListElement>>();


            try
            {

                List<object> aChargeDataObjects = new List<object>();
                aChargeDataObjects = GetChargesDetails("lgt_sp_getChargesList");
                oDRSEntity.chargesDetails = aChargeDataObjects.Cast<ChargeDetail>().ToList();

                List<object> aChargePurchaseDataObjects = new List<object>();
                aChargeDataObjects = GetChargesDetails("lgt_sp_getPurchaseChargesList");
                oDRSEntity.chargePurchaseDetails = aChargeDataObjects.Cast<ChargeDetail>().ToList();

                if (nEntityRowId < 0)
                {
                    oDRSEntity.drsHead = (DRSHead)RafaiWFOrmImplementation.getNewDataObject(typeof(DRSHead));

                    DateTime ent = DateTime.Now;
                    oDRSEntity.drsHead.EntryDate = ent;
                    DateTime dt = new DateTime(DateTime.Now.Year, DateTime.Now.Month, DateTime.Now.Day);
                    oDRSEntity.drsHead.TDate = ent;
                    oDRSEntity.drsHead.TTime = dt;

                    oDropdownListData = UtilityDataAccess.getPageDropdownLists("TEMPO_SHEET_STATUS");
                    oAppDropdownList = UtilityDataAccess.getAppDropdownListElementByRefText(oDropdownListData, "TEMPO_SHEET_STATUS", "CREATED");
                    oDRSEntity.drsHead.DRSStatus.Code = oAppDropdownList.Code;
                    oDRSEntity.drsHead.DRSStatus.Text = oAppDropdownList.Text;

                    oDRSEntity.drsDetails = new List<DRSDetail>();
                    oDRSEntity.drsRoutes = new List<DRSRoute>();
                    oDRSEntity.drsPurchaseCharges = new List<DRSPurchaseCharge>();
                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getDRSEntityGraph", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@DRSID", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(DRSHead), typeof(DRSHead).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                oDRSEntity.drsHead = (DRSHead)aDataObjects[0];
                                //oCashEntity.CashHead.LhsNoToLink.Code = null;

                                // Read 2nd result i.e. drsDetails
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(DRSDetail), typeof(DRSDetail).GetProperties(), oSqlReader);
                                oDRSEntity.drsDetails = aDataObjects.Cast<DRSDetail>().ToList();

                                // A DRS detail can legitimately have no sales charges yet. Keep the
                                // child collection usable so the Angular edit flow can add its first charge.
                                oDRSEntity.drsDetails.ForEach(detail => detail.drsSalesCharge = new List<DRSSalesCharge>());

                                // Read 3rd result i.e. drsSaleCharge
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(DRSSalesCharge), typeof(DRSSalesCharge).GetProperties(), oSqlReader);
                                List<DRSSalesCharge> oListDRSSalesCharge = aDataObjects.Cast<DRSSalesCharge>().ToList();
                                if (oListDRSSalesCharge.Count > 0)
                                {
                                    for (int i = 0; i < oDRSEntity.drsDetails.Count; i++)
                                    {
                                        int LRID = Convert.ToInt32(oDRSEntity.drsDetails[i].DocumentID);
                                        oDRSEntity.drsDetails[i].drsSalesCharge = new List<DRSSalesCharge>();
                                        oDRSEntity.drsDetails[i].drsSalesCharge.AddRange(oListDRSSalesCharge.Where(e => e.LrID == LRID));
                                    }
                                }

                                // Read 4th result i.e. drsPurchaseCharge
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(DRSPurchaseCharge), typeof(DRSPurchaseCharge).GetProperties(), oSqlReader);
                                oDRSEntity.drsPurchaseCharges = aDataObjects.Cast<DRSPurchaseCharge>().ToList();

                                // Read 5th result i.e. drsRoutes
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(DRSRoute), typeof(DRSRoute).GetProperties(), oSqlReader);
                                oDRSEntity.drsRoutes = aDataObjects.Cast<DRSRoute>().ToList();

                            }


                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getdrsEntityGraph()", oException);
            }

            if (oDRSEntity.drsRoutes == null)
            {
                oDRSEntity.drsRoutes = new List<DRSRoute>();
            }

            return oDRSEntity;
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
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_SelectGcListAvailableForDrsCommon", oConnection))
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
                            sStatusMsg = String.Format("Out of {0} scanned GCs {1} ({2}) are not valid to add to DRS, Do you want to add {3} valid GCs to DRS?",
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
            DRSBookingChargesEntity oDRSBookingChargesEntity = new DRSBookingChargesEntity();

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
                                oDRSBookingChargesEntity.oChargesDetails = aDataObjects.Cast<ChargeDetail>().ToList();

                            }


                        }
                    }
                }

                oRetValue.Add("BookingChargesByLRDataEntity", JsonConvert.SerializeObject(oDRSBookingChargesEntity));
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in DRS getBookingChargesByLR()", oException);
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
                        ApiLogService.writeExceptionApiLog("Exception in getdrsEntityGraph() GetChargesDetails", oException);


                    }

                }

            }
            return aDataObjects;
        }

        private static Dictionary<string, string> managePreSaveDRSData(DRSDataEntity oUserEntryDRSEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            DRSHead oDRSHead = oUserEntryDRSEntity.drsHead!;




            //ApiLogService.writeApiLog(LogType.Debug, "managePreSavedrsData() 01",


            // drs can be added to LHS only during new drs save else ignore value from UI by sending Lhs head row id = -1
            // Update manual fields 1st create specific 
            if (oDRSHead.DataState.DBAction == DBActionState.Create)
            {
                // Pradeep 12-Jan-2024 Now one time script will migrate all branches at go live
                // migrateBranchToNewdrsIdScheme(oLogisticSessionData); 

                oDRSHead.CreatedByBranch.Code = oLogisticSessionData.LoginBranch.Code;
                //oCashHea. = oLogisticSessionData.LoginBranch.Code;
                oDRSHead.CreatedByUser.Code = oLogisticSessionData.LoginUser.Code;
                //oDRSHead.CreatedForAccount.Code = oLogisticSessionData.LoginAccount.Code;
                //oDRSHead.CreatedByDept.Code = oLogisticSessionData.LoginDept.Code;



            }

            List<DRSPurchaseCharge> oListDRSPurchaseCharge = new List<DRSPurchaseCharge>();
            if (oUserEntryDRSEntity.drsPurchaseCharges.Count > 0)
            {
                foreach (DRSPurchaseCharge oDRSPurchaseCharge in oUserEntryDRSEntity.drsPurchaseCharges)
                {
                    if (oDRSPurchaseCharge.DataState.DBAction == DBActionState.Create)
                    {
                        if (oDRSPurchaseCharge.Amount != 0)
                        {

                            oListDRSPurchaseCharge.Add(oDRSPurchaseCharge);
                        }
                    }
                    else
                    {
                        oDRSPurchaseCharge.DataState.DBAction = DBActionState.Update;
                        oListDRSPurchaseCharge.Add(oDRSPurchaseCharge);
                    }
                }

            }

            oUserEntryDRSEntity.drsPurchaseCharges = oListDRSPurchaseCharge;


            string sLRLastStatusIDs = "", sDeletedGcRowIds = "", sAddedGCRowIds = "", sAddedConsineeRowId = "",
           sDeletedChargesRowIds = "", sJSONData = "", sUpdatedGCRowIds = "";
            // get added and deleted GC nos as comma seprated list
            List<string> aLRLastStatusIDs = new List<string>(); List<string> aDeletedGcRowIds = new List<string>();
            List<string> aAddedGCRowIds = new List<string>();
            List<string> aAddedConsineeIds = new List<string>();
            List<string> aUpdatedGCRowIds = new List<string>();
            List<string> aDeletedChargesRowIds = new List<string>();
            List<DRSLRSTATUS> oDRSLRSTATUS = new List<DRSLRSTATUS>();

            foreach (DRSDetail oDRSDetails in oUserEntryDRSEntity.drsDetails)
            {
                if (oDRSDetails.DataState.DBAction == DBActionState.Delete)
                {
                    DRSLRSTATUS ooDRSLRSTATUS = new DRSLRSTATUS();
                    ooDRSLRSTATUS.LrRowId = oDRSDetails.DocumentID;
                    ooDRSLRSTATUS.StatusRowId = oDRSDetails.last_lr_ops_status2app_elm;
                    ooDRSLRSTATUS.DbAction = "Delete";
                    oDRSLRSTATUS.Add(ooDRSLRSTATUS);
                    aDeletedGcRowIds.Add(oDRSDetails.DocumentID.ToString()!);
                    aLRLastStatusIDs.Add(oDRSDetails.last_lr_ops_status2app_elm.ToString()!);
                }
                if (oDRSDetails.DataState.DBAction == DBActionState.Create)
                {

                    aAddedGCRowIds.Add(oDRSDetails.DocumentID.ToString()!);
                    aAddedConsineeIds.Add(oDRSDetails.LrConsignee.ToString()!);

                }
                if (oDRSDetails.DataState.DBAction == DBActionState.Update)
                {
                    aUpdatedGCRowIds.Add(oDRSDetails.DocumentID.ToString()!);
                }
                /* Pradeep 28-01-2025 Specific fix for special character ', not needed once ORM is enhanced to remove it before generate SQL code */
                if ((oDRSDetails.DataState.DBAction == DBActionState.Create) || (oDRSDetails.DataState.DBAction == DBActionState.Update))
                {
                    oDRSDetails.Receiver = oDRSDetails.Receiver.Replace("'", "");
                }
            }


            if (oDRSLRSTATUS.Count > 0)
            {
                sJSONData = JsonConvert.SerializeObject(oDRSLRSTATUS);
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
            if (!string.IsNullOrWhiteSpace(sAddedConsineeRowId))
            {
                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("SP_Balance_pay_Lock_ontemposheet", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@cust_nm", sAddedConsineeRowId); // comma-separated customer names
                        oSqlCmd.Parameters.AddWithValue("@LoginBranch", oLogisticSessionData.LoginBranch.Code.ToString()); // comma-separated customer names

                        try
                        {
                            oSqlConn.Open();
                            using (SqlDataReader reader = oSqlCmd.ExecuteReader())
                            {
                                List<string> notSettledCustomers = new List<string>();

                                while (reader.Read())
                                {
                                    string custName = reader["cust_name"]?.ToString();
                                    string custId = reader["cust_rowid"]?.ToString();

                                    if (!string.IsNullOrEmpty(custName))
                                    {
                                        notSettledCustomers.Add($"{custName} (ID: {custId})");
                                    }
                                }

                                if (notSettledCustomers.Any())
                                {
                                    string resultMessage = "Please check unsettled challan(s) for customer(s): " +
                                                           string.Join(", ", notSettledCustomers);
                                    oRetValues["ChallanNotFinalError"] = resultMessage;
                                    return oRetValues;
                                }
                            }
                        }
                        catch (SqlException ex)
                        {
                            throw new Exception("Unexpected SQL error during challan check: " + ex.Message);
                        }
                    }
                }
            }

            if (oUserEntryDRSEntity.drsRoutes == null)
            {
                oUserEntryDRSEntity.drsRoutes = new List<DRSRoute>();
            }

            List<DRSRoute> aValidDRSRoutes = new List<DRSRoute>();
            HashSet<string> aRouteIds = new HashSet<string>();
            foreach (DRSRoute oDRSRoute in oUserEntryDRSEntity.drsRoutes)
            {
                if (oDRSRoute.DataState.DBAction == DBActionState.Delete)
                {
                    aValidDRSRoutes.Add(oDRSRoute);
                    continue;
                }

                if (oDRSRoute.LocalRouteName == null || String.IsNullOrWhiteSpace(oDRSRoute.LocalRouteName.Code) || oDRSRoute.LocalRouteName.Code == "-1")
                {
                    continue;
                }

                if (!aRouteIds.Contains(oDRSRoute.LocalRouteName.Code))
                {
                    aRouteIds.Add(oDRSRoute.LocalRouteName.Code);
                    aValidDRSRoutes.Add(oDRSRoute);
                }
            }

            oUserEntryDRSEntity.drsRoutes = aValidDRSRoutes;
            DRSRoute? oFirstActiveRoute = oUserEntryDRSEntity.drsRoutes.FirstOrDefault(x => x.DataState.DBAction != DBActionState.Delete);
            if (oDRSHead.LocalRouteName == null)
            {
                oDRSHead.LocalRouteName = new ObjectReference() { Code = "-1", Text = "" };
            }

            if (oFirstActiveRoute != null)
            {
                oDRSHead.LocalRouteName.Code = oFirstActiveRoute.LocalRouteName.Code;
                oDRSHead.LocalRouteName.Text = oFirstActiveRoute.LocalRouteName.Text;
            }

            if (oFirstActiveRoute == null)
            {
                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_SP_Check_Local_Route_Available", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@BranchRowId", oLogisticSessionData.LoginBranch.Code);

                        try
                        {
                            oSqlConn.Open();

                            int routeCount = Convert.ToInt32(oSqlCmd.ExecuteScalar());

                            if (routeCount > 0)
                            {
                                string resultMessage =
                                    oLogisticSessionData.LoginBranch.Text +
                                    " has Local Route. Please add at least one Local Route.";

                                oRetValues["LocalRouteError"] = resultMessage;
                                return oRetValues;
                            }
                        }
                        catch (SqlException ex)
                        {
                            throw new Exception("Unexpected SQL error during Local Route check: " + ex.Message);
                        }
                    }
                }
            }

            if (oDRSHead.RowId == null || oDRSHead.RowId < 1)
            {
                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_SP_Check_Drs_Veh_InUsed", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@VehRowId", oDRSHead.VehicleRtoNo.Code);
                        oSqlCmd.Parameters.AddWithValue("@VehicleNo", oDRSHead.VehicleRtoNo.Text);

                        try
                        {
                            oSqlConn.Open();

                            object result = oSqlCmd.ExecuteScalar();

                            if (result != null && !string.IsNullOrWhiteSpace(result.ToString()))
                            {
                                oRetValues["VEHICLE_TRANSIT"] = result.ToString();
                                return oRetValues;
                            }
                        }
                        catch (SqlException ex)
                        {
                            throw new Exception("Unexpected SQL error during vehicle transit check: " + ex.Message);
                        }
                    }
                }
            }
            if (!string.IsNullOrWhiteSpace(sAddedGCRowIds))
            {
                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_SP_CheckLRAlreadyUsedInTempoSheet", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@LR_ROWIDS", sAddedGCRowIds);

                        try
                        {
                            oSqlConn.Open();

                            using (SqlDataReader reader = oSqlCmd.ExecuteReader())
                            {
                                List<string> usedLRs = new List<string>();

                                //while (reader.Read())
                                //{
                                //    string lrNo = reader["lr_id"]?.ToString();
                                //    string lrId = reader["row_id"]?.ToString();

                                //    if (!string.IsNullOrEmpty(lrNo))
                                //    {
                                //        usedLRs.Add($"{lrNo} (ID: {lrId})");
                                //    }
                                //}

                                //if (usedLRs.Any())
                                //{
                                //    string resultMessage =
                                //        "Following LR(s) already used in TempoSheet: " +
                                //        string.Join(", ", usedLRs);

                                //    oRetValues["LRAlreadyUsedError"] = resultMessage;
                                //    return oRetValues;
                                //}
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
                                           "These LR(s) : " + string.Join(", ", usedLRs) + " are already added in another DRS";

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

        public static ApiOutputWrap saveDRSEntityGraphMain(string sUserEntryDRSEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSavedrsData = new Dictionary<string, string>();

            DRSDataEntity? oUserEntryDRSEntity = null;
            DRSDataEntity? oSavedDRSEntity = null;
            string sStatusMsg = "";
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewDRSEntry = false;
            Boolean lIsEwayBillApplicable = Int32.Parse(AppGlobalConfigData.CATCHED_APP_VAR_DATA["CHECKEWAYBINNNO_TS_HEAD"]) > 0 ? true : false;
            string sStatusMsgConsolidate = ""; int nEwayBillResultFlag = 0;
            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryDRSEntity = JsonConvert.DeserializeObject<DRSDataEntity>(sUserEntryDRSEntityGraph);
                lIsNewDRSEntry = (oUserEntryDRSEntity.drsHead.DataState.DBAction == DBActionState.Create) ? true : false;

                //Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  

                sStatusMsg = (oUserEntryDRSEntity.drsHead.DataState.DBAction == DBActionState.Create) ?
                    "New DRS  Entry created successfully with DRS Invoice as '{0}'." : "Existing DRS  Entry with Id '{0}' saved successfully.";

                ApiLogService.writeApiLog(LogType.Debug, "DRS Save Perf 01", String.Format("Is New = {0},Eway Applicable = {1}", lIsNewDRSEntry, lIsEwayBillApplicable));

                oPreSavedrsData = managePreSaveDRSData(oUserEntryDRSEntity!, oLogisticSessionData);

                if (oPreSavedrsData.ContainsKey("ChallanNotFinalError"))
                {
                    oRetData.Add("StatusMsg", oPreSavedrsData["ChallanNotFinalError"]);
                    return new ApiOutputWrap() { Result = -1, ErrorMsg = oPreSavedrsData["ChallanNotFinalError"], DataOutPackets = oRetData };
                }
                if (oPreSavedrsData.ContainsKey("LRAlreadyUsedError"))
                {
                    oRetData.Add("StatusMsg", oPreSavedrsData["LRAlreadyUsedError"]);
                    return new ApiOutputWrap() { Result = -1, ErrorMsg = oPreSavedrsData["LRAlreadyUsedError"], DataOutPackets = oRetData };
                }
                if (oPreSavedrsData.ContainsKey("LocalRouteError"))
                {
                    oRetData.Add("StatusMsg", oPreSavedrsData["LocalRouteError"]);
                    return new ApiOutputWrap() { Result = -1, ErrorMsg = oPreSavedrsData["LocalRouteError"], DataOutPackets = oRetData };
                }
                if (oPreSavedrsData.ContainsKey("VEHICLE_TRANSIT"))
                {
                    oRetData.Add("StatusMsg", oPreSavedrsData["VEHICLE_TRANSIT"]);
                    return new ApiOutputWrap() { Result = -1, ErrorMsg = oPreSavedrsData["VEHICLE_TRANSIT"], DataOutPackets = oRetData };
                }
                //
                oSavedDRSEntity = saveDRSEntityGraphByOrm(oUserEntryDRSEntity!, oPreSavedrsData, oLogisticSessionData);

                ApiLogService.writeApiLog(LogType.Debug, "DRS Save Perf 02", String.Format("Eway Applicable = {0},DRS RowId = {1}", lIsEwayBillApplicable, oSavedDRSEntity.drsHead.RowId));

                if (lIsEwayBillApplicable)
                {
                    nEwayBillResultFlag = ConsolidateEwaybillMain(oPreSavedrsData["AddedGCRowIds"], oSavedDRSEntity, lIsNewDRSEntry, oLogisticSessionData, ref sStatusMsgConsolidate);
                }
                ApiLogService.writeApiLog(LogType.Debug, "DRS Save Perf 03", String.Format("Eway Applicable = {0},nEwayBillResultFlag = {1}", lIsEwayBillApplicable, nEwayBillResultFlag));

                if (nEwayBillResultFlag > 1)  // It means save success and consolidate ewaybill failed
                {
                    //oRetData.Add("DocRowId", String.Format("{0}", "-1"));
                    //oRetData.Add("DocEntityId", "");
                    //oRetData.Add("StatusMsg", String.Format(sStatusMsgConsolidate, oSavedDRSEntity.drsHead.DRSNo!));
                    //oRetData.Add("DataEntity", JsonConvert.SerializeObject(oPreSavedrsData));
                    //oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sStatusMsgConsolidate, DataOutPackets = oRetData };
                    //ApiLogService.writeApiLog(LogType.Debug, "DRS Save Perf 04-01", String.Format("EWayBill Failed Msg = {0}", sStatusMsgConsolidate));




                    //



                    oRetData.Add("DocRowId", String.Format("{0}", oSavedDRSEntity.drsHead.RowId));
                    oRetData.Add("DocEntityId", oSavedDRSEntity.drsHead.DRSNo!);

                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedDRSEntity.drsHead.DRSNo!) + " " + sStatusMsgConsolidate);

                    if (lIsNewDRSEntry)
                    {
                        oRetData.Add("DataEntity", JsonConvert.SerializeObject(getDRSEntityGraph(-1)));
                    }
                    else
                    {
                        oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedDRSEntity));
                    }
                    oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };

                    //
                }
                else                        // else it means save and eway bill generation both success 
                {

                    oRetData.Add("DocRowId", String.Format("{0}", oSavedDRSEntity.drsHead.RowId));
                    oRetData.Add("DocEntityId", String.Format("{0}", oSavedDRSEntity.drsHead.DRSNo));
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedDRSEntity.drsHead.DRSNo!) + "  " + sStatusMsgConsolidate);

                    if (lIsNewDRSEntry)
                    {
                        oRetData.Add("DataEntity", JsonConvert.SerializeObject(getDRSEntityGraph(-1)));
                    }
                    else
                    {
                        oRetData.Add("DataEntity", JsonConvert.SerializeObject(getDRSEntityGraph(oSavedDRSEntity.drsHead.RowId)));
                    }
                    ApiLogService.writeApiLog(LogType.Debug, "DRS Save Perf 04-02",
                        String.Format("Is DRS New = {0}, Eway Applicable = {1}, DRS RowId = {2} ", lIsNewDRSEntry, lIsEwayBillApplicable, oSavedDRSEntity.drsHead.RowId));
                }
                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };

            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** savedrsEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("savedrsEntityGraphMain()", oException);
            }
            return oRetResponse;
        }

        private static DRSDataEntity saveDRSEntityGraphByOrm(DRSDataEntity oPreProcessedDRSEntity, Dictionary<string, string> oPreSaveDRSData, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewDRSEntry = (oPreProcessedDRSEntity.drsHead.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear = oLogisticSessionData.FinancialYearObj.Text.Substring(oLogisticSessionData.FinancialYearObj.Text.Length - 2);

            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "drs Save Block");

            object[] aTableObjects = { };
            DRSDataEntity oRetValue = new DRSDataEntity();

            ApiLogService.writeApiLog(LogType.Debug, "savedrsEntityGraphByOrm() 01", String.Format("Saved Begin. drs Entry mode is '{0}'", oPreProcessedDRSEntity.drsHead.DataState.DBAction));

            /* Name the save block for expection error handling, declare and pre not needed in drs */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "DRS Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            sPostSaveSql = @"
            exec lgt_sp_postSaveDRSEntity 
                @DRSHeadID = {0},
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

            if (lIsNewDRSEntry)
            {
                oPreProcessedDRSEntity.drsHead.DRSNo = Path.GetRandomFileName().Replace(".", "");//GetTemposheetNumber(Convert.ToString(oLogisticSessionData.LoginBranch.Code!));

            }
            oPreProcessedDRSEntity.drsHead.CreatedByDepart.Code = oLogisticSessionData.LoginDept.Code;
            oPreProcessedDRSEntity.drsHead.CreatedByDepart.Text = oLogisticSessionData.LoginDept.Text;
            oPreProcessedDRSEntity.drsHead.CreatedByBuisnessAcc.Code = oLogisticSessionData.LoginAccount.Code;
            oPreProcessedDRSEntity.drsHead.CreatedByBuisnessAcc.Text = oLogisticSessionData.LoginAccount.Text;


            aTableObjects = new List<DRSHead>() { oPreProcessedDRSEntity.drsHead! }.ToArray();
            oSaveSqls.Add("TemposheetHead",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(DRSHead)),
                        aTableObjects,
                        typeof(DRSHead).GetProperties(), -1)
                    );


            if (oPreProcessedDRSEntity.drsRoutes == null)
            {
                oPreProcessedDRSEntity.drsRoutes = new List<DRSRoute>();
            }

            aTableObjects = oPreProcessedDRSEntity.drsRoutes.ToArray();
            oSaveSqls.Add("DrsRoute",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(DRSRoute)),
                        aTableObjects,
                        typeof(DRSRoute).GetProperties(), oPreProcessedDRSEntity.drsHead.RowId)
                    );


            aTableObjects = oPreProcessedDRSEntity.drsDetails.ToArray();
            oSaveSqls.Add("TemposheetDet",
                          RafaiWFOrmImplementation.getSaveSql(
                          RafaiWFOrmImplementation.getObjectInfo(typeof(DRSDetail)),
                          aTableObjects,
                          typeof(DRSDetail).GetProperties(), oPreProcessedDRSEntity.drsHead.RowId)
                      );

            List<DRSSalesCharge> oDRSSalesCharges = new List<DRSSalesCharge>();

            if (oPreProcessedDRSEntity.drsDetails.Count > 0)
            {
                for (int i = 0; i < oPreProcessedDRSEntity.drsDetails.Count; i++)
                {
                    if (oPreProcessedDRSEntity.drsDetails[i].drsSalesCharge != null)
                    {
                        if (oPreProcessedDRSEntity.drsDetails[i].drsSalesCharge.Count > 0)
                        {
                            //oDRSSalesCharges = oPreProcessedDRSEntity.drsDetails[i].drsSalesCharge!.ToList();
                            oDRSSalesCharges.AddRange(oPreProcessedDRSEntity.drsDetails[i].drsSalesCharge!.ToList());
                        }
                    }
                }
                aTableObjects = oDRSSalesCharges.ToArray();
                oSaveSqls.Add("ChallenChargesSales",
                          RafaiWFOrmImplementation.getSaveSql(
                          RafaiWFOrmImplementation.getObjectInfo(typeof(DRSSalesCharge)),
                          aTableObjects,
                          typeof(DRSSalesCharge).GetProperties(), oPreProcessedDRSEntity.drsHead.RowId)
                      );
            }


            aTableObjects = oPreProcessedDRSEntity.drsPurchaseCharges.ToArray();
            oSaveSqls.Add("TsPurchaseCharges",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(DRSPurchaseCharge)),
                        aTableObjects,
                        typeof(DRSPurchaseCharge).GetProperties(), oPreProcessedDRSEntity.drsHead.RowId)
                    );



            sSaveSql = sSaveSql + oSaveSqls["TemposheetHead"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["TemposheetHead"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["TemposheetHead"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["DrsRoute"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["DrsRoute"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["DrsRoute"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["TemposheetDet"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["TemposheetDet"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["TemposheetDet"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["ChallenChargesSales"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["ChallenChargesSales"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["ChallenChargesSales"].UpdateSql;


            sSaveSql = sSaveSql + oSaveSqls["TsPurchaseCharges"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["TsPurchaseCharges"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["TsPurchaseCharges"].UpdateSql;

            sPostSaveSql = String.Format(sPostSaveSql, oPreProcessedDRSEntity.drsHead.RowId,
                  oLogisticSessionData.LoginBranch.Code, oLogisticSessionData.LoginAccount.Code,
                  oLogisticSessionData.LoginUser.Code, oLogisticSessionData.LoginDept.Code,
                  (@lIsNewDRSEntry ? "1" : "0"), oPreSaveDRSData["LRLastStatusIDs"], oPreSaveDRSData["DeletedGcRowIds"], oPreSaveDRSData["AddedGCRowIds"], oPreSaveDRSData["JsonData"], oLogisticSessionData.FinancialYearObj.Code, oPreSaveDRSData["UpdatededGCRowIds"]
                  , oLogisticSessionData.LoginGodown.Code);


            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "savedrsEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);
            //oRetValue = getCashEntityGraph(oPreProcessedCashEntity.CashHead.RowId);

            //ApiLogService.writeApiLog(LogType.Debug, "savedrsEntityGraphByOrm() 03", String.Format("Save Done. Row Id, drs Id are {0} {1}", oRetValue.drsHead.RowId, oRetValue.drsHead.drsId));

            oRetValue = getDRSEntityGraph(oPreProcessedDRSEntity.drsHead.RowId);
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
                oRetValue.Add("DrsAppliedCharges", JsonConvert.SerializeObject(oRetResult));
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in GetLRData()", oException);
            }

            return oRetValue;
        }

        private static int ConsolidateEwaybillMain(string sAddedRowIds, DRSDataEntity oSavedEntity, Boolean lIsNewGdmEntry, LogisticSessionData oLogisticSessionData, ref string sEwayBillResultMsg)
        {
            int nRetResultFlag = 0;
            string sLrRowIds = sAddedRowIds;
            // string sLrRowIds = "12345678";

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
                sConsolidateEwaybillResult = GenerateConsolidateEwaybill(oSavedEntity.drsHead.RowId, oLogisticSessionData.LoginBranch.Code!, "TEMPOSHEET");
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
                    sEwayBillResultMsg += "'Generating Consoledate Ewaybill is failed'  " + sConsolidateEwaybillResult;


                    //if (!RevertDRS_details(oSavedEntity.drsHead.RowId, sLrRowIds, lIsNewGdmEntry ? "Insert" : "Update"))
                    //{
                    //    sEwayBillResultMsg += "'Generating Consoledate Ewaybill is failed, Reverting  details is failed'  " + sConsolidateEwaybillResult;
                    //}
                    //else
                    //{
                    //    sEwayBillResultMsg += "Please Remove lr and save again.!!! 'Problem in Generating consoledate Ewaybill no. ' " + sConsolidateEwaybillResult;
                    //}
                }
            }
            return nRetResultFlag;
        }

        private static string GenerateConsolidateEwaybill(int RowId, string sLoginBranchRowid, string DocType)
        {
            ApiLogService.writeApiLog(LogType.Debug, "GenerateConsolidateEwaybill() 01", String.Format("Consolidate Ewb Start. DRS Row Id - {0}, Branch - {1} , DocType {2}", RowId, sLoginBranchRowid, DocType));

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
            ApiLogService.writeApiLog(LogType.Debug, "GenerateConsolidateEwaybill() 02", String.Format("Consolidate Ewb Done. DRS Row Id - {0}, Branch - {1} , DocType {2}, Resut = {3}", RowId, sLoginBranchRowid, DocType, sResult));

            return sResult;
        }

        public static bool RevertDRS_details(int DrsRowId, string lrrow_id, string sMode)
        {
            try
            {
                using (SqlConnection oDBConnection = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("Revert_DRS_Failuer_Consoledate", oDBConnection))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@row_id", DrsRowId);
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
                ApiLogService.writeExceptionApiLog("Exception RevertDRS_details()", ex);

                return false;
            }
        }
    }
}
