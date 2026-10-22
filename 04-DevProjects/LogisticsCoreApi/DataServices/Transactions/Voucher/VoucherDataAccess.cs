using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.DotNetCoreOrm.Transactions.Route;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Voucher;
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

namespace LogisticsCoreApi.DataServices.Transactions.Voucher
{
    public class VoucherDataAccess
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            VoucherEntity oEntity = new VoucherEntity();

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oEntity = getEntityGraph(nEntityRowId, oLogisticSessionData);

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
            oRetValue.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDetailEmptyRecord()));
            oRetValue.Add("VoucherDetailEmptyRecord", JsonConvert.SerializeObject(getVoucherDetailEmptyRecord()));
            oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));

            return oRetValue;
        }
        private static VoucherDetail getDetailEmptyRecord()
        {
            VoucherDetail oRetValue = new VoucherDetail();
            //oRetValue.VisitingBranchToArea = new ObjectReference();
            //oRetValue.VisitingBranchToSite = new ObjectReference();
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }
        private static VoucherRefrence getVoucherDetailEmptyRecord()
        {
            VoucherRefrence oRetValue = new VoucherRefrence();
            //oRetValue.VisitingBranchToArea = new ObjectReference();
            //oRetValue.VisitingBranchToSite = new ObjectReference();
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }
        private static VoucherEntity getEntityGraph(int nEntityRowId, LogisticSessionData oLogisticSessionData)
        {
            VoucherEntity oEntity = new VoucherEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;


            try
            {
                if (nEntityRowId < 0)
                {
                    oEntity.voucherMaster = (VoucherMaster)RafaiWFOrmImplementation.getNewDataObject(typeof(VoucherMaster));
                    oEntity.voucherMaster.DataState.DBAction = DBActionState.Create;
                    //oEntity.pocHead.create = DateTime.Now.ToString("yyyy/MM/dd");
                    oEntity.voucherMaster.CreatedDate = DateTime.Now;

                    oEntity.voucherDetail = new List<VoucherDetail>();
                    oEntity.voucherRefrence = new List<VoucherRefrence>();
                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getVoucherEntityGraph", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);
                            oSqlCmd.Parameters.AddWithValue("@nLoginBranchRowId", oLogisticSessionData.LoginBranch.Code);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(VoucherMaster), typeof(VoucherMaster).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {

                                oEntity.voucherMaster = (VoucherMaster)aDataObjects[0];
                                oEntity.voucherMaster.DataState.DBAction = DBActionState.Update;
                                // Read 2nd result i.e. voucherDetail
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(VoucherDetail), typeof(VoucherDetail).GetProperties(), oSqlReader);

                                oEntity.voucherDetail = aDataObjects.Cast<VoucherDetail>().ToList();
                                oEntity.voucherDetail.ForEach(detail => detail.DataState.DBAction = DBActionState.Update);

                                // Read 3nd result i.e. voucherRefrence
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(VoucherRefrence), typeof(VoucherRefrence).GetProperties(), oSqlReader);

                                oEntity.voucherRefrence = aDataObjects.Cast<VoucherRefrence>().ToList();
                                oEntity.voucherRefrence.ForEach(detail => detail.DataState.DBAction = DBActionState.Update);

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
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            try
            {
                int.TryParse(sEntityRowId, out nEntityRowId);

                VoucherEntity oEntity = getEntityGraph(nEntityRowId, oLogisticSessionData);
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));

                //
                // oRetData.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDetailEmptyRecord()));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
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
        public static ApiOutputWrap saveEntityGraphMain(string sUserEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();

            VoucherEntity? oUserEntryEntity = null;
            VoucherEntity? oSavedEntity = null;
            string sStatusMsg = "";

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<VoucherEntity>(sUserEntryEntityGraph);
                lIsNewEntry = (oUserEntryEntity.voucherMaster.DataState.DBAction == DBActionState.Create) ? true : false;

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  
                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (oUserEntryEntity.voucherMaster.DataState.DBAction == DBActionState.Create) ?
                        "New Route Master Entry created successfully with ID as '{0}'." : "Existing Receipt Entry with ID '{0}' saved successfully.";

                    oPreSaveData = managePreSaveData(oUserEntryEntity!, oLogisticSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);

                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.voucherMaster.RowId));
                    oRetData.Add("DocEntityId", oSavedEntity.voucherMaster.DocumentNumber!);
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.voucherMaster.DocumentNumber!));

                    if (lIsNewEntry)
                    {
                        oRetData.Add("DataEntity", JsonConvert.SerializeObject(getEntityGraph(-1, oLogisticSessionData)));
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

        private static ApiOutputWrap managePreSaveValidations(VoucherEntity oUserEntryEntity, Boolean lIsNewEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oParms = new Dictionary<string, string>();
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "",
            DataOutPackets = new Dictionary<string, string>() { } };
            //Boolean lLockGdmSaveForTurChecking = Int32.Parse(AppGlobalConfigData.CATCHED_APP_VAR_DATA["GDM-LOCK-IN-TRANSIT-VEHICLE"]) > 0 ? true : false;
            /* As of now Lhs no and TUR validation done before new Gdm save is proceeeded to CRUD save */
            if ((lIsNewEntity))
            {

            }
            else
            {

                ApiLogService.writeApiLog(LogType.Debug, "managePreSaveValidations() 01 Edit mode", "ROUTE managePreSaveValidations edit mode");
            }
            /* Add more pre save validations as needed in future ... */

            return oRetResponse;
        }
        private static Dictionary<string, string> managePreSaveData(VoucherEntity oUserEntryEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            VoucherMaster ovmaster = oUserEntryEntity.voucherMaster!;
            double? dWeigtht = 0;
            string sAddedGcRowIds = "", sDeletedGcRowIds = "";

            List<string> aAddedRowIds = new List<string>(); List<string> aDeletedRowIds = new List<string>();


            // Update manual fields 1st create specific 
            if (ovmaster.DataState.DBAction == DBActionState.Create)
            {
                // Pradeep 12-Jan-2024 Now one time script will migrate all branches at go live
                // migrateBranchToNewGdmIdScheme(oLogisticSessionData); 

                //oReceiptHead.BillRecForBranch.Code = oLogisticSessionData.LoginBranch.Code;


            }

            foreach (VoucherDetail oDetail in oUserEntryEntity.voucherDetail)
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
        private static VoucherEntity saveEntityGraphByOrm(VoucherEntity oPreProcessedEntity, Dictionary<string, string> oPreSaveData, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewEntry = (oPreProcessedEntity.voucherMaster.DataState.DBAction == DBActionState.Create) ? true : false;
            //if(lIsNewEntry==false) {
            //    lIsNewEntry=(oPreProcessedEntity.routeMaster.DataState.DBAction == DBActionState.Update) ? true : false;
            //     lIsNewEntry = oPreProcessedEntity.routeDetail
            //            .Any(route => route.DataState.DBAction == DBActionState.Update);

            //}
            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);

            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "BillReceipt Save Block");

            object[] aTableObjects = { };
            VoucherEntity oRetValue = new VoucherEntity();

            ApiLogService.writeApiLog(LogType.Debug, "savepocEntityGraphByOrm() 01", String.Format("Saved Begin. BillReceipt Entry mode is '{0}'", oPreProcessedEntity.voucherMaster.DataState.DBAction));

            /* Name the save block for expection error handling, declare and pre not needed in BillReceipt */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "BillReceipt Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            sPostSaveSql = @"
                    exec lgt_sp_postSaveVoucher 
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
                oPreProcessedEntity.voucherMaster.DocumentNumber = Path.GetRandomFileName().Replace(".", "");
            }
            aTableObjects = new List<VoucherMaster>() { oPreProcessedEntity.voucherMaster! }.ToArray();
            oSaveSqls.Add("VoucherMaster",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(VoucherMaster)),
                        aTableObjects,
                        typeof(VoucherMaster).GetProperties(), -1)
                    );

            aTableObjects = oPreProcessedEntity.voucherDetail.ToArray();
            oSaveSqls.Add("VoucherDetail",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(VoucherDetail)),
                        aTableObjects,
                        typeof(VoucherDetail).GetProperties(), oPreProcessedEntity.voucherMaster.RowId)
                    );

            aTableObjects = oPreProcessedEntity.voucherRefrence.ToArray();
            oSaveSqls.Add("VoucherRefrence",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(VoucherRefrence)),
                        aTableObjects,
                        typeof(VoucherRefrence).GetProperties(), oPreProcessedEntity.voucherMaster.RowId)
                    );



            sSaveSql = sSaveSql + oSaveSqls["VoucherMaster"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["VoucherMaster"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["VoucherMaster"].UpdateSql;


            sSaveSql = sSaveSql + oSaveSqls["VoucherDetail"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["VoucherDetail"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["VoucherDetail"].UpdateSql;


            sSaveSql = sSaveSql + oSaveSqls["VoucherRefrence"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["VoucherRefrence"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["VoucherRefrence"].UpdateSql;


            sPostSaveSql = String.Format(sPostSaveSql,
                    oPreProcessedEntity.voucherMaster.RowId, (lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    oPreSaveData["AddedRowIds"], oPreSaveData["DeletedRowIds"],
                    JsonConvert.SerializeObject(oPreProcessedEntity)

                );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);


            ApiLogService.writeApiLog(LogType.Debug, "savepocEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);
            oRetValue = getEntityGraph(oPreProcessedEntity.voucherMaster.RowId, oLogisticSessionData);

            ApiLogService.writeApiLog(LogType.Debug, "savepocEntityGraphByOrm() 03", String.Format("Save Done. Row Id, BillReceipt Id are {0} {1}", oRetValue.voucherMaster.RowId, oRetValue.voucherMaster.DocumentNumber));

            return oRetValue;
        }

    }
}
