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
using System.IO;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Lhs;
using static LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.DistanceMaster.DistanceMasterDataModel;
using System.Diagnostics.Eventing.Reader;
using System.Runtime.InteropServices;
using System.Data.Entity.Infrastructure;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.DistanceMaster;

namespace LogisticsCoreApi.DataServices.Transactions.User
{
    public class DistanceMasterDataAccess
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);
            int nFlag = Int32.Parse(oPageDataSpec["flag"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            DistanceMasterEntity oEntity = new DistanceMasterEntity();

            
            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oEntity = getEntityGraph(nEntityRowId,nFlag);

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
            oRetValue.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDistanceEmptyRecord()));
            oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));

               return oRetValue;
            }

        private static DistanceMasterEntity getDistanceEmptyRecord()
        {
            DistanceMasterEntity oRetValue = new DistanceMasterEntity();
            
            return oRetValue;
        }

        /* The method gets called (a) Page load method above (b) cancel button from UI (c) post save reload data back to UI */

        private static DistanceMasterEntity getEntityGraph(int nEntityRowId,int flag)
        {
            DistanceMasterEntity oEntity = new DistanceMasterEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;

            oEntity.dBranchToBranch = (BranchToBranch)RafaiWFOrmImplementation.getNewDataObject(typeof(BranchToBranch));


            oEntity.dBranchToArea = (BranchToArea)RafaiWFOrmImplementation.getNewDataObject(typeof(BranchToArea));


            oEntity.dPincodeToPincode = (PincodeToPincode)RafaiWFOrmImplementation.getNewDataObject(typeof(PincodeToPincode));

            try
            {
                if (nEntityRowId < 0)
                {
                      oEntity.DataState.DBAction = DBActionState.Create;
                    if (flag==0)
                    {
                        oEntity.dBranchToBranch.DataState.DBAction = DBActionState.Create;
                        oEntity.dBranchToArea.DataState.DBAction = DBActionState.Read;
                        oEntity.dPincodeToPincode.DataState.DBAction = DBActionState.Read;
                    }
                    else if (flag == 1)
                    {
                        oEntity.dBranchToBranch.DataState.DBAction = DBActionState.Read;
                        oEntity.dBranchToArea.DataState.DBAction = DBActionState.Create;
                        oEntity.dPincodeToPincode.DataState.DBAction = DBActionState.Read;
                    }
                    else if (flag == 2)
                    {
                        oEntity.dBranchToBranch.DataState.DBAction = DBActionState.Read;
                        oEntity.dBranchToArea.DataState.DBAction = DBActionState.Read;
                        oEntity.dPincodeToPincode.DataState.DBAction = DBActionState.Create;
                    }
                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getDistanceMasterEntityGraph", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);
                            oSqlCmd.Parameters.AddWithValue("@flag", flag);
                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            if (flag==0)
                            {
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(BranchToBranch), typeof(BranchToBranch).GetProperties(), oSqlReader);
                                if (aDataObjects.Count > 0)
                                {
                                    oEntity.dBranchToBranch = (BranchToBranch)aDataObjects[0];
                                    oEntity.dBranchToBranch.DataState.DBAction = DBActionState.Update;
                                    oEntity.dBranchToArea.DataState.DBAction = DBActionState.Read;
                                    oEntity.dPincodeToPincode.DataState.DBAction = DBActionState.Read;
                                    oEntity.DataState.DBAction = DBActionState.Update;

                                }
                            }
                            else if (flag == 1)
                            {
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(BranchToArea), typeof(BranchToArea).GetProperties(), oSqlReader);
                                if (aDataObjects.Count > 0)
                                {
                                    oEntity.dBranchToArea = (BranchToArea)aDataObjects[0];
                                    oEntity.dBranchToArea.DataState.DBAction = DBActionState.Update;
                                    oEntity.dBranchToBranch.DataState.DBAction = DBActionState.Read;
                                    oEntity.dPincodeToPincode.DataState.DBAction = DBActionState.Read;
                                    oEntity.DataState.DBAction = DBActionState.Update;

                                }
                            }
                           else if (flag == 2)
                            {
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(PincodeToPincode), typeof(PincodeToPincode).GetProperties(), oSqlReader);
                                if (aDataObjects.Count > 0)
                                {
                                    oEntity.dPincodeToPincode = (PincodeToPincode)aDataObjects[0];
                                    oEntity.dPincodeToPincode.DataState.DBAction = DBActionState.Update;
                                    oEntity.dBranchToBranch.DataState.DBAction = DBActionState.Read;
                                    oEntity.dBranchToArea.DataState.DBAction = DBActionState.Read;
                                    oEntity.DataState.DBAction = DBActionState.Update;

                                }
                            }



                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getDistanceEntityGraph()", oException);
            }
            //ApiLogService.writeApiLog(LogType.Debug, "getDistanceEntityGraph() 01", JsonConvert.SerializeObject(oDistanceEntity));
            return oEntity;
        }

        public static ApiOutputWrap getEntityGraph(string sEntityRowId,string flag, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            int nEntityRowId; 
            int nFlag = Int32.Parse(flag);
            try
            {
                int.TryParse(sEntityRowId, out nEntityRowId);

                DistanceMasterEntity oEntity = getEntityGraph(nEntityRowId, nFlag);
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }

            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "* Distance saveEntityGraphMain() Exception Info *", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("DISTANCE saveEntityGraphMain()", oException);
            }

            return oRetResponse;
        }

        private static ApiOutputWrap managePreSaveValidations(DistanceMasterEntity oDistanceEntryEntity, Boolean lIsNewEntity, LogisticSessionData oLogisticSessionData, string flag)
        {
            Dictionary<string, string> oParms = new Dictionary<string, string>();
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };
            //Boolean lLockGdmSaveForTurChecking = Int32.Parse(AppGlobalConfigData.CATCHED_APP_VAR_DATA["GDM-LOCK-IN-TRANSIT-VEHICLE"]) > 0 ? true : false;
            /* As of now Lhs no and TUR validation done before new Gdm save is proceeeded to CRUD save */
           // if ((lIsNewEntity))
           // {
                // Call the duplicate validation method
                if (checkForDuplicateEntry(oDistanceEntryEntity, oLogisticSessionData,  flag))
                {
                    string errorMessage = "Duplicate entry detected. Please check the data and try again.";
                    oRetResponse = new ApiOutputWrap
                    {
                        Result = -1,
                        ErrorMsg = errorMessage,
                        DataOutPackets = new Dictionary<string, string> { { "StatusMsg", errorMessage } }
                    };
                    return oRetResponse;
                }

           // }
            else
            {

                ApiLogService.writeApiLog(LogType.Debug, "managePreSaveValidations() 01 Edit mode", "Distance managePreSaveValidations edit mode");
            }
            /* Add more pre save validations as needed in future ... */

            return oRetResponse;
        }

      private static bool checkForDuplicateEntry(DistanceMasterEntity oEntity, LogisticSessionData oLogisticSessionData, string flag)
        {
            bool isDuplicate = false;
            int nFlag = Int32.Parse(flag);

            try
            {
                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_checkDuplicateDistanceEntry", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;

                        /*     int row_id = oEntity.dBranchToBranch?.RowId ?? oEntity.dBranchToArea?.RowId ?? oEntity.dPincodeToPincode?.RowId ?? -1; */
                        int row_id =
                                        (oEntity.dBranchToBranch?.RowId > 0 ? oEntity.dBranchToBranch.RowId : (int?)null)
                                     ?? (oEntity.dBranchToArea?.RowId > 0 ? oEntity.dBranchToArea.RowId : (int?)null)
                                     ?? (oEntity.dPincodeToPincode?.RowId > 0 ? oEntity.dPincodeToPincode.RowId : (int?)null)
                                     ?? -1;  
              

                        // Add parameters for duplicate check. These should match the unique constraints of the entity.
                        oSqlCmd.Parameters.AddWithValue("@flag", flag);
                        oSqlCmd.Parameters.AddWithValue("@RowId", row_id);
                        oSqlCmd.Parameters.AddWithValue("@FromBranch", oEntity.dBranchToBranch.FromBranch.Code);
                        oSqlCmd.Parameters.AddWithValue("@ToBranch", oEntity.dBranchToBranch.ToBranch.Code);
                        oSqlCmd.Parameters.AddWithValue("@FromBranchA", oEntity.dBranchToArea.FromBranch.Code);
                        oSqlCmd.Parameters.AddWithValue("@ToArea", oEntity.dBranchToArea.ToArea.Code);
                        oSqlCmd.Parameters.AddWithValue("@FromPincode", oEntity.dPincodeToPincode.FromPincode.Code);
                        oSqlCmd.Parameters.AddWithValue("@ToPincode", oEntity.dPincodeToPincode.ToPincode.Code);

                        oSqlConn.Open();
                        var result = oSqlCmd.ExecuteScalar();


                        // If the stored procedure returns a count > 0, it's a duplicate.
                        if (result != null && Convert.ToInt32(result) > 0)
                        {
                            isDuplicate = true;
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ApiLogService.writeExceptionApiLog("checkForDuplicateEntry", ex);
            }

            return isDuplicate;
        }

        /* 
         * This function manage pre save data issues like and returns 
         * (a) (return value) pre save data like list of added and deleted lrs  
         * (b) (by ref update to entity instance) manual updates like sum weight, gdm id etc 
         * (c) If new GDM calls new num scheme setup for each new save and GDM id field is set to new GDM id
        */

        public static ApiOutputWrap saveEntityGraphMain(string sDistanceEntryEntityGraph, CoreSessionData oCoreSessionData, string flag)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();

            DistanceMasterEntity? oDistanceEntryEntity = null;
            DistanceMasterEntity? oSavedEntity = null;
            string sStatusMsg = "";

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oDistanceEntryEntity = JsonConvert.DeserializeObject<DistanceMasterEntity>(sDistanceEntryEntityGraph);
               lIsNewEntry = (oDistanceEntryEntity.DataState.DBAction == DBActionState.Create) ? true : false;

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  
                oRetResponse = managePreSaveValidations(oDistanceEntryEntity, lIsNewEntry, oLogisticSessionData, flag);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = 
                        "New user Entry created successfully or saved successfully.";

                    oPreSaveData = managePreSaveData(oDistanceEntryEntity!, oLogisticSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oDistanceEntryEntity!, oPreSaveData, oLogisticSessionData);

                    //oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.userModel.RowId));
                    //oRetData.Add("DocEntityId", oSavedEntity.userModel.UserId!);
                    oRetData.Add("StatusMsg", "");

                    //if (lIsNewEntry)
                    //{
                    //    oRetData.Add("DataEntity", JsonConvert.SerializeObject(getEntityGraph(-1));
                    //}
                    //else
                    //{
                    //    oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedEntity));
                    //}
                    //oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };

                }
            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** user saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("user saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }

        private static DistanceMasterEntity saveEntityGraphByOrm(DistanceMasterEntity oPreProcessedEntity, Dictionary<string, string> oPreSaveData, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();        
            Boolean lIsNewEntry = (oPreProcessedEntity.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear = "2025-2026";
                // oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);
            //string sFinancialYear = "2024-2025";
            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "DISTANCE" +
                " Save Block");

            object[] aTableObjects = { };
            DistanceMasterEntity oRetValue = new DistanceMasterEntity();

           // ApiLogService.writeApiLog(LogType.Debug, "saveuserEntityGraphByOrm() 01", String.Format("Saved Begin. USER Entry mode is '{0}'", oPreProcessedEntity.userModel.DataState.DBAction));

            /* Name the save block for expection error handling, declare and pre not needed in POC */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "Distance Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            sPostSaveSql = @"
                    exec lgt_sp_postSaveDistanceEntity 
                        
                        @nRowId = {0},
                        @lIsNewEntry = {1},
                        @nLoginBranchRowId = {2},
	                    @sFinancialYear = '{3}',   
                        @sAddedRowIds = '{4}', 
                        @sDeletedRowIds = '{5}',
                        @sJsonEntity ='{6}';
                        ";

           
            if (oPreProcessedEntity.dBranchToBranch.DataState.DBAction != DBActionState.Read)
            {
                aTableObjects = new List<BranchToBranch>() { oPreProcessedEntity.dBranchToBranch! }.ToArray();

                oSaveSqls.Add("dBranchToBranch",
                            RafaiWFOrmImplementation.getSaveSql(
                            RafaiWFOrmImplementation.getObjectInfo(typeof(BranchToBranch)),
                            aTableObjects,
                            typeof(BranchToBranch).GetProperties(), -1)
                        );
                sSaveSql = sSaveSql + oSaveSqls["dBranchToBranch"].DeleteSql;
                sSaveSql = sSaveSql + oSaveSqls["dBranchToBranch"].InsertSql;
                sSaveSql = sSaveSql + oSaveSqls["dBranchToBranch"].UpdateSql;
                sPostSaveSql = String.Format(sPostSaveSql,
                               oPreProcessedEntity.dBranchToBranch.RowId, (lIsNewEntry ? "1" : "0"),
                   oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                   oPreSaveData["AddedRowIds"], oPreSaveData["DeletedRowIds"],
                   JsonConvert.SerializeObject(oPreProcessedEntity));
            }
            else if (oPreProcessedEntity.dBranchToArea.DataState.DBAction != DBActionState.Read)
            {
                aTableObjects = new List<BranchToArea>() { oPreProcessedEntity.dBranchToArea! }.ToArray();
                oSaveSqls.Add("dBranchToArea",
                            RafaiWFOrmImplementation.getSaveSql(
                            RafaiWFOrmImplementation.getObjectInfo(typeof(BranchToArea)),
                            aTableObjects,
                            typeof(BranchToArea).GetProperties(), -1)
                        );
                sSaveSql = sSaveSql + oSaveSqls["dBranchToArea"].DeleteSql;
                sSaveSql = sSaveSql + oSaveSqls["dBranchToArea"].InsertSql;
                sSaveSql = sSaveSql + oSaveSqls["dBranchToArea"].UpdateSql;
                sPostSaveSql = String.Format(sPostSaveSql,
                               oPreProcessedEntity.dBranchToArea.RowId, (lIsNewEntry ? "1" : "0"),
                   oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                   oPreSaveData["AddedRowIds"], oPreSaveData["DeletedRowIds"],
                   JsonConvert.SerializeObject(oPreProcessedEntity));
            }
            else if (oPreProcessedEntity.dPincodeToPincode.DataState.DBAction != DBActionState.Read)
            {
                aTableObjects = new List<PincodeToPincode>() { oPreProcessedEntity.dPincodeToPincode! }.ToArray();
                oSaveSqls.Add("dPincodeToPincode",
                            RafaiWFOrmImplementation.getSaveSql(
                            RafaiWFOrmImplementation.getObjectInfo(typeof(PincodeToPincode)),
                            aTableObjects,
                            typeof(PincodeToPincode).GetProperties(), -1)
                        );

                sSaveSql = sSaveSql + oSaveSqls["dPincodeToPincode"].DeleteSql;
                sSaveSql = sSaveSql + oSaveSqls["dPincodeToPincode"].InsertSql;
                sSaveSql = sSaveSql + oSaveSqls["dPincodeToPincode"].UpdateSql;
                sPostSaveSql = String.Format(sPostSaveSql,                 
                               oPreProcessedEntity.dPincodeToPincode.RowId, (lIsNewEntry ? "1" : "0"),
                   oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                   oPreSaveData["AddedRowIds"], oPreSaveData["DeletedRowIds"],
                   JsonConvert.SerializeObject(oPreProcessedEntity)

               );

            }                   
                        
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "savepocEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);
            //oRetValue = getEntityGraph(oPreProcessedEntity.userModel.RowId);

         //   ApiLogService.writeApiLog(LogType.Debug, "savepocEntityGraphByOrm() 03", String.Format("Save Done. Row Id, POC Id are {0} {1}", oRetValue.userModel, oRetValue.userModel.UserId));

            return oRetValue;
        }

        private static Dictionary<string, string> managePreSaveData(DistanceMasterEntity oDistanceEntryEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            //BranchToBranch oDistanceModel = oDistanceEntryEntity.dBranchToBranch!;

            double? dWeigtht = 0;
            string sAddedRowIds = "", sDeletedRowIds = "";

            List<string> aAddedRowIds = new List<string>(); List<string> aDeletedRowIds = new List<string>();


            // Update manual fields 1st create specific 
            if (oDistanceEntryEntity.DataState.DBAction == DBActionState.Create)
            {
                // Pradeep 12-Jan-2024 Now one time script will migrate all branches at go live
                //migrateBranchToNewGdmIdScheme(oLogisticSessionData); 

                //oReceiptHead.BillRecForBranch.Code = oLogisticSessionData.LoginBranch.Code;


            }
            //foreach (DistanceMasterEntity oDetail in oDistanceEntryEntity)
            //{
            //    if (oDetail.DataState.DBAction == DBActionState.Create)
            //    {
            //        aAddedRowIds.Add(oDetail.RowId.ToString());
            //    }
            //    else if (oDetail.DataState.DBAction == DBActionState.Delete)
            //    {
            //        aDeletedRowIds.Add(oDetail.RowId.ToString());
            //    }


            //}

            string sAddedGdmRowIds = string.Join(",", aAddedRowIds.ToArray());
            string sDeletedGdmRowIds = string.Join(",", aDeletedRowIds.ToArray());

            oRetValues.Add("AddedRowIds", sAddedRowIds);
            oRetValues.Add("DeletedRowIds", sDeletedRowIds);

            return oRetValues;
        }
    }
}
