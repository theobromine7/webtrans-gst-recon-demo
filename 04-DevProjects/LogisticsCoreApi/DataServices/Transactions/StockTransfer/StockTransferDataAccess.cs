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
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.StockTransfer;
using System.Data.Entity.Core.Common.CommandTrees.ExpressionBuilder;


namespace LogisticsCoreApi.DataServices.Transactions.StockTransfer
{
    public class StockTransferDataAccess
    {

        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            StockTransferEntity oEntity = new StockTransferEntity();

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oEntity = getEntityGraph(nEntityRowId);
            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
            oRetValue.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDetailEmptyRecord()));
            oRetValue.Add("StockChargesEmptyRecord", JsonConvert.SerializeObject(getStockChargesEmptyRecord()));
            oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));

            return oRetValue;
        }


        

        private static StockTransferDetail getDetailEmptyRecord()
        {
            StockTransferDetail oRetValue = new StockTransferDetail();
            oRetValue.lrID = new ObjectReference();
            oRetValue.LrPaymentType = new ObjectReference();

            ApiLogService.writeApiLog(LogType.Debug, "getStockDetailEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            oRetValue.DataState.DBAction = DBActionState.Create;

            return oRetValue;
        }

        private static StockTransferCharges getStockChargesEmptyRecord()
        {
            StockTransferCharges oRetValue = new StockTransferCharges();
            oRetValue = (StockTransferCharges)RafaiWFOrmImplementation.getNewDataObject(typeof(StockTransferCharges));
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }
        



        //New charges logic
        public static StockTransferEntity getEntityGraph(int nEntityRowId)
        {
            StockTransferEntity oEntity = new StockTransferEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;

            try
            {
                // CREATE MODE
                if (nEntityRowId < 0)
                {
                    oEntity.stocktransferHead = (StockTransferHead)RafaiWFOrmImplementation.getNewDataObject(typeof(StockTransferHead));

                    oEntity.stocktransferHead.DataState.DBAction = DBActionState.Create;
                    oEntity.stocktransferHead.TransferDate = DateTime.Now;
                    oEntity.stocktransferHead.ReceiveDate = DateTime.Now;

                    oEntity.stocktransferDetails = new List<StockTransferDetail>();

                    // Fetch Stock Transfer Charges
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getStockTransferCharges", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlConn.Open();

                        oSqlReader = oSqlCmd.ExecuteReader();   // do not redeclare

                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(
                                            typeof(StockTransferCharges),
                                            typeof(StockTransferCharges).GetProperties(),
                                            oSqlReader
                                       );

                        oEntity.stocktransferCharges = aDataObjects.Cast<StockTransferCharges>().ToList();

                        // Set default CREATE
                        oEntity.stocktransferCharges.ForEach(ch => ch.DataState.DBAction = DBActionState.Create);
                    }
                }
                else
                {
                    // EDIT MODE
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getStockTransferEntityGraph", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                        oSqlConn.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();

                        // 1st Result — Head
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(
                                            typeof(StockTransferHead),
                                            typeof(StockTransferHead).GetProperties(),
                                            oSqlReader
                                       );

                        if (aDataObjects.Count > 0)
                        {
                            oEntity.stocktransferHead = (StockTransferHead)aDataObjects[0];
                            oEntity.stocktransferHead.DataState.DBAction = DBActionState.Update;

                            // 2nd Result — Details
                            oSqlReader.NextResult();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(
                                                typeof(StockTransferDetail),
                                                typeof(StockTransferDetail).GetProperties(),
                                                oSqlReader
                                           );

                            oEntity.stocktransferDetails = aDataObjects
                                                            .Cast<StockTransferDetail>()
                                                            .ToList();

                            oEntity.stocktransferDetails
                                   .ForEach(d => d.DataState.DBAction = DBActionState.Update);

                            // 3rd Result — Charges
                            oSqlReader.NextResult();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(
                                                typeof(StockTransferCharges),
                                                typeof(StockTransferCharges).GetProperties(),
                                                oSqlReader
                                           );

                            oEntity.stocktransferCharges = aDataObjects
                                                            .Cast<StockTransferCharges>()
                                                            .ToList();

                            oEntity.stocktransferCharges
                                   .ForEach(ch => ch.DataState.DBAction = DBActionState.Update);
                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getStockTransferEntityGraph()", oException);
            }

            return oEntity;
        }



        public static ApiOutputWrap saveEntityGraphMain(string sUserEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();

            StockTransferEntity? oUserEntryEntity = null;
            StockTransferEntity? oSavedEntity = null;
            string sStatusMsg = "";

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<StockTransferEntity>(sUserEntryEntityGraph);
                lIsNewEntry = (oUserEntryEntity.stocktransferHead.DataState.DBAction == DBActionState.Create) ? true : false;

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  
                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (oUserEntryEntity.stocktransferHead.DataState.DBAction == DBActionState.Create) ?
                        "New StockTransfer  Entry created successfully with ID as '{0}'." : "Existing StockTransfer Entry with ID '{0}' Update successfully.";

                    oPreSaveData = managePreSaveData(oUserEntryEntity!, oLogisticSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);

                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.stocktransferHead.RowId));
                    oRetData.Add("DocEntityId", oSavedEntity.stocktransferHead.TransferNo!);
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.stocktransferHead.TransferNo!));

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
                ApiLogService.writeApiLog(LogType.Debug, "** StockTransfer saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("StockTransfer saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }




        private static ApiOutputWrap managePreSaveValidations(StockTransferEntity oUserEntryEntity, Boolean lIsNewEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oParms = new Dictionary<string, string>();
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };
            DateTime CURRENTDATETIME = DateTime.Now;

            if ((lIsNewEntity))
            {
                if (oUserEntryEntity.stocktransferHead.ReceiveDate > CURRENTDATETIME)
                {
                    oRetResponse.Result = -1;
                    oRetResponse.ErrorMsg = "Receive date should not be future date.";
                }
               
            }

            else if ((!lIsNewEntity))
            {
                if (oUserEntryEntity.stocktransferHead.ReceiveDate > CURRENTDATETIME)
                {
                    oRetResponse.Result = -1;
                    oRetResponse.ErrorMsg = "Receive date should not be future date.";
                }
                
            }

            else
                    {
                ApiLogService.writeApiLog(LogType.Debug, "managePreSaveValidations() 01 Edit mode", "Stock Transfer managePreSaveValidations edit mode");
            }
            /* Add more pre save validations as needed in future ... */


            return oRetResponse;
        }

        private static Dictionary<string, string> managePreSaveData(StockTransferEntity oUserEntryEntity, LogisticSessionData oLogisticSessionData)

        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            StockTransferHead oStockTransferHead = oUserEntryEntity.stocktransferHead!;
            double? dWeigtht = 0;
            string sAddedRowIds = "", sDeletedGcRowIds = "";

            List<string> aAddedRowIds = new List<string>(); List<string> aDeletedRowIds = new List<string>();



            // Update manual fields 1st create specific 
            if (oStockTransferHead.DataState.DBAction == DBActionState.Create)
            {
                // Pradeep 12-Jan-2024 Now one time script will migrate all branches at go live
                // migrateBranchToNewGdmIdScheme(oLogisticSessionData); 

                //oReceiptHead.BillRecForBranch.Code = oLogisticSessionData.LoginBranch.Code;



            }

            foreach (StockTransferDetail oDetail in oUserEntryEntity.stocktransferDetails)
            {
                if (oDetail.DataState.DBAction == DBActionState.Create)
                {
                    aAddedRowIds.Add(oDetail.RowId.ToString());
                }
                else if (oDetail.DataState.DBAction == DBActionState.Delete)
                {
                    aDeletedRowIds.Add(oDetail.lrID.Code.ToString());
                }


            }

            string sAddedGdmRowIds = string.Join(",", aAddedRowIds.ToArray());
            string sDeletedGdmRowIds = string.Join(",", aDeletedRowIds.ToArray());

            oRetValues.Add("AddedRowIds", sAddedGdmRowIds);
            oRetValues.Add("DeletedRowIds", sDeletedGdmRowIds);


            return oRetValues;
        }


        private static StockTransferEntity saveEntityGraphByOrm(StockTransferEntity oPreProcessedEntity, Dictionary<string, string> oPreSaveData, LogisticSessionData oLogisticSessionData)
        {


            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewEntry = (oPreProcessedEntity.stocktransferHead.DataState.DBAction == DBActionState.Create) ? true : false;

            if (lIsNewEntry)
            {
                oPreProcessedEntity.stocktransferHead.PageSource = false; // default to Transfer
            }
            //else
            //{
            //    // EDIT mode: set based on your condition, e.g., if receiving stock
            //    oPreProcessedEntity.stocktransferHead.PageSource = true; // Receive
            //}
            string sFinancialYear = "25";
            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "StockTransfer Save Block");

            object[] aTableObjects = { };
            StockTransferEntity oRetValue = new StockTransferEntity();

            ApiLogService.writeApiLog(LogType.Debug, "savepocEntityGraphByOrm() 01", String.Format("Saved Begin. StockTransfer Entry mode is '{0}'", oPreProcessedEntity.stocktransferHead.DataState.DBAction));

            /* Name the save block for expection error handling, declare and pre not needed in BillReceipt */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "StockTransfer Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            sPostSaveSql = @"
                    exec lgt_sp_postSaveStockTransferEntity
                        @nRowId = {0},
                        @lIsNewEntry = {1},
                        @nLoginBranchRowId = {2},
	                    @sFinancialYear = '{3}',   
                        @sAddedRowIds = '{4}', 
                        @sDeletedRowIds = '{5}',
                        @sJsonEntity ='{6}',
                        @lRowId={7};
                         ";


            if (lIsNewEntry)
            {
                oPreProcessedEntity.stocktransferHead.TransferNo = Path.GetRandomFileName().Replace(".", "");
            }
            aTableObjects = new List<StockTransferHead>() { oPreProcessedEntity.stocktransferHead! }.ToArray();
            oSaveSqls.Add("StockTransferHead",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(StockTransferHead)),
                        aTableObjects,
                        typeof(StockTransferHead).GetProperties(), -1)
                    );

            aTableObjects = oPreProcessedEntity.stocktransferDetails.ToArray();
            oSaveSqls.Add("StockTransferDetail",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(StockTransferDetail)),
                        aTableObjects,
                        typeof(StockTransferDetail).GetProperties(), oPreProcessedEntity.stocktransferHead.RowId)
                    );

            aTableObjects = oPreProcessedEntity.stocktransferCharges.ToArray();
            oSaveSqls.Add("StockTransferCharges",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(StockTransferCharges)),
                        aTableObjects,
                        typeof(StockTransferCharges).GetProperties(), oPreProcessedEntity.stocktransferHead.RowId)
                    );
            sSaveSql = sSaveSql + oSaveSqls["StockTransferHead"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["StockTransferHead"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["StockTransferHead"].UpdateSql;


            sSaveSql = sSaveSql + oSaveSqls["StockTransferDetail"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["StockTransferDetail"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["StockTransferDetail"].UpdateSql;


            sSaveSql = sSaveSql + oSaveSqls["StockTransferCharges"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["StockTransferCharges"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["StockTransferCharges"].UpdateSql;


            sPostSaveSql = String.Format(sPostSaveSql,
                    oPreProcessedEntity.stocktransferHead.RowId, (lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,

                    oPreSaveData["AddedRowIds"],
                    oPreSaveData["DeletedRowIds"],
                    JsonConvert.SerializeObject(oPreProcessedEntity),
                    0
                    

                );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);


            ApiLogService.writeApiLog(LogType.Debug, "saveStockTransferEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);
            oRetValue = getEntityGraph(oPreProcessedEntity.stocktransferHead.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "saveStockTransferEntityGraphByOrm() 03", String.Format("Save Done. Row Id, StockTransfer Id are {0} {1}", oRetValue.stocktransferHead.RowId, oRetValue.stocktransferHead.TransferNo));

            return oRetValue;
        }



    }
}
