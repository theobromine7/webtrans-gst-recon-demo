using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.PartyMaster;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.VendorMaster;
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

namespace LogisticsCoreApi.DataServices.Masters.VendorMaster
{
    public class VendorMasterDataAccess
    {

        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            VendorEntity oPartyEntity = new VendorEntity();

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oPartyEntity = getEntityGraph(nEntityRowId);         
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oPartyEntity));
            //oRetValue.Add("AddressEmptyRecord", JsonConvert.SerializeObject(getPartyAddressDetailEmptyRecord()));
            oRetValue.Add("DeptDetailEmptyRecord", JsonConvert.SerializeObject(getBusCustDeptEmptyRecord()));
            oRetValue.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDetailEmptyRecord()));

            //oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));

            return oRetValue;
        }
        private static VendorAddress getPartyAddressDetailEmptyRecord()
        {
            VendorAddress oRetValue = new VendorAddress();
            oRetValue = (VendorAddress)RafaiWFOrmImplementation.getNewDataObject(typeof(VendorAddress));
            oRetValue.DataState.DBAction = DBActionState.Create;

            ApiLogService.writeApiLog(LogType.Debug, "getPartyDetailEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        private static VendorDocuments getDetailEmptyRecord()
        {
            VendorDocuments oRetValue = new VendorDocuments();

            oRetValue = (VendorDocuments)RafaiWFOrmImplementation.getNewDataObject(typeof(VendorDocuments));
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }
        private static VendorDept getBusCustDeptEmptyRecord()
        {
            VendorDept oRetValue = new VendorDept();
            oRetValue = (VendorDept)RafaiWFOrmImplementation.getNewDataObject(typeof(VendorDept));
            oRetValue.DataState.DBAction = DBActionState.Create;

            ApiLogService.writeApiLog(LogType.Debug, "getDepartmentEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }    
        public static ApiOutputWrap getEntityGraph(string sEntityRowId, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            int nEntityRowId;
            try
            {
                int.TryParse(sEntityRowId, out nEntityRowId);

                VendorEntity oEntity = getEntityGraph(nEntityRowId);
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
        private static VendorEntity getEntityGraph(int nEntityRowId)
        {
            VendorEntity oPartyEntity = new VendorEntity(); 
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            AppDropdownListElement oAppDropdownListElement = new AppDropdownListElement();
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = new Dictionary<string, List<AppDropdownListElement>>();

            try
            {
                if (nEntityRowId < 0)
                {

                    oPartyEntity.partyMaster = (VendorMasterModel)RafaiWFOrmImplementation.getNewDataObject(typeof(VendorMasterModel));
                    oPartyEntity.partyMaster.CreateDate = DateTime.UtcNow;
                    oPartyEntity.partyMaster.DataState.DBAction = DBActionState.Create;

                    oPartyEntity.partyAddress = (VendorAddress)RafaiWFOrmImplementation.getNewDataObject(typeof(VendorAddress));
                    oPartyEntity.partyAddress.CreateDate = DateTime.UtcNow;
                    oPartyEntity.partyAddress.DataState.DBAction = DBActionState.Create;

                    oPartyEntity.busCustDept = new List<VendorDept>();
                    oPartyEntity.vendorDocuments = new List<VendorDocuments>();

                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getVendorMasterEntityGraph", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);
                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(VendorMasterModel), typeof(VendorMasterModel).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {

                                oPartyEntity.partyMaster = (VendorMasterModel)aDataObjects[0];
                                oPartyEntity.partyMaster.DataState.DBAction = DBActionState.Update;

                                oSqlReader.NextResult();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject( typeof(VendorAddress),typeof(VendorAddress).GetProperties(), oSqlReader);
                                oPartyEntity.partyAddress = aDataObjects.Count > 0 ? (VendorAddress)aDataObjects[0]: (VendorAddress)RafaiWFOrmImplementation.getNewDataObject(typeof(VendorAddress));
                                oPartyEntity.partyAddress.DataState.DBAction = aDataObjects.Count > 0 ? DBActionState.Update : DBActionState.Create;

                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(VendorDept), typeof(VendorDept).GetProperties(), oSqlReader);
                                oPartyEntity.busCustDept = aDataObjects.Cast<VendorDept>().ToList();
                             
                                oPartyEntity.busCustDept.ForEach(ad => ad.DataState.DBAction = DBActionState.Update);


                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(VendorDocuments), typeof(VendorDocuments).GetProperties(), oSqlReader);
                                oPartyEntity.vendorDocuments = aDataObjects.Cast<VendorDocuments>().ToList();
                                oPartyEntity.vendorDocuments.ForEach(ad => ad.DataState.DBAction = DBActionState.Update);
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

            VendorEntity? oUserEntryEntity = null;
            VendorEntity? oSavedEntity = null;
            string sStatusMsg = "";

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<VendorEntity>(sUserEntryEntityGraph);

                lIsNewEntry = (oUserEntryEntity.partyMaster.DataState.DBAction == DBActionState.Create) ? true : false;

                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oCoreSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (oUserEntryEntity.partyMaster.DataState.DBAction == DBActionState.Create) ?
                        "New Vendor created successfully." : "Existing Vendor Entry updated successfully.";

                    oPreSaveData = managePreSaveData(oUserEntryEntity!, oCoreSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oCoreSessionData);

                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.partyMaster.RowId));
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.partyMaster.CustName));

                    if (lIsNewEntry)
                    {
                        oRetData.Add("DataEntity", JsonConvert.SerializeObject(getEntityGraph(-1)));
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

        private static ApiOutputWrap managePreSaveValidations(VendorEntity partyEntryEntity, Boolean lIsNewEntity, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> pParms = new Dictionary<string, string>();
            ApiOutputWrap oRetData = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() };

            try
            {
          
            }
            catch (Exception ex)
            {
                ApiLogService.writeExceptionApiLog("managePreSaveValidations()", ex);
                oRetData.Result = -1;
                oRetData.ErrorMsg = "Error occurred during GST validation: " + ex.Message;
            }

            return oRetData;
        }     

        private static Dictionary<string, string> managePreSaveData(VendorEntity partyEntryEntity, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> partyRetValues = new Dictionary<string, string>();
            VendorEntity opartyEntity = partyEntryEntity!;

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

        public static ApiOutputWrap GetVendorSeriesNumber(ApiInputWrap oPostData,CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oApiOutput = new ApiOutputWrap();
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);
                string vendorTypeCode = oPostData.DataInPackets["VendorTypeCode"].ToString();

                using (SqlConnection conn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand cmd = new SqlCommand("lgt_sp_GetSeriesNumber_VendorMaster", conn))
                    {
                        cmd.CommandType = CommandType.StoredProcedure;

                        cmd.Parameters.AddWithValue("@LoginBranchID", oLogisticSessionData.LoginBranch.Code);
                        cmd.Parameters.AddWithValue("@VendorTypeCode", vendorTypeCode);

                        SqlParameter outputParam = new SqlParameter("@SeriesNumber", SqlDbType.VarChar, 20)
                        {
                            Direction = ParameterDirection.Output
                        };

                        cmd.Parameters.Add(outputParam);

                        conn.Open();
                        cmd.ExecuteNonQuery();

                        string generatedCode = outputParam.Value != null ? outputParam.Value.ToString() : "";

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

        private static VendorEntity saveEntityGraphByOrm(VendorEntity oPreProcessedPartyEntity, Dictionary<string, string> oPreSavePartyData, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();

            oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            Boolean lIsNewEntry = (oPreProcessedPartyEntity.partyMaster.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);
            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "party Save Block");

            object[] aTableObjects = { };
            VendorEntity oRetValue = new VendorEntity();

            ApiLogService.writeApiLog(LogType.Debug, "savepartyEntityGraphByOrm() 01", String.Format("Saved Begin. party Entry mode is '{0}'", oPreProcessedPartyEntity.partyMaster.DataState.DBAction));

            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "party Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            sPostSaveSql = @"
                    exec lgt_sp_postSaveVendorMasterEntity 
                        @nRowId = {0},
                        @lIsNewEntry = {1},
                        @nLoginBranchRowId = {2},
                        @sFinancialYear = '{3}',
                        @sAddedRowIds = '{4}',
                        @sDeletedRowIds = '{5}',
                        @sJsonEntity = '{6}'";

            if (lIsNewEntry)
            {             
                oPreProcessedPartyEntity.partyMaster.CreateDate = DateTime.UtcNow;
            }
            else
            {
                oPreProcessedPartyEntity.partyMaster.UpdateDate = DateTime.UtcNow;

            }
            oPreProcessedPartyEntity.partyMaster.CustId = oPreProcessedPartyEntity.partyMaster.UserDefId;
            aTableObjects = new List<VendorMasterModel>() { oPreProcessedPartyEntity.partyMaster! }.ToArray();
            oSaveSqls.Add("partyMaster",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(VendorMasterModel)),
                        aTableObjects,
                        typeof(VendorMasterModel).GetProperties(), -1)
                    );

            aTableObjects = new List<VendorAddress>() { oPreProcessedPartyEntity.partyAddress! }.ToArray();
            oSaveSqls.Add("partyAddress",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(VendorAddress)),
                        aTableObjects,
                        typeof(VendorAddress).GetProperties(), oPreProcessedPartyEntity.partyMaster.RowId)
                    );

            aTableObjects = oPreProcessedPartyEntity.busCustDept.ToArray();
            oSaveSqls.Add("busCustDept",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(VendorDept)),
                        aTableObjects,
                        typeof(VendorDept).GetProperties(), oPreProcessedPartyEntity.partyMaster.RowId)
                    );

            aTableObjects = oPreProcessedPartyEntity.vendorDocuments.ToArray();
            oSaveSqls.Add("VendorDocuments",
                          RafaiWFOrmImplementation.getSaveSql(
                          RafaiWFOrmImplementation.getObjectInfo(typeof(VendorDocuments)),
                          aTableObjects,
                          typeof(VendorDocuments).GetProperties(), oPreProcessedPartyEntity.partyMaster.RowId)
                      );


            sSaveSql = sSaveSql + oSaveSqls["partyMaster"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["partyMaster"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["partyMaster"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["partyAddress"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["partyAddress"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["partyAddress"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["busCustDept"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["busCustDept"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["busCustDept"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["VendorDocuments"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["VendorDocuments"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["VendorDocuments"].UpdateSql;


            sPostSaveSql = String.Format(sPostSaveSql,
                    oPreProcessedPartyEntity.partyMaster.RowId, (@lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    oPreSavePartyData["AddedRowIds"], oPreSavePartyData["DeletedRowIds"],
                    JsonConvert.SerializeObject(oPreProcessedPartyEntity)
               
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
