using System;
using System.Collections.Generic;
using System.Linq;
using Microsoft.Data.SqlClient;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Design;
using RafaiWFOrm.RafaiWFOrm.Implementation;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Data;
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
using System.Reflection;
using Microsoft.AspNetCore.Http;
using Microsoft.SqlServer.Server;
using System.Globalization;
using Microsoft.AspNetCore.Components;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.VehicleMaster;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.AdditionalCharges;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.CreditRecovery;
using LogisticsCoreApi.DataServices.Masters.VehicleTAT;

namespace LogisticsCoreApi.DataServices.Masters.Vehicle
{
    public class VehicleDataAccess
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            VehicleEntity oEntity = new VehicleEntity();

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oEntity = getEntityGraph(nEntityRowId);
            // oEntity.lhsDetails.Add(getDetailEmptyRecord());
            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
            oRetValue.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDetailEmptyRecord()));
            oRetValue.Add("AccessoriesEmptyRecord", JsonConvert.SerializeObject(getAccessoriesEmptyRecord()));
            oRetValue.Add("EmiEmptyRecord", JsonConvert.SerializeObject(getEmiEmptyRecord()));

            // oRetValue.Add("AdvanceEmptyRecord", JsonConvert.SerializeObject(getAdvanceEmptyRecord()));

            //oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));

            return oRetValue;
        }
        private static VehicleMasterAccessories getAccessoriesEmptyRecord()
        {
            VehicleMasterAccessories oRetValue = new VehicleMasterAccessories();

            oRetValue = (VehicleMasterAccessories)
                RafaiWFOrmImplementation.getNewDataObject(typeof(VehicleMasterAccessories));

            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }

        private static VehicleMasterEmi getEmiEmptyRecord()
        {
            VehicleMasterEmi oRetValue = new VehicleMasterEmi();

            oRetValue = (VehicleMasterEmi)
                RafaiWFOrmImplementation.getNewDataObject(typeof(VehicleMasterEmi));

            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }

        private static VehicleDocuments getDetailEmptyRecord()
        {
            VehicleDocuments oRetValue = new VehicleDocuments();

            oRetValue = (VehicleDocuments)RafaiWFOrmImplementation.getNewDataObject(typeof(VehicleDocuments));
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }
        private static VehicleEntity getEntityGraph(int nEntityRowId)
        {
            VehicleEntity oEntity = new VehicleEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;


            try
            {
                if (nEntityRowId < 0)
                {
                    oEntity.vehicleMasterDataModel = (VehicleMasterDataModel)RafaiWFOrmImplementation.getNewDataObject(typeof(VehicleMasterDataModel));
                    oEntity.vehicleMasterDataModel.DataState.DBAction = DBActionState.Create;
                    oEntity.vehicleDocuments = new List<VehicleDocuments>();
                    oEntity.vehicleMasterDataModel.CreateDate = DateTime.Now;
                    oEntity.vehicleMasterAccessories = new List<VehicleMasterAccessories>();
                    oEntity.vehicleMasterEmi = new List<VehicleMasterEmi>();




                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getVehicleEntityGraph", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(VehicleMasterDataModel), typeof(VehicleMasterDataModel).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {

                                oEntity.vehicleMasterDataModel = (VehicleMasterDataModel)aDataObjects[0];
                                oEntity.vehicleMasterDataModel.DataState.DBAction = DBActionState.Update;

                                // Read 2nd result i.e. routeDetail
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(VehicleDocuments), typeof(VehicleDocuments).GetProperties(), oSqlReader);
                                oEntity.vehicleDocuments = aDataObjects.Cast<VehicleDocuments>().ToList();
                                 oEntity.vehicleDocuments.ForEach(detail => detail.DataState.DBAction = DBActionState.Update);

                                //oEntity.vehicleMasterAccessories = aDataObjects.Cast<VehicleMasterAccessories>().ToList();

                                //oEntity.vehicleMasterAccessories.ForEach(
                                //    a => a.DataState.DBAction = DBActionState.Update);
                                // Move to 3rd result set (Accessories)
                                oSqlReader.NextResult();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(
                                    typeof(VehicleMasterAccessories),
                                    typeof(VehicleMasterAccessories).GetProperties(),
                                    oSqlReader
                                );

                                // ✅ RETURN ALL ACCESSORIES
                                oEntity.vehicleMasterAccessories = aDataObjects
                                    .Cast<VehicleMasterAccessories>()
                                    .ToList();

                                // ✅ MARK AS EXISTING / UPDATE
                                oEntity.vehicleMasterAccessories.ForEach(acc =>
                                {
                                    acc.DataState.DBAction = DBActionState.Update;
                                });


                                // ✅ Move to 4th result set (Vehicle EMI)
                                oSqlReader.NextResult();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(
                                    typeof(VehicleMasterEmi),
                                    typeof(VehicleMasterEmi).GetProperties(),
                                    oSqlReader
                                );

                                // ✅ SET VEHICLE EMI LIST
                                oEntity.vehicleMasterEmi = aDataObjects
                                    .Cast<VehicleMasterEmi>()
                                    .ToList();

                                // ✅ MARK EMI AS UPDATE
                                oEntity.vehicleMasterEmi.ForEach(emi =>
                                {
                                    emi.DataState.DBAction = DBActionState.Update;
                                });
                            }
                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getGdmEntityGraph()", oException);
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

                VehicleEntity oEntity = getEntityGraph(nEntityRowId);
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

            VehicleEntity? oUserEntryEntity = null;
            VehicleEntity? oSavedEntity = null;
            string sStatusMsg = "";

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<VehicleEntity>(sUserEntryEntityGraph);
                lIsNewEntry = (oUserEntryEntity.vehicleMasterDataModel.DataState.DBAction == DBActionState.Create) ? true : false;

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  
                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);

                // Perform Pre-Save Validations
                // oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);

                if (oRetResponse.Result == 0)
                {
                    // **If validation fails, return status message and stop further processing**
                    sStatusMsg = "Validation failed: " + oRetResponse.ErrorMsg;
                    oRetData.Add("StatusMsg", sStatusMsg);
                    return new ApiOutputWrap() { Result = 0, ErrorMsg = oRetResponse.ErrorMsg, DataOutPackets = oRetData };
                }
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (oUserEntryEntity.vehicleMasterDataModel.DataState.DBAction == DBActionState.Create) ?

                        "New Vehicle  Entry created successfully with ID as '{0}'." : "Existing Vehicle Entry with ID '{0}' Update successfully.";


                    oPreSaveData = managePreSaveData(oUserEntryEntity!, oLogisticSessionData);
                    if (oPreSaveData.ContainsKey("DuplicateLrError"))
                    {
                        oRetData.Add("StatusMsg", oPreSaveData["DuplicateLrError"]);
                        return new ApiOutputWrap() { Result = -1, ErrorMsg = oPreSaveData["DuplicateLrError"], DataOutPackets = oRetData };
                    }
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);

                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.vehicleMasterDataModel.RowId));
                    oRetData.Add("DocEntityId", oSavedEntity.vehicleMasterDataModel.RtoNumber!);
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.vehicleMasterDataModel.RtoNumber!));

                    if (lIsNewEntry)
                    {
                        oRetData.Add("DataEntity", JsonConvert.SerializeObject(getEntityGraph(-1)));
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
                ApiLogService.writeApiLog(LogType.Debug, "** POC saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("POC saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }
        //private static ApiOutputWrap managePreSaveValidations(VehicleEntity oUserEntryEntity, bool lIsNewEntity, CoreSessionData oCoreSessionData)
        //{
        //    ApiOutputWrap oRetResponse = new ApiOutputWrap()
        //    {
        //        Result = 1,
        //        ErrorMsg = "",
        //        DataOutPackets = new Dictionary<string, string>()
        //    };

        //    DateTime currentDate = DateTime.Now;

        //    if (oUserEntryEntity?.vehicleMasterDataModel != null)
        //    {
        //        //if (oUserEntryEntity.lhsHead.VehplacementPlanDate > currentDate)
        //        //    return Error("Future date and time are not allowed for Placement Plan Time.");

        //        //if (oUserEntryEntity.lhsHead.VehicleplacementActualDate > currentDate)
        //        //    return Error("Future date and time are not allowed for Placement Actual Time.");

        //        //if (oUserEntryEntity.lhsHead.EmptyreturnLoadedDate > currentDate)
        //        //    return Error("Future date and time are not allowed for Empty Return Load Time.");
        //    }



        //    return oRetResponse;

        //    // --- Local function for returning early
        //    ApiOutputWrap Error(string message) => new ApiOutputWrap
        //    {
        //        Result = -1,
        //        ErrorMsg = message,
        //        DataOutPackets = new Dictionary<string, string>()
        //    };
        //}

        private static ApiOutputWrap managePreSaveValidations(VehicleEntity oUserEntryEntity, bool lIsNewEntity, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap()
            {
                Result = 1,
                ErrorMsg = "",
                DataOutPackets = new Dictionary<string, string>()
            };

            try
            {
                if (oUserEntryEntity?.vehicleMasterDataModel == null)
                    return Error("Vehicle data is missing.");

                string rtoNo = oUserEntryEntity.vehicleMasterDataModel.RtoNumber?.Trim();
                long rowId = oUserEntryEntity.vehicleMasterDataModel.RowId;

              

                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_CheckDuplicateVehicle", oSqlConn))
                {
                    oSqlCmd.CommandType = CommandType.StoredProcedure;
                    oSqlCmd.Parameters.AddWithValue("@rto_no", rtoNo);
                    oSqlCmd.Parameters.AddWithValue("@row_id", rowId);

                    try
                    {
                        oSqlConn.Open();
                        using (SqlDataReader reader = oSqlCmd.ExecuteReader())
                        {
                            if (reader.Read() && reader["DuplicateRtoNo"] != DBNull.Value)
                            {
                                string duplicateRto = reader["DuplicateRtoNo"]?.ToString();
                                if (!string.IsNullOrEmpty(duplicateRto))
                                {
                                    oRetResponse.Result = -1;
                                    oRetResponse.ErrorMsg = $"Vehicle with RTO No '{duplicateRto}' already exists. Please use a unique RTO number.";
                                    return oRetResponse;
                                }
                            }
                        }
                    }
                    catch (SqlException ex)
                    {
                        throw new Exception("Database error during duplicate vehicle validation: " + ex.Message);
                    }
                }

            }
            catch (Exception ex)
            {
                oRetResponse.Result = -1;
                oRetResponse.ErrorMsg = "Error during validation: " + ex.Message;
            }

            return oRetResponse;

            // --- Local helper for early exit on errors ---
            ApiOutputWrap Error(string message) => new ApiOutputWrap
            {
                Result = -1,
                ErrorMsg = message,
                DataOutPackets = new Dictionary<string, string>()
            };
        }

        private static Dictionary<string, string> managePreSaveData(VehicleEntity oUserEntryEntity, LogisticSessionData oLogisticSessionData)

        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            VehicleMasterDataModel oLhsHead = oUserEntryEntity.vehicleMasterDataModel!;
            double? dWeigtht = 0;
            string sAddedGcRowIds = "", sDeletedGcRowIds = "";

            List<string> aAddedRowIds = new List<string>(); List<string> aDeletedRowIds = new List<string>();
            List<string> aAddedLrRowIds = new List<string>();


            // Update manual fields 1st create specific 
            if (oLhsHead.DataState.DBAction == DBActionState.Create)
            {

            }

            foreach (VehicleDocuments oDetail in oUserEntryEntity.vehicleDocuments)
            {
                if (oDetail.DataState.DBAction == DBActionState.Create)
                {
                   // aAddedRowIds.Add(oDetail.veh.Code.ToString());
                    // aAddedLrRowIds.Add(oDetail.LrHeadRowId.Code.ToString());
                }
                else if (oDetail.DataState.DBAction == DBActionState.Delete)
                {
                   // aDeletedRowIds.Add(oDetail.Callen2ChallenHeadSale.Code.ToString());
                }


            }
            string sAddedLRRowIds = string.Join(",", aAddedLrRowIds.ToArray());
            string sAddedGdmRowIds = string.Join(",", aAddedRowIds.ToArray());
            string sDeletedGdmRowIds = string.Join(",", aDeletedRowIds.ToArray());

            oRetValues.Add("AddedLRRowIds", sAddedLRRowIds);
            oRetValues.Add("AddedRowIds", sAddedGdmRowIds);
            oRetValues.Add("DeletedRowIds", sDeletedGdmRowIds);

            return oRetValues;
        }

        private static VehicleEntity saveEntityGraphByOrm(VehicleEntity oPreProcessedEntity, Dictionary<string, string> oPreSaveData, LogisticSessionData oLogisticSessionData)
        {


            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewEntry = (oPreProcessedEntity.vehicleMasterDataModel.DataState.DBAction == DBActionState.Create) ? true : false;
            Boolean lIsNewEntryAdvance = false;


            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);
            //string sFinancialYear = "2024-2025";
            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "BillReceipt Save Block");

            object[] aTableObjects = { };
            VehicleEntity oRetValue = new VehicleEntity();

            ApiLogService.writeApiLog(LogType.Debug, "savepocEntityGraphByOrm() 01", String.Format("Saved Begin. BillReceipt Entry mode is '{0}'", oPreProcessedEntity.vehicleMasterDataModel.DataState.DBAction));

            /* Name the save block for expection error handling, declare and pre not needed in BillReceipt */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "BillReceipt Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            sPostSaveSql = @"
                    exec lgt_sp_postSaveVehicleEntity
                        @nRowId = {0},
                        @lIsNewEntry = {1},
                        @nLoginBranchRowId = {2},
	                    @sFinancialYear = '{3}',   
                        @sAddedRowIds = '{4}', 
                        @sDeletedRowIds = '{5}',
                        @sJsonEntity ='{6}',
                        @lIsNewEntryAdvance ={7};
                        ";


            if (lIsNewEntry)
            {
               /// oPreProcessedEntity.creditRecoveryHead.RecoveryId = Path.GetRandomFileName().Replace(".", "");


            }
            aTableObjects = new List<VehicleMasterDataModel>() { oPreProcessedEntity.vehicleMasterDataModel! }.ToArray();
            oSaveSqls.Add("VehicleMasterDataModel",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(VehicleMasterDataModel)),
                        aTableObjects,
                        typeof(VehicleMasterDataModel).GetProperties(), -1)
                    );



            aTableObjects = oPreProcessedEntity.vehicleDocuments.ToArray();


            oSaveSqls.Add("VehicleDocuments",
                          RafaiWFOrmImplementation.getSaveSql(
                          RafaiWFOrmImplementation.getObjectInfo(typeof(VehicleDocuments)),
                          aTableObjects,
                          typeof(VehicleDocuments).GetProperties(), oPreProcessedEntity.vehicleMasterDataModel.RowId)
                      );
            aTableObjects = oPreProcessedEntity.vehicleMasterAccessories?.ToArray() ?? Array.Empty<object>();

            oSaveSqls.Add("VehicleMasterAccessories",
                RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(VehicleMasterAccessories)),
                    aTableObjects,
                    typeof(VehicleMasterAccessories).GetProperties(),
                    oPreProcessedEntity.vehicleMasterDataModel.RowId
                )
            );

            aTableObjects = oPreProcessedEntity.vehicleMasterEmi?.ToArray() ?? Array.Empty<object>();

            oSaveSqls.Add("VehicleMasterEmi",
                RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(VehicleMasterEmi)),
                    aTableObjects,
                    typeof(VehicleMasterEmi).GetProperties(),
                    oPreProcessedEntity.vehicleMasterDataModel.RowId
                )
            );


            sSaveSql = sSaveSql + oSaveSqls["VehicleMasterDataModel"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["VehicleMasterDataModel"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["VehicleMasterDataModel"].UpdateSql;


            sSaveSql = sSaveSql + oSaveSqls["VehicleDocuments"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["VehicleDocuments"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["VehicleDocuments"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["VehicleMasterAccessories"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["VehicleMasterAccessories"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["VehicleMasterAccessories"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["VehicleMasterEmi"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["VehicleMasterEmi"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["VehicleMasterEmi"].UpdateSql;



            sPostSaveSql = String.Format(sPostSaveSql,
                    oPreProcessedEntity.vehicleMasterDataModel.RowId, (lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    oPreSaveData["AddedRowIds"], oPreSaveData["DeletedRowIds"],

                    JsonConvert.SerializeObject(oPreProcessedEntity),
                     (lIsNewEntryAdvance ? "1" : "0")

                );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);


            ApiLogService.writeApiLog(LogType.Debug, "savepocEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);
            oRetValue = getEntityGraph(oPreProcessedEntity.vehicleMasterDataModel.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "savepocEntityGraphByOrm() 03", String.Format("Save Done. Row Id, BillReceipt Id are {0} {1}", oRetValue.vehicleMasterDataModel.RowId, oRetValue.vehicleMasterDataModel.RtoNumber));

            return oRetValue;
        }
        //public static ApiOutputWrap GetViewList(string sCreditInvoiceViewListSearchParms, CoreSessionData oCoreSessionData)
        //{
        //    ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
        //    Dictionary<string, string>? oCreditInvoiceViewListSearchParms = new Dictionary<string, string>();
        //    string sUmbrellaSearchText = ""; Boolean lIsShowOpenCreditInvoiceList = false;
        //    int transportmode = -1;
        //    int partyrowid = -1;
        //    DateTime? fromDate = null;
        //    DateTime? toDate = null;
        //    List<object> aDataObjects = new List<object>();
        //    SqlDataReader oSqlReader = null!;
        //    List<CreditRecoveryList> oResult = new List<CreditRecoveryList>();
        //    LogisticSessionData oLogisticSessionData = new LogisticSessionData();

        //    try
        //    {
        //        oCreditInvoiceViewListSearchParms = JsonConvert.DeserializeObject<Dictionary<string, string>>(sCreditInvoiceViewListSearchParms);
        //        oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

        //        ApiLogService.writeApiLog(LogType.Debug, "GetViewList() 01", JsonConvert.SerializeObject(oCreditInvoiceViewListSearchParms));

        //        sUmbrellaSearchText = oCreditInvoiceViewListSearchParms["sUmbrellaSearchText"];
        //        if (oCreditInvoiceViewListSearchParms.ContainsKey("TransportMode"))
        //        {
        //            int.TryParse(oCreditInvoiceViewListSearchParms["TransportMode"], out transportmode);
        //        }
        //        if (oCreditInvoiceViewListSearchParms.ContainsKey("party"))
        //        {
        //            int.TryParse(oCreditInvoiceViewListSearchParms["party"], out partyrowid);
        //        }
        //        if (oCreditInvoiceViewListSearchParms.ContainsKey("fromDate"))
        //        {
        //            DateTime temp;
        //            if (DateTime.TryParse(oCreditInvoiceViewListSearchParms["fromDate"], out temp))
        //            {
        //                fromDate = temp;
        //            }
        //        }
        //        if (oCreditInvoiceViewListSearchParms.ContainsKey("toDate"))
        //        {
        //            DateTime temp;
        //            if (DateTime.TryParse(oCreditInvoiceViewListSearchParms["toDate"], out temp))
        //            {
        //                toDate = temp;
        //            }
        //        }
        //        sUmbrellaSearchText = String.IsNullOrWhiteSpace(sUmbrellaSearchText) ? "%" : String.Format("%{0}%", sUmbrellaSearchText);
        //        lIsShowOpenCreditInvoiceList = Boolean.Parse(oCreditInvoiceViewListSearchParms["lIsShowOpenCreditInvoiceList"]);

        //        ApiLogService.writeApiLog(LogType.Debug, "GetViewList() 02", String.Format("{0} {1} {2}", oLogisticSessionData.LoginBranch.Code, sUmbrellaSearchText, lIsShowOpenCreditInvoiceList));

        //        using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
        //        {
        //            using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getCreditRecoveryList", oSqlConn))
        //            {
        //                oSqlCmd.CommandType = CommandType.StoredProcedure;
        //                oSqlCmd.Parameters.AddWithValue("@nLoginBranch", oLogisticSessionData.LoginBranch.Code);
        //                //oSqlCmd.Parameters.AddWithValue("@TransportMode", transportmode);
        //                oSqlCmd.Parameters.AddWithValue("@party", partyrowid);
        //                oSqlCmd.Parameters.AddWithValue("@fromDate", (object?)fromDate ?? DBNull.Value);
        //                oSqlCmd.Parameters.AddWithValue("@toDate", (object?)toDate ?? DBNull.Value);


        //                oSqlCmd.Parameters.AddWithValue("@sUmbrellaSearchText", sUmbrellaSearchText);
        //                oSqlCmd.Parameters.AddWithValue("@lIsShowOpenCreditInvoiceList", lIsShowOpenCreditInvoiceList);

        //                oSqlConn.Open();
        //                oSqlReader = oSqlCmd.ExecuteReader();
        //                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(CreditRecoveryList), typeof(CreditRecoveryList).GetProperties(), oSqlReader);
        //                oResult = aDataObjects.Cast<CreditRecoveryList>().ToList();
        //            }
        //        }

        //        oApiOutputWrap.DataOutPackets.Add("CreditInvoiceList", JsonConvert.SerializeObject(oResult));
        //        ApiLogService.writeApiLog(LogType.Debug, "GetViewList() 03", String.Format("No of CreditInvoice Entries selected {0}", oResult.Count));
        //    }
        //    catch (Exception oException)
        //    {
        //        string sExceptionMsg = "Error in CreditInvoice API Service Handler";
        //        ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
        //        oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
        //        oApiOutputWrap.DataOutPackets.Add("GetViewList", sExceptionMsg);
        //    }
        //    return oApiOutputWrap;
        //}


    }
}
