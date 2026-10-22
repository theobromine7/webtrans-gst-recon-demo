using LogisticsCoreApi.DataModel.DotNetCoreOrm.Transactions.Route;
using LogisticsCoreApi.DataServices.Domain;
using Newtonsoft.Json;
using Microsoft.Data.SqlClient;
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
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using LogisticsCoreApi.DomainDesign;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.BranchMaster;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.TaskMaster;

namespace LogisticsCoreApi.DataServices.Transactions.Route
{
    public class RouteDataAccess
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            RouteEntity oEntity = new RouteEntity();

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oEntity = getEntityGraph(nEntityRowId);

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
            oRetValue.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDetailEmptyRecord()));
            oRetValue.Add("ChargesEmptyRecord", JsonConvert.SerializeObject(getChargesEmptyRecord()));
            oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));

            return oRetValue;
        }     
        private static RouteDetail getDetailEmptyRecord()
        {
            RouteDetail oRetValue = new RouteDetail();
            oRetValue.VisitingBranchToArea = new ObjectReference();
            oRetValue.VisitingBranchToSite = new ObjectReference();
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }
        //private static RouteCharges getChargesEmptyRecord()
        //{
        //    RouteCharges oRetValue = new RouteCharges();
        //    oRetValue.RouteChargToChargHead = new ObjectReference();
        //    oRetValue.DataState.DBAction = DBActionState.Create;
        //    return oRetValue;
        //}
        private static RouteCharges getChargesEmptyRecord()
        {
            RouteCharges oRetValue = new RouteCharges();
            oRetValue = (RouteCharges)RafaiWFOrmImplementation.getNewDataObject(typeof(RouteCharges));
            oRetValue.DataState.DBAction = DBActionState.Create;

            ApiLogService.writeApiLog(LogType.Debug, "get charges EmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }
        private static RouteEntity getEntityGraph(int nEntityRowId)
        {
            RouteEntity oEntity = new RouteEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;


            try
            {
                if (nEntityRowId < 0)
                {
                    oEntity.routeMaster = (RouteMaster)RafaiWFOrmImplementation.getNewDataObject(typeof(RouteMaster));
                    oEntity.routeMaster.DataState.DBAction = DBActionState.Create;
                    //oEntity.pocHead.create = DateTime.Now.ToString("yyyy/MM/dd");
                    //oEntity.pocHead.EntryDate = DateTime.Now;

                    oEntity.routeDetail = new List<RouteDetail>();
                    oEntity.routeCharges = new List<RouteCharges>();
                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getRouteEntityGraph", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(RouteMaster), typeof(RouteMaster).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {

                                oEntity.routeMaster = (RouteMaster)aDataObjects[0];
                                oEntity.routeMaster.DataState.DBAction = DBActionState.Update;
                                // Read 2nd result i.e. routeDetail
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(RouteDetail), typeof(RouteDetail).GetProperties(), oSqlReader);

                                oEntity.routeDetail = aDataObjects.Cast<RouteDetail>().ToList();
                                oEntity.routeDetail.ForEach(detail => detail.DataState.DBAction = DBActionState.Update);


                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(RouteCharges), typeof(RouteCharges).GetProperties(), oSqlReader);
                                oEntity.routeCharges = aDataObjects.Cast<RouteCharges>().ToList();
                                oEntity.routeCharges.ForEach(detail => detail.DataState.DBAction = DBActionState.Update);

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
            try
            {
                int.TryParse(sEntityRowId, out nEntityRowId);

                RouteEntity oEntity = getEntityGraph(nEntityRowId);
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

            RouteEntity? oUserEntryEntity = null;
            RouteEntity? oSavedEntity = null;
            string sStatusMsg = "";

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<RouteEntity>(sUserEntryEntityGraph);
                lIsNewEntry = (oUserEntryEntity.routeMaster.DataState.DBAction == DBActionState.Create) ? true : false;

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  
                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (oUserEntryEntity.routeMaster.DataState.DBAction == DBActionState.Create) ?
                        "New Route Master Entry created successfully with ID as '{0}'." : "Existing Route Master Entry with ID '{0}' saved successfully.";

                    oPreSaveData = managePreSaveData(oUserEntryEntity!, oLogisticSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);

                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.routeMaster.RowId));
                    oRetData.Add("DocEntityId", oSavedEntity.routeMaster.RouteId!);
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.routeMaster.RouteId!));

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
                ApiLogService.writeApiLog(LogType.Debug, "** POC saveEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("POC saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }

        private static ApiOutputWrap managePreSaveValidations(RouteEntity oUserEntryEntity, Boolean lIsNewEntity, LogisticSessionData oLogisticSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() };
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            try
            {
                string jsonString = JsonConvert.SerializeObject(oUserEntryEntity);

                using (SqlConnection con = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))

                using (SqlCommand cmd = new SqlCommand("lgt_sp_PreSave_ValidationRoute", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.Add("@JsonData", SqlDbType.NVarChar).Value = jsonString;

                    con.Open();

                    using (SqlDataReader dr = cmd.ExecuteReader())
                    {
                        if (dr.Read())
                        {
                            int isValid = Convert.ToInt32(dr["IsValid"]);
                            string message = Convert.ToString(dr["Message"]);

                            if (isValid == 0)
                            {
                                // Validation failed
                                oRetResponse.Result = -1;
                                oRetResponse.ErrorMsg = message;
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                string sErrorMsg = ex.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** managePreSaveValidations() Exception Info **", ex.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", ex.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("managePreSaveValidations()", ex);
            }

            return oRetResponse;
        }
        private static Dictionary<string, string> managePreSaveData(RouteEntity oUserEntryEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            RouteMaster oPocHead = oUserEntryEntity.routeMaster!;
            double? dWeigtht = 0;
            string sAddedGcRowIds = "", sDeletedGcRowIds = "";

            List<string> aAddedRowIds = new List<string>(); List<string> aDeletedRowIds = new List<string>();


            // Update manual fields 1st create specific 
            if (oPocHead.DataState.DBAction == DBActionState.Create)
            {
                // Pradeep 12-Jan-2024 Now one time script will migrate all branches at go live
                // migrateBranchToNewGdmIdScheme(oLogisticSessionData); 

                //oReceiptHead.BillRecForBranch.Code = oLogisticSessionData.LoginBranch.Code;


            }

            foreach (RouteDetail oDetail in oUserEntryEntity.routeDetail)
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

            foreach (RouteCharges oDetail in oUserEntryEntity.routeCharges)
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
        private static RouteEntity saveEntityGraphByOrm(RouteEntity oPreProcessedEntity, Dictionary<string, string> oPreSaveData, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewEntry = (oPreProcessedEntity.routeMaster.DataState.DBAction == DBActionState.Create) ? true : false;
            //if(lIsNewEntry==false) {
            //    lIsNewEntry=(oPreProcessedEntity.routeMaster.DataState.DBAction == DBActionState.Update) ? true : false;
            //     lIsNewEntry = oPreProcessedEntity.routeDetail
            //            .Any(route => route.DataState.DBAction == DBActionState.Update);

            //}
            string sFinancialYear = null;
               // oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);

            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "BillReceipt Save Block");

            object[] aTableObjects = { };
            RouteEntity oRetValue = new RouteEntity();

            ApiLogService.writeApiLog(LogType.Debug, "savepocEntityGraphByOrm() 01", String.Format("Saved Begin. BillReceipt Entry mode is '{0}'", oPreProcessedEntity.routeMaster.DataState.DBAction));

            /* Name the save block for expection error handling, declare and pre not needed in BillReceipt */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "BillReceipt Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            sPostSaveSql = @"
                    exec lgt_sp_postSaveRoute 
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
                oPreProcessedEntity.routeMaster.RouteId = Path.GetRandomFileName().Replace(".", "");
            }
            aTableObjects = new List<RouteMaster>() { oPreProcessedEntity.routeMaster! }.ToArray();
            oSaveSqls.Add("RouteMaster",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(RouteMaster)),
                        aTableObjects,
                        typeof(RouteMaster).GetProperties(), -1)
                    );

            aTableObjects = oPreProcessedEntity.routeDetail.ToArray();
            oSaveSqls.Add("RouteDetail",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(RouteDetail)),
                        aTableObjects,
                        typeof(RouteDetail).GetProperties(), oPreProcessedEntity.routeMaster.RowId)
                    );

            aTableObjects = oPreProcessedEntity.routeCharges.ToArray();
            oSaveSqls.Add("RouteCharges",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(RouteCharges)),
                        aTableObjects,
                        typeof(RouteCharges).GetProperties(), oPreProcessedEntity.routeMaster.RowId)
                    );

            sSaveSql = sSaveSql + oSaveSqls["RouteMaster"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["RouteMaster"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["RouteMaster"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["RouteDetail"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["RouteDetail"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["RouteDetail"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["RouteCharges"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["RouteCharges"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["RouteCharges"].UpdateSql;

            sPostSaveSql = String.Format(sPostSaveSql,
                    oPreProcessedEntity.routeMaster.RowId, (lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    oPreSaveData["AddedRowIds"], oPreSaveData["DeletedRowIds"],
                    JsonConvert.SerializeObject(oPreProcessedEntity)

                );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);


            ApiLogService.writeApiLog(LogType.Debug, "savepocEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);
            oRetValue = getEntityGraph(oPreProcessedEntity.routeMaster.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "savepocEntityGraphByOrm() 03", String.Format("Save Done. Row Id, BillReceipt Id are {0} {1}", oRetValue.routeMaster.RowId, oRetValue.routeMaster.RouteId));

            return oRetValue;
        }

    }
}
