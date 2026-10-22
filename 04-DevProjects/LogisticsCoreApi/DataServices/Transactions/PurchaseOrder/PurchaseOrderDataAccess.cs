using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.PurchaseOrder;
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
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Lhs;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.Accounts;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Lr;



namespace LogisticsCoreApi.DataServices.Transactions.PurchaseOrder
{
    public class PurchaseOrderDataAccess
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            PurchaseOrderEntity oPurchaseOrderEntity = new PurchaseOrderEntity();           

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oPurchaseOrderEntity = getEntityGraph(nEntityRowId);
          
           // oPurchaseOrderEntity.purchaseOrderDetails.Add(getPurchaseOrderDetailEmptyRecord());
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));            
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oPurchaseOrderEntity));
            oRetValue.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getPurchaseOrderDetailEmptyRecord()));
            oRetValue.Add("AttachmentDetailEmptyRecord", JsonConvert.SerializeObject(getPurchaseOrderAttachmentEmptyRecord()));


            oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));

            return oRetValue;
        }
      
        private static PurchaseOrderDetail getPurchaseOrderDetailEmptyRecord()
        {
            PurchaseOrderDetail oRetValue = new PurchaseOrderDetail();
            oRetValue = (PurchaseOrderDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(PurchaseOrderDetail));
            oRetValue.DataState.DBAction = DBActionState.Create;

            ApiLogService.writeApiLog(LogType.Debug, "getPurchaseOrderDetailEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        private static PurchaseOrderAttachment getPurchaseOrderAttachmentEmptyRecord()
        {
            PurchaseOrderAttachment oRetValue = new PurchaseOrderAttachment();
            oRetValue.LinkedDate = DateTime.Now;
            ApiLogService.writeApiLog(LogType.Debug, "getPurchaseOrderAttachmentEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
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

                PurchaseOrderEntity oEntity = getEntityGraph(nEntityRowId);
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }

            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** PurchaseOrder saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("PurchaseOrder saveEntityGraphMain()", oException);
            }

            return oRetResponse;
        }
        private static PurchaseOrderEntity getEntityGraph(int nEntityRowId)
        {
            PurchaseOrderEntity oPurchaseOrderEntity = new PurchaseOrderEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            DateTime now = DateTime.Now;

            AppDropdownListElement oAppDropdownListElement = new AppDropdownListElement();
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = new Dictionary<string, List<AppDropdownListElement>>();

            try
            {
                if (nEntityRowId < 0)
                {

                    oPurchaseOrderEntity.purchaseOrderHead = (PurchaseOrderHead)RafaiWFOrmImplementation.getNewDataObject(typeof(PurchaseOrderHead));
                    oPurchaseOrderEntity.purchaseOrderHead.CreatedDate = now;
                    oPurchaseOrderEntity.purchaseOrderHead.PODate = now;
                    oPurchaseOrderEntity.purchaseOrderHead.SuppLierBillDate = now;
                    oPurchaseOrderEntity.purchaseOrderHead.DataState.DBAction = DBActionState.Create;

                    oPurchaseOrderEntity.purchaseOrderDetails = new List<PurchaseOrderDetail>();
                    oPurchaseOrderEntity.purchaseOrderAttachment = new List<PurchaseOrderAttachment>();

                    // oPurchaseOrderEntity.purchaseOrderDetails.Add((PurchaseOrderDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(PurchaseOrderDetail)));

                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getEntityGraphForPurchaseOrder", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);
                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(PurchaseOrderHead), typeof(PurchaseOrderHead).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {

                                oPurchaseOrderEntity.purchaseOrderHead = (PurchaseOrderHead)aDataObjects[0];
                                oPurchaseOrderEntity.purchaseOrderHead.DataState.DBAction = DBActionState.Update;
                                oPurchaseOrderEntity.purchaseOrderHead.UpdatedDate = DateTime.UtcNow;


                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(PurchaseOrderDetail), typeof(PurchaseOrderDetail).GetProperties(), oSqlReader);
                                oPurchaseOrderEntity.purchaseOrderDetails = aDataObjects.Cast<PurchaseOrderDetail>().ToList();
                                // Set DBAction for each BusCustDept
                                oPurchaseOrderEntity.purchaseOrderDetails.ForEach(ad => ad.DataState.DBAction = DBActionState.Update);



                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(PurchaseOrderAttachment), typeof(PurchaseOrderAttachment).GetProperties(), oSqlReader);
                                oPurchaseOrderEntity.purchaseOrderAttachment = aDataObjects.Cast<PurchaseOrderAttachment>().ToList();
                                // Set DBAction for each BusCustDept
                                oPurchaseOrderEntity.purchaseOrderAttachment.ForEach(ad => ad.DataState.DBAction = DBActionState.Update);

                            }
                        }
                    }
                }
            }
            catch (Exception pException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getEntityGraph()", pException);
            }
            return oPurchaseOrderEntity;
        }

    
        public static ApiOutputWrap saveEntityGraphMain(string sUserEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();

            PurchaseOrderEntity? oUserEntryEntity = null;
            PurchaseOrderEntity? oSavedEntity = null;
            string sStatusMsg = "";

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<PurchaseOrderEntity>(sUserEntryEntityGraph);

                lIsNewEntry = (oUserEntryEntity.purchaseOrderHead.DataState.DBAction == DBActionState.Create) ? true : false;

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  
                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (oUserEntryEntity.purchaseOrderHead.DataState.DBAction == DBActionState.Create) ?
                     // "New  Entry created successfully." : "Existing  Entry updated successfully.";
                     "New PO Entry created successfully with ID as '{0}'." : "Existing PO Entry with ID '{0}' Update successfully.";

                    oPreSaveData = managePreSaveData(oUserEntryEntity!, oLogisticSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);

                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.purchaseOrderHead.RowId));
                    //oRetData.Add("DocEntityId", oSavedEntity.DocId!);
                   // oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity));
                   
                    oRetData.Add("DocEntityId", oSavedEntity.purchaseOrderHead.PoNumber!);
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.purchaseOrderHead.PoNumber!));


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
                ApiLogService.writeApiLog(LogType.Debug, "** Purchase Order saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("Party saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }
        private static ApiOutputWrap managePreSaveValidations(PurchaseOrderEntity oUserEntryEntity, Boolean lIsNewEntity, LogisticSessionData partyLogisticSessionData)
        {
            Dictionary<string, string> pParms = new Dictionary<string, string>();
            ApiOutputWrap oRetData = new ApiOutputWrap()
            { 
                Result = 1,
                ErrorMsg = "",
                DataOutPackets = new Dictionary<string, string>()
            };

            DateTime? poDate = oUserEntryEntity.purchaseOrderHead.PODate;
            DateTime? SuppLierBillDate = oUserEntryEntity.purchaseOrderHead.SuppLierBillDate;


            if (!SuppLierBillDate.HasValue)
            {
                oRetData.Result = -1;
                oRetData.ErrorMsg = "Please select Supplier Bill Date.";
                return oRetData;
            }


            if (poDate.HasValue && SuppLierBillDate < poDate.Value)
            {
                oRetData.Result = -1;
                oRetData.ErrorMsg = "SuppLier Bill Date should be greater than or equal to PO Date.";
                return oRetData;
            }
            return oRetData;
        }


        

        public static ApiOutputWrap getGstCalculationData(string sGstParams)
        {
            List<object> aDataObjects = new List<object>(); GstTaxDetails oGstTaxDetails = new GstTaxDetails();
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            Dictionary<string, string>? oGstParams = JsonConvert.DeserializeObject<Dictionary<string, string>>(sGstParams);

            SqlDataReader oSqlReader = null!;
            int nVendorRowId = Int32.Parse(oGstParams["VendorRowId"]);
            int nFromBranchRowId = Int32.Parse(oGstParams["FromBranchRowId"]);
            int nToBranchRowId = Int32.Parse(oGstParams["ToBranchRowId"]);

            try
            {
                ApiLogService.writeApiLog(LogType.Debug, "getGstCalculationData 01",
                    String.Format("Parms {0} {1} {2}", nVendorRowId, nFromBranchRowId, nToBranchRowId));

                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getGstCalculationData", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@nVendorRowId", nVendorRowId);
                        oSqlCmd.Parameters.AddWithValue("@nFromBranchRowId", nFromBranchRowId);
                        oSqlCmd.Parameters.AddWithValue("@nToBranchRowId", nToBranchRowId);

                        oSqlConn.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();

                        aDataObjects = new List<object>();
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(GstTaxDetails), typeof(GstTaxDetails).GetProperties(), oSqlReader);
                        if (aDataObjects.Count > 0)
                        {
                            oGstTaxDetails = aDataObjects.Cast<GstTaxDetails>().ToList()[0];
                        }
                        oRetValue.Add("GstCalculationData", JsonConvert.SerializeObject(oGstTaxDetails));
                        oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetValue };
                    }
                    oSqlConn.Close();
                }
                ApiLogService.writeApiLog(LogType.Debug, "getGstCalculationData 02",
                    String.Format("Parms {0}\n{1}", nVendorRowId, JsonConvert.SerializeObject(oGstTaxDetails)));
            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** getNewEntryData() Exception Info **", oException.Message);

                oRetValue.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = "Error occured in getting GST calculation Data ", DataOutPackets = oRetValue };
                ApiLogService.writeExceptionApiLog("getNewEntryData()", oException);
            }
            return oRetResponse;
        }

        private static Dictionary<string, string> managePreSaveData(PurchaseOrderEntity purchaseEntryEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> purchaseRetValues = new Dictionary<string, string>();
            PurchaseOrderEntity oPurchaseOrderEntity = purchaseEntryEntity!;

            List<string> purchaseAddedRowIds = new List<string>(); List<string> purchaseDeletedRowIds = new List<string>();

            if (oPurchaseOrderEntity.purchaseOrderHead.DataState.DBAction == DBActionState.Create)
            {

            }
            string pAddedRowIds = string.Join(",", purchaseAddedRowIds.ToArray());
            string pDeletedRowIds = string.Join(",", purchaseDeletedRowIds.ToArray());
            purchaseRetValues.Add("AddedRowIds", pAddedRowIds);
            purchaseRetValues.Add("DeletedRowIds", pDeletedRowIds);
            return purchaseRetValues;
        }

        private static PurchaseOrderEntity saveEntityGraphByOrm(PurchaseOrderEntity oPreProcessedPurchaseOrderEntity, Dictionary<string, string> oPreSavePurchaseOrderData, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewEntry = (oPreProcessedPurchaseOrderEntity.purchaseOrderHead.DataState.DBAction == DBActionState.Create) ? true : false;
            // string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);
            //string sFinancialYear = "2024-2025";
            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);

            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "purchaseOrder Save Block");

            object[] aTableObjects = { };
            PurchaseOrderEntity oRetValue = new PurchaseOrderEntity();

            //  oPreProcessedPurchaseOrderEntity.partyMaster.CustBusAcc =  ;

            ApiLogService.writeApiLog(LogType.Debug, "savePurchaseOrderEntityGraphByOrm() 01", String.Format("Saved Begin. Purchase Entry mode is '{0}'", oPreProcessedPurchaseOrderEntity.purchaseOrderHead.DataState.DBAction));

            /* Name the save block for expection error handling, declare and pre not needed in purchaseOrder */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "purchaseOrder Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            sPostSaveSql = @"
                    exec lgt_sp_postSavePurchaseOrderEntity 
                        @nRowId = {0},
                        @lIsNewEntry = {1},
                        @nLoginBranchRowId = {2},
                        @sFinancialYear = '{3}',
                        @sAddedRowIds = '{4}',
                        @sDeletedRowIds = '{5}',
                        @sJsonEntity = '{6}'";

            if (lIsNewEntry)
            {
                oPreProcessedPurchaseOrderEntity.purchaseOrderHead.PoNumber = Path.GetRandomFileName().Replace(".", "");
                oPreProcessedPurchaseOrderEntity.purchaseOrderHead.CreatedDate = DateTime.UtcNow;
            }
            else
            {
                oPreProcessedPurchaseOrderEntity.purchaseOrderHead.UpdatedDate = DateTime.UtcNow;

            }
            aTableObjects = new List<PurchaseOrderHead>() { oPreProcessedPurchaseOrderEntity.purchaseOrderHead! }.ToArray();
            oSaveSqls.Add("PurchaseOrderHead",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(PurchaseOrderHead)),
                        aTableObjects,
                        typeof(PurchaseOrderHead).GetProperties(), -1)
                    );

            aTableObjects = oPreProcessedPurchaseOrderEntity.purchaseOrderDetails.ToArray();
            oSaveSqls.Add("PurchaseOrderDetail",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(PurchaseOrderDetail)),
                        aTableObjects,
                        typeof(PurchaseOrderDetail).GetProperties(), oPreProcessedPurchaseOrderEntity.purchaseOrderHead.RowId)
                    );


            aTableObjects = oPreProcessedPurchaseOrderEntity.purchaseOrderAttachment.ToArray();
            oSaveSqls.Add("PurchaseOrderAttachment",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(PurchaseOrderAttachment)),
                        aTableObjects,
                        typeof(PurchaseOrderAttachment).GetProperties(), oPreProcessedPurchaseOrderEntity.purchaseOrderHead.RowId)
                    );



            sSaveSql = sSaveSql + oSaveSqls["PurchaseOrderHead"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["PurchaseOrderHead"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["PurchaseOrderHead"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["PurchaseOrderDetail"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["PurchaseOrderDetail"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["PurchaseOrderDetail"].UpdateSql;


            sSaveSql = sSaveSql + oSaveSqls["PurchaseOrderAttachment"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["PurchaseOrderAttachment"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["PurchaseOrderAttachment"].UpdateSql;

            sPostSaveSql = String.Format(sPostSaveSql,
                    oPreProcessedPurchaseOrderEntity.purchaseOrderHead.RowId, (@lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    oPreSavePurchaseOrderData["AddedRowIds"], oPreSavePurchaseOrderData["DeletedRowIds"],
                    JsonConvert.SerializeObject(oPreProcessedPurchaseOrderEntity)
                // oPreSavePartyData["HeadRowId"]
                );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "savePurchaseOrderEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: {0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);
            oRetValue = getEntityGraph(oPreProcessedPurchaseOrderEntity.purchaseOrderHead.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "savePurchaseOrderEntityGraphByOrm() 03", String.Format("Save Done"));

            return oRetValue;
        }


    }
}
