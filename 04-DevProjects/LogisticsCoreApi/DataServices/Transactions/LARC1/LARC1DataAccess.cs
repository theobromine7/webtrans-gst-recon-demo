using System;
using System.Collections.Generic;
using System.Data;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.LAR;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.LARC1;
using LogisticsCoreApi.DataServices.Domain;
using LogisticsCoreApi.DomainDesign;
using Newtonsoft.Json;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.CoreDesign;
using RafaiWFCore.DataModel.Utility;
using RafaiWFCore.Utility;
using Microsoft.Data.SqlClient;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Design;
using RafaiWFOrm.RafaiWFOrm.Implementation;

namespace LogisticsCoreApi.DataServices.Transactions.LARC1
{
    public  class LARC1DataAccess
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oLogisticSessionData)
        {
            Dictionary<string, string> larRetValue = new Dictionary<string, string>();
            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int larEntityRowId = Int32.Parse(oPageDataSpec["LarEntityRowId"]);
            int lhsEntityRowId = Int32.Parse(oPageDataSpec["LhsEntityRowId"]);
            Dictionary<string, List<AppDropdownListElement>> larDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            LARCDataEntity larEntity = new LARCDataEntity();
            larDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            larEntity = getEntityGraph(larEntityRowId, lhsEntityRowId);
            larRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            larRetValue.Add("DropdownList", JsonConvert.SerializeObject(larDropdownListdata));
            larRetValue.Add("DataEntity", JsonConvert.SerializeObject(larEntity));
            larRetValue.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDetailEmptyRecord()));

            return larRetValue;
        }
        private static LarDetail getDetailEmptyRecord()
        {
            LarDetail larRetValue = new LarDetail();
            //larRetValue.GowdownBranch = new ObjectReference();
            //larRetValue.DelayunloadReasonMst = new ObjectReference();
            //larRetValue.OnTimeDeliveryFailReasonMst = new ObjectReference();
            //larRetValue.UnloadNotOKReasonMst = new ObjectReference();
            //larRetValue.LrNumber = new ObjectReference();
            larRetValue.DataState.DBAction = DBActionState.Create;
            return larRetValue;
        }
        public static ApiOutputWrap getEntityGraph(string larEntityRowId, string lhsEntityRowId, CoreSessionData oLogisticSessionData)
        {
            ApiOutputWrap larRetResponse = new ApiOutputWrap();
            Dictionary<string, string> larRetData = new Dictionary<string, string>();
            int nLarEntityRowId;
            int nLhsEntityRowId;

            try
            {
                int.TryParse(larEntityRowId, out nLarEntityRowId);
                int.TryParse(lhsEntityRowId, out nLhsEntityRowId);
                LARCDataEntity larEntity = getEntityGraph(nLarEntityRowId, nLhsEntityRowId);
                larRetData.Add("DataEntity", JsonConvert.SerializeObject(larEntity));
                larRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = larRetData };
            }

            catch (Exception oException)
            {
                string larErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "* LAR saveEntityGraphMain() Exception Info *", oException.Message);

                larRetData.Add("StatusMsg", String.Format(larErrorMsg + " '{0}'", oException.Message));
                larRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = larErrorMsg, DataOutPackets = larRetData };
                ApiLogService.writeExceptionApiLog("LAR saveEntityGraphMain()", oException);
            }
            return larRetResponse;
        }
        private static LARCDataEntity getEntityGraph(int larEntityRowId, int lhsEntityRowId)
        {
            LARCDataEntity larEntity = new LARCDataEntity();
            List<object> larDataObjects = new List<object>();
            SqlDataReader larSqlReader = null!;

            try
            {
                if (lhsEntityRowId < 0 && larEntityRowId < 0)
                {
                    larEntity.larhead = (LarCHead)RafaiWFOrmImplementation.getNewDataObject(typeof(LarCHead));
                    //larEntity.larHead.CreateDate = DateTime.Now;
                    //larEntity.larHead.DataState.DBAction = DBActionState.Create;
                    larEntity.lardetails = new List<LarCDetail>();
                }
                else
                {

                    using (SqlConnection larSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand larSqlCmd = new SqlCommand("lgt_sp_getEntityGraphLar", larSqlConn))
                        {
                            larSqlCmd.CommandType = CommandType.StoredProcedure;
                            larSqlCmd.Parameters.AddWithValue("@nLarEntityRowId", larEntityRowId);
                            larSqlCmd.Parameters.AddWithValue("@nLhsEntityRowId", lhsEntityRowId);
                            larSqlConn.Open();
                            larSqlReader = larSqlCmd.ExecuteReader();
                            larDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LarCHead), typeof(LarCHead).GetProperties(), larSqlReader);

                            if (larDataObjects.Count > 0)
                            {
                                larEntity.larhead = (LarCHead)larDataObjects[0];

                                if (larEntityRowId > 0)
                                {
                                    larEntity.larhead.DataState.DBAction = DBActionState.Update;
                                    larSqlReader.NextResult();
                                    larDataObjects = new List<object>();
                                    larDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LarCDetail), typeof(LarCDetail).GetProperties(), larSqlReader);
                                    larEntity.lardetails = larDataObjects.Cast<LarCDetail>().ToList();
                                    larEntity.lardetails.ForEach(det => det.DataState.DBAction = DBActionState.Update);
                                }
                                else
                                {
                                    larEntity.larhead.DataState.DBAction = DBActionState.Create;
                                    larEntity.larhead.CreateDate = DateTime.Now;
                                    larEntity.larhead.ArrivalDate = DateTime.Now;
                                    

                                    larSqlReader.NextResult();
                                    larDataObjects = new List<object>();
                                    larDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LarCDetail), typeof(LarCDetail).GetProperties(), larSqlReader);
                                    larEntity.lardetails = larDataObjects.Cast<LarCDetail>().ToList();
                                    larEntity.lardetails.ForEach(det => det.DataState.DBAction = DBActionState.Create);
                                }
                                
                            }
                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getEntityGraph()", oException);
            }

            ApiLogService.writeApiLog(LogType.Debug, "getEntityGraph() 01", JsonConvert.SerializeObject(larEntity));

            return larEntity;
        }
        public static ApiOutputWrap saveEntityGraphMain(string larUserEntryEntityGraph, CoreSessionData oLogisticSessionData)
        {
            ApiOutputWrap larRetResponse = new ApiOutputWrap();
            Dictionary<string, string> larRetData = new Dictionary<string, string>();
            Dictionary<string, string> larPreSaveData = new Dictionary<string, string>();

            LARCDataEntity? larUserEntryEntity = null;
            LARCDataEntity? larSavedEntity = null;
            string larStatusMsg = "";
            Boolean lIsNewEntry = false;

            try
            {

                larUserEntryEntity = JsonConvert.DeserializeObject<LARCDataEntity>(larUserEntryEntityGraph);
                lIsNewEntry = (larUserEntryEntity.larhead.DataState.DBAction == DBActionState.Create) ? true : false;

                larRetResponse = managePreSaveValidations(larUserEntryEntity, lIsNewEntry, oLogisticSessionData);

                if (larRetResponse.Result == 1)
                {
                    larStatusMsg = (larUserEntryEntity.larhead.DataState.DBAction == DBActionState.Create) ?
                        "New LAR Head Entry created successfully with ID as '{0}'." : "Existing LAR with ID '{0}' saved successfully.";

                    larPreSaveData = managePreSaveData(larUserEntryEntity!, oLogisticSessionData);
                    if (larPreSaveData.ContainsKey("DuplicateLHSError"))
                    {
                        larRetData.Add("StatusMsg", larPreSaveData["DuplicateLHSError"]);
                        return new ApiOutputWrap() { Result = -1, ErrorMsg = larPreSaveData["DuplicateLHSError"], DataOutPackets = larRetData };
                    }
                    LogisticSessionData oLogisticSessionDatam = new LogisticSessionData();
                    oLogisticSessionDatam = AppDataAccess.retrieveLegacyLoginSessionData(oLogisticSessionData);

                    larSavedEntity = saveEntityGraphByOrm(larUserEntryEntity!, larPreSaveData, oLogisticSessionDatam);
                    larRetData.Add("DocRowId", String.Format("{0}", larSavedEntity.larhead.RowId));
                    larRetData.Add("DocEntityId", larSavedEntity.larhead.LARNo!);
                    larRetData.Add("StatusMsg", String.Format(larStatusMsg, larSavedEntity.larhead.LARNo!));

                    larRetData.Add("DataEntity", JsonConvert.SerializeObject(larSavedEntity));

                    larRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = larRetData };

                }
            }

            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "* LAR saveEntityGraphMain() Exception Info *", oException.Message);
                larRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                larRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = larRetData };
                ApiLogService.writeExceptionApiLog("LAR saveEntityGraphMain()", oException);
            }
            return larRetResponse;
        }
        private static ApiOutputWrap managePreSaveValidations(LARCDataEntity oUserEntryEntity, Boolean lIsNewEntity, CoreSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oParms = new Dictionary<string, string>();

            ApiOutputWrap custInvRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };

            if (lIsNewEntity)
            {
                
            }
            else if ((!lIsNewEntity))
            {
               
            }

            ApiLogService.writeApiLog(LogType.Debug, "managePreSaveValidations() 01 Edit mode", "LAR managePreSaveValidations edit mode");


            return custInvRetResponse;
        }
        private static Dictionary<string, string> managePreSaveData(LARCDataEntity larUserEntryEntity, CoreSessionData oLogisticSessionData)
        {
            Dictionary<string, string> larRetValues = new Dictionary<string, string>();
            LarCHead oLarHead = larUserEntryEntity.larhead!;

            List<string> larAddedRowIds = new List<string>();
            List<string> LHSAddedRowIds = new List<string>();
            List<string> larDeletedRowIds = new List<string>();

            if (oLarHead.DataState.DBAction == DBActionState.Create)
            {

            }
           // LHSAddedRowIds.Add(larUserEntryEntity.larhead.LarLhsHead.Code.ToString());
            foreach (LarCDetail oDetail in larUserEntryEntity.lardetails)
            {
                if (oDetail.DataState.DBAction == DBActionState.Create)
                {
                    larAddedRowIds.Add(oDetail.LRNO.ToString());
                }
                else if (oDetail.DataState.DBAction == DBActionState.Delete)
                {
                    larDeletedRowIds.Add(oDetail.RowId.ToString());
                }
            }
            string sLHSAddedRowIds = string.Join(",", LHSAddedRowIds.ToArray());
            string AddedLarRowIds = string.Join(",", larAddedRowIds.ToArray());
            string DeletedLarRowIds = string.Join(",", larDeletedRowIds.ToArray());
            larRetValues.Add("sLHSAddedRowIds", sLHSAddedRowIds);
            larRetValues.Add("AddedRowIds", AddedLarRowIds);
            larRetValues.Add("DeletedRowIds", DeletedLarRowIds);

           
            return larRetValues;
        }
        private static LARCDataEntity saveEntityGraphByOrm(LARCDataEntity larPreProcessedEntity, Dictionary<string, string> larPreSaveData, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> larSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewEntry = (larPreProcessedEntity.larhead.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear = "";

            string larSaveSql = "", larPostSaveSql = "";
            string larSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "LAR Save Block");

            object[] larTableObjects = { };
            LARCDataEntity larRetValue = new LARCDataEntity();

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 01", String.Format("Saved Begin. LAR Entry mode is '{0}'", larPreProcessedEntity.larhead.DataState.DBAction));

            larSaveBlock = larSaveBlock.Replace("%SAVE-BLOCK-ID%", "LAR Save Block");
            larSaveBlock = larSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            larSaveBlock = larSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            larPostSaveSql = @"
             exec lgt_sp_postSaveEntityLar 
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
               larPreProcessedEntity.larhead.LARNo = Path.GetRandomFileName().Replace(".", "");
            }
            else
            {
              //  larPreProcessedEntity.larhead.ModifyDate = DateTime.Now;
            }

            larTableObjects = new List<LarCHead>() { larPreProcessedEntity.larhead! }.ToArray();
            larSaveSqls.Add("LarCHead",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(LarCHead)),
                        larTableObjects,
                        typeof(LarCHead).GetProperties(), -1)
                    );

            larTableObjects = larPreProcessedEntity.lardetails.ToArray();
            larSaveSqls.Add("LarCDetail",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(LarCDetail)),
                        larTableObjects,
                        typeof(LarCDetail).GetProperties(), larPreProcessedEntity.larhead.RowId)
                    );

            larSaveSql = larSaveSql + larSaveSqls["LarCHead"].DeleteSql;
            larSaveSql = larSaveSql + larSaveSqls["LarCHead"].InsertSql;
            larSaveSql = larSaveSql + larSaveSqls["LarCHead"].UpdateSql;

            larSaveSql = larSaveSql + larSaveSqls["LarCDetail"].DeleteSql;
            larSaveSql = larSaveSql + larSaveSqls["LarCDetail"].InsertSql;
            larSaveSql = larSaveSql + larSaveSqls["LarCDetail"].UpdateSql;

            larPostSaveSql = String.Format(larPostSaveSql,
                    larPreProcessedEntity.larhead.RowId, (lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code,
                   
                    sFinancialYear,
                    larPreSaveData["AddedRowIds"], larPreSaveData["DeletedRowIds"],
                    JsonConvert.SerializeObject(larPreProcessedEntity)
                );

            larSaveBlock = larSaveBlock.Replace("%CUSTOM-POST-SQL%", larPostSaveSql);
            larSaveBlock = larSaveBlock.Replace("%SAVE-SQL%", larSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", larSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref larSaveBlock);
            larRetValue = getEntityGraph(larPreProcessedEntity.larhead.RowId, -1);

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 03", String.Format("Save Done. Row Id, LAR Id are {0} {1}", larRetValue.larhead.RowId, larRetValue.larhead.LARNo));

            return larRetValue;
        }

    }
}
