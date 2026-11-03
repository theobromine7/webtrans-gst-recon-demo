using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.AdditionalCharges;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Indent;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.PurchaseOrder;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.SalesContract;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.StockTransfer;
using LogisticsCoreApi.DataServices.Domain;
using LogisticsCoreApi.DomainDesign;
using Microsoft.AspNetCore.Mvc;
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
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataServices.Transactions.SalesContract
{
    public class SalesContractDataAccess
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec,
                 CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            //LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            salescontractEntity oEntity = new salescontractEntity();
            oEntity = getEntityGraph(nEntityRowId);

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
            oRetValue.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDetailEmptyRecord()));
            oRetValue.Add("ContractChargesEmptyRecord", JsonConvert.SerializeObject(getContractChargesEmptyRecord()));
            oRetValue.Add("AttachmentDetailEmptyRecord", JsonConvert.SerializeObject(getSalesContractAttachmentEmptyRecord()));

            return oRetValue;
        }

        private static SalesContractDetail getDetailEmptyRecord()
        {
            SalesContractDetail oRetValue = new SalesContractDetail();
            oRetValue = (SalesContractDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(SalesContractDetail));
            ApiLogService.writeApiLog(LogType.Debug, "getDetailEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        private static SalesContractCharges getContractChargesEmptyRecord()
        {
            SalesContractCharges oRetValue = new SalesContractCharges();
            oRetValue = (SalesContractCharges)RafaiWFOrmImplementation.getNewDataObject(typeof(SalesContractCharges));
            ApiLogService.writeApiLog(LogType.Debug, "getDetailEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }


        private static SalesContractAttachment getSalesContractAttachmentEmptyRecord()
        {
            SalesContractAttachment oRetValue = new SalesContractAttachment();
            oRetValue.LinkedDate = DateTime.Now;
            ApiLogService.writeApiLog(LogType.Debug, "getSalesContractAttachmentEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        private static salescontractEntity getEntityGraph(int nEntityRowId)
        {
            salescontractEntity oEntity = new salescontractEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;

            try
            {
                if (nEntityRowId < 0)
                {
                    oEntity.salescontracthead = (SalesContractHead)RafaiWFOrmImplementation.getNewDataObject(typeof(SalesContractHead));
                    oEntity.salescontracthead.CreateDate = DateTime.Now;
                    oEntity.salescontracthead.DataState.DBAction = DBActionState.Create;
                    oEntity.salescontracthead.IsItem = false;
                    oEntity.salescontracthead.IsLrType = false;
                    oEntity.salescontracthead.IsPkgType = false;
                    oEntity.salescontracthead.IsVehicleType = false;
                    oEntity.salescontracthead.IsConsignor = false;
                    oEntity.salescontracthead.IsConsignee = false;
                    oEntity.salescontracthead.KmSlab = false;
                    oEntity.salescontracthead.IsSelfContract = true;

                    oEntity.salescontractDetail = new List<SalesContractDetail>();
                    oEntity.salescontractCharges = new List<SalesContractCharges>();
                    oEntity.salescontractAttachment = new List<SalesContractAttachment>();

                    // Fetch Stock Transfer Charges
                    //using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    //using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getSalesContractCharges", oSqlConn))
                    //{
                    //    oSqlCmd.CommandType = CommandType.StoredProcedure;
                    //    oSqlConn.Open();

                    //    oSqlReader = oSqlCmd.ExecuteReader();   // do not redeclare

                    //    aDataObjects = RafaiWFOrmImplementation.getSqlToObject(
                    //                        typeof(SalesContractCharges),
                    //                        typeof(SalesContractCharges).GetProperties(),
                    //                        oSqlReader
                    //                   );

                    //    oEntity.salescontractCharges = aDataObjects.Cast<SalesContractCharges>().ToList();

                    //    // Set default CREATE
                    //    oEntity.salescontractCharges.ForEach(ch => ch.DataState.DBAction = DBActionState.Create);
                    //}
                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getEntityGraphSalesContract", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();

                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(SalesContractHead), typeof(SalesContractHead).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                oEntity.salescontracthead = (SalesContractHead)aDataObjects[0];
                                oEntity.salescontracthead.UpdateDate = DateTime.Now;
                                oEntity.salescontracthead.DataState.DBAction = DBActionState.Update;

                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(SalesContractDetail), typeof(SalesContractDetail).GetProperties(), oSqlReader);
                                oEntity.salescontractDetail = aDataObjects.Cast<SalesContractDetail>().ToList();
                                oEntity.salescontractDetail.ForEach(detail => detail.DataState.DBAction = DBActionState.Update);

                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(SalesContractCharges), typeof(SalesContractCharges).GetProperties(), oSqlReader);
                                oEntity.salescontractCharges = aDataObjects.Cast<SalesContractCharges>().ToList();
                                oEntity.salescontractCharges.ForEach(detail => detail.DataState.DBAction = DBActionState.Update);

                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(SalesContractAttachment), typeof(SalesContractAttachment).GetProperties(), oSqlReader);
                                oEntity.salescontractAttachment = aDataObjects.Cast<SalesContractAttachment>().ToList();
                                oEntity.salescontractAttachment.ForEach(detail => detail.DataState.DBAction = DBActionState.Update);
                            }
                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getEntityGraph()", oException);
            }
            //ApiLogService.writeApiLog(LogType.Debug, "getGdmEntityGraph() 01", JsonConvert.SerializeObject(oGdmEntity));
            return oEntity;
        }

        public static ApiOutputWrap getEntityGraph(string sEntityRowId, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            int nEntityRowId;

            try
            {
                int.TryParse(sEntityRowId, out nEntityRowId);

                salescontractEntity oEntity = getEntityGraph(nEntityRowId);
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));


                // oRetData.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDetailEmptyRecord()));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }

            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** POC saveEntityGraphMain() Exception Info **", oException.Message);
                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("ROUT saveEntityGraphMain()", oException);
            }

            return oRetResponse;
        }

        public static ApiOutputWrap saveEntityGraphMain(string sUserEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();

            salescontractEntity? oUserEntryEntity = null;
            salescontractEntity? oSavedEntity = null;
            string sStatusMsg = "";
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<salescontractEntity>(sUserEntryEntityGraph);
                lIsNewEntry = (oUserEntryEntity.salescontracthead.DataState.DBAction == DBActionState.Create) ? true : false;

                ApiLogService.writeApiLog(LogType.Debug, "saveLhsEntityGraphMain() 01", JsonConvert.SerializeObject(oUserEntryEntity));

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains
                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (lIsNewEntry) ?
                        "New SalesContract Entry created successfully with SalesContract No as '{0}'." :
                        "Existing SalesContract Entry with No '{0}' saved successfully.";

                    oPreSaveData = managePreSaveData(oUserEntryEntity!, lIsNewEntry, oLogisticSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);

                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.salescontracthead.RowId));
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.salescontracthead.ContractId!));
                    oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedEntity));
                    oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
                }
            }




            //catch (Exception oException)
            //{
            //    string sErrorMsg = oException.Message;

            //    // 🔹 Handle Duplicate Contract Error from SP
            //    if (sErrorMsg.Contains("Duplicate contract exists"))
            //    {
            //        sErrorMsg = "Duplicate contract exists for same Customer, Date Range and Contract Status.";
            //    }

            //    // 🔹 Handle Duplicate Contract Detail
            //    else if (sErrorMsg.Contains("Duplicate contract detail"))
            //    {
            //        sErrorMsg = "Duplicate contract detail found. Same configuration with same KM range already exists.";
            //    }

            //    else if (sErrorMsg.Contains("UQ_tbl_contract_head_sales_contract_id")
            //        || sErrorMsg.Contains("UNIQUE KEY constraint")
            //        || sErrorMsg.Contains("duplicate key"))
            //    {
            //        sErrorMsg = "Contract Id already exists.";
            //    }

            //    ApiLogService.writeApiLog(LogType.Debug,
            //        "** saveEntityGraphMain() Exception Info **",
            //        oException.ToString());

            //    oRetData.Add("StatusMsg", sErrorMsg);

            //    oRetResponse = new ApiOutputWrap
            //    {
            //        Result = -1,
            //        ErrorMsg = sErrorMsg,
            //        DataOutPackets = oRetData
            //    };

            //    ApiLogService.writeExceptionApiLog("saveEntityGraphMain()", oException);
            //}

            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;

                // 🔹 Handle Duplicate Contract Error from SP
                if (sErrorMsg.Contains("Duplicate contract exists"))
                {
                    sErrorMsg = "Duplicate contract exists for same Customer, Date Range and Contract Status.";
                }
                // 🔹 Handle Duplicate Contract Detail
                else if (sErrorMsg.Contains("Duplicate contract detail"))
                {
                    sErrorMsg = "Duplicate contract detail found. Same configuration with same KM range already exists.";
                }
                // 🔹 Handle Contract Id duplicate
                else if (sErrorMsg.Contains("UQ_tbl_contract_head_sales_contract_id")
                    || sErrorMsg.Contains("UNIQUE KEY constraint")
                    || sErrorMsg.Contains("duplicate key"))
                {
                    sErrorMsg = "Contract Id already exists.";
                }
                // 🔹 Handle Unit Range Overlap (new)
                else if (sErrorMsg.Contains("Duplicate configuration found. Unit range overlaps"))
                {
                    sErrorMsg = "Duplicate configuration found: The weight/unit range overlaps with an existing configuration.";
                }

                ApiLogService.writeApiLog(LogType.Debug,
                    "** saveEntityGraphMain() Exception Info **",
                    oException.ToString());

                oRetData.Add("StatusMsg", sErrorMsg);

                oRetResponse = new ApiOutputWrap
                {
                    Result = -1,
                    ErrorMsg = sErrorMsg,
                    DataOutPackets = oRetData
                };

                ApiLogService.writeExceptionApiLog("saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }











        private static ApiOutputWrap managePreSaveValidations(salescontractEntity oUserEntryEntity, Boolean lIsNewEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oParms = new Dictionary<string, string>();
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };

            SalesContractHead oHead = oUserEntryEntity.salescontracthead!;
            bool isSelfContract = oHead.IsSelfContract == true;
            int partyRowId = 0;
            Int32.TryParse(oHead.Customer?.Code, out partyRowId);
            bool hasActiveDetails = (oUserEntryEntity.salescontractDetail ?? new List<SalesContractDetail>())
                .Any(detail => detail.DataState.DBAction != DBActionState.Delete);

            if (!isSelfContract && partyRowId <= 0)
            {
                oRetResponse.Result = -1;
                oRetResponse.ErrorMsg = "Party is required when Is Self Contract is unchecked.";
                return oRetResponse;
            }

            /* Once details exist, their party-specific Zone/City Zone references depend on the
               header Party. Prevent callers from bypassing the Angular header lock. */
            if (!lIsNewEntity && hasActiveDetails && oHead.RowId > 0)
            {
                using (SqlConnection connection = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                using (SqlCommand command = new SqlCommand(@"
                    SELECT TOP 1 ISNULL(customer2bus_cust, 0), ISNULL(isselfcontract, 0), ISNULL(clone_rowid, 0)
                    FROM tbl_contract_head
                    WHERE row_id = @ContractRowId
                      AND EXISTS
                      (
                          SELECT 1 FROM tbl_contract_details
                          WHERE contract_id2contract_head = @ContractRowId
                      );", connection))
                {
                    command.Parameters.AddWithValue("@ContractRowId", oHead.RowId);
                    connection.Open();
                    using (SqlDataReader reader = command.ExecuteReader())
                    {
                        if (reader.Read())
                        {
                            int savedPartyRowId = Convert.ToInt32(reader.GetValue(0));
                            bool savedIsSelfContract = Convert.ToBoolean(reader.GetValue(1));
                            int cloneSourceRowId = Convert.ToInt32(reader.GetValue(2));
                            bool isClonedContract = cloneSourceRowId > 0;
                            if (!isClonedContract && savedPartyRowId != partyRowId || savedIsSelfContract != isSelfContract)
                            {
                                oRetResponse.Result = -1;
                                oRetResponse.ErrorMsg = "Party and Is Self Contract cannot be changed after contract details have been added.";
                                return oRetResponse;
                            }
                        }
                    }
                }
            }

            if ((lIsNewEntity))
            {

            }
            else
            {
                ApiLogService.writeApiLog(LogType.Debug, "managePreSaveValidations() 01 Edit mode", "ROUTE managePreSaveValidations edit mode");
            }
            return oRetResponse;
        }

        private static Dictionary<string, string> managePreSaveData(salescontractEntity oUserEntryEntity, Boolean lIsNewEntry, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            string sAddedRowIds = ""; string sDeletedRowIds = "";
            List<string> aAddedRowIds = new List<string>(); List<string> aDeletedRowIds = new List<string>();

            foreach (SalesContractDetail oDetail in oUserEntryEntity.salescontractDetail)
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

            sAddedRowIds = string.Join(",", aAddedRowIds.ToArray());
            sDeletedRowIds = string.Join(",", aDeletedRowIds.ToArray());

            oRetValues.Add("AddedRowIds", sAddedRowIds);
            oRetValues.Add("DeletedRowIds", sDeletedRowIds);

            return oRetValues;

        }

        private static salescontractEntity saveEntityGraphByOrm(salescontractEntity oPreProcessedEntity, Dictionary<string, string> oPreSaveData, LogisticSessionData oLogisticSessionData)
        {
            salescontractEntity oSavedEntity = new salescontractEntity();
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewEntry = (oPreProcessedEntity.salescontracthead.DataState.DBAction == DBActionState.Create) ? true : false;
            //string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);
            string sFinancialYear = "";

            if (!string.IsNullOrEmpty(oLogisticSessionData.FinancialYear)
                && oLogisticSessionData.FinancialYear.Length >= 2)
            {
                sFinancialYear = oLogisticSessionData.FinancialYear
                    .Substring(oLogisticSessionData.FinancialYear.Length - 2);
            }

            Dictionary<string, string> oBigParmValues = new Dictionary<string, string>();
            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "SALESCONTRACT Save Block");

            object[] aTableObjects = { };

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 01", String.Format("Saved Begin. SalesContract Entry mode is '{0}'", oPreProcessedEntity.salescontracthead.DataState.DBAction));

            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "SALESCONTRACT Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            aTableObjects = new List<SalesContractHead>() { oPreProcessedEntity.salescontracthead }.ToArray();
            oSaveSqls.Add("SalesContractHead",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(SalesContractHead)),
                        aTableObjects,
                        typeof(SalesContractHead).GetProperties(), -1)
                    );

            aTableObjects = oPreProcessedEntity.salescontractDetail.ToArray();
            oSaveSqls.Add("SalesContractDetail",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(SalesContractDetail)),
                        aTableObjects,
                        typeof(SalesContractDetail).GetProperties(), oPreProcessedEntity.salescontracthead.RowId)
                    );

            aTableObjects = oPreProcessedEntity.salescontractCharges.ToArray();
            oSaveSqls.Add("SalesContractCharges",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(SalesContractCharges)),
                        aTableObjects,
                        typeof(SalesContractCharges).GetProperties(), oPreProcessedEntity.salescontracthead.RowId)
                    );

            aTableObjects = oPreProcessedEntity.salescontractAttachment.ToArray();
            oSaveSqls.Add("SalesContractAttachment",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(SalesContractAttachment)),
                        aTableObjects,
                        typeof(SalesContractAttachment).GetProperties(), oPreProcessedEntity.salescontracthead.RowId)
                    );
            sSaveSql = sSaveSql + oSaveSqls["SalesContractHead"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["SalesContractHead"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["SalesContractHead"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["SalesContractDetail"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["SalesContractDetail"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["SalesContractDetail"].UpdateSql;


            sSaveSql = sSaveSql + oSaveSqls["SalesContractCharges"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["SalesContractCharges"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["SalesContractCharges"].UpdateSql;


            sSaveSql = sSaveSql + oSaveSqls["SalesContractAttachment"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["SalesContractAttachment"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["SalesContractAttachment"].UpdateSql;

            sPostSaveSql = @" 
                        exec lgt_sp_postSaveSalesContractEntity
                        @nSalesContractHeadRowId = {0},
                        @lIsNewEntry = {1},
                        @nLoginBranchRowId = {2},
                     @sFinancialYear = '{3}',   
                        @sAddedRowIds = '{4}', 
                        @sDeletedRowIds = '{5}',
                        @sJsonEntity = '{6}' 
                         ";



            sPostSaveSql = String.Format(sPostSaveSql,
                    oPreProcessedEntity.salescontracthead.RowId, (@lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    oPreSaveData["AddedRowIds"], oPreSaveData["DeletedRowIds"],
                    JsonConvert.SerializeObject(oPreProcessedEntity)
                );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            oBigParmValues.Add("@sJsonEntity", JsonConvert.SerializeObject(oPreProcessedEntity));
            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 02",
                String.Format("About to exec SQL generated block: \n{0}\n{1}", oBigParmValues["@sJsonEntity"].Length, sSaveBlock));

            // RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock, oBigParmValues);
            //RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);

            //oSavedEntity = getEntityGraph(oPreProcessedEntity.salescontracthead.RowId, oLogisticSessionData);

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock, oBigParmValues);
            oSavedEntity = getEntityGraph(oPreProcessedEntity.salescontracthead.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 03",
                String.Format("Save Done. Row Id, SalesContract No are {0} ", oSavedEntity.salescontracthead.RowId));

            return oSavedEntity;
        }

        public static ApiOutputWrap ExcelImport(Dictionary<string, string> DataInPackets, CoreSessionData oLogisticSessionData)
        {
            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            SqlConnection oSqlConn = null;
            SqlCommand oSqlCmd = null;
            SqlDataReader oSqlReader = null;

            try
            {

                // The JSON data (Excel data) received from frontend
                string jsonData = DataInPackets.ContainsKey("JsonData") ? DataInPackets["JsonData"] : string.Empty;
                int contractHeadRowId = 0;
                if (DataInPackets.ContainsKey("ContractHeadRowId"))
                {
                    Int32.TryParse(DataInPackets["ContractHeadRowId"], out contractHeadRowId);
                }
                string deletedDetailRowIds = DataInPackets.ContainsKey("DeletedDetailRowIds")
                    ? DataInPackets["DeletedDetailRowIds"]
                    : string.Empty;
                int partyRowId = 0;
                if (DataInPackets.ContainsKey("PartyRowId"))
                {
                    Int32.TryParse(DataInPackets["PartyRowId"], out partyRowId);
                }
                bool isSelfContract = DataInPackets.ContainsKey("IsSelfContract") &&
                    (DataInPackets["IsSelfContract"] == "1" ||
                     DataInPackets["IsSelfContract"].Equals("true", StringComparison.OrdinalIgnoreCase));

                if (string.IsNullOrWhiteSpace(jsonData))
                {
                    oApiOutputWrap.Result = -1;
                    oApiOutputWrap.ErrorMsg = "No Excel data received.";
                    return oApiOutputWrap;
                }

                if (!isSelfContract && partyRowId <= 0)
                {
                    oApiOutputWrap.Result = -1;
                    oApiOutputWrap.ErrorMsg = "Party is required before importing contract details when Is Self Contract is unchecked.";
                    return oApiOutputWrap;
                }

                using (oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (oSqlCmd = new SqlCommand("lgt_sp_getExcelSalesContractData", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@JsonData", jsonData);
                        oSqlCmd.Parameters.AddWithValue("@ContractHeadRowId", contractHeadRowId);
                        oSqlCmd.Parameters.AddWithValue("@DeletedDetailRowIds", deletedDetailRowIds);
                        oSqlCmd.Parameters.AddWithValue("@PartyRowId", partyRowId);
                        oSqlCmd.Parameters.AddWithValue("@IsSelfContract", isSelfContract);

                        oSqlConn.Open();
                        oSqlCmd.CommandTimeout = 360;
                        using (SqlDataAdapter da = new SqlDataAdapter(oSqlCmd))
                        {

                            DataTable dtResult = new DataTable();
                            da.Fill(dtResult);


                            // ✅ Convert DataTable → JSON string
                            string jsonResult = JsonConvert.SerializeObject(dtResult);

                            oApiOutputWrap.Result = 1;
                            oApiOutputWrap.ErrorMsg = string.Empty;

                            oApiOutputWrap.DataOutPackets = new Dictionary<string, string>
                            {
                                {
                                    "ResultData", jsonResult
                                }
                            };


                        }
                    }
                }
            }
            catch (SqlException ex)
            {
                oApiOutputWrap.Result = -1;
                string procedure = string.IsNullOrWhiteSpace(ex.Procedure)
                    ? "lgt_sp_getExcelSalesContractData"
                    : ex.Procedure;
                oApiOutputWrap.ErrorMsg = String.Format(
                    "Excel import failed in SQL procedure {0}, SQL line {1} (error {2}): {3}",
                    procedure,
                    ex.LineNumber,
                    ex.Number,
                    ex.Message
                );
            }
            catch (Exception ex)
            {
                oApiOutputWrap.Result = -1;
                oApiOutputWrap.ErrorMsg = "Error while processing Excel import: " + ex.Message;
            }

            return oApiOutputWrap;
        }







        public static ApiOutputWrap cloneSalesContract(string sEntityRowId, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();

            try
            {
                int nEntityRowId = Convert.ToInt32(sEntityRowId);

                salescontractEntity oOldEntity = getEntityGraph(nEntityRowId);

                // store original id first
                int originalRowId = oOldEntity.salescontracthead.RowId;

                SalesContractHead oHead = oOldEntity.salescontracthead;

                oHead.RowId = -1;
                oHead.CloneRowId = originalRowId;
                oHead.ContractId = "CopyOf_" + oHead.ContractId;
                //oHead.Customer = null;

                oHead.CreateDate = DateTime.Now;
                oHead.UpdateDate = DateTime.Now;
                oHead.DataState.DBAction = DBActionState.Create;

                foreach (var detail in oOldEntity.salescontractDetail)
                {
                    detail.RowId = -1;
                    detail.ParentRowId = -1;
                    detail.DataState.DBAction = DBActionState.Create;
                }

                foreach (var charge in oOldEntity.salescontractCharges)
                {
                    charge.RowId = -1;
                    charge.ParentRowId = -1;
                    charge.DataState.DBAction = DBActionState.Create;
                }

                salescontractEntity oCloneEntity = new salescontractEntity();
                oCloneEntity.salescontracthead = oHead;
                oCloneEntity.salescontractDetail = oOldEntity.salescontractDetail;
                oCloneEntity.salescontractCharges = oOldEntity.salescontractCharges;

                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oCloneEntity));

                oRetResponse = new ApiOutputWrap()
                {
                    Result = 1,
                    ErrorMsg = "",
                    DataOutPackets = oRetData
                };
            }
            catch (Exception oException)
            {
                oRetResponse = new ApiOutputWrap()
                {
                    Result = -1,
                    ErrorMsg = oException.Message
                };
            }

            return oRetResponse;
        }

    }
}