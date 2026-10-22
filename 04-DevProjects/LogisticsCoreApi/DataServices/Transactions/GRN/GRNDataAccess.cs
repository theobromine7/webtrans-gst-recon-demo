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
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Gdm;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.Accounts;
using System.Reflection;
using Microsoft.AspNetCore.Http;
using Microsoft.SqlServer.Server;
using System.Globalization;
using Microsoft.AspNetCore.Components;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.GRN;
using System.Data.Entity.Core.Common.CommandTrees.ExpressionBuilder;

namespace LogisticsCoreApi.DataServices.Transactions.GRN
{

    public class GRNDataAccess
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            GRNEntity oEntity = new GRNEntity();

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oEntity = getEntityGraph(nEntityRowId);
            // oEntity.lhsDetails.Add(getDetailEmptyRecord());
            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
            oRetValue.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDetailEmptyRecord()));

            oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));

            return oRetValue;
        }


        private static GRNDetail getDetailEmptyRecord()
        {
            GRNDetail oRetValue = new GRNDetail();

            oRetValue = (GRNDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(GRNDetail));
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }


        private static GRNEntity getEntityGraph(int nEntityRowId)
        {
            GRNEntity oEntity = new GRNEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            DateTime now = DateTime.Now;
            try
            {
                if (nEntityRowId < 0)
                {
                    oEntity.grnHead = (GRNHead)RafaiWFOrmImplementation.getNewDataObject(typeof(GRNHead));
                    oEntity.grnHead.GRNDate = now;
                    oEntity.grnHead.BillDate = now;


                    oEntity.grnHead.DataState.DBAction = DBActionState.Create;
                    oEntity.grnDetails = new List<GRNDetail>();

                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getGRNEntityGraph", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(GRNHead), typeof(GRNHead).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {

                                oEntity.grnHead = (GRNHead)aDataObjects[0];
                                oEntity.grnHead.DataState.DBAction = DBActionState.Update;

                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(GRNDetail), typeof(GRNDetail).GetProperties(), oSqlReader);
                                oEntity.grnDetails = aDataObjects.Cast<GRNDetail>().ToList();
                                oEntity.grnDetails.ForEach(detail => detail.DataState.DBAction = DBActionState.Update);





                            }
                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getGRNEntityGraph()", oException);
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

                GRNEntity oEntity = getEntityGraph(nEntityRowId);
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

            GRNEntity? oUserEntryEntity = null;
            GRNEntity? oSavedEntity = null;
            string sStatusMsg = "";

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<GRNEntity>(sUserEntryEntityGraph);
                lIsNewEntry = (oUserEntryEntity.grnHead.DataState.DBAction == DBActionState.Create) ? true : false;


                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);

                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (oUserEntryEntity.grnHead.DataState.DBAction == DBActionState.Create) ?

                        "New GRN  Entry created successfully with ID as '{0}'." : "Existing GRN Entry with ID '{0}' Update successfully.";


                    oPreSaveData = managePreSaveData(oUserEntryEntity!, oLogisticSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);

                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.grnHead.RowId));
                    oRetData.Add("DocEntityId", oSavedEntity.grnHead.GRNNumber!);
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.grnHead.GRNNumber!));

                    //if (lIsNewEntry)
                    //{
                    //    oRetData.Add("DataEntity", JsonConvert.SerializeObject(getEntityGraph(-1)));
                    //}
                    //else
                    //{
                    //    oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedEntity));
                    //}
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


        private static ApiOutputWrap managePreSaveValidations(GRNEntity oUserEntryEntity, bool lIsNewEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oParms = new Dictionary<string, string>();
            ApiOutputWrap oRetResponse = new ApiOutputWrap()
            {
                Result = 1,
                ErrorMsg = "",
                DataOutPackets = new Dictionary<string, string>()
            };

            DateTime? poDate = oUserEntryEntity.grnHead.PoDate;
            DateTime grnDate = oUserEntryEntity.grnHead.GRNDate;
            DateTime billDate = oUserEntryEntity.grnHead.BillDate;

            if (poDate.HasValue && grnDate < poDate.Value)
            {
                oRetResponse.Result = -1;
                oRetResponse.ErrorMsg = "GRN Date should be greater than or equal to PO Date.";
                return oRetResponse;
            }

            //if (billDate < grnDate)
            //{
            //    oRetResponse.Result = -1;
            //    oRetResponse.ErrorMsg = "Bill Date should be greater than or equal to GRN Date.";
            //    return oRetResponse;
            //}



            // Use GRN date’s year for financial year validation
            DateTime fyStart = new DateTime(grnDate.Month >= 4 ? grnDate.Year : grnDate.Year - 1, 4, 1);
            DateTime fyEnd = fyStart.AddYears(1).AddDays(-1);

            if (billDate < fyStart || billDate > fyEnd)
            {
                oRetResponse.Result = -1;
                oRetResponse.ErrorMsg = "Bill Date should be within the same financial year as GRN Date.";
                return oRetResponse;
            }

            return oRetResponse;
        }

        private static Dictionary<string, string> managePreSaveData(GRNEntity oUserEntryEntity, LogisticSessionData oLogisticSessionData)

        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            GRNHead oGRNHead = oUserEntryEntity.grnHead!;
            double? dWeigtht = 0;
            string sAddedRowIds = "", sDeletedGcRowIds = "";

            List<string> aAddedRowIds = new List<string>(); List<string> aDeletedRowIds = new List<string>();



            // Update manual fields 1st create specific 
            if (oGRNHead.DataState.DBAction == DBActionState.Create)
            {
                // Pradeep 12-Jan-2024 Now one time script will migrate all branches at go live
                // migrateBranchToNewGdmIdScheme(oLogisticSessionData); 

                //oReceiptHead.BillRecForBranch.Code = oLogisticSessionData.LoginBranch.Code;



            }

            foreach (GRNDetail oDetail in oUserEntryEntity.grnDetails)
            {
                if (oDetail.DataState.DBAction == DBActionState.Create)
                {
                    aAddedRowIds.Add(oDetail.RowId.ToString());
                }
                else if (oDetail.DataState.DBAction == DBActionState.Delete)
                {
                    //aDeletedRowIds.Add(oDetail.RowId.Code.ToString());
                }


            }

            string sAddedGdmRowIds = string.Join(",", aAddedRowIds.ToArray());
            string sDeletedGdmRowIds = string.Join(",", aDeletedRowIds.ToArray());

            oRetValues.Add("AddedRowIds", sAddedGdmRowIds);
            oRetValues.Add("DeletedRowIds", sDeletedGdmRowIds);


            return oRetValues;
        }


        private static GRNEntity saveEntityGraphByOrm(GRNEntity oPreProcessedEntity, Dictionary<string, string> oPreSaveData, LogisticSessionData oLogisticSessionData)
        {


            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewEntry = (oPreProcessedEntity.grnHead.DataState.DBAction == DBActionState.Create) ? true : false;


            //string sFinancialYear = "25";
            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);
            //string sFinancialYear = "2024-2025";
            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "GRN Save Block");

            object[] aTableObjects = { };
            GRNEntity oRetValue = new GRNEntity();

            ApiLogService.writeApiLog(LogType.Debug, "savepocEntityGraphByOrm() 01", String.Format("Saved Begin. GRN Entry mode is '{0}'", oPreProcessedEntity.grnHead.DataState.DBAction));

            /* Name the save block for expection error handling, declare and pre not needed in BillReceipt */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "GRN Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            sPostSaveSql = @"
                    exec lgt_sp_postSaveGRNEntity
                        @nRowId = {0},
                        @lIsNewEntry = {1},
                        @nLoginBranchRowId = {2},
                        @sFinancialYear = '{3}',   
                        @sAddedRowIds = '{4}', 
                        @sDeletedRowIds = '{5}',
                        @sJsonEntity ='{6}'";


            if (lIsNewEntry)
            {
                oPreProcessedEntity.grnHead.GRNNumber = Path.GetRandomFileName().Replace(".", "");
            }
            aTableObjects = new List<GRNHead>() { oPreProcessedEntity.grnHead! }.ToArray();
            oSaveSqls.Add("GRNHead",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(GRNHead)),
                        aTableObjects,
                        typeof(GRNHead).GetProperties(), -1)
                    );

            aTableObjects = oPreProcessedEntity.grnDetails.ToArray();
            oSaveSqls.Add("GRNDetail",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(GRNDetail)),
                        aTableObjects,
                        typeof(GRNDetail).GetProperties(), oPreProcessedEntity.grnHead.RowId)
                    );


            sSaveSql = sSaveSql + oSaveSqls["GRNHead"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["GRNHead"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["GRNHead"].UpdateSql;


            sSaveSql = sSaveSql + oSaveSqls["GRNDetail"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["GRNDetail"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["GRNDetail"].UpdateSql;

            sPostSaveSql = String.Format(sPostSaveSql,
                    oPreProcessedEntity.grnHead.RowId, (lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    oPreSaveData["AddedRowIds"], oPreSaveData["DeletedRowIds"],
                    JsonConvert.SerializeObject(oPreProcessedEntity)
                );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "savepocEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);
            oRetValue = getEntityGraph(oPreProcessedEntity.grnHead.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "savepocEntityGraphByOrm() 03", String.Format("Save Done. Row Id, BillReceipt Id are {0} {1}", oRetValue.grnHead.RowId, oRetValue.grnHead));

            return oRetValue;
        }





        public static ApiOutputWrap getPoDetailsForGrn(string sInputData, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();

            SqlDataReader oSqlReader = null!;
            List<object> aDataObjects = new List<object>();
            List<GRNDetail> aGrnDetails = new List<GRNDetail>();

            try
            {
                // ✅ Parse input JSON safely
                dynamic oInput = JsonConvert.DeserializeObject<dynamic>(sInputData);

                int nTopRows = oInput?.nTopRows != null ? (int)oInput.nTopRows : 200;
                string sUserSearchText = oInput?.sUserSearchText != null ? (string)oInput.sUserSearchText : "";
                string sExcludeRowIds = oInput?.sExcludeRowIds != null ? (string)oInput.sExcludeRowIds : "";
                int? nPoHeadRowId = oInput?.nPoHeadRowId != null ? (int?)oInput.nPoHeadRowId : null;

                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_SelectPoNumberforGrn", oSqlConn))
                {
                    oSqlCmd.CommandType = CommandType.StoredProcedure;

                    oSqlCmd.Parameters.AddWithValue("@nTopRows", nTopRows);
                    oSqlCmd.Parameters.AddWithValue("@sUserSearchText", sUserSearchText);
                    oSqlCmd.Parameters.AddWithValue("@sExcludeRowIds", sExcludeRowIds);
                    oSqlCmd.Parameters.AddWithValue("@nPoHeadRowId",
                        nPoHeadRowId.HasValue ? nPoHeadRowId.Value : DBNull.Value);

                    oSqlConn.Open();
                    oSqlReader = oSqlCmd.ExecuteReader();

                    // ✅ ORM mapping
                    aDataObjects = RafaiWFOrmImplementation.getSqlToObject(
                        typeof(GRNDetail),
                        typeof(GRNDetail).GetProperties(),
                        oSqlReader
                    );
                }

                foreach (GRNDetail oDetail in aDataObjects.Cast<GRNDetail>())
                {
                    // ✅ Ensure DataState exists
                    oDetail.DataState ??= new DataState();
                    oDetail.DataState.DBAction = DBActionState.Create;

                    aGrnDetails.Add(oDetail);
                }

                // ✅ Return packet name EXACTLY as frontend expects
                oRetData.Add("PoDetails", JsonConvert.SerializeObject(aGrnDetails));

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
                    "Exception in getPoDetailsForGrn()", oException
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
