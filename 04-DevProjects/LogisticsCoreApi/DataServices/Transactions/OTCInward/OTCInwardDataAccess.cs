using LogisticsCoreApi.DataModel.RafaiWFOrm.Lr;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.OTCInward;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.StockTransfer;
using LogisticsCoreApi.DataServices.Domain;
using LogisticsCoreApi.DomainDesign;
using Microsoft.Extensions.Configuration;
using Microsoft.Identity.Client;
using Newtonsoft.Json;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.CoreDesign;
using RafaiWFCore.DataModel.ComboDialog;
using RafaiWFCore.DataModel.Utility;
using RafaiWFCore.Utility;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Design;
using RafaiWFOrm.RafaiWFOrm.Implementation;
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
using Microsoft.Data.SqlClient;

namespace LogisticsCoreApi.DataServices.Transactions.OTCInward
{
    public class OTCInwardDataAccess
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            OTCInwardEntity oEntity = new OTCInwardEntity();

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oEntity = getEntityGraph(nEntityRowId);

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
            oRetValue.Add("HeadEmptyRecord", JsonConvert.SerializeObject(getHeadEmptyRecord()));
            oRetValue.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDetailEmptyRecord()));
            oRetValue.Add("ChargesEmptyRecord", JsonConvert.SerializeObject(getChargesEmptyRecord()));
            //oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));

            return oRetValue;
        }

        private static LrHead getHeadEmptyRecord()
        {
            LrHead oRetValue = new LrHead();
            oRetValue = (LrHead)RafaiWFOrmImplementation.getNewDataObject(typeof(LrHead));
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }
        private static LrDetail getDetailEmptyRecord()
        {
            LrDetail oRetValue = new LrDetail();
            oRetValue = (LrDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(LrDetail));
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }
        private static LrCharge getChargesEmptyRecord()
        {
            LrCharge oRetValue = new LrCharge();
            oRetValue = (LrCharge)RafaiWFOrmImplementation.getNewDataObject(typeof(LrCharge));
            oRetValue.DataState.DBAction = DBActionState.Create;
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

                OTCInwardEntity oEntity = getEntityGraph(nEntityRowId);
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }

            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** Otcinward saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("Otcinward saveEntityGraphMain()", oException);
            }

            return oRetResponse;
        }

        private static OTCInwardEntity getEntityGraph(int nEntityRowId)
        {
            OTCInwardEntity oEntity = new OTCInwardEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            DateTime now = DateTime.Now;

            try
            {
                if (nEntityRowId < 0)
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getOTC_inwardEntityGraph", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(OTCInwardHead), typeof(OTCInwardHead).GetProperties(), oSqlReader);
                            oEntity.OtcinwardHead = (OTCInwardHead)RafaiWFOrmImplementation.getNewDataObject(typeof(OTCInwardHead));
                            oEntity.OtcinwardHead.CreateDate = now;
                            oEntity.OtcinwardHead.InwardDate = DateTime.Now;
                            oEntity.OtcinwardHead.AgencyDocDate = DateTime.Now;
                            //oEntity.oLRHeadEmptyRecord.EntryDate = DateTime.Now;
                            oEntity.OtcinwardHead.DataState.DBAction = DBActionState.Create;
                            //Read 1st result i.e. lrhead
                            oSqlReader.NextResult();
                            aDataObjects = new List<object>();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LrHead), typeof(LrHead).GetProperties(), oSqlReader);
                            oEntity.lrHead = aDataObjects.Cast<LrHead>().ToList();
                            // Read 2nd result i.e. lrcharges
                            oSqlReader.NextResult();
                            aDataObjects = new List<object>();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LrCharge), typeof(LrCharge).GetProperties(), oSqlReader);
                            oEntity.lrCharges = aDataObjects.Cast<LrCharge>().ToList();
                            //// Read 3rd result i.e. lrDetails
                            //oSqlReader.NextResult();
                            //aDataObjects = new List<object>();
                            //aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LrDetail), typeof(LrDetail).GetProperties(), oSqlReader);
                            //oEntity.LrDetails = aDataObjects.Cast<LrDetail>().ToList();
                            oEntity.lrDetails = new List<LrDetail>();
                            // }
                        }
                    }

                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getOTC_inwardEntityGraph", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(OTCInwardHead), typeof(OTCInwardHead).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                oEntity.OtcinwardHead = (OTCInwardHead)aDataObjects[0];
                                //oEntity.lrHead.UpdatedDate = now;
                                oEntity.OtcinwardHead.DataState.DBAction = DBActionState.Update;
                                // Read 1st result i.e. lrHead
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LrHead), typeof(LrHead).GetProperties(), oSqlReader);
                                oEntity.lrHead = aDataObjects.Cast<LrHead>().ToList();
                                // Read 2nd result i.e. lrcharges
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LrCharge), typeof(LrCharge).GetProperties(), oSqlReader);
                                oEntity.lrCharges = aDataObjects.Cast<LrCharge>().ToList();
                                // Read 3rd result i.e. lrDetails
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LrDetail), typeof(LrDetail).GetProperties(), oSqlReader);
                                oEntity.lrDetails = aDataObjects.Cast<LrDetail>().ToList();

                            }
                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getOTC_inwardEntityGraph()", oException);
            }
            //ApiLogService.writeApiLog(LogType.Debug, "getGdmEntityGraph() 01", JsonConvert.SerializeObject(oGdmEntity));
            return oEntity;
        }







        public static ApiOutputWrap saveEntityGraphMain(string sUserEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();

            OTCInwardEntity? oUserEntryEntity = null;
            OTCInwardEntity? oSavedEntity = null;
            string sStatusMsg = "";

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<OTCInwardEntity>(sUserEntryEntityGraph);
                lIsNewEntry = (oUserEntryEntity.OtcinwardHead.DataState.DBAction == DBActionState.Create) ? true : false;

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  
                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (oUserEntryEntity.OtcinwardHead.DataState.DBAction == DBActionState.Create) ?
                        "New OTCInward head Entry created successfully with ID as '{0}'." : "Existing OTCInward Entry with ID '{0}' saved successfully.";

                    oPreSaveData = managePreSaveData(oUserEntryEntity!, oCoreSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);



                    if (lIsNewEntry)
                    {
                        if (oSavedEntity.OtcinwardHead.RowId != 0)
                        {
                            oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedEntity));
                            oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.OtcinwardHead.RowId));
                            oRetData.Add("DocEntityId", oSavedEntity.OtcinwardHead.InwardId!);
                            oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.OtcinwardHead.InwardId!));

                        }
                        else
                        {
                            oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedEntity));
                            oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.OtcinwardHead.RowId));
                            oRetData.Add("DocEntityId", oSavedEntity.OtcinwardHead.InwardId!);
                            oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.OtcinwardHead.RowId!));
                        }
                    }
                    else
                    {
                        oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedEntity));
                        oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.OtcinwardHead.RowId));
                        oRetData.Add("DocEntityId", oSavedEntity.OtcinwardHead.InwardId!);
                        oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.OtcinwardHead.InwardId!));
                    }
                    oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };

                }
            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** OTCInward saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("OTCInward saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }

        private static ApiOutputWrap managePreSaveValidations(OTCInwardEntity oUserEntryEntity, Boolean lIsNewEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oParms = new Dictionary<string, string>();
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };
            //Boolean lLockGdmSaveForTurChecking = Int32.Parse(AppGlobalConfigData.CATCHED_APP_VAR_DATA["GDM-LOCK-IN-TRANSIT-VEHICLE"]) > 0 ? true : false;
            /* As of now Lhs no and TUR validation done before new Gdm save is proceeeded to CRUD save */
            DateTime CURRENTDATETIME = DateTime.Now;

            if ((lIsNewEntity))
            {
                if (oUserEntryEntity.OtcinwardHead.CreateDate > CURRENTDATETIME)
                {
                    oRetResponse.Result = -1;
                    oRetResponse.ErrorMsg = "Future Date is not Allowed";
                }
                
            }
            else if ((!lIsNewEntity))
            {

                
            }
            else
            {

                ApiLogService.writeApiLog(LogType.Debug, "managePreSaveValidations() 01 Edit mode", "OTCInward managePreSaveValidations edit mode");
            }
            /* Add more pre save validations as needed in future ... */

            return oRetResponse;
        }


        private static Dictionary<string, string> managePreSaveData(OTCInwardEntity oUserEntryEntity, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            OTCInwardHead oOTCInwardHead = oUserEntryEntity.OtcinwardHead!;
            double? dWeigtht = 0;
            string sAddedGcRowIds = "", sDeletedGcRowIds = "";

            List<string> aAddedRowIds = new List<string>(); List<string> aDeletedRowIds = new List<string>();


            // Update manual fields 1st create specific 
            if (oOTCInwardHead.DataState.DBAction == DBActionState.Create)
            {
                // Pradeep 12-Jan-2024 Now one time script will migrate all branches at go live
                // migrateBranchToNewGdmIdScheme(oLogisticSessionData); 

                //oReceiptHead.BillRecForBranch.Code = oLogisticSessionData.LoginBranch.Code;


            }

            foreach (LrHead oHead in oUserEntryEntity.lrHead)
            {
                if (oHead.DataState.DBAction == DBActionState.Create)
                {
                    aAddedRowIds.Add(oHead.RowId.ToString());
                }
                else if (oHead.DataState.DBAction == DBActionState.Delete)
                {
                    aDeletedRowIds.Add(oHead.RowId.ToString());
                }


            }
            foreach (LrDetail oDetail in oUserEntryEntity.lrDetails)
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
            foreach (LrCharge oDetail in oUserEntryEntity.lrCharges)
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


        



     private static OTCInwardEntity saveEntityGraphByOrm(OTCInwardEntity oPreProcessedEntity,Dictionary<string, string> oPreSaveData, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewEntry = (oPreProcessedEntity.OtcinwardHead.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);
            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "OtcInward Save Block");
            object[] aTableObjects = { };
            OTCInwardEntity oRetValue = new OTCInwardEntity();
            ApiLogService.writeApiLog(LogType.Debug, "saveOtcInwardEntityGraphByOrm() 01",
                String.Format("Saved Begin. OtcInward Entry mode is '{0}'", oPreProcessedEntity.OtcinwardHead.DataState.DBAction));
            /* Setup save block */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "OtcInward Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");
            /* ✅ FIXED: Added proper {6} and closing quote */
            sPostSaveSql = @"
        exec lgt_sp_postSaveOTC_InwardEntity 
            @nRowId = {0},
            @lIsNewEntry = {1},
            @nLoginBranchRowId = {2},
            @sFinancialYear = '{3}',   
            @sAddedRowIds = '{4}', 
            @sDeletedRowIds = '{5}',
            @sJsonEntity = '{6}'";

            /* Prepare ORM save SQL */
            aTableObjects = new List<OTCInwardHead>() { oPreProcessedEntity.OtcinwardHead! }.ToArray();
            oSaveSqls.Add("OTCInwardHead",
                RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(OTCInwardHead)),
                    aTableObjects,
                    typeof(OTCInwardHead).GetProperties(),
                    -1
                )
            );

            /* Build SQL */
            sSaveSql += oSaveSqls["OTCInwardHead"].DeleteSql;
            sSaveSql += oSaveSqls["OTCInwardHead"].InsertSql;
            sSaveSql += oSaveSqls["OTCInwardHead"].UpdateSql;

            /* ✅ FIXED: Added 7th parameter */
            sPostSaveSql = String.Format(
                sPostSaveSql,
                oPreProcessedEntity.OtcinwardHead.RowId,          // {0}
                (lIsNewEntry ? "1" : "0"),                        // {1}
                oLogisticSessionData.LoginBranch.Code,            // {2}
                sFinancialYear,                                   // {3}
                oPreSaveData["AddedRowIds"],                      // {4}
                oPreSaveData["DeletedRowIds"],                    // {5}
                Newtonsoft.Json.JsonConvert.SerializeObject(oPreProcessedEntity) // {6}
            );

            /* Merge into save block */
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);
            ApiLogService.writeApiLog(LogType.Debug, "saveOtcInwardEntityGraphByOrm() 02",
                String.Format("About to exec SQL generated block: \n{0}", sSaveBlock));
            /* Execute */
            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);
            /* Fetch saved data */
            oRetValue = getEntityGraph(oPreProcessedEntity.OtcinwardHead.RowId);
            ApiLogService.writeApiLog(LogType.Debug, "saveOtcInwardEntityGraphByOrm() 03",
                String.Format("Save Done. Row Id is {0}", oRetValue.OtcinwardHead.RowId));
            return oRetValue;
        }

        public static ApiOutputWrap getOTCLRList(string sInputData, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();

            SqlDataReader oSqlReader = null!;
            List<object> aDataObjects = new List<object>();
            List<LRList> aLRList = new List<LRList>();

            try
            {
                // ✅ Parse input JSON
                dynamic oInput = JsonConvert.DeserializeObject<dynamic>(sInputData);

                int nTopRows = oInput?.nTopRows != null ? (int)oInput.nTopRows : 100;
                string sUserSearchText = oInput?.sUserSearchText != null ? (string)oInput.sUserSearchText : "";
                string sExcludeRowIds = oInput?.sExcludeRowIds != null ? (string)oInput.sExcludeRowIds : "";
                int? nLRRowId = oInput?.nLRRowId != null ? (int?)oInput.nLRRowId : null;
                int? nInwardId = oInput?.nInwardId != null ? (int?)oInput.nInwardId : null;

                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_SelectLR_OTCViewList", oSqlConn))
                {
                    oSqlCmd.CommandType = CommandType.StoredProcedure;

                    oSqlCmd.Parameters.AddWithValue("@nTopRows", nTopRows);
                    oSqlCmd.Parameters.AddWithValue("@sUserSearchText", sUserSearchText);
                    oSqlCmd.Parameters.AddWithValue("@sExcludeRowIds", sExcludeRowIds);
                    oSqlCmd.Parameters.AddWithValue("@nLRRowId",
                        nLRRowId.HasValue ? nLRRowId.Value : DBNull.Value);
                    oSqlCmd.Parameters.AddWithValue("@nInwardId",
                        nInwardId.HasValue ? nInwardId.Value : DBNull.Value);

                    oSqlConn.Open();
                    oSqlReader = oSqlCmd.ExecuteReader();

                    // ✅ ORM mapping
                    aDataObjects = RafaiWFOrmImplementation.getSqlToObject(
                        typeof(LRList),
                        typeof(LRList).GetProperties(),
                        oSqlReader
                    );
                }

                foreach (LRList oItem in aDataObjects.Cast<LRList>())
                {
                    oItem.DataState ??= new DataState();
                    oItem.DataState.DBAction = DBActionState.Create;

                    aLRList.Add(oItem);
                }

                // ✅ IMPORTANT: packet name must match frontend
                oRetData.Add("LRList", JsonConvert.SerializeObject(aLRList));

                oRetResponse = new ApiOutputWrap()
                {
                    Result = 1,
                    ErrorMsg = "",
                    DataOutPackets = oRetData
                };
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog(
                    "Exception in getOTCLRList()", oException
                );

                oRetResponse = new ApiOutputWrap()
                {
                    Result = -1,
                    ErrorMsg = oException.Message,
                    DataOutPackets = new Dictionary<string, string>()
                };
            }

            return oRetResponse;
        }

    }
    
}
