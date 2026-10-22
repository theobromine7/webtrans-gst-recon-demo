using LogisticsCoreApi.DataModel.RafaiWFOrm.Lr;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.EmployeeMaster;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.PartyMaster;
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

namespace LogisticsCoreApi.DataServices.Masters.PartyMaster
{
    public class PartyMasterDataAccess
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            partyEntity oPartyEntity = new partyEntity();
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oPartyEntity = getEntityGraph(nEntityRowId);
            int? stateRowId = GetStateRowIdForBranch(oLogisticSessionData);
            //oPartyEntity.busCustDept.Add(getBusCustDeptEmptyRecord());
            //oPartyEntity.partyAddress.Add(getPartyAddressDetailEmptyRecord());
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oPartyEntity));
            oRetValue.Add("AddressEmptyRecord", JsonConvert.SerializeObject(getPartyAddressDetailEmptyRecord()));
            oRetValue.Add("DeptDetailEmptyRecord", JsonConvert.SerializeObject(getBusCustDeptEmptyRecord()));
            oRetValue.Add("PartyBelongsToCustEmptyRecord", JsonConvert.SerializeObject(getPartyBelongsToCustEmptyRecord()));
            oRetValue.Add("SalesExecutive", JsonConvert.SerializeObject(getSalesExecutiveDetailEmptyRecord()));
            oRetValue.Add("Holiday", JsonConvert.SerializeObject(getHolidayDetailEmptyRecord()));
            oRetValue.Add("Contact", JsonConvert.SerializeObject(getContactDetailEmptyRecord()));
            oRetValue.Add("BillingCycle", JsonConvert.SerializeObject(getBillingCycleDetailEmptyRecord()));
            oRetValue.Add("WeeklyOff", JsonConvert.SerializeObject(getWeeklyOffDetailEmptyRecord()));
            oRetValue.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDetailEmptyRecord()));
            oRetValue.Add("StateRowId", stateRowId?.ToString() ?? "0");

            return oRetValue;
        }
        private static PartyAddress getPartyAddressDetailEmptyRecord()
        {
            PartyAddress oRetValue = new PartyAddress();
            oRetValue = (PartyAddress)RafaiWFOrmImplementation.getNewDataObject(typeof(PartyAddress));
            oRetValue.DataState.DBAction = DBActionState.Create;

            ApiLogService.writeApiLog(LogType.Debug, "getPartyDetailEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        private static PartyDocuments getDetailEmptyRecord()
        {
            PartyDocuments oRetValue = new PartyDocuments();

            oRetValue = (PartyDocuments)RafaiWFOrmImplementation.getNewDataObject(typeof(PartyDocuments));
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }

        private static Contact getContactDetailEmptyRecord()
        {
            Contact oRetValue = new Contact();
            oRetValue = (Contact)RafaiWFOrmImplementation.getNewDataObject(typeof(Contact));
            oRetValue.DataState.DBAction = DBActionState.Create;

            ApiLogService.writeApiLog(LogType.Debug, "getContactDetailEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        private static Holiday getHolidayDetailEmptyRecord()
        {
            Holiday oRetValue = new Holiday();
            oRetValue = (Holiday)RafaiWFOrmImplementation.getNewDataObject(typeof(Holiday));
            oRetValue.DataState.DBAction = DBActionState.Create;

            ApiLogService.writeApiLog(LogType.Debug, "getHolidayEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        private static BillingCycle getBillingCycleDetailEmptyRecord()
        {
            BillingCycle oRetValue = new BillingCycle();
            oRetValue = (BillingCycle)RafaiWFOrmImplementation.getNewDataObject(typeof(BillingCycle));
            oRetValue.DataState.DBAction = DBActionState.Create;

            ApiLogService.writeApiLog(LogType.Debug, "getBillingCycleDetailEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        private static WeeklyOff getWeeklyOffDetailEmptyRecord()
        {
            WeeklyOff oRetValue = new WeeklyOff();
            oRetValue = (WeeklyOff)RafaiWFOrmImplementation.getNewDataObject(typeof(WeeklyOff));
            oRetValue.DataState.DBAction = DBActionState.Create;

            ApiLogService.writeApiLog(LogType.Debug, "getWeeklyOffDetailEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        private static SalesExecutive getSalesExecutiveDetailEmptyRecord()
        {
            SalesExecutive oRetValue = new SalesExecutive();
            oRetValue = (SalesExecutive)RafaiWFOrmImplementation.getNewDataObject(typeof(SalesExecutive));
            oRetValue.DataState.DBAction = DBActionState.Create;

            ApiLogService.writeApiLog(LogType.Debug, "getPartyDetailEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }
        private static BusCustDept getBusCustDeptEmptyRecord()
        {
            BusCustDept oRetValue = new BusCustDept();
            oRetValue = (BusCustDept)RafaiWFOrmImplementation.getNewDataObject(typeof(BusCustDept));
            oRetValue.DataState.DBAction = DBActionState.Create;

            ApiLogService.writeApiLog(LogType.Debug, "getDepartmentEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }
        private static PartyBelongsToCust getPartyBelongsToCustEmptyRecord()
        {
            PartyBelongsToCust oRetValue = new PartyBelongsToCust();
            oRetValue = (PartyBelongsToCust)RafaiWFOrmImplementation.getNewDataObject(typeof(PartyBelongsToCust));
            oRetValue.DataState.DBAction = DBActionState.Create;

            ApiLogService.writeApiLog(LogType.Debug, "getPartyBelongsToCustEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        public static int? GetStateRowIdForBranch(LogisticSessionData oLogisticSessionData)
        {
            if (oLogisticSessionData == null) return null;

            try
            {
               
                string branchCode = oLogisticSessionData.LoginBranch?.Code;

                
                using (var conn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                using (var cmd = new SqlCommand("dbo.lgt_sp_getBranchStateRowId", conn))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.AddWithValue("@nLoginBranchRowId", branchCode);

                    conn.Open();
                    object result = cmd.ExecuteScalar();

                    if (result == null || result == DBNull.Value)
                        return null;

                    return int.TryParse(result.ToString(), out int stateRowId) ? stateRowId : (int?)null;
                }
            }
            catch (Exception ex)
            {
                ApiLogService.writeExceptionApiLog("GetStateRowIdForBranch(LogisticSessionData)", ex);
                return null;
            }
        }
        public static ApiOutputWrap getEntityGraph(string sEntityRowId, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            int nEntityRowId;
            try
            {
                int.TryParse(sEntityRowId, out nEntityRowId);

                partyEntity oEntity = getEntityGraph(nEntityRowId);
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }

            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "* Party saveEntityGraphMain() Exception Info *", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("Party saveEntityGraphMain()", oException);
            }

            return oRetResponse;
        }
        private static partyEntity getEntityGraph(int nEntityRowId)
        {
            partyEntity oPartyEntity = new partyEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            AppDropdownListElement oAppDropdownListElement = new AppDropdownListElement();
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = new Dictionary<string, List<AppDropdownListElement>>();

            try
            {
                
                if (nEntityRowId < 0)
                {

                    oPartyEntity.partyMaster = (PartyMasterModel)RafaiWFOrmImplementation.getNewDataObject(typeof(PartyMasterModel));
                    oPartyEntity.partyMaster.CreateDate = DateTime.UtcNow;
                    oPartyEntity.partyMaster.DataState.DBAction = DBActionState.Create;
                    oPartyEntity.partyAddress = new List<PartyAddress>();
                    oPartyEntity.busCustDept = new List<BusCustDept>();
                    oPartyEntity.salesexecutive = new List<SalesExecutive>();
                    oPartyEntity.contact = new List<Contact>();
                    oPartyEntity.billingcycle = new List<BillingCycle>();
                    oPartyEntity.holiday = new List<Holiday>();
                    oPartyEntity.weeklyoff = new List<WeeklyOff>();
                    oPartyEntity.partyBelongsToCusts = new List<PartyBelongsToCust>();
                    oPartyEntity.partyDocuments = new List<PartyDocuments>();
                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getPartyMasterEntityGraph", oSqlConn))  
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);
                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(PartyMasterModel), typeof(PartyMasterModel).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                
                                oPartyEntity.partyMaster = (PartyMasterModel)aDataObjects[0];
                                oPartyEntity.partyMaster.DataState.DBAction = DBActionState.Update;
                                
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(PartyAddress), typeof(PartyAddress).GetProperties(), oSqlReader);
                                oPartyEntity.partyAddress = aDataObjects.Cast<PartyAddress>().ToList();
                                oPartyEntity.partyAddress.ForEach(ad => ad.DataState.DBAction = DBActionState.Update);
                               
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(BusCustDept), typeof(BusCustDept).GetProperties(), oSqlReader);
                                oPartyEntity.busCustDept = aDataObjects.Cast<BusCustDept>().ToList();
                                oPartyEntity.busCustDept.ForEach(ad => ad.DataState.DBAction = DBActionState.Update);
                                
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(SalesExecutive), typeof(SalesExecutive).GetProperties(), oSqlReader);
                                oPartyEntity.salesexecutive = aDataObjects.Cast<SalesExecutive>().ToList();
                                oPartyEntity.salesexecutive.ForEach(ad => ad.DataState.DBAction = DBActionState.Update);
                                
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(Contact), typeof(Contact).GetProperties(), oSqlReader);
                                oPartyEntity.contact = aDataObjects.Cast<Contact>().ToList();
                                oPartyEntity.contact.ForEach(ad => ad.DataState.DBAction = DBActionState.Update);
                                
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(BillingCycle), typeof(BillingCycle).GetProperties(), oSqlReader);
                                oPartyEntity.billingcycle = aDataObjects.Cast<BillingCycle>().ToList();
                                oPartyEntity.billingcycle.ForEach(ad => ad.DataState.DBAction = DBActionState.Update);
                                
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(Holiday), typeof(Holiday).GetProperties(), oSqlReader);
                                oPartyEntity.holiday = aDataObjects.Cast<Holiday>().ToList();
                                oPartyEntity.holiday.ForEach(ad => ad.DataState.DBAction = DBActionState.Update);
                               
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(WeeklyOff), typeof(WeeklyOff).GetProperties(), oSqlReader);
                                oPartyEntity.weeklyoff = aDataObjects.Cast<WeeklyOff>().ToList();
                                oPartyEntity.weeklyoff.ForEach(ad => ad.DataState.DBAction = DBActionState.Update);
                                
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(PartyBelongsToCust), typeof(PartyBelongsToCust).GetProperties(), oSqlReader);
                                oPartyEntity.partyBelongsToCusts = aDataObjects.Cast<PartyBelongsToCust>().ToList();
                                oPartyEntity.partyBelongsToCusts.ForEach(ad => ad.DataState.DBAction = DBActionState.Update);

                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(PartyDocuments), typeof(PartyDocuments).GetProperties(), oSqlReader);
                                oPartyEntity.partyDocuments = aDataObjects.Cast<PartyDocuments>().ToList();
                                oPartyEntity.partyDocuments.ForEach(ad => ad.DataState.DBAction = DBActionState.Update);

                            }
                        }
                    }
                }
            }
            catch (Exception pException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getEntityGraph()", pException);
            }
            return oPartyEntity;
        }



        public static ApiOutputWrap saveEntityGraphMain(string sUserEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();

            partyEntity? oUserEntryEntity = null;
            partyEntity? oSavedEntity = null;
            string sStatusMsg = "";

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<partyEntity>(sUserEntryEntityGraph);

                lIsNewEntry = (oUserEntryEntity.partyMaster.DataState.DBAction == DBActionState.Create) ? true : false;

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  
                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oCoreSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (oUserEntryEntity.partyMaster.DataState.DBAction == DBActionState.Create) ?
                        "New Party Entry created successfully with ID as '{0}'." : "Existing  Entry updated successfully with ID '{0}'.";

                    oPreSaveData = managePreSaveData(oUserEntryEntity!, oCoreSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oCoreSessionData);

                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.partyMaster.RowId));
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.partyMaster.CustName!));

                    if (lIsNewEntry)
                    {
                        oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedEntity));
                        oRetData.Add("DataEntityWithNewEntryData", JsonConvert.SerializeObject(oSavedEntity));
                    }
                    else
                    {
                        oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedEntity));
                    }
                    oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };

                }
            }


            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "* Party saveEntityGraphMain() Exception Info *", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("Party saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }
        //private static ApiOutputWrap managePreSaveValidations(partyEntity partyEntryEntity, Boolean lIsNewEntity, LogisticSessionData partyLogisticSessionData)
        //{
        //    Dictionary<string, string> pParms = new Dictionary<string, string>();
        //    ApiOutputWrap oRetData = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };

        //    if ((lIsNewEntity))
        //    {

        //    }
        //    else
        //    {
        //        ApiLogService.writeApiLog(LogType.Debug, "managePreSaveValidations() 01 Edit mode", "Party Master managePreSaveValidations edit mode");
        //    }
        //    return oRetData;
        //}

        private static ApiOutputWrap managePreSaveValidations(partyEntity partyEntryEntity, Boolean lIsNewEntity, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> pParms = new Dictionary<string, string>();
            ApiOutputWrap oRetData = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() };

            try
            {
                if (partyEntryEntity?.partyMaster == null)
                {
                    oRetData.Result = -1;
                    oRetData.ErrorMsg = "Invalid party data received.";
                    return oRetData;
                }

                string custName = partyEntryEntity.partyMaster?.CustName?.Trim();
                string custCode = partyEntryEntity.partyMaster?.CustId?.Trim();
                int rowId = partyEntryEntity.partyMaster.RowId;

                
                if (!lIsNewEntity && rowId <= 0)
                {
                    oRetData.Result = -1;
                    oRetData.ErrorMsg = "Invalid RowId received in Edit mode.";
                    return oRetData;
                }

                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    oSqlConn.Open();

                    // Collect ALL GSTs from all addresses
                    string gstList = string.Join(",",
                        partyEntryEntity.partyAddress
                            .Where(a => !string.IsNullOrWhiteSpace(a.GstCustWise))
                            .Select(a => a.GstCustWise.Trim())
                    );

                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_CheckDuplicateParty", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@CustName", custName ?? (object)DBNull.Value);
                        oSqlCmd.Parameters.AddWithValue("@CustCode", custCode ?? (object)DBNull.Value);
                        oSqlCmd.Parameters.AddWithValue("@RowId", rowId);
                        oSqlCmd.Parameters.AddWithValue("@GstList",
                            string.IsNullOrWhiteSpace(gstList) ? (object)DBNull.Value : gstList); // ← all GSTs

                        DataTable dt = new DataTable();
                        using (SqlDataAdapter da = new SqlDataAdapter(oSqlCmd))
                        {
                            da.Fill(dt);
                        }

                        if (dt.Rows.Count > 0 && Convert.ToInt32(dt.Rows[0]["IsDuplicate"]) == 1)
                        {
                            oRetData.Result = -1;
                            oRetData.ErrorMsg = Convert.ToString(dt.Rows[0]["Message"]);
                            return oRetData;
                        }
                    }

                    if (partyEntryEntity.partyAddress != null &&
                        partyEntryEntity.partyAddress.Count > 0)
                    {
                        foreach (var address in partyEntryEntity.partyAddress)
                        {
                            string gstNumber = address?.GstCustWise?.Trim();
                            string stateRowId = address.AddressStateId.Code;
                            int addressRowId = address.RowId;

                            if (!string.IsNullOrWhiteSpace(gstNumber))
                            {
                                using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_CheckDuplicateGst", oSqlConn))
                                {
                                    oSqlCmd.CommandType = CommandType.StoredProcedure;

                                    oSqlCmd.Parameters.AddWithValue("@GstNo", gstNumber);
                                    //oSqlCmd.Parameters.AddWithValue("@StateId", stateRowId);
                                    //oSqlCmd.Parameters.AddWithValue("@AddressId", addressRowId);
                                    oSqlCmd.Parameters.AddWithValue("@partyrowid", partyEntryEntity.partyMaster.RowId);

                                    DataTable dtGst = new DataTable();

                                    using (SqlDataAdapter da = new SqlDataAdapter(oSqlCmd))
                                    {
                                        da.Fill(dtGst);
                                    }

                                    if (dtGst.Rows.Count > 0 &&
                                        Convert.ToInt32(dtGst.Rows[0]["IsDuplicate"]) == 1)
                                    {
                                        oRetData.Result = -1;
                                        oRetData.ErrorMsg = Convert.ToString(dtGst.Rows[0]["Message"]);
                                        return oRetData;
                                    }
                                }
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ApiLogService.writeExceptionApiLog("managePreSaveValidations()", ex);
                oRetData.Result = -1;
                oRetData.ErrorMsg = "Error occurred during validation: " + ex.Message;
            }

            return oRetData;
        }
        private static bool CheckIfGSTNumberExists(string gstNumber, int currentRowId)
        {
            bool gstExists = false;

            try
            {
                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {

                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_validate_GSTNumber", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@GSTNumber", gstNumber);
                        oSqlCmd.Parameters.AddWithValue("@RowID", currentRowId);
                        oSqlConn.Open();
                        //oSqlReader = oSqlCmd.ExecuteReader();

                        // oSqlCmd.Parameters.AddWithValue("@CurrentRowId", currentRowId); // Exclude current record if updating

                        int count = Convert.ToInt32(oSqlCmd.ExecuteScalar());
                        gstExists = count > 0;
                    }
                }
            }
            catch (Exception ex)
            {
                ApiLogService.writeExceptionApiLog("CheckIfGSTNumberExists()", ex);
            }

            return gstExists;
        }

        public static ApiOutputWrap GetCorporateCustomerCode(ApiInputWrap oPostData,CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oApiOutput = new ApiOutputWrap();
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);
                using (SqlConnection conn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand cmd = new SqlCommand("lgt_sp_GetSeriesNumber_CorporateCustomer", conn))
                    {
                        cmd.CommandType = CommandType.StoredProcedure;

                        cmd.Parameters.AddWithValue("@LoginBranchID", oLogisticSessionData.LoginBranch.Code);

                        SqlParameter outputParam = new SqlParameter("@SeriesNumber", SqlDbType.VarChar, 20)
                        {
                            Direction = ParameterDirection.Output
                        };

                        cmd.Parameters.Add(outputParam);

                        conn.Open();
                        cmd.ExecuteNonQuery();

                        string generatedCode = outputParam.Value.ToString();

                        Dictionary<string, string> oRetValue = new Dictionary<string, string>();
                        oRetValue.Add("GeneratedCode", generatedCode);

                        oApiOutput.DataOutPackets = oRetValue;
                    }
                }
            }
            catch (Exception ex)
            {
                oApiOutput.Result = -1;
                oApiOutput.ErrorMsg = ex.Message;
            }

            return oApiOutput;
        }

        private static Dictionary<string, string> managePreSaveData(partyEntity partyEntryEntity, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> partyRetValues = new Dictionary<string, string>();
            partyEntity opartyEntity = partyEntryEntity!;

            List<string> partyAddedRowIds = new List<string>(); List<string> partyDeletedRowIds = new List<string>();

            if (opartyEntity.partyMaster.DataState.DBAction == DBActionState.Create)
            {

            }
            string pAddedRowIds = string.Join(",", partyAddedRowIds.ToArray());
            string pDeletedRowIds = string.Join(",", partyDeletedRowIds.ToArray());
            partyRetValues.Add("AddedRowIds", pAddedRowIds);
            partyRetValues.Add("DeletedRowIds", pDeletedRowIds);
            return partyRetValues;
        }

        private static partyEntity saveEntityGraphByOrm(partyEntity oPreProcessedPartyEntity, Dictionary<string, string> oPreSavePartyData, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();

            oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            Boolean lIsNewEntry = (oPreProcessedPartyEntity.partyMaster.DataState.DBAction == DBActionState.Create) ? true : false;
            // string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);
            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);
            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "party Save Block");

            object[] aTableObjects = { };
            partyEntity oRetValue = new partyEntity();

            //  oPreProcessedPartyEntity.partyMaster.CustBusAcc =  ;

            ApiLogService.writeApiLog(LogType.Debug, "savepartyEntityGraphByOrm() 01", String.Format("Saved Begin. party Entry mode is '{0}'", oPreProcessedPartyEntity.partyMaster.DataState.DBAction));

            /* Name the save block for expection error handling, declare and pre not needed in Party */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "party Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            sPostSaveSql = @"
                    exec lgt_sp_postSavePartyMasterEntity 
                        @nRowId = {0},
                        @lIsNewEntry = {1},
                        @nLoginBranchRowId = {2},
                        @sFinancialYear = '{3}',
                        @sAddedRowIds = '{4}',
                        @sDeletedRowIds = '{5}',
                        @sJsonEntity = '{6}'";

            if (lIsNewEntry)
            {
                // oPreProcessedPartyEntity.partyAddressHead.RowId = Path.GetRandomFileName().Replace(".", "");
                oPreProcessedPartyEntity.partyMaster.CreateDate = DateTime.UtcNow;
            }
            else
            {
                oPreProcessedPartyEntity.partyMaster.UpdateDate = DateTime.UtcNow;

            }
            oPreProcessedPartyEntity.partyMaster.UserDefId = oPreProcessedPartyEntity.partyMaster.CustId;
            oPreProcessedPartyEntity.partyMaster.Route = oPreProcessedPartyEntity.partyMaster.LocalRoute.Text;
            aTableObjects = new List<PartyMasterModel>() { oPreProcessedPartyEntity.partyMaster! }.ToArray();
            oSaveSqls.Add("PartyMaster",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(PartyMasterModel)),
                        aTableObjects,
                        typeof(PartyMasterModel).GetProperties(), -1)
                    );

            aTableObjects = oPreProcessedPartyEntity.partyAddress.ToArray();
            oSaveSqls.Add("PartyAddress",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(PartyAddress)),
                        aTableObjects,
                        typeof(PartyAddress).GetProperties(), oPreProcessedPartyEntity.partyMaster.RowId)
                    );

            aTableObjects = oPreProcessedPartyEntity.busCustDept.ToArray();
            oSaveSqls.Add("busCustDept",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(BusCustDept)),
                        aTableObjects,
                        typeof(BusCustDept).GetProperties(), oPreProcessedPartyEntity.partyMaster.RowId)
                    );

            aTableObjects = oPreProcessedPartyEntity.partyBelongsToCusts.ToArray();
            oSaveSqls.Add("partyBelongsToCusts",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(PartyBelongsToCust)),
                        aTableObjects,
                        typeof(PartyBelongsToCust).GetProperties(), oPreProcessedPartyEntity.partyMaster.RowId)
                    );

            aTableObjects = oPreProcessedPartyEntity.salesexecutive.ToArray();
            oSaveSqls.Add("salesexecutive",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(SalesExecutive)),
                        aTableObjects,
                        typeof(SalesExecutive).GetProperties(), oPreProcessedPartyEntity.partyMaster.RowId)
                    );

            aTableObjects = oPreProcessedPartyEntity.contact.ToArray();
            oSaveSqls.Add("contact",
                      RafaiWFOrmImplementation.getSaveSql(
                      RafaiWFOrmImplementation.getObjectInfo(typeof(Contact)),
                      aTableObjects,
                      typeof(Contact).GetProperties(), oPreProcessedPartyEntity.partyMaster.RowId));

            aTableObjects = oPreProcessedPartyEntity.holiday.ToArray();
            oSaveSqls.Add("holiday",
                      RafaiWFOrmImplementation.getSaveSql(
                      RafaiWFOrmImplementation.getObjectInfo(typeof(Holiday)),
                      aTableObjects,
                      typeof(Holiday).GetProperties(),oPreProcessedPartyEntity.partyMaster.RowId));

            aTableObjects = oPreProcessedPartyEntity.billingcycle.ToArray();
            oSaveSqls.Add("billingcycle",
                      RafaiWFOrmImplementation.getSaveSql(
                      RafaiWFOrmImplementation.getObjectInfo(typeof(BillingCycle)),
                      aTableObjects,
                      typeof(BillingCycle).GetProperties(), oPreProcessedPartyEntity.partyMaster.RowId));

            aTableObjects = oPreProcessedPartyEntity.weeklyoff.ToArray();
            oSaveSqls.Add("weeklyoff",
                      RafaiWFOrmImplementation.getSaveSql(
                      RafaiWFOrmImplementation.getObjectInfo(typeof(WeeklyOff)),
                      aTableObjects,
                      typeof(WeeklyOff).GetProperties(), oPreProcessedPartyEntity.partyMaster.RowId));

            aTableObjects = oPreProcessedPartyEntity.partyDocuments.ToArray();
            oSaveSqls.Add("PartyDocuments",
                          RafaiWFOrmImplementation.getSaveSql(
                          RafaiWFOrmImplementation.getObjectInfo(typeof(PartyDocuments)),
                          aTableObjects,
                          typeof(PartyDocuments).GetProperties(), oPreProcessedPartyEntity.partyMaster.RowId)
                      );


            sSaveSql = sSaveSql + oSaveSqls["PartyMaster"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["PartyMaster"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["PartyMaster"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["PartyAddress"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["PartyAddress"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["PartyAddress"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["busCustDept"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["busCustDept"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["busCustDept"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["partyBelongsToCusts"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["partyBelongsToCusts"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["partyBelongsToCusts"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["contact"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["contact"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["contact"].UpdateSql;


            sSaveSql = sSaveSql + oSaveSqls["salesexecutive"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["salesexecutive"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["salesexecutive"].UpdateSql;


            sSaveSql = sSaveSql + oSaveSqls["holiday"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["holiday"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["holiday"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["billingcycle"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["billingcycle"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["billingcycle"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["weeklyoff"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["weeklyoff"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["weeklyoff"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["PartyDocuments"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["PartyDocuments"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["PartyDocuments"].UpdateSql;


            sPostSaveSql = String.Format(sPostSaveSql,
                    oPreProcessedPartyEntity.partyMaster.RowId, (@lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    oPreSavePartyData["AddedRowIds"], oPreSavePartyData["DeletedRowIds"],
                    JsonConvert.SerializeObject(oPreProcessedPartyEntity)
                // oPreSavePartyData["HeadRowId"]
                );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "savepartyEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: {0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);
            oRetValue = getEntityGraph(oPreProcessedPartyEntity.partyMaster.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "savePartyEntityGraphByOrm() 03", String.Format("Save Done"));

            return oRetValue;
        }
    }
}
