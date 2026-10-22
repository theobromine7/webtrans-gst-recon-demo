//using LogisticsCoreApi.ExternalDataModel;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Lr;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Firstmile;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Indent;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Lhs;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Poc;
using LogisticsCoreApi.DataServices.Domain;
using LogisticsCoreApi.DomainDesign;
//using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Lr;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;
using Microsoft.Identity.Client;
using Microsoft.IdentityModel.Tokens;
using Newtonsoft.Json;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.CoreDesign;
using RafaiWFCore.DataModel.ComboDialog;
using RafaiWFCore.DataModel.Utility;
using RafaiWFCore.Utility;
using RafaiWFOrm;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Design;
using RafaiWFOrm.RafaiWFOrm.Implementation;
using System;
using System.Collections;
using System.Collections.Generic;
using System.Data;
using System.Data.Entity.Core.Common.CommandTrees.ExpressionBuilder;
using System.IO;
using System.Linq;
using System.Runtime.CompilerServices;
using System.Runtime.Intrinsics.X86;
using System.Security.Policy;
using System.Text;
using System.Text.Json;
using System.Threading.Tasks;
using System.Web;

namespace LogisticsCoreApi.DataServices.Transactions.Indent
{
    internal class IndentDataAccess
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            IndentEntity oEntity = new IndentEntity();

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oEntity = getEntityGraph(nEntityRowId);

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
            oRetValue.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDetailEmptyRecord()));
            oRetValue.Add("ChargesEmptyRecord", JsonConvert.SerializeObject(getChargesEmptyRecord()));
            oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));

            return oRetValue;
        }

        private static IndentDetail getDetailEmptyRecord()
        {
            IndentDetail oRetValue = new IndentDetail();
            oRetValue = (IndentDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(IndentDetail));
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }

        private static LrCharges getChargesEmptyRecord()
        {
            LrCharges oRetValue = new LrCharges();
            oRetValue = (LrCharges)RafaiWFOrmImplementation.getNewDataObject(typeof(LrCharges));
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }

        /* The method gets called (a) Page load method above (b) cancel button from UI (c) post save reload data back to UI */
        public static ApiOutputWrap getEntityGraph(string sEntityRowId, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            int nEntityRowId;
            try
            {
                int.TryParse(sEntityRowId, out nEntityRowId);

                IndentEntity oEntity = getEntityGraph(nEntityRowId);
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }

            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** Indent saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("Indent saveEntityGraphMain()", oException);
            }

            return oRetResponse;
        }
        //private static IndentEntity getEntityGraph(int nEntityRowId)
        //{
        //    IndentEntity oEntity = new IndentEntity();
        //    List<object> aDataObjects = new List<object>();
        //    SqlDataReader oSqlReader = null!;
        //    DateTime now = DateTime.Now;

        //    try
        //    {
        //        if (nEntityRowId < 0)
        //        {
        //            oEntity.IndentHead = (IndentHead)RafaiWFOrmImplementation.getNewDataObject(typeof(IndentHead));

        //            oEntity.IndentHead.CreationDate = now;
        //            oEntity.IndentHead.EntryDate = now;
        //            oEntity.IndentHead.CargoReadyDate = now.AddMinutes(1);
        //            oEntity.IndentHead.ExpectedCollectionDate = now.AddMinutes(1);
        //            oEntity.IndentHead.ReportingDate = now.AddMinutes(2);
        //            oEntity.IndentHead.DataState.DBAction = DBActionState.Create;


        //            oSqlReader.NextResult();
        //            aDataObjects = new List<object>();
        //            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LrCharges), typeof(LrCharge).GetProperties(), oSqlReader);
        //            oEntity.lrCharges = aDataObjects.Cast<LrCharges>().ToList();
        //            //// Read 3rd result i.e. lrDetails
        //            //oSqlReader.NextResult();
        //            //aDataObjects = new List<object>();
        //            //aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LrDetail), typeof(LrDetail).GetProperties(), oSqlReader);
        //            //oEntity.LrDetails = aDataObjects.Cast<LrDetail>().ToList();
        //            oEntity.IndentDetails = new List<IndentDetail>();


        //        }
        //        else
        //        {
        //            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
        //            {
        //                using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getIndentEntityGraph", oSqlConn))
        //                {
        //                    oSqlCmd.CommandType = CommandType.StoredProcedure;
        //                    oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

        //                    oSqlConn.Open();
        //                    oSqlReader = oSqlCmd.ExecuteReader();
        //                    aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(IndentHead), typeof(IndentHead).GetProperties(), oSqlReader);

        //                    if (aDataObjects.Count > 0)
        //                    {
        //                        oEntity.IndentHead = (IndentHead)aDataObjects[0];
        //                        oEntity.IndentHead.UpdatedDate = now;

        //                        // Read 2nd result i.e. gdmDetails
        //                        oSqlReader.NextResult();
        //                        aDataObjects = new List<object>();
        //                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LrCharges), typeof(LrCharges).GetProperties(), oSqlReader);
        //                        oEntity.lrCharges = aDataObjects.Cast<LrCharges>().ToList();

        //                        oEntity.IndentDetails = new List<IndentDetail>();
        //                            aDataObjects = new List<object>();
        //                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(IndentDetail), typeof(IndentDetail).GetProperties(), oSqlReader);
        //                            oEntity.IndentDetails = aDataObjects.Cast<IndentDetail>().ToList();
        //                            oEntity.IndentDetails.ForEach(det => det.DataState.DBAction = DBActionState.Update);
        //                    }
        //                }
        //            }
        //        }
        //    }
        //    catch (Exception oException)
        //    {
        //        ApiLogService.writeExceptionApiLog("Exception in getGdmEntityGraph()", oException);
        //    }
        //    //ApiLogService.writeApiLog(LogType.Debug, "getGdmEntityGraph() 01", JsonConvert.SerializeObject(oGdmEntity));
        //    return oEntity;
        //}

        private static IndentEntity getEntityGraph(int nEntityRowId)
        {
            IndentEntity oEntity = new IndentEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            DateTime now = DateTime.Now;
            AppDropdownListElement oAppDropdownListElement = new AppDropdownListElement();
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = new Dictionary<string, List<AppDropdownListElement>>();

            try
            {
                
                if (nEntityRowId < 0)
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getIndentEntityGraph", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(IndentHead), typeof(IndentHead).GetProperties(), oSqlReader);

                            //if (aDataObjects.Count > 0)
                            //{
                            // oEntity.LrHead = (LrHead)aDataObjects[0];
                            oEntity.indentHead = (IndentHead)RafaiWFOrmImplementation.getNewDataObject(typeof(IndentHead));
                            oEntity.indentHead.CreationDate = now;
                            oEntity.indentHead.EntryDate = now;
                            oEntity.indentHead.CreationDate = now;
                           // oEntity.IndentHead.FranchiseChallanDate = now;
                            oEntity.indentHead.ReportingDate = now;
                            oEntity.indentHead.ExpectedCollectionDate = now;
                            oAppDropdownListElement = UtilityDataAccess.getAppDropdownListElementByRefText(oDropdownListData, "LR_OPS_STATUS", "INDENT_INITIATED");
                            oEntity.indentHead.OperationalStatus.Code = oAppDropdownListElement.Code;
                            oEntity.indentHead.OperationalStatus.Text = oAppDropdownListElement.Text;
                            oEntity.indentHead.DataState.DBAction = DBActionState.Create;
                            // Read 2nd result i.e. lrcharges

                            oSqlReader.NextResult();
                            oEntity.IndentDetails = new List<IndentDetail>();
                            oSqlReader.NextResult();
                            aDataObjects = new List<object>();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LrCharges), typeof(LrCharges).GetProperties(), oSqlReader);
                            oEntity.lrCharges = aDataObjects.Cast<LrCharges>().ToList();
                            //// Read 3rd result i.e. lrDetails
                            //oSqlReader.NextResult();
                            //aDataObjects = new List<object>();
                            //aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LrDetail), typeof(LrDetail).GetProperties(), oSqlReader);
                            //oEntity.LrDetails = aDataObjects.Cast<LrDetail>().ToList();
                           
                        
                            // }
                        }
                    }

                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getIndentEntityGraph", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(IndentHead), typeof(IndentHead).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                oEntity.indentHead = (IndentHead)aDataObjects[0];
                                oEntity.indentHead.UpdatedDate = now;
                                oEntity.indentHead.DataState.DBAction = DBActionState.Update;

                                // Read 2nd result i.e. lrcharges

                                //oSqlReader.NextResult();
                                //aDataObjects = new List<object>();
                                //aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LrCharges), typeof(LrCharges).GetProperties(), oSqlReader);
                                //oEntity.lrCharges = aDataObjects.Cast<LrCharges>().ToList();
                                // Read 3rd result i.e. lrDetails

                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(IndentDetail), typeof(IndentDetail).GetProperties(), oSqlReader);
                                oEntity.IndentDetails = aDataObjects.Cast<IndentDetail>().ToList();

                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LrCharges), typeof(LrCharges).GetProperties(), oSqlReader);
                                oEntity.lrCharges = aDataObjects.Cast<LrCharges>().ToList();


                            }
                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getlrEntityGraph()", oException);
            }
            //ApiLogService.writeApiLog(LogType.Debug, "getGdmEntityGraph() 01", JsonConvert.SerializeObject(oGdmEntity));
            return oEntity;
        }

        public static ApiOutputWrap saveEntityGraphMain(string sUserEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();

            IndentEntity? oUserEntryEntity = null;
            IndentEntity? oSavedEntity = null;
            string sStatusMsg = "";

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<IndentEntity>(sUserEntryEntityGraph);
                lIsNewEntry = (oUserEntryEntity.indentHead.DataState.DBAction == DBActionState.Create) ? true : false;

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  
                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (oUserEntryEntity.indentHead.DataState.DBAction == DBActionState.Create) ?
                        "New Indent head Entry created successfully with ID as '{0}'." : "Existing Receipt Entry with ID '{0}' saved successfully.";

                    oPreSaveData = managePreSaveData(oUserEntryEntity!, oLogisticSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);
                    
                    if (lIsNewEntry)
                    {
                        oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedEntity));
                        oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.indentHead.RowId));
                        oRetData.Add("DocEntityId", oSavedEntity.indentHead.LrId!);
                        oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.indentHead.LrId!));
                    }
                    else
                    {
                        oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedEntity));
                        oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.indentHead.RowId));
                        oRetData.Add("DocEntityId", oSavedEntity.indentHead.LrId!);
                        oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.indentHead.LrId!));
                    }
                    oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };

                }
               
            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** Indent saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("Indent saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }

        private static ApiOutputWrap managePreSaveValidations(IndentEntity oUserEntryEntity, Boolean lIsNewEntity, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oParms = new Dictionary<string, string>();
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };
            //Boolean lLockGdmSaveForTurChecking = Int32.Parse(AppGlobalConfigData.CATCHED_APP_VAR_DATA["GDM-LOCK-IN-TRANSIT-VEHICLE"]) > 0 ? true : false;
            /* As of now Lhs no and TUR validation done before new Gdm save is proceeeded to CRUD save */
            DateTime CURRENTDATETIME = DateTime.Now;

            if ((lIsNewEntity))
            {
                //validate date
                if (oUserEntryEntity.indentHead.CreationDate > CURRENTDATETIME )
                {
                    oRetResponse.Result = -1;
                    oRetResponse.ErrorMsg = "Indent Receive date should not be future date.";
                }
                else if (oUserEntryEntity.indentHead.CargoReadyDate < oUserEntryEntity.indentHead.CreationDate)
                {
                    oRetResponse.Result = -1;
                    oRetResponse.ErrorMsg = "Cargo Readiness Date must be greater than or equal to Indent Receive Date.";
                }
                else if (oUserEntryEntity.indentHead.ExpectedCollectionDate < oUserEntryEntity.indentHead.CargoReadyDate)
                {
                    oRetResponse.Result = -1;
                    oRetResponse.ErrorMsg = "Expected Collection Date must be greater than or equal to Cargo Readiness Date.";
                }
                else if (oUserEntryEntity.indentHead.RevisedExpectedCollectionDate < oUserEntryEntity.indentHead.ExpectedCollectionDate)
                {
                    oRetResponse.Result = -1;
                    oRetResponse.ErrorMsg = "Revised-Expected Collection Date must be greater than Expected Collection Date.";
                }
                else if (oUserEntryEntity.indentHead.ReportingDate < oUserEntryEntity.indentHead.RevisedExpectedCollectionDate)
                {
                    oRetResponse.Result = -1;
                    oRetResponse.ErrorMsg = "Expected Delivery Date must be greater than or equal to Revised-Expected Collection Date.";
                }
                //reason
                //if (oUserEntryEntity.IndentHead.RevisedExpectedCollectionDate != null && oUserEntryEntity.IndentHead.RevisedExpectedCollectionReason == null)
                //{
                //    oRetResponse.Result = -1;
                //    oRetResponse.ErrorMsg = "Revised-Expected Collection Reason is required when Revised-Expected Collection Date is selected.";
                //}

                //if (oUserEntryEntity.IndentHead.RevisedScheduleDate != null && oUserEntryEntity.IndentHead.RevisedExpectedDeliveryReason == null)
                //{
                //    oRetResponse.Result = -1;
                //    oRetResponse.ErrorMsg = "Revised-Expected Delivery Reason is required when Revised-Expected Delivery Date is selected.";
                //}

            }
            else if ((!lIsNewEntity))
            {
                //validate date
                if (oUserEntryEntity.indentHead.CreationDate > CURRENTDATETIME)
                {
                    oRetResponse.Result = -1;
                    oRetResponse.ErrorMsg = "Indent Receive date should not be future date.";
                }
                else if (oUserEntryEntity.indentHead.CargoReadyDate < oUserEntryEntity.indentHead.CreationDate)
                {
                    oRetResponse.Result = -1;
                    oRetResponse.ErrorMsg = "Cargo Readiness Date must be greater than or equal to Indent Receive Date.";
                }
                else if (oUserEntryEntity.indentHead.ExpectedCollectionDate < oUserEntryEntity.indentHead.CargoReadyDate)
                {
                    oRetResponse.Result = -1;
                    oRetResponse.ErrorMsg = "Expected Collection Date must be greater than or equal to Cargo Readiness Date.";
                }
                else if (oUserEntryEntity.indentHead.RevisedExpectedCollectionDate < oUserEntryEntity.indentHead.ExpectedCollectionDate)
                {
                    oRetResponse.Result = -1;
                    oRetResponse.ErrorMsg = "Revised-Expected Collection Date must be greater than Expected Collection Date.";
                }
                else if (oUserEntryEntity.indentHead.ReportingDate < oUserEntryEntity.indentHead.RevisedExpectedCollectionDate)
                {
                    oRetResponse.Result = -1;
                    oRetResponse.ErrorMsg = "Expected Delivery Date must be greater than or equal to Revised-Expected Collection Date.";
                }
                //reason
                //if (oUserEntryEntity.IndentHead.RevisedExpectedCollectionDate != null && oUserEntryEntity.IndentHead.RevisedExpectedCollectionReason == null)
                //{
                //    oRetResponse.Result = -1;
                //    oRetResponse.ErrorMsg = "Revised-Expected Collection Reason is required when Revised-Expected Collection Date is selected.";
                //}

                //if (oUserEntryEntity.IndentHead.RevisedScheduleDate != null && oUserEntryEntity.IndentHead.RevisedExpectedDeliveryReason == null)
                //{
                //    oRetResponse.Result = -1;
                //    oRetResponse.ErrorMsg = "Revised-Expected Delivery Reason is required when Revised-Expected Delivery Date is selected.";
                //}

            }
            else
            {

                ApiLogService.writeApiLog(LogType.Debug, "managePreSaveValidations() 01 Edit mode", "Indent managePreSaveValidations edit mode");
            }
            /* Add more pre save validations as needed in future ... */

            return oRetResponse;
        }

        /* 
         * This function manage pre save data issues like and returns 
         * (a) (return value) pre save data like list of added and deleted lrs  
         * (b) (by ref update to entity instance) manual updates like sum weight, gdm id etc 
         * (c) If new GDM calls new num scheme setup for each new save and GDM id field is set to new GDM id
        */
        private static Dictionary<string, string> managePreSaveData(IndentEntity oUserEntryEntity, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            IndentHead oIndentHead = oUserEntryEntity.indentHead!;
            double? dWeigtht = 0;
            string sAddedGcRowIds = "", sDeletedGcRowIds = "";

            List<string> aAddedRowIds = new List<string>(); List<string> aDeletedRowIds = new List<string>();


            // Update manual fields 1st create specific 
            if (oIndentHead.DataState.DBAction == DBActionState.Create)
            {
                // Pradeep 12-Jan-2024 Now one time script will migrate all branches at go live
                // migrateBranchToNewGdmIdScheme(oLogisticSessionData); 

                //oReceiptHead.BillRecForBranch.Code = oLogisticSessionData.LoginBranch.Code;


            }
            foreach (IndentDetail oDetail in oUserEntryEntity.IndentDetails)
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


            string sAddedGdmRowIds = string.Join(",", aAddedRowIds.ToArray());
            string sDeletedGdmRowIds = string.Join(",", aDeletedRowIds.ToArray());

            oRetValues.Add("AddedRowIds", sAddedGdmRowIds);
            oRetValues.Add("DeletedRowIds", sDeletedGdmRowIds);


            return oRetValues;
        }


        private static IndentEntity saveEntityGraphByOrm(IndentEntity oPreProcessedEntity, Dictionary<string, string> oPreSaveData, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            AppDropdownListElement oAppDropdownListElement = new AppDropdownListElement();
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData =  new Dictionary<string, List<AppDropdownListElement>>();
            Boolean lIsNewEntry = (oPreProcessedEntity.indentHead.DataState.DBAction == DBActionState.Create) ? true : false;
            //  string sFinancialYear = "2024-2025";
            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);

           // oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);

            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "Indent Save Block");

            object[] aTableObjects = { };
            IndentEntity oRetValue = new IndentEntity();

            ApiLogService.writeApiLog(LogType.Debug, "saveIndentEntityGraphByOrm() 01", String.Format("Saved Begin. Indent Entry mode is '{0}'", oPreProcessedEntity.indentHead.DataState.DBAction));

            /* Name the save block for expection error handling, declare and pre not needed in Indent */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "Indent Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            sPostSaveSql = @"
                    exec lgt_sp_postSaveIndentEntity 
                        @nRowId = {0},
                        @lIsNewEntry = {1},
                        @nLoginBranchRowId = {2},
	                    @sFinancialYear = '{3}',   
                        @sAddedRowIds = '{4}', 
                        @sDeletedRowIds = '{5}',
                        @sJsonEntity ='{6}';
                        ";

            if (lIsNewEntry)
            {
                oPreProcessedEntity.indentHead.LrId = Path.GetRandomFileName().Replace(".", "");
            }
            if (oPreProcessedEntity.indentHead.OperationalStatus.Text == "Indent Approved")
            {
                string sRefText = "INDENT_APPROVED";
                oDropdownListData = UtilityDataAccess.getPageDropdownLists("LR_OPS_STATUS");
                UtilityDataAccess.getAppDropdownListElementByRefText(oDropdownListData, "LR_OPS_STATUS", sRefText);

                if (oDropdownListData.ContainsKey("LR_OPS_STATUS"))
                {
                    oAppDropdownListElement = oDropdownListData["LR_OPS_STATUS"].FirstOrDefault(x => x.RefText.Equals(sRefText, StringComparison.OrdinalIgnoreCase));
                    if (oAppDropdownListElement != null)
                    {
                        oPreProcessedEntity.indentHead.OperationalStatus.Code =oAppDropdownListElement.Code;
                        oPreProcessedEntity.indentHead.OperationalStatus.Text =oAppDropdownListElement.Text;
                    }
                }
            }
            else if (oPreProcessedEntity.indentHead.OperationalStatus.Text == "Rejected")
            {
                string sRefText = "INDENT_REJECTED";
                oDropdownListData = UtilityDataAccess.getPageDropdownLists("LR_OPS_STATUS");
                UtilityDataAccess.getAppDropdownListElementByRefText(oDropdownListData, "LR_OPS_STATUS",sRefText);
                if (oDropdownListData.ContainsKey("LR_OPS_STATUS"))
                {
                    oAppDropdownListElement = oDropdownListData["LR_OPS_STATUS"].FirstOrDefault(x =>x.RefText.Equals(sRefText, StringComparison.OrdinalIgnoreCase));

                    if (oAppDropdownListElement != null)
                    {
                        oPreProcessedEntity.indentHead.OperationalStatus.Code = oAppDropdownListElement.Code;
                        oPreProcessedEntity.indentHead.OperationalStatus.Text =oAppDropdownListElement.Text;
                    }
                }
            }
            aTableObjects = new List<IndentHead>() { oPreProcessedEntity.indentHead! }.ToArray();
            oSaveSqls.Add("IndentHead",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(IndentHead)),
                        aTableObjects,
                        typeof(IndentHead).GetProperties(), -1)
                    );

            aTableObjects = oPreProcessedEntity.IndentDetails.ToArray();
            oSaveSqls.Add("IndentDetail",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(IndentDetail)),
                        aTableObjects,
                        typeof(IndentDetail).GetProperties(), oPreProcessedEntity.indentHead.RowId)
                    );

            aTableObjects = oPreProcessedEntity.lrCharges.ToArray();
            oSaveSqls.Add("LrCharges",
            RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(LrCharges)),
                        aTableObjects,
                        typeof(LrCharges).GetProperties(), oPreProcessedEntity.indentHead.RowId)
                    );



            sSaveSql = sSaveSql + oSaveSqls["IndentHead"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["IndentHead"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["IndentHead"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["IndentDetail"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["IndentDetail"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["IndentDetail"].UpdateSql;


            sSaveSql = sSaveSql + oSaveSqls["LrCharges"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["LrCharges"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["LrCharges"].UpdateSql;

            sPostSaveSql = String.Format(sPostSaveSql,
                    oPreProcessedEntity.indentHead.RowId, (lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, //sFinancialYear,
                    oPreSaveData["AddedRowIds"], oPreSaveData["DeletedRowIds"],
                    JsonConvert.SerializeObject(oPreProcessedEntity)

                );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);


            ApiLogService.writeApiLog(LogType.Debug, "saveIndentEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);
            oRetValue = getEntityGraph(oPreProcessedEntity.indentHead.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "saveIndentEntityGraphByOrm() 03", String.Format("Save Done. Row Id, {0}", oRetValue.indentHead.RowId));

            return oRetValue;
        }


        private static string getNewIndentId(LogisticSessionData oLogisticSessionData)
        {
            int nLoginBranchRowId = 0;
            string sFinancialYear = "";
            string sNewIndentId = "";
            string sFailedMessage = "";

            try
            {
                Int32.TryParse(oLogisticSessionData.LoginBranch.Code, out nLoginBranchRowId);
                sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);

                using (SqlConnection oDBConnection = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getNewIndentId", oDBConnection))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@nLoginBranchRowId", nLoginBranchRowId);
                        oSqlCmd.Parameters.AddWithValue("@sFinancialYear", sFinancialYear);

                        SqlParameter oNewId = oSqlCmd.Parameters.Add("@sNewId", SqlDbType.VarChar, 20);
                        oNewId.Direction = ParameterDirection.Output;

                        if (oDBConnection.State == ConnectionState.Open) { oDBConnection.Close(); }
                        oDBConnection.Open();
                        oSqlCmd.ExecuteNonQuery();

                        sNewIndentId = (string)(oNewId.Value);

                        oDBConnection.Close();

                        if (sFailedMessage.Trim().Length > 0)
                        {
                            throw new Exception(sFailedMessage);
                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception getNewIndentId()", oException);
            }
            return sNewIndentId;
        }

        //public TENDERREQUESTOUTPUT TenderRequest(TENDERREQUESTINPUT oIn)
        //{

        //    TENDERREQUESTOUTPUT oTenderResponse = new TENDERREQUESTOUTPUT();
        //    try
        //    {

        //        string sMessage;
        //        string sShipmentNumberList = "";
        //        TenderRequestFml.TenderRequest(oIn, out oTenderResponse, out sMessage);
        //        for (int l = 0; l < oIn.LoadTenderRequest.Load.Shipment.Length; l++)
        //        {
        //            if (l == 0) { sShipmentNumberList = oIn.LoadTenderRequest.Load.Shipment[l].ShipmentNumber; }
        //            else { sShipmentNumberList = sShipmentNumberList + "," + oIn.LoadTenderRequest.Load.Shipment[l].ShipmentNumber; }

        //        }

        //        DataTable dt = new DataTable();
        //        dt = validate_LoadShipmentStatus(oIn.LoadTenderRequest.Load.LoadID, oIn.LoadTenderRequest.Load.ActionCode, sShipmentNumberList, "LoadShipment");

        //        if (dt.Rows.Count > 0)
        //        {
        //            for (int tl = 0; tl < dt.Rows.Count; tl++)
        //            {
        //              //  getEntityGraph_Tender(dt, tl);
        //                continue;
                       
        //            }
        //        }
        //    }
        //    catch (Exception ex)
        //    {
        //       // ModelServices.apiDebugInfo("oTenderResponse 99", "Exception occured building error API response");

        //    }
        //    finally
        //    {


        //    }
        //    return oTenderResponse;
        //}
        public static DataTable validate_LoadShipmentStatus(string LoadID, string ActionCode, string sShipmentNumberList, string sType)
        {
            DataTable dt = new DataTable();
           // SqlConnection con = new SqlConnection(ApiGlobals.apiSQLConnection);
            SqlDataAdapter sda;
            SqlCommand cmdStoredProcedure = new SqlCommand();
            SqlConnection cnStoredProcedure = new SqlConnection();
          //  cnStoredProcedure = con;
            cmdStoredProcedure.Connection = cnStoredProcedure;
            cmdStoredProcedure.CommandTimeout = 0;
            if (cnStoredProcedure.State == ConnectionState.Closed)
            {
                cnStoredProcedure.Open();
            }

            try
            {
                //  con = cs.getMyconnection();
                // sda = new SqlDataAdapter("[dbo].[jwf_sp_validate_LoadShipmentStatus]", con);
                sda = new SqlDataAdapter("[dbo].[jwf_sp_validate_LoadShipmentStatus]", cnStoredProcedure);
                sda.SelectCommand.CommandType = CommandType.StoredProcedure;
                sda.SelectCommand.Parameters.AddWithValue("@sLoadID", LoadID);
                sda.SelectCommand.Parameters.AddWithValue("@sActionCode", ActionCode);
                sda.SelectCommand.Parameters.AddWithValue("@sShipmentNumberList", sShipmentNumberList);
                sda.SelectCommand.Parameters.AddWithValue("@sType", sType);

                DataSet dsout = new DataSet();
                sda.SelectCommand.CommandTimeout = 3000;
                sda.Fill(dsout, "[dbo].[jwf_sp_validate_LoadShipmentStatus]");

                if (dsout.Tables[0].Rows.Count > 0)
                { dt = dsout.Tables[0]; }
            }
            catch (Exception ex)
            {

            }
            finally
            {

                cnStoredProcedure.Close();
            }

            return dt;
        }

        // public IndentEntryEntity getEntityGraph_Tender(string LoadID, string ShipmentNumber)
        //public static IndentDataAccess getEntityGraph_Tender(DataTable dt, int tl)
        //{
        //    string LoadID, ShipmentNumber;
        //    LoadID = dt.Rows[tl]["LOADID"].ToString();
        //    ShipmentNumber = dt.Rows[tl]["SHIPMENT_NUMBER"].ToString();
        //    string oscheme = "";
        //    IndentDataAccess oIndentService = new IndentDataAccess();
        //  //  apiDataOutWrap oApiResponse = null;
        //    string sEntityGraph = null;
        //   // apiDataOutWrap oGetContractRates = null;

        //    IndentEntity oLrEntryEntity = new IndentEntity();
        //    //List<LrCharge> aLrCharges = new List<LrCharge>();
        //    List<IndentDetail> aLrDetails = new List<IndentDetail>();

        //    List<object> aLrObjects = new List<object>();

        //    try
        //    {
        //        using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
        //        {
        //            using (SqlCommand oSqlCmd = new SqlCommand("jwf_sp_indent_getEntityGraph_tender", oSqlConn))
        //            {
        //                oSqlCmd.CommandType = CommandType.StoredProcedure;
        //                oSqlCmd.Parameters.AddWithValue("@sEntityId", ShipmentNumber);
        //                oSqlCmd.Parameters.AddWithValue("@sLoadID", LoadID);

        //                oSqlConn.Open();
        //                SqlDataReader oSqlReader = oSqlCmd.ExecuteReader();
        //                //SqlDataAdapter oSqlAdapter=oSqlCmd.ex
        //                // Read 1st result i.e. Lr Header
        //                aLrObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(IndentHead), typeof(IndentHead).GetProperties(), oSqlReader);
        //                if (aLrObjects.Count < 1)
        //                {
        //                   // oApiResponse = new apiDataOutWrap() { Result = -1, ErrorMsg = "Indent entry with id '{GC-ID}' either not found or does not belongs to login branch".Replace("{GC-ID}", ShipmentNumber), dataOutPacket = new List<string> { "" } };
                            
        //                }
        //                else
        //                {
        //                    oLrEntryEntity.IndentHead = (IndentHead)aLrObjects[0];

        //                    // Read 2nd result i.e. LrCharges
        //                    //oSqlReader.NextResult();
        //                    //aLrObjects = new List<object>();
        //                    //aLrObjects = ModelServices.getSqlToObject(typeof(ind), typeof(LrCharge).GetProperties(), oSqlReader);
        //                    //oLrEntryEntity.lrCharges = aLrObjects.Cast<LrCharge>().ToList();

        //                    // Read 3rd result i.e. LrDetails
        //                    oSqlReader.NextResult();
        //                    aLrObjects = new List<object>();
        //                    aLrObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(IndentDetail), typeof(IndentDetail).GetProperties(), oSqlReader);
        //                    oLrEntryEntity.IndentDetails = aLrObjects.Cast<IndentDetail>().ToList();

        //                    sEntityGraph = JsonConvert.SerializeObject(oLrEntryEntity);
        //                    oApiResponse = new apiDataOutWrap() { Result = 1, ErrorMsg = "", dataOutPacket = new List<string> { sEntityGraph } };


        //                }
        //            }
        //        }
        //    }
        //    catch (Exception oException)
        //    {
        //       // ModelServices.apiDebugInfo("LR getEntityGraphTender() 99", "Exception occured building error API response");
        //        oApiResponse = apiDataOutWrap.getApiExceptionResponse(oException);
        //    }
        //    string var_MaxDigits, var_IsFranchiseBranch, var_NextGcIdHint, var_AlfaCode, var_GcIdScheme, var_PrintType, var_GcIdLength;
        //    string var_FromBranchStateRowId, var_NumRange, var_DeliveryTypeRowId, var_IsApplyGst;
        //    try
        //    {
        //       // oIndentHead.DataState.DBAction == DBActionState.Create
        //        oLrEntryEntity.IndentHead.DataState.DBAction = DBActionState.Create;
        //        oLrEntryEntity.IndentDetails[0].DataState.DBAction = DBActionState.Create;
        //        // oLrEntryEntity.lrCharges[0].DataState.DBAction = ApiGlobals.DATA_STATE_INSERT;
        //        ClientSessionInfo oclientSession = new ClientSessionInfo();
        //        oclientSession.LoginBranchRowId = "268436393";
        //        oclientSession.LoginBusAccRowId = "268435457";// "268435457";
        //        oclientSession.LoginUserId = "268436597";// "268435584";
        //        oclientSession.LoginUserId = "268436597";// "rcpl";

        //        //oLrEntryEntity.lrHead.FromBranch.Code = "268436393";
        //        //oLrEntryEntity.lrHead.CreatedByBranch.Code = "268436393";
        //        oLrEntryEntity.IndentHead.CreatedForBusDept.Code = "268435502";
        //        oLrEntryEntity.IndentHead.CurrentBranch.Code = "268436393";
        //        oLrEntryEntity.IndentHead.CurrentBranch.Text = "268436393";
        //        oLrEntryEntity.IndentHead.createdBy.Code = "268436597";
        //        oLrEntryEntity.IndentHead.createdBy.Text = "268436597";

        //        SqlConnection con = new SqlConnection(ApiGlobals.apiSQLConnection);
        //        SqlDataAdapter sda;
        //        SqlCommand cmdStoredProcedure = new SqlCommand();
        //        SqlConnection cnStoredProcedure = new SqlConnection();
        //        cnStoredProcedure = con;
        //        cmdStoredProcedure.Connection = cnStoredProcedure;
        //        cmdStoredProcedure.CommandTimeout = 0;
        //        if (cnStoredProcedure.State == ConnectionState.Closed)
        //        {
        //            cnStoredProcedure.Open();
        //        }

        //        try
        //        {
        //            //  con = cs.getMyconnection();
        //            sda = new SqlDataAdapter("[dbo].[jwf_sp_indent_getGcIdScheme]", con);
        //            sda.SelectCommand.CommandType = CommandType.StoredProcedure;
        //            sda.SelectCommand.Parameters.AddWithValue("@nLoginBranchRowId", "268436393");
        //            DataSet dsout = new DataSet();
        //            sda.SelectCommand.CommandTimeout = 3000;
        //            sda.Fill(dsout, "[dbo].[jwf_sp_indent_getGcIdScheme]");

        //            //[dbo].[jwf_sp_lr_getGcIdScheme]   @nLoginBranchRowId @nLoginDeptRowId @nGodownRowId 
        //            if (dsout.Tables[0].Rows.Count > 0)
        //            {									//IsZeroFreightAllowed
        //                var_MaxDigits = (dsout.Tables[0].Rows[0]["MaxDigits"]).ToString();
        //                var_IsFranchiseBranch = (dsout.Tables[0].Rows[0]["IsFranchiseBranch"]).ToString();
        //                var_NextGcIdHint = (dsout.Tables[0].Rows[0]["NextGcIdHint"]).ToString();
        //                var_AlfaCode = (dsout.Tables[0].Rows[0]["AlfaCode"]).ToString();
        //                var_GcIdScheme = (dsout.Tables[0].Rows[0]["GcIdScheme"]).ToString();
        //                var_PrintType = (dsout.Tables[0].Rows[0]["PrintType"]).ToString();
        //                var_GcIdLength = (dsout.Tables[0].Rows[0]["GcIdLength"]).ToString();
        //                var_FromBranchStateRowId = (dsout.Tables[0].Rows[0]["FromBranchStateRowId"]).ToString();
        //                var_NumRange = null;
        //                var_DeliveryTypeRowId = (dsout.Tables[0].Rows[0]["DeliveryTypeRowId"]).ToString();
        //                var_IsApplyGst = (dsout.Tables[0].Rows[0]["IsApplyGst"]).ToString();
        //            }
        //            else
        //            {
        //                var_MaxDigits = "0";
        //                var_IsFranchiseBranch = "false";
        //                var_NextGcIdHint = "";
        //                var_AlfaCode = "";
        //                var_GcIdScheme = "2";
        //                var_PrintType = "0";
        //                var_GcIdLength = "5";
        //                var_FromBranchStateRowId = "268435457";
        //                var_NumRange = null;
        //                var_DeliveryTypeRowId = "268435459";
        //                var_IsApplyGst = "true";
        //            }
        //            oscheme = "{'MaxDigits':" + var_MaxDigits + ",'IsFranchiseBranch':false,'NextGcIdHint':'','AlfaCode':'" + var_AlfaCode + "','GcIdScheme':" + var_GcIdScheme + ",'PrintType':" + var_PrintType + ",'GcIdLength':" + var_GcIdLength + ",'FromBranchStateRowId':" + var_FromBranchStateRowId + ",'NumRange':null,'DeliveryTypeRowId':" + var_DeliveryTypeRowId + ",'IsApplyGst':false}";

        //        }
        //        catch (Exception ex)
        //        {

        //        }
        //        finally
        //        {

        //            cnStoredProcedure.Close();
        //        }
        //        Dictionary<string, string> oGcIdScheme = JsonConvert.DeserializeObject<Dictionary<string, string>>(oscheme);
        //        if (dt.Rows[tl]["STATUS"].ToString() == "INSERT")
        //        {
        //            for (int a = 0; a < oLrEntryEntity.IndentDetails.Count; a++)
        //            {
        //                oLrEntryEntity.IndentDetails[a].DataState.DBAction = DBActionState.Create;
        //            }
        //         //   oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);

        //           // Hashtable oSaveResult = oIndentService.doSaveEntityGraph(oLrEntryEntity, oclientSession, oGcIdScheme);
        //        }
        //        else if (dt.Rows[tl]["STATUS"].ToString() == "UPDATE")
        //        {
        //            oLrEntryEntity.IndentHead.RowId = Int32.Parse(dt.Rows[tl]["INDENT_ROW_ID"].ToString());
        //            oLrEntryEntity.IndentHead.LrId = dt.Rows[tl]["INDENT_ID"].ToString();

        //            oclientSession.LoginBranchRowId = dt.Rows[tl]["CREATED_BRANCH"].ToString();// "268436344";
        //            oclientSession.LoginBusAccRowId = dt.Rows[tl]["CREATED_ACCOUNT"].ToString();// "268435457";
        //            oclientSession.LoginUserId = dt.Rows[tl]["CREATED_USER"].ToString();// "268435584";
        //            oLrEntryEntity.IndentHead.DataState.DBAction = DBActionState.Update;
        //            oLrEntryEntity.IndentHead.OperationalStatus.Code = dt.Rows[tl]["STATUS_ROWID"].ToString();
        //            oLrEntryEntity.IndentHead.OperationalStatus.Text = dt.Rows[tl]["STATUS_ROWID"].ToString();

        //            DataTable dt1 = new DataTable();
        //            dt1 = validate_LoadShipmentStatus(LoadID, dt.Rows[tl]["STATUS"].ToString(), ShipmentNumber, "LoadShipmentItem");


        //            for (int a = 0; a < oLrEntryEntity.IndentDetails.Count; a++)
        //            {
        //                for (int a1 = 0; a1 < dt1.Rows.Count; a1++)
        //                {
        //                    if (oLrEntryEntity.IndentDetails[a].PartNo == dt1.Rows[a1]["ShipmentItemId"].ToString())
        //                    {
        //                        if (dt1.Rows[a1]["STATUS"].ToString() == "INSERT")
        //                        { oLrEntryEntity.IndentDetails[a].DataState.DBAction = DBActionState.Create; }
        //                        else if (dt1.Rows[a1]["STATUS"].ToString() == "UPDATE")
        //                        {
        //                            oLrEntryEntity.IndentDetails[a].DataState.DBAction = DBActionState.Update;
        //                            oLrEntryEntity.IndentDetails[a].RowId = Int32.Parse(dt1.Rows[a1]["INDENT_DTL_ROW_ID"].ToString());
        //                            oLrEntryEntity.IndentDetails[a].ParentRowId = Int32.Parse(dt1.Rows[a1]["INDENT_ROW_ID"].ToString());
        //                        }
        //                        else if (dt1.Rows[a1]["STATUS"].ToString() == "CANCEL")
        //                        { oLrEntryEntity.IndentDetails[a].DataState.DBAction = DBActionState.Delete; }
        //                    }


        //                }
        //            }
        //            // else { break; }

        //           // Hashtable oSaveResult = oIndentService.doSaveEntityGraph(oLrEntryEntity, oclientSession, oGcIdScheme);
        //        }
        //        else if (dt.Rows[tl]["STATUS"].ToString() == "CANCEL")
        //        {
        //            oLrEntryEntity.IndentHead.RowId = Int32.Parse(dt.Rows[tl]["INDENT_ROW_ID"].ToString());
        //            oLrEntryEntity.IndentHead.LrId = dt.Rows[tl]["INDENT_ID"].ToString();
        //            oclientSession.LoginBranchRowId = dt.Rows[tl]["CREATED_BRANCH"].ToString();// "268436344";
        //            oclientSession.LoginBusAccRowId = dt.Rows[tl]["CREATED_ACCOUNT"].ToString();// "268435457";
        //            oclientSession.LoginUserId = dt.Rows[tl]["CREATED_USER"].ToString();// "268435584";
        //            oLrEntryEntity.IndentHead.DataState.DBAction = DBActionState.Update;
        //            oLrEntryEntity.IndentHead.OperationalStatus.Code = dt.Rows[tl]["STATUS_ROWID"].ToString();
        //            oLrEntryEntity.IndentHead.OperationalStatus.Text = dt.Rows[tl]["STATUS_ROWID"].ToString();

        //          //  Hashtable oSaveResult = oIndentService.doSaveEntityGraph(oLrEntryEntity, oclientSession, oGcIdScheme);
        //        }


        //    }
        //    catch (Exception oException)
        //    {
        //       // RafaiWFOrmImplementation.apiDebugInfo("LR getEntityGraph() 99", "Exception occured building error API response");
        //        oApiResponse = apiDataOutWrap.getApiExceptionResponse(oException);
        //    }
        //      return oIndentService;
        //}

    }
}
