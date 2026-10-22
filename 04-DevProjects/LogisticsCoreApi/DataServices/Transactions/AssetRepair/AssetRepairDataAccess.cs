using System;
using System.Collections.Generic;
using System.Data;
using Microsoft.Data.SqlClient;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.DocketTATModel;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.AssetAllocation;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Poc;
using LogisticsCoreApi.DataServices.Domain;
using LogisticsCoreApi.DataServices.Tools;
using LogisticsCoreApi.DomainDesign;
using Newtonsoft.Json;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.CoreDesign;
using RafaiWFCore.DataModel.Utility;
using RafaiWFCore.Utility;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Design;
using RafaiWFOrm.RafaiWFOrm.Implementation;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.AssetRepair;

namespace LogisticsCoreApi.DataServices.Transactions.AssetRepair
{
   public class AssetRepairDataAccess
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int oEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);
            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            RepairIssueEntity oEntity = new RepairIssueEntity();
            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oEntity = getEntityGraph(oEntityRowId);

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
            oRetValue.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDetailEmptyRecord()));
            return oRetValue;
        }
        private static RepairIssueDeatils getDetailEmptyRecord()
        {
            RepairIssueDeatils oRetValue = new RepairIssueDeatils();
            oRetValue = (RepairIssueDeatils)RafaiWFOrmImplementation.getNewDataObject(typeof(RepairIssueDeatils));
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }
        public static ApiOutputWrap getEntityGraph(string oEntityRowId, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            int nEntityRowId;

            try
            {
                int.TryParse(oEntityRowId, out nEntityRowId);
                RepairIssueEntity oEntity = getEntityGraph(nEntityRowId);
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }
            catch (Exception oException)
            {
                string oErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "* Asset Repair saveEntityGraphMain() Exception Info *", oException.Message);
                oRetData.Add("StatusMsg", String.Format(oErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = oErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("Asset Repair saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }
        private static RepairIssueEntity getEntityGraph(int oEntityRowId)
        {
            RepairIssueEntity oEntity = new RepairIssueEntity();
            List<object> oDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;

            try
            {
                if (oEntityRowId < 0)
                {
                    oEntity.repairIssueHead = (RepairIssueHead)RafaiWFOrmImplementation.getNewDataObject(typeof(RepairIssueHead));
                    //oEntity.repairIssueHead.RepairIssueDate = DateTime.Now;
                    oEntity.repairIssueHead.DataState.DBAction = DBActionState.Create;
                    oEntity.repairIssueDeatils = new List<RepairIssueDeatils>();
                }

                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand userSqlCmd = new SqlCommand("lgt_sp_getEntityGraphAssetRepair", oSqlConn))
                        {
                            userSqlCmd.CommandType = CommandType.StoredProcedure;
                            userSqlCmd.Parameters.AddWithValue("@nEntityRowId", oEntityRowId);
                            oSqlConn.Open();
                            oSqlReader = userSqlCmd.ExecuteReader();
                            oDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(RepairIssueHead), typeof(RepairIssueHead).GetProperties(), oSqlReader);

                            if (oDataObjects.Count > 0)
                            {
                                oEntity.repairIssueHead = (RepairIssueHead)oDataObjects[0];

                                oEntity.repairIssueHead.DataState.DBAction = DBActionState.Update;
                                oSqlReader.NextResult();
                                oDataObjects = new List<object>();
                                oDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(RepairIssueDeatils), typeof(RepairIssueDeatils).GetProperties(), oSqlReader);
                                oEntity.repairIssueDeatils = oDataObjects.Cast<RepairIssueDeatils>().ToList();
                                oEntity.repairIssueDeatils.ForEach(det => det.DataState.DBAction = DBActionState.Update);
                            }
                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception  in Asset Repair getEntityGraph()", oException);
            }

            //   ApiLogService.writeApiLog(LogType.Debug, "getEntityGraph() 01", JsonConvert.SerializeObject(oEntity));

            return oEntity;
        }
        public static ApiOutputWrap saveEntityGraphMain(string oEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();
            RepairIssueEntity? oEntryEntity = null;
            RepairIssueEntity? oSavedEntity = null;
            string oStatusMsg = "";
            Boolean lIsNewEntry = false;

            try
            {
                oEntryEntity = JsonConvert.DeserializeObject<RepairIssueEntity>(oEntryEntityGraph);
                lIsNewEntry = (oEntryEntity.repairIssueHead.DataState.DBAction == DBActionState.Create) ? true : false;

                oRetResponse = managePreSaveValidations(oEntryEntity, lIsNewEntry, oCoreSessionData);

                if (oRetResponse.Result == 1)
                {
                    oStatusMsg = (oEntryEntity.repairIssueHead.DataState.DBAction == DBActionState.Create) ?
                        "New Asset Repair Entry created successfully with Issue No. as '{0}'." : "Existing Asset Repair with Name '{0}' updated successfully.";

                    oPreSaveData = managePreSaveData(oEntryEntity!, oCoreSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oEntryEntity!, oPreSaveData, oCoreSessionData);
                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.repairIssueHead.RowId));
                    //oRetData.Add("DocEntityId", oSavedEntity.repairIssueHead.IssueNo!);
                    oRetData.Add("StatusMsg", String.Format(oStatusMsg, oSavedEntity.repairIssueHead.RepairIssueNo!));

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
                else
                {
                    oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = oRetResponse.ErrorMsg, DataOutPackets = oRetData };
                }

            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "* Asset Repair saveEntityGraphMain() Exception Info *", oException.Message);
                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("Asset Repair saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }
        private static ApiOutputWrap managePreSaveValidations(RepairIssueEntity oEntryEntity, Boolean lIsNewEntity, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oParms = new Dictionary<string, string>();
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };

            if ((lIsNewEntity))
            {

            }
            else
            {
                ApiLogService.writeApiLog(LogType.Debug, "managePreSaveValidations() 01 Edit mode", "Docket managePreSaveValidations edit mode");
            }

            return oRetResponse;
        }
        private static Dictionary<string, string> managePreSaveData(RepairIssueEntity oEntryEntity, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            RepairIssueHead oIssueHead = oEntryEntity.repairIssueHead!;

            List<string> oAddedRowIds = new List<string>();
            List<string> oDeletedRowIds = new List<string>();

            if (oIssueHead.DataState.DBAction == DBActionState.Create)
            {

            }

            foreach (RepairIssueDeatils oDetail in oEntryEntity.repairIssueDeatils)
            {
                if (oDetail.DataState.DBAction == DBActionState.Create)
                {
                    oAddedRowIds.Add(oDetail.RowId.ToString());
                }
                else if (oDetail.DataState.DBAction == DBActionState.Delete)
                {
                    oDeletedRowIds.Add(oDetail.RowId.ToString());
                }
            }

            string AddedIssueRowIds = string.Join(",", oAddedRowIds.ToArray());
            string DeletedIssueRowIds = string.Join(",", oDeletedRowIds.ToArray());
            oRetValues.Add("AddedRowIds", AddedIssueRowIds);
            oRetValues.Add("DeletedRowIds", DeletedIssueRowIds);
            return oRetValues;
        }
        private static RepairIssueEntity saveEntityGraphByOrm(RepairIssueEntity oPreProcessedEntity, Dictionary<string, string> oPreSaveData, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();

            oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            Boolean lIsNewEntry = (oPreProcessedEntity.repairIssueHead.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);


            string oSaveSql = "", oPostSaveSql = "";
            string oSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "Asset Repair Save Block");

            object[] oTableObjects = { };
            RepairIssueEntity oRetValue = new RepairIssueEntity();

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 01", String.Format("Saved Begin. Asset Repair Entry mode is '{0}'", oPreProcessedEntity.repairIssueHead.DataState.DBAction));

            oSaveBlock = oSaveBlock.Replace("%SAVE-BLOCK-ID%", "Asset Repair Save Block");
            oSaveBlock = oSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            oSaveBlock = oSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");
            oPostSaveSql = @"
             exec lgt_sp_postSaveAssetRepair 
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
                oPreProcessedEntity.repairIssueHead.RepairIssueNo = Path.GetRandomFileName().Replace(".", "");
                oPreProcessedEntity.repairIssueHead.CreateDate = DateTime.UtcNow;
            }
            else
            {
                oPreProcessedEntity.repairIssueHead.UpdateDate = DateTime.UtcNow;
            }

            oTableObjects = new List<RepairIssueHead>() { oPreProcessedEntity.repairIssueHead! }.ToArray();
            oSaveSqls.Add("repairIssueHead",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(RepairIssueHead)),
                        oTableObjects,
                        typeof(RepairIssueHead).GetProperties(), -1)
                    );
            oTableObjects = oPreProcessedEntity.repairIssueDeatils.ToArray();
            oSaveSqls.Add("repairIssueDeatils",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(RepairIssueDeatils)),
                        oTableObjects,
                        typeof(RepairIssueDeatils).GetProperties(), oPreProcessedEntity.repairIssueHead.RowId)
                    );

            oSaveSql = oSaveSql + oSaveSqls["repairIssueHead"].DeleteSql;
            oSaveSql = oSaveSql + oSaveSqls["repairIssueHead"].InsertSql;
            oSaveSql = oSaveSql + oSaveSqls["repairIssueHead"].UpdateSql;
            oSaveSql = oSaveSql + oSaveSqls["repairIssueDeatils"].DeleteSql;
            oSaveSql = oSaveSql + oSaveSqls["repairIssueDeatils"].InsertSql;
            oSaveSql = oSaveSql + oSaveSqls["repairIssueDeatils"].UpdateSql;


            oPostSaveSql = String.Format(oPostSaveSql,
                    oPreProcessedEntity.repairIssueHead.RowId, (lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,

                    oPreSaveData["AddedRowIds"], oPreSaveData["DeletedRowIds"],
                    JsonConvert.SerializeObject(oPreProcessedEntity)
                );

            oSaveBlock = oSaveBlock.Replace("%CUSTOM-POST-SQL%", oPostSaveSql);
            oSaveBlock = oSaveBlock.Replace("%SAVE-SQL%", oSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", oSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref oSaveBlock);
            oRetValue = getEntityGraph(oPreProcessedEntity.repairIssueHead.RowId);

            //ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 03", String.Format("Save Done. Row Id, Issue Head Id are {0} {1}", oRetValue.repairIssueHead.RowId, oRetValue.repairIssueHead.RowId));
            ApiLogService.writeApiLog(LogType.Debug, "savePurchaseOrderEntityGraphByOrm() 03", String.Format("Save Done"));

            return oRetValue;
        }

    }
}
