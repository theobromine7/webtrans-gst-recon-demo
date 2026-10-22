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

namespace LogisticsCoreApi.DataServices.Transactions.AssetAllocation
{
    public class AssetAllocationDataAccess
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int oEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);
            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            IssueEntity oEntity = new IssueEntity();
            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oEntity = getEntityGraph(oEntityRowId);
            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
            oRetValue.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDetailEmptyRecord()));
            return oRetValue;
        }
        private static IssueDeatils getDetailEmptyRecord()
        {
            IssueDeatils oRetValue = new IssueDeatils();
            oRetValue = (IssueDeatils)RafaiWFOrmImplementation.getNewDataObject(typeof(IssueDeatils));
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
                IssueEntity oEntity = getEntityGraph(nEntityRowId);
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }
            catch (Exception oException)
            {
                string oErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "* Asset Allocation saveEntityGraphMain() Exception Info *", oException.Message);
                oRetData.Add("StatusMsg", String.Format(oErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = oErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("Asset Allocation saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }
        private static IssueEntity getEntityGraph(int oEntityRowId)
        {
            IssueEntity oEntity = new IssueEntity();
            List<object> oDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;

            try
            {
                if (oEntityRowId < 0)
                {
                    oEntity.issueHead = (IssueHead)RafaiWFOrmImplementation.getNewDataObject(typeof(IssueHead));
                   // oEntity.issueHead.IssueDate = DateTime.Now;
                    oEntity.issueHead.DataState.DBAction = DBActionState.Create;
                    oEntity.issueDeatils = new List<IssueDeatils>();
                }

                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand userSqlCmd = new SqlCommand("lgt_sp_getEntityGraphAssetAllocation", oSqlConn))
                        {
                            userSqlCmd.CommandType = CommandType.StoredProcedure;
                            userSqlCmd.Parameters.AddWithValue("@nEntityRowId", oEntityRowId);
                            oSqlConn.Open();
                            oSqlReader = userSqlCmd.ExecuteReader();
                            oDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(IssueHead), typeof(IssueHead).GetProperties(), oSqlReader);

                            if (oDataObjects.Count > 0)
                            {
                                oEntity.issueHead = (IssueHead)oDataObjects[0];

                                oEntity.issueHead.DataState.DBAction = DBActionState.Update;
                                oSqlReader.NextResult();
                                oDataObjects = new List<object>();
                                oDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(IssueDeatils), typeof(IssueDeatils).GetProperties(), oSqlReader);
                                oEntity.issueDeatils = oDataObjects.Cast<IssueDeatils>().ToList();
                                oEntity.issueDeatils.ForEach(det => det.DataState.DBAction = DBActionState.Update);
                            }
                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getEntityGraph()", oException);
            }

         //   ApiLogService.writeApiLog(LogType.Debug, "getEntityGraph() 01", JsonConvert.SerializeObject(oEntity));

            return oEntity;
        }
        public static ApiOutputWrap saveEntityGraphMain(string oEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();
            IssueEntity? oEntryEntity = null;
            IssueEntity? oSavedEntity = null;
            string oStatusMsg = "";
            Boolean lIsNewEntry = false;

            try
            {
                oEntryEntity = JsonConvert.DeserializeObject<IssueEntity>(oEntryEntityGraph);
                lIsNewEntry = (oEntryEntity.issueHead.DataState.DBAction == DBActionState.Create) ? true : false;

                oRetResponse = managePreSaveValidations(oEntryEntity, lIsNewEntry, oCoreSessionData);

                if (oRetResponse.Result == 1)
                {
                    oStatusMsg = (oEntryEntity.issueHead.DataState.DBAction == DBActionState.Create) ?
                        "New Asset Allocation Entry created successfully with Allocation Id as '{0}'." : "Existing Asset Allocation with Name '{0}' updated successfully.";

                    oPreSaveData = managePreSaveData(oEntryEntity!, oCoreSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oEntryEntity!, oPreSaveData, oCoreSessionData);
                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.issueHead.RowId));
                    //oRetData.Add("DocEntityId", oSavedEntity.issueHead.IssueNo!);
                    oRetData.Add("StatusMsg", String.Format(oStatusMsg, oSavedEntity.issueHead.IssueNo!));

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
                ApiLogService.writeApiLog(LogType.Debug, "* Asset Allocation saveEntityGraphMain() Exception Info *", oException.Message);
                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("Asset Allocation saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }
        private static ApiOutputWrap managePreSaveValidations(IssueEntity oEntryEntity, Boolean lIsNewEntity, CoreSessionData oCoreSessionData)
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
        private static Dictionary<string, string> managePreSaveData(IssueEntity oEntryEntity, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            IssueHead oIssueHead = oEntryEntity.issueHead!;

            List<string> oAddedRowIds = new List<string>();
            List<string> oDeletedRowIds = new List<string>();

            if (oIssueHead.DataState.DBAction == DBActionState.Create)
            {

            }

            foreach (IssueDeatils oDetail in oEntryEntity.issueDeatils)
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
        private static IssueEntity saveEntityGraphByOrm(IssueEntity oPreProcessedEntity, Dictionary<string, string> oPreSaveData, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();

            oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            Boolean lIsNewEntry = (oPreProcessedEntity.issueHead.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);

            string oSaveSql = "", oPostSaveSql = "";
            string oSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "Asset Allocation Save Block");

            object[] oTableObjects = { };
            IssueEntity oRetValue = new IssueEntity();

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 01", String.Format("Saved Begin. Asset Allocation Entry mode is '{0}'", oPreProcessedEntity.issueHead.DataState.DBAction));

            oSaveBlock = oSaveBlock.Replace("%SAVE-BLOCK-ID%", "Asset Allocation Save Block");
            oSaveBlock = oSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            oSaveBlock = oSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");
            oPostSaveSql = @"
             exec lgt_sp_postSaveAssetAllocation 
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
                  oPreProcessedEntity.issueHead.IssueNo = Path.GetRandomFileName().Replace(".", "");
            }
            else
            {
               
            }

            oTableObjects = new List<IssueHead>() { oPreProcessedEntity.issueHead! }.ToArray();
            oSaveSqls.Add("issueHead",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(IssueHead)),
                        oTableObjects,
                        typeof(IssueHead).GetProperties(), -1)
                    );
            oTableObjects = oPreProcessedEntity.issueDeatils.ToArray();
            oSaveSqls.Add("issueDeatils",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(IssueDeatils)),
                        oTableObjects,
                        typeof(IssueDeatils).GetProperties(), oPreProcessedEntity.issueHead.RowId)
                    );

            oSaveSql = oSaveSql + oSaveSqls["issueHead"].DeleteSql;
            oSaveSql = oSaveSql + oSaveSqls["issueHead"].InsertSql;
            oSaveSql = oSaveSql + oSaveSqls["issueHead"].UpdateSql;
            oSaveSql = oSaveSql + oSaveSqls["issueDeatils"].DeleteSql;
            oSaveSql = oSaveSql + oSaveSqls["issueDeatils"].InsertSql;
            oSaveSql = oSaveSql + oSaveSqls["issueDeatils"].UpdateSql;


            oPostSaveSql = String.Format(oPostSaveSql,
                    oPreProcessedEntity.issueHead.RowId, (lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,

                    oPreSaveData["AddedRowIds"], oPreSaveData["DeletedRowIds"],
                    JsonConvert.SerializeObject(oPreProcessedEntity)
                );

            oSaveBlock = oSaveBlock.Replace("%CUSTOM-POST-SQL%", oPostSaveSql);
            oSaveBlock = oSaveBlock.Replace("%SAVE-SQL%", oSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", oSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref oSaveBlock);
            oRetValue = getEntityGraph(oPreProcessedEntity.issueHead.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 03", String.Format("Save Done. Row Id, Issue Head Id are {0} {1}", oRetValue.issueHead.RowId, oRetValue.issueHead.RowId));

            return oRetValue;
        }
    }
}
