using Microsoft.Data.SqlClient;
using RafaiWFOrm;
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
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Gdm;
using RafaiWFCore.ApiLogger;
using System.Web;
using RafaiWFCore.CoreDesign;
using RafaiWFCore.Utility;
using RafaiWFCore.DataModel.Utility;
using System.Runtime.CompilerServices;
using LogisticsCoreApi.DomainDesign;
using LogisticsCoreApi.DataServices.Domain;
using RafaiWFCore.DataModel.ComboDialog;
using System.Data.Entity.Core.Common.CommandTrees.ExpressionBuilder;
using System.Runtime.Intrinsics.X86;
using System.Security.Policy;
using Microsoft.Identity.Client;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Receipt_old;   
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Lhs;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Poc;

namespace LogisticsCoreApi.DataServices.Transactions.PaymentReceipt_old
{
    public class PaymentReceiptDataAccess
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            PaymentReceiptEntity oEntity = new PaymentReceiptEntity();

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oEntity = getEntityGraph(nEntityRowId);

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
            oRetValue.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDetailEmptyRecord()));
            oRetValue.Add("DeductionMapingEmptyRecord", JsonConvert.SerializeObject(getDeductionMapingDetailEmptyRecord()));
            oRetValue.Add("AccReferenceEmptyRecord", JsonConvert.SerializeObject(getAccReferenceDetailEmptyRecord()));
            oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));

            return oRetValue;
        }

        private static PaymentReceiptDetail getDetailEmptyRecord()
        {
            PaymentReceiptDetail oRetValue = new PaymentReceiptDetail();
            oRetValue.ChallanId = new ObjectReference();
            oRetValue.PayType = new ObjectReference();

            ApiLogService.writeApiLog(LogType.Debug, "getReceiptDetailEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            oRetValue.DataState.DBAction = DBActionState.Create;

            return oRetValue;
        }

        private static DeductionAccessMappings getDeductionMapingDetailEmptyRecord()
        {
            DeductionAccessMappings oRetValue = new DeductionAccessMappings();
            oRetValue = (DeductionAccessMappings)RafaiWFOrmImplementation.getNewDataObject(typeof(DeductionAccessMappings));
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }
        private static OnAccountReferences getAccReferenceDetailEmptyRecord()
        {
            OnAccountReferences oRetValue = new OnAccountReferences();
            oRetValue = (OnAccountReferences)RafaiWFOrmImplementation.getNewDataObject(typeof(OnAccountReferences));
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }

        /* The method gets called (a) Page load method above (b) cancel button from UI (c) post save reload data back to UI */
        private static PaymentReceiptEntity getEntityGraph(int nEntityRowId)
        {
            PaymentReceiptEntity oEntity = new PaymentReceiptEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;


            try
            {
                if (nEntityRowId < 0)
                {
                    oEntity.paymentReceiptHead = (PaymentReceiptHead)RafaiWFOrmImplementation.getNewDataObject(typeof(PaymentReceiptHead));
                    oEntity.paymentReceiptHead.DataState.DBAction = DBActionState.Create;

                    oEntity.paymentReceiptHead.BillDate = DateTime.Now;

                   oEntity.paymentReceiptHead.EntryDate = DateTime.Now;
                    oEntity.PaymentReceiptDetails = new List<PaymentReceiptDetail>();
                    oEntity.deductionAccessMapping = new List<DeductionAccessMappings>();
                    oEntity.onAccountReferences = new List<OnAccountReferences>();
                }
                else
                {

                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getPaymentReceiptEntityGraph", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(PaymentReceiptHead), typeof(PaymentReceiptHead).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                oEntity.paymentReceiptHead = (PaymentReceiptHead)aDataObjects[0];
                                oEntity.paymentReceiptHead.DataState.DBAction = DBActionState.Update;
                                // Read 2nd result i.e. gdmDetails
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(PaymentReceiptDetail), typeof(PaymentReceiptDetail).GetProperties(), oSqlReader);

                                oEntity.PaymentReceiptDetails = aDataObjects.Cast<PaymentReceiptDetail>().ToList();
                                oEntity.PaymentReceiptDetails.ForEach(detail => detail.DataState.DBAction = DBActionState.Update);


                                //deduct
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(DeductionAccessMappings), typeof(DeductionAccessMappings).GetProperties(), oSqlReader);

                                oEntity.deductionAccessMapping = aDataObjects.Cast<DeductionAccessMappings>().ToList();
                                oEntity.deductionAccessMapping.ForEach(detail => detail.DataState.DBAction = DBActionState.Update);

                                //accountref
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(OnAccountReferences), typeof(OnAccountReferences).GetProperties(), oSqlReader);

                                oEntity.onAccountReferences = aDataObjects.Cast<OnAccountReferences>().ToList();
                                oEntity.onAccountReferences.ForEach(detail => detail.DataState.DBAction = DBActionState.Update);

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

        public static ApiOutputWrap saveEntityGraphMain(string sUserEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();

            PaymentReceiptEntity? oUserEntryEntity = null;
            PaymentReceiptEntity? oSavedEntity = null;
            string sStatusMsg = "";

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<PaymentReceiptEntity>(sUserEntryEntityGraph);
                lIsNewEntry = (oUserEntryEntity.paymentReceiptHead.DataState.DBAction == DBActionState.Create) ? true : false;
               
                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  
                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (oUserEntryEntity.paymentReceiptHead.DataState.DBAction == DBActionState.Create) ?
                        "New Payment Entry created successfully with ID as '{0}'." : "Existing Payment Entry with ID '{0}' saved successfully.";

                    oPreSaveData = managePreSaveData(oUserEntryEntity!, oLogisticSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);

                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.paymentReceiptHead.RowId));
                    oRetData.Add("DocEntityId", oSavedEntity.paymentReceiptHead.BillNumber!);
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.paymentReceiptHead.BillNumber!));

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
                ApiLogService.writeApiLog(LogType.Debug, "** Bill Receipt saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("Bill Receipt saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }

        private static ApiOutputWrap managePreSaveValidations(PaymentReceiptEntity oUserEntryEntity, Boolean lIsNewEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oParms = new Dictionary<string, string>();
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };
            //Boolean lLockGdmSaveForTurChecking = Int32.Parse(AppGlobalConfigData.CATCHED_APP_VAR_DATA["GDM-LOCK-IN-TRANSIT-VEHICLE"]) > 0 ? true : false;

            /* As of now Lhs no and TUR validation done before new Gdm save is proceeeded to CRUD save */
           
            if ((lIsNewEntity))
            {

            }
            else
            {
                ApiLogService.writeApiLog(LogType.Debug, "managePreSaveValidations() 01 Edit mode", "Bill Receipt managePreSaveValidations edit mode");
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
        private static Dictionary<string, string> managePreSaveData(PaymentReceiptEntity oUserEntryEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            PaymentReceiptHead oLhsHead = oUserEntryEntity.paymentReceiptHead!;
            double? dWeigtht = 0;
            string sAddedGcRowIds = "", sDeletedGcRowIds = "";

            List<string> aAddedRowIds = new List<string>(); List<string> aDeletedRowIds = new List<string>();


           
            if (oLhsHead.DataState.DBAction == DBActionState.Create)
            {
                // Pradeep 12-Jan-2024 Now one time script will migrate all branches at go live
                // migrateBranchToNewGdmIdScheme(oLogisticSessionData); 

                //oReceiptHead.BillRecForBranch.Code = oLogisticSessionData.LoginBranch.Code;



            }

            foreach (PaymentReceiptDetail oDetail in oUserEntryEntity.PaymentReceiptDetails)
            {
                if (oDetail.DataState.DBAction == DBActionState.Create)
                {
                    aAddedRowIds.Add(oDetail.RowId.ToString());
                }
                else if (oDetail.DataState.DBAction == DBActionState.Delete)
                {
                    aDeletedRowIds.Add(oDetail.ChallanId.Code.ToString());
                }


            }

            string sAddedGdmRowIds = string.Join(",", aAddedRowIds.ToArray());
            string sDeletedGdmRowIds = string.Join(",", aDeletedRowIds.ToArray());

            
            oRetValues.Add("AddedRowIds", sAddedGdmRowIds);
            oRetValues.Add("DeletedRowIds", sDeletedGdmRowIds);


            return oRetValues;
        }


        private static PaymentReceiptEntity saveEntityGraphByOrm(PaymentReceiptEntity oPreProcessedEntity, Dictionary<string, string> oPreSaveData, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewEntry = (oPreProcessedEntity.paymentReceiptHead.DataState.DBAction == DBActionState.Create) ? true : false;
           // string sFinancialYear = "25";
            //oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);
            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);

            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "BillReceipt Save Block");

            object[] aTableObjects = { };
            PaymentReceiptEntity oRetValue = new PaymentReceiptEntity();

            ApiLogService.writeApiLog(LogType.Debug, "saveBillReceiptEntityGraphByOrm() 01", String.Format("Saved Begin. BillReceipt Entry mode is '{0}'", oPreProcessedEntity.paymentReceiptHead.DataState.DBAction));

            /* Name the save block for expection error handling, declare and pre not needed in BillReceipt */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "BillReceipt Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            sPostSaveSql = @"
                    exec lgt_sp_postSavePaymentEntity 
                        @nRowId = {0},
                        @lIsNewEntry = {1},
                        @nLoginBranchRowId = {2},
	                    @sFinancialYear = '{3}',   
                        @sAddedGcRowIds = '{4}', 
                        @sDeletedGcRowIds = '{5}',
                        @sJsonEntity ='{6}'
                        ,@nLoginuserRowId ='{7}';
                        ";

            if (lIsNewEntry)
            {
                oPreProcessedEntity.paymentReceiptHead.BillNumber = Path.GetRandomFileName().Replace(".", "");
            }
            aTableObjects = new List<PaymentReceiptHead>() { oPreProcessedEntity.paymentReceiptHead! }.ToArray();
            oSaveSqls.Add("PaymentReceiptHead",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(PaymentReceiptHead)),
                        aTableObjects,
                        typeof(PaymentReceiptHead).GetProperties(), -1)
                    );
            aTableObjects = oPreProcessedEntity.deductionAccessMapping.ToArray();
            oSaveSqls.Add("DeductionAccessMappings",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(DeductionAccessMappings)),
                        aTableObjects,
                        typeof(DeductionAccessMappings).GetProperties(), oPreProcessedEntity.paymentReceiptHead.RowId)
                    );
            aTableObjects = oPreProcessedEntity.onAccountReferences.ToArray();
            oSaveSqls.Add("OnAccountReferences",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(OnAccountReferences)),
                        aTableObjects,
                        typeof(OnAccountReferences).GetProperties(), oPreProcessedEntity.paymentReceiptHead.RowId)
                    );

            aTableObjects = oPreProcessedEntity.PaymentReceiptDetails.ToArray();
            oSaveSqls.Add("PaymentReceiptDetail",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(PaymentReceiptDetail)),
                        aTableObjects,
                        typeof(PaymentReceiptDetail).GetProperties(), oPreProcessedEntity.paymentReceiptHead.RowId)
                    );

            sSaveSql = sSaveSql + oSaveSqls["PaymentReceiptHead"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["PaymentReceiptHead"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["PaymentReceiptHead"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["PaymentReceiptDetail"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["PaymentReceiptDetail"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["PaymentReceiptDetail"].UpdateSql;


            sSaveSql = sSaveSql + oSaveSqls["DeductionAccessMappings"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["DeductionAccessMappings"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["DeductionAccessMappings"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["OnAccountReferences"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["OnAccountReferences"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["OnAccountReferences"].UpdateSql;

            sPostSaveSql = String.Format(sPostSaveSql,
                    oPreProcessedEntity.paymentReceiptHead.RowId, (lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    //oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    oPreSaveData["AddedRowIds"], oPreSaveData["DeletedRowIds"],
                    JsonConvert.SerializeObject(oPreProcessedEntity)
                    , oLogisticSessionData.LoginUser.Code

                );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);


            ApiLogService.writeApiLog(LogType.Debug, "saveBillReceiptEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);
            oRetValue = getEntityGraph(oPreProcessedEntity.paymentReceiptHead.RowId);
            ApiLogService.writeApiLog(LogType.Debug, "saveBillReceiptEntityGraphByOrm() 03", String.Format("Save Done. Row Id, BillReceipt Id are {0} {1}", oRetValue.paymentReceiptHead.RowId, oRetValue.paymentReceiptHead.BillNumber));

            return oRetValue;
        }


        private static string getNewBillReceiptId(LogisticSessionData oLogisticSessionData)
        {
            int nLoginBranchRowId = 0;
            string sFinancialYear = "";
            string sNewBillReceiptId = "";
            string sFailedMessage = "";

            try
            {
                Int32.TryParse(oLogisticSessionData.LoginBranch.Code, out nLoginBranchRowId);
                sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);

                using (SqlConnection oDBConnection = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getNewBillReceiptId", oDBConnection))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@nLoginBranchRowId", nLoginBranchRowId);
                        oSqlCmd.Parameters.AddWithValue("@sFinancialYear", sFinancialYear);

                        SqlParameter oNewId = oSqlCmd.Parameters.Add("@sNewId", SqlDbType.VarChar, 20);
                        oNewId.Direction = ParameterDirection.Output;

                        if (oDBConnection.State == ConnectionState.Open) { oDBConnection.Close(); }
                        oDBConnection.Open();
                        oSqlCmd.ExecuteNonQuery();

                        sNewBillReceiptId = (string)(oNewId.Value);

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
                ApiLogService.writeExceptionApiLog("Exception getNewBillReceiptId()", oException);
            }
            return sNewBillReceiptId;
        }

        public static ApiOutputWrap GetViewList(string sViewListSearchParms, CoreSessionData oCoreSessionData)
        {

            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            Dictionary<string, string>? oViewListSearchParms = new Dictionary<string, string>();
            string sUmbrellaSearchText = ""; Boolean lIsShowOpenList = false;

            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            List<GdmList> oResult = new List<GdmList>();
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();

            try
            {
                oViewListSearchParms = JsonConvert.DeserializeObject<Dictionary<string, string>>(sViewListSearchParms);
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                ApiLogService.writeApiLog(LogType.Debug, "Bill receipt GetList() 01", JsonConvert.SerializeObject(oViewListSearchParms));

                sUmbrellaSearchText = oViewListSearchParms["sUmbrellaSearchText"];
                sUmbrellaSearchText = String.IsNullOrWhiteSpace(sUmbrellaSearchText) ? "%" : String.Format("%{0}%", sUmbrellaSearchText);
                lIsShowOpenList = Boolean.Parse(oViewListSearchParms["lIsShowOpenList"]);

                ApiLogService.writeApiLog(LogType.Debug, "Bill receipt GetViewList() 02", String.Format("{0} {1} {2}", oLogisticSessionData.LoginBranch.Code, sUmbrellaSearchText, lIsShowOpenList));

                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getBillReceiptList", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@nLoginBranch", oLogisticSessionData.LoginBranch.Code);
                        oSqlCmd.Parameters.AddWithValue("@sUmbrellaSearchText", sUmbrellaSearchText);
                        oSqlCmd.Parameters.AddWithValue("@lIsShowOpenList", lIsShowOpenList);

                        oSqlConn.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();
                        aDataObjects = new List<object>();
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(GdmList), typeof(GdmList).GetProperties(), oSqlReader);
                        oResult = aDataObjects.Cast<GdmList>().ToList();
                    }
                }

                oApiOutputWrap.DataOutPackets.Add("ViewList", JsonConvert.SerializeObject(oResult));
                ApiLogService.writeApiLog(LogType.Debug, "Bill receipt GetViewList() 03", String.Format("No of Gdm Entries selected {0}", oResult.Count));
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in Bill receipt GetViewList() API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add("ViewList", sExceptionMsg);
            }

            return oApiOutputWrap;
        }

        //public static Dictionary<string, string> getReceiptList(string sReceiptSearchParms, CoreSessionData oCoreSessionData)
        //{
        //    Dictionary<string, string> oRetValue = new Dictionary<string, string>();
        //    Dictionary<string, string>? oReceiptSearchDict = new Dictionary<string, string>();
        //    SqlDataReader oSqlReader = null!;
        //    List<object> aDataObjects = new List<object>();
        //    List<BillReceiptHead> aReceiptViewList = new List<BillReceiptHead>();
        //    LogisticSessionData oLogisticSessionData = new LogisticSessionData();

        //    try
        //    {
        //        oReceiptSearchDict = JsonConvert.DeserializeObject<Dictionary<string, string>>(sReceiptSearchParms);
        //        oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

        //        string sUmbrellaSearchText = oReceiptSearchDict["sUmbrellaSearchText"];
        //        sUmbrellaSearchText = String.IsNullOrWhiteSpace(sUmbrellaSearchText) ? "%" : String.Format("%{0}%", sUmbrellaSearchText);
        //        bool lIsShowOpenReceiptList = Boolean.Parse(oReceiptSearchDict["lIsShowOpenReceiptList"]);
        //        int nLoginBranch = Convert.ToInt32(oReceiptSearchDict["nLoginBranch"]);

        //        ApiLogService.writeApiLog(LogType.Debug, "getReceiptList() 01", JsonConvert.SerializeObject(oReceiptSearchDict));

        //        using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
        //        {
        //            using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getBillReceiptList", oSqlConn))
        //            {
        //                oSqlCmd.CommandType = CommandType.StoredProcedure;
        //                oSqlCmd.CommandTimeout = 500;

        //                oSqlCmd.Parameters.AddWithValue("@sUmbrellaSearchText", sUmbrellaSearchText);
        //                oSqlCmd.Parameters.AddWithValue("@nLoginBranch", nLoginBranch);
        //                oSqlCmd.Parameters.AddWithValue("@lIsShowOpenReceiptList", lIsShowOpenReceiptList);

        //                oSqlConn.Open();
        //                oSqlReader = oSqlCmd.ExecuteReader();

        //                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(BillReceiptHead), typeof(BillReceiptHead).GetProperties(), oSqlReader);
        //                aReceiptViewList = aDataObjects.Cast<BillReceiptHead>().ToList();
        //            }
        //        }

        //        oRetValue.Add("Result1", JsonConvert.SerializeObject(aReceiptViewList));
        //        ApiLogService.writeApiLog(LogType.Debug, "getReceiptList() 02", $"Fetched {aReceiptViewList.Count} receipt entries.");
        //    }
        //    catch (Exception oException)
        //    {
        //        ApiLogService.writeExceptionApiLog("Error in getReceiptList()", oException);
        //    }

        //    return oRetValue;
        //}
        public static Dictionary<string, string> getReceiptList(string sReceiptSearchParms, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            Dictionary<string, string>? oReceiptSearchDict = JsonConvert.DeserializeObject<Dictionary<string, string>>(sReceiptSearchParms);

            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sUmbrellaSearchText = oReceiptSearchDict["sUmbrellaSearchText"];
            sUmbrellaSearchText = string.IsNullOrWhiteSpace(sUmbrellaSearchText) ? "%" : $"%{sUmbrellaSearchText}%";
            bool lIsShowOpenReceiptList = bool.Parse(oReceiptSearchDict["lIsShowOpenReceiptList"]);
            int nLoginBranch = Convert.ToInt32(oReceiptSearchDict["nLoginBranch"]);

            List<Dictionary<string, object>> listDynamicResult = new List<Dictionary<string, object>>();

            try
            {
                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getBillReceiptList", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@sUmbrellaSearchText", sUmbrellaSearchText);
                        oSqlCmd.Parameters.AddWithValue("@nLoginBranch", nLoginBranch);
                        oSqlCmd.Parameters.AddWithValue("@lIsShowOpenReceiptList", lIsShowOpenReceiptList);

                        oSqlConn.Open();
                        using (SqlDataReader reader = oSqlCmd.ExecuteReader())
                        {
                            while (reader.Read())
                            {
                                var row = new Dictionary<string, object>();
                                for (int i = 0; i < reader.FieldCount; i++)
                                {
                                    row.Add(reader.GetName(i), reader.GetValue(i));
                                }
                                listDynamicResult.Add(row);
                            }
                        }
                    }
                }

                // Convert to JSON and return
                oRetValue.Add("Result1", JsonConvert.SerializeObject(listDynamicResult));
            }
            catch (Exception ex)
            {
                ApiLogService.writeExceptionApiLog("Error in getReceiptList()", ex);
            }

            return oRetValue;
        }


    }
}
