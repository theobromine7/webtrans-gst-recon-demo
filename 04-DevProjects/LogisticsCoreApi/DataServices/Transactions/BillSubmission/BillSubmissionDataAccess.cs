using System;
using System.Collections.Generic;
using System.Data;
using Microsoft.Data.SqlClient;
using System.Linq;
using Newtonsoft.Json;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.BillSubmission;

using RafaiWFCore.ApiLogger;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Design;
using RafaiWFOrm.RafaiWFOrm.Implementation;
using RafaiWFCore.BaseDataServices;
using LogisticsCoreApi.DomainDesign;
using RafaiWFCore.CoreDesign;
using RafaiWFCore.DataModel.Utility;
using RafaiWFCore.Utility;
using LogisticsCoreApi.DataServices.Domain;

namespace LogisticsCoreApi.DataServices.Transactions.BillSubmission
{
    public class BillSubmissionDataAccess
    {
        public static Dictionary<string, string> getEntryPageData(
            Dictionary<string, string> oPageDataSpec,
            CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = new();
            BillSubmissionEntity oBillEntity = new();

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oBillEntity = getEntityGraph(nEntityRowId);

            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oBillEntity));
            oRetValue.Add("BillSubmissionDetailEmptyRecord", JsonConvert.SerializeObject(GetBillSubmissionDetailEmptyRecord()));

            return oRetValue;
        }

        private static BillSubmissionDetail GetBillSubmissionDetailEmptyRecord()
        {
            var oRetValue = (BillSubmissionDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(BillSubmissionDetail));
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }

        public static ApiOutputWrap getEntityGraph(string sEntityRowId, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new();
            Dictionary<string, string> oRetData = new();
            int nEntityRowId;

            try
            {
                int.TryParse(sEntityRowId, out nEntityRowId);

                BillSubmissionEntity oEntity = getEntityGraph(nEntityRowId);
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "* BillSubmission getEntityGraph() Exception *", sErrorMsg);

                oRetData.Add("StatusMsg", sErrorMsg);
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("BillSubmission getEntityGraph()", oException);
            }

            return oRetResponse;
        }

        private static BillSubmissionEntity getEntityGraph(int nEntityRowId)
        {
            BillSubmissionEntity oBillEntity = new();
            List<object> aDataObjects = new();
            SqlDataReader oSqlReader = null!;

            try
            {
                if (nEntityRowId < 0)
                {
                    oBillEntity.BillSubmissionHead = (BillSubmissionHead)RafaiWFOrmImplementation.getNewDataObject(typeof(BillSubmissionHead));
                    oBillEntity.BillSubmissionHead.BillSubmissionDate = DateTime.UtcNow;
                    oBillEntity.BillSubmissionHead.DataState.DBAction = DBActionState.Create;

                    oBillEntity.BillSubmissionDetails = new List<BillSubmissionDetail>();
                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getBillSubmissionEntityGraph", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();

                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(
                                typeof(BillSubmissionHead),
                                typeof(BillSubmissionHead).GetProperties(),
                                oSqlReader
                            );

                            if (aDataObjects.Count > 0)
                            {
                                oBillEntity.BillSubmissionHead = (BillSubmissionHead)aDataObjects[0];
                                oBillEntity.BillSubmissionHead.DataState.DBAction = DBActionState.Update;
                            }

                            oSqlReader.NextResult();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(
                                typeof(BillSubmissionDetail),
                                typeof(BillSubmissionDetail).GetProperties(),
                                oSqlReader
                            );

                            oBillEntity.BillSubmissionDetails = aDataObjects.Cast<BillSubmissionDetail>().ToList();
                            oBillEntity.BillSubmissionDetails.ForEach(r => r.DataState.DBAction = DBActionState.Update);
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                ApiLogService.writeExceptionApiLog("BillSubmissionDataAccess.getEntityGraph()", ex);
            }

            return oBillEntity;
        }

        public static ApiOutputWrap saveEntityGraphMain(string sBillEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new();
            Dictionary<string, string> oRetData = new();

            BillSubmissionEntity? oUserEntryEntity = null;
            BillSubmissionEntity? oSavedEntity = null;
            string sStatusMsg = "";

            LogisticSessionData oLogisticSessionData = new();
            bool lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<BillSubmissionEntity>(sBillEntityGraph);
                lIsNewEntry = (oUserEntryEntity.BillSubmissionHead.DataState.DBAction == DBActionState.Create);

                oSavedEntity = SaveEntityGraphByOrm(oUserEntryEntity, oCoreSessionData);

                sStatusMsg = lIsNewEntry
                    ? "New Bill Submission entry created successfully."
                    : "Existing Bill Submission entry updated successfully.";

                oRetData.Add("DocRowId", $"{oSavedEntity.BillSubmissionHead.RowId}");
                oRetData.Add("StatusMsg", sStatusMsg);

                if (lIsNewEntry)
                    oRetData.Add("DataEntity", JsonConvert.SerializeObject(getEntityGraph(-1)));
                else
                    oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedEntity));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }
            catch (Exception ex)
            {
                string sErrorMsg = ex.Message;
                ApiLogService.writeApiLog(LogType.Debug, "* Bill Submission Save Exception *", sErrorMsg);

                oRetData.Add("StatusMsg", sErrorMsg);
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("BillSubmissionService.SaveEntityGraph()", ex);
            }

            return oRetResponse;
        }

        private static BillSubmissionEntity SaveEntityGraphByOrm(BillSubmissionEntity entity, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            bool lIsNewEntry = (entity.BillSubmissionHead.DataState.DBAction == DBActionState.Create);

            string sSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "Bill Submission Save Block");

            object[] aTableObjects;

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            aTableObjects = new List<BillSubmissionHead>() { entity.BillSubmissionHead }.ToArray();
            oSaveSqls.Add("BillSubmissionHead",
                RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(BillSubmissionHead)),
                    aTableObjects,
                    typeof(BillSubmissionHead).GetProperties(),
                    -1));

            aTableObjects = entity.BillSubmissionDetails.ToArray();
            oSaveSqls.Add("BillSubmissionDetail",
                RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(BillSubmissionDetail)),
                    aTableObjects,
                    typeof(BillSubmissionDetail).GetProperties(),
                    entity.BillSubmissionHead.RowId));

            foreach (var kvp in oSaveSqls)
            {
                sSaveSql += kvp.Value.DeleteSql;
                sSaveSql += kvp.Value.InsertSql;
                sSaveSql += kvp.Value.UpdateSql;
            }

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "saveBillSubmissionEntityGraphByOrm", $"Executing SaveBlock: {sSaveBlock}");

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);

            return getEntityGraph(entity.BillSubmissionHead.RowId);
        }
    }
}
