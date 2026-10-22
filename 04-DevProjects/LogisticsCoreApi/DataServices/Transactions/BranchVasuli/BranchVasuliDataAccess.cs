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
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.BranchVasuli;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.BillSubmission;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Lhs;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Lr;

namespace LogisticsCoreApi.DataServices.Transactions.BranchVasuli
{
    public class BranchVasuliDataAccess
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListData));
            oRetValue.Add("EmptyRecords", JsonConvert.SerializeObject(getEmptyRecords(oLogisticSessionData, oDropdownListData)));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(getEntityGraph(nEntityRowId, oLogisticSessionData)));

            return oRetValue;
        }
        private static Dictionary<string, string> getEmptyRecords(LogisticSessionData oLogisticSessionData, Dictionary<string, List<AppDropdownListElement>> oDropdownListData)
        {
            BranchVasuliDetail oBranchVasuliDetail = (BranchVasuliDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(BranchVasuliDetail));
            BranchVasuliAdvance oBranchVasuliAdvance = (BranchVasuliAdvance)RafaiWFOrmImplementation.getNewDataObject(typeof(BranchVasuliAdvance));
            BranchVasuliCharges oBranchVasuliCharge = (BranchVasuliCharges)RafaiWFOrmImplementation.getNewDataObject(typeof(BranchVasuliCharges));
            BranchVasuliScreenDetail oBranchVasuliScreenDetail = (BranchVasuliScreenDetail)RafaiWFOrmImplementation.getNewDataObject(typeof(BranchVasuliScreenDetail));
            AppDropdownListElement oAppDropdownListElement = new AppDropdownListElement();
            Dictionary<string, string> oEmptyRecords = new Dictionary<string, string>();



            oBranchVasuliAdvance.PayableAtBranch.Code = oLogisticSessionData.LoginBranch.Code;
            oBranchVasuliAdvance.PayableAtBranch.Text = oLogisticSessionData.LoginBranch.Text;
            oEmptyRecords.Add("BranchVasuliAdvance", JsonConvert.SerializeObject(oBranchVasuliAdvance));
            oEmptyRecords.Add("BranchVasuliCharge", JsonConvert.SerializeObject(oBranchVasuliCharge));
            oEmptyRecords.Add("BranchVasuliDetail", JsonConvert.SerializeObject(oBranchVasuliDetail));
            oEmptyRecords.Add("BranchVasuliScreenDetail", JsonConvert.SerializeObject(oBranchVasuliScreenDetail));

            //oAppDropdownListElement = UtilityDataAccess.getAppDropdownListElementByRefText(oDropdownListData, "LHS_ROUTE_STATUS", "DISPATCHED");
            //oLhsRoute.RouteStatus.Code = oAppDropdownListElement.Code;
            //oLhsRoute.RouteStatus.Text = oAppDropdownListElement.Text;

            //oLhsRoute.RouteAddressBranch.Code = oLogisticSessionData.LoginBranch.Code;
            //oLhsRoute.RouteAddressBranch.Text = oLogisticSessionData.LoginBranch.Text;


            return oEmptyRecords;
        }
        public static ApiOutputWrap getEntityGraph(string sEntityRowId, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new();
            Dictionary<string, string> oRetData = new();
            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);
            int nEntityRowId;

            try
            {
                int.TryParse(sEntityRowId, out nEntityRowId);

                BranchVasuliEntity oEntity = getEntityGraph(nEntityRowId, oLogisticSessionData);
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
        private static BranchVasuliEntity getEntityGraph(int nEntityRowId, LogisticSessionData oLogisticSessionData)
        {
            BranchVasuliEntity oBranchVasuliEntity = new BranchVasuliEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            AppDropdownListElement oAppDropdownListElement = new AppDropdownListElement();
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = new Dictionary<string, List<AppDropdownListElement>>();

            try
            {
                if (nEntityRowId < 0)
                {
                    oBranchVasuliEntity.branchVasuliHead = (BranchVasuliHead)RafaiWFOrmImplementation.getNewDataObject(typeof(BranchVasuliHead));
                    oBranchVasuliEntity.branchVasuliHead.CreatedDateTime = DateTime.Now;
                    //oBranchVasuliEntity.branchVasuliHead.EntryDate = DateTime.Now;

                    oDropdownListData = UtilityDataAccess.getPageDropdownLists("LHS_STATE,LHS_STATUS,GDM_TYPE,LHS_DEMAND_STATUS");
                    oAppDropdownListElement = UtilityDataAccess.getAppDropdownListElementByRefText(oDropdownListData, "LHS_STATE", "NEW_LHS");

                    //aDataObjects = new List<object>();
                    oBranchVasuliEntity.branchVasuliCharges = new List<BranchVasuliCharges>();
                    oBranchVasuliEntity.branchVasuliAdvances = new List<BranchVasuliAdvance>();
                    oBranchVasuliEntity.branchVasuliDetails = new List<BranchVasuliDetail>();
                    oBranchVasuliEntity.branchVasuliScreenDetails = new List<BranchVasuliScreenDetail>();

                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getLhsCharges", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();


                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(
                                typeof(BranchVasuliCharges),
                                typeof(BranchVasuliCharges).GetProperties(),
                            oSqlReader

                            );
                            oBranchVasuliEntity.branchVasuliCharges = aDataObjects.Cast<BranchVasuliCharges>().ToList();
                            oBranchVasuliEntity.branchVasuliCharges.ForEach(charge => charge.DataState.DBAction = DBActionState.Create);
                            if (nEntityRowId > 0)
                            {
                                oBranchVasuliEntity.branchVasuliCharges.ForEach(charge => charge.DataState.DBAction = DBActionState.Update);

                            }

                        }
                    }

                        //aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(BranchVasuliCharges), typeof(BranchVasuliCharges).GetProperties(), oSqlReader);
                        //oBranchVasuliEntity.branchVasuliCharges = aDataObjects.Cast<BranchVasuliCharges>().ToList();
                        //foreach (BranchVasuliCharges oBranchVasuliCharge in oBranchVasuliEntity.branchVasuliCharges)
                        //{
                        //    oBranchVasuliCharge.DataState.DBAction = DBActionState.Create;
                        //}
                        //aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(BranchVasuliDetail), typeof(BranchVasuliDetail).GetProperties(), oSqlReader);
                        //oBranchVasuliEntity.branchVasuliDetails = aDataObjects.Cast<BranchVasuliDetail>().ToList();
                        //foreach (BranchVasuliDetail oBranchVasuliDetail in oBranchVasuliEntity.branchVasuliDetails)
                        //{

                        //    oBranchVasuliDetail.DataState.DBAction = DBActionState.Create;
                        //}
                        //aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(BranchVasuliCharges), typeof(BranchVasuliCharges).GetProperties(), oSqlReader);
                        //oBranchVasuliEntity.branchVasuliCharges = aDataObjects.Cast<BranchVasuliCharges>().ToList();
                        //foreach (BranchVasuliCharges oBranchVasuliCharges in oBranchVasuliEntity.branchVasuliCharges)
                        //{

                        //    oBranchVasuliCharges.DataState.DBAction = DBActionState.Create;
                        //}
                        //aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(BranchVasuliAdvance), typeof(BranchVasuliAdvance).GetProperties(), oSqlReader);
                        //oBranchVasuliEntity.branchVasuliAdvances = aDataObjects.Cast<BranchVasuliAdvance>().ToList();
                        //foreach (BranchVasuliAdvance oBranchVasuliAdvances in oBranchVasuliEntity.branchVasuliAdvances)
                        //{

                        //    oBranchVasuliAdvances.DataState.DBAction = DBActionState.Create;
                        //}

                        //oBranchVasuliEntity.lhsRoutes = new List<LhsRoute>();

                        ApiLogService.writeApiLog(LogType.Debug, "getLhsEntityGraph() 01", String.Format("New LHS entity {0} {1} {2}", nEntityRowId, oLogisticSessionData.LoginBranch.Code!, aDataObjects.Count));

                }
                //oBranchVasuliEntity.branchVasuliHead.State.Code = oAppDropdownListElement.Code;
                //oBranchVasuliEntity.branchVasuliHead.State.Text = oAppDropdownListElement.Text;

                //oAppDropdownListElement = UtilityDataAccess.getAppDropdownListElementByRefText(oDropdownListData, "LHS_STATUS", "INITIATED");
                //oBranchVasuliEntity.branchVasuliHead.Status.Code = oAppDropdownListElement.Code;
                //oBranchVasuliEntity.branchVasuliHead.Status.Text = oAppDropdownListElement.Text;

                //oAppDropdownListElement = UtilityDataAccess.getAppDropdownListElementByRefText(oDropdownListData, "GDM_TYPE", "REGULAR_GDM");
                //oBranchVasuliEntity.branchVasuliHead.LoadType.Code = oAppDropdownListElement.Code;
                //oBranchVasuliEntity.branchVasuliHead.LoadType.Text = oAppDropdownListElement.Text;

                //oAppDropdownListElement = UtilityDataAccess.getAppDropdownListElementByRefText(oDropdownListData, "LHS_DEMAND_STATUS", "NOT_RAISED");
                //oBranchVasuliEntity.branchVasuliHead.DemandStatus.Code = oAppDropdownListElement.Code;
                //oBranchVasuliEntity.branchVasuliHead.DemandStatus.Text = oAppDropdownListElement.Text;
                else
                {

                    /* Read either just empty lhs charges (nEntityRowId < 0) or whole entity (nEntityRowId > 0) */
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getBranchVasuliEntityGraph", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);
                            oSqlCmd.Parameters.AddWithValue("@nLoginBranchRowId", Int32.Parse(oLogisticSessionData.LoginBranch.Code!));

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();



                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(BranchVasuliHead), typeof(BranchVasuliHead).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                oBranchVasuliEntity.branchVasuliHead = (BranchVasuliHead)aDataObjects[0];
                            }
                            //        ApiLogService.writeApiLog(LogType.Debug, "getLhsEntityGraph() 01", String.Format("Existing LHS entity {0} {1} {2}", nEntityRowId, oLogisticSessionData.LoginBranch.Code!, oBranchVasuliEntity.branchVasuliHead.IsDisableModify));

                            // Read 2nd result i.e. lhsDetails
                            if (oSqlReader.NextResult())
                            {
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(BranchVasuliDetail), typeof(BranchVasuliDetail).GetProperties(), oSqlReader);
                                oBranchVasuliEntity.branchVasuliDetails = aDataObjects.Cast<BranchVasuliDetail>().ToList();
                            }

                            // Read 3nd result i.e. lhsCharges
                            if (oSqlReader.NextResult())
                            {
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(BranchVasuliCharges), typeof(BranchVasuliCharges).GetProperties(), oSqlReader);
                                oBranchVasuliEntity.branchVasuliCharges = aDataObjects.Cast<BranchVasuliCharges>().ToList();

                            }

                            // Read 4th result i.e. lhsAdvances
                            if (oSqlReader.NextResult())
                            {
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(BranchVasuliAdvance), typeof(BranchVasuliAdvance).GetProperties(), oSqlReader);
                                oBranchVasuliEntity.branchVasuliAdvances = aDataObjects.Cast<BranchVasuliAdvance>().ToList();
                            }
                            

                            if(oSqlReader.NextResult())
                            {
                                 aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(BranchVasuliScreenDetail), typeof(BranchVasuliScreenDetail).GetProperties(), oSqlReader);
                                oBranchVasuliEntity.branchVasuliScreenDetails = aDataObjects.Cast<BranchVasuliScreenDetail>().ToList();

                            }

                            // Read 5th result i.e. lhsRoutes
                            //    if (oSqlReader.NextResult())
                            //    {
                            //        aDataObjects = new List<object>();
                            //        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LhsRoute), typeof(LhsRoute).GetProperties(), oSqlReader);
                            //        oBranchVasuliEntity.lhsRoutes = aDataObjects.Cast<LhsRoute>().ToList();
                            //    }
                            //}
                            oSqlConn.Close();
                        }
                    }
                }

            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getLhsEntityGraph()", oException);
            }
            ApiLogService.writeApiLog(LogType.Debug, "getLhsEntityGraph() 02", JsonConvert.SerializeObject(oBranchVasuliEntity));
            return oBranchVasuliEntity;
        }
        private static Dictionary<string, string> managePreSaveData(BranchVasuliEntity oUserEntryEntity, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> RetValues = new Dictionary<string, string>();

            List<string> AddedRowIds = new List<string>();
            List<string> DeletedRowIds = new List<string>();
            foreach (var rec in oUserEntryEntity.branchVasuliDetails)
            {
                if (rec.DataState.DBAction == DBActionState.Delete)
                {
                    DeletedRowIds.Add(
                        $"{rec.LrHead.Code.ToString()}:{rec.PrevOpsStat.Code.ToString()}"
                    );
                }
                if (rec.DataState.DBAction == DBActionState.Create)
                    AddedRowIds.Add(rec.LrHead.Code.ToString());
            }
            string pAddedRowIds = string.Join(",", AddedRowIds);
            string pDeletedRowIds = string.Join(",", DeletedRowIds);

            RetValues.Add("AddedRowIds", pAddedRowIds);
            RetValues.Add("DeletedRowIds", pDeletedRowIds);

            return RetValues;
        }
        public static ApiOutputWrap saveEntityGraphMain(string sUserEntryLhsEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveLhsData = new Dictionary<string, string>();

            BranchVasuliEntity? oUserEntryLhsEntity = null;
            BranchVasuliEntity? oSavedLhsEntity = null;
            string sStatusMsg = "";
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewLhsEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryLhsEntity = JsonConvert.DeserializeObject<BranchVasuliEntity>(sUserEntryLhsEntityGraph);
                lIsNewLhsEntry = (oUserEntryLhsEntity.branchVasuliHead.DataState.DBAction == DBActionState.Create) ? true : false;

                ApiLogService.writeApiLog(LogType.Debug, "saveLhsEntityGraphMain() 01", JsonConvert.SerializeObject(oUserEntryLhsEntity));

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  
                // oRetResponse = managePreSaveValidations(oUserEntryLhsEntity, lIsNewLhsEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (lIsNewLhsEntry) ?
                        "New OTC Entry created successfully with Crossing No as '{0}'." :
                        "Existing OTC Entry with No '{0}' saved successfully.";

                    oPreSaveLhsData = managePreSaveData(oUserEntryLhsEntity,oLogisticSessionData);
                    oSavedLhsEntity = saveEntityGraphByOrm(oUserEntryLhsEntity!, oPreSaveLhsData, oLogisticSessionData);

                    oRetData.Add("DocRowId", String.Format("{0}", oSavedLhsEntity.branchVasuliHead.RowId));
                    oRetData.Add("DocEntityId"," ");
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedLhsEntity.branchVasuliHead.VasuliNo!));

                    if (lIsNewLhsEntry)
                    {
                        oRetData.Add("DataEntity", JsonConvert.SerializeObject(getEntityGraph(-1, oLogisticSessionData)));
                    }
                    else
                    {
                        oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedLhsEntity));
                    }
                    oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
                }
            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** saveLhsEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("saveLhsEntityGraphMain()", oException);
            }
            return oRetResponse;
        }
        private static BranchVasuliEntity saveEntityGraphByOrm(BranchVasuliEntity oPreProcessedLhsEntity, Dictionary<string, string> oPreSaveLhsData, LogisticSessionData oLogisticSessionData)
        {
            BranchVasuliEntity oSavedLhsEntity = new BranchVasuliEntity();
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewLhsEntry = (oPreProcessedLhsEntity.branchVasuliHead.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);

            Dictionary<string, string> oBigParmValues = new Dictionary<string, string>();
            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "LHS Save Block");

            object[] aTableObjects = { };

            ApiLogService.writeApiLog(LogType.Debug, "saveLhsEntityGraphByOrm() 01", String.Format("Saved Begin. Lhs Entry mode is '{0}'", oPreProcessedLhsEntity.branchVasuliHead.DataState.DBAction));

            /* Name the save block for expection error handling, declare and pre not needed in GDM */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "LHS Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            //if (lIsNewLhsEntry)
            //{
            //    oPreProcessedLhsEntity.branchVasuliHead. = Path.GetRandomFileName().Replace(".", "");
            //}
            aTableObjects = new List<BranchVasuliHead>() { oPreProcessedLhsEntity.branchVasuliHead }.ToArray();
            oSaveSqls.Add("BranchVasuliHead",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(BranchVasuliHead)),
                        aTableObjects,
                        typeof(BranchVasuliHead).GetProperties(), -1)
                    );

            aTableObjects = oPreProcessedLhsEntity.branchVasuliDetails.ToArray();
            oSaveSqls.Add("BranchVasuliDetails",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(BranchVasuliDetail)),
                        aTableObjects,
                        typeof(BranchVasuliDetail).GetProperties(), oPreProcessedLhsEntity.branchVasuliHead.RowId)
                    );

            aTableObjects = oPreProcessedLhsEntity.branchVasuliCharges.ToArray();
            
            oSaveSqls.Add("BranchVasuliCharges",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(BranchVasuliCharges)),
                        aTableObjects,
                        typeof(BranchVasuliCharges).GetProperties(), oPreProcessedLhsEntity.branchVasuliHead.RowId)
                    );

            //aTableObjects = oPreProcessedLhsEntity.lhsRoutes.ToArray();
            //oSaveSqls.Add("LhsRoutes",
            //            RafaiWFOrmImplementation.getSaveSql(
            //            RafaiWFOrmImplementation.getObjectInfo(typeof(LhsRoute)),
            //            aTableObjects,
            //            typeof(LhsRoute).GetProperties(), oPreProcessedLhsEntity.lhsHead.RowId)
            //        );

            aTableObjects = oPreProcessedLhsEntity.branchVasuliAdvances.ToArray();
            oSaveSqls.Add("BranchVasuliAdvances",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(BranchVasuliAdvance)),
                        aTableObjects,
                        typeof(BranchVasuliAdvance).GetProperties(), oPreProcessedLhsEntity.branchVasuliHead.RowId)
                    );

            sSaveSql = sSaveSql + oSaveSqls["BranchVasuliHead"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["BranchVasuliHead"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["BranchVasuliHead"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["BranchVasuliDetails"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["BranchVasuliDetails"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["BranchVasuliDetails"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["BranchVasuliCharges"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["BranchVasuliCharges"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["BranchVasuliCharges"].UpdateSql;


            //sSaveSql = sSaveSql + oSaveSqls["LhsRoutes"].DeleteSql;
            //sSaveSql = sSaveSql + oSaveSqls["LhsRoutes"].InsertSql;
            //sSaveSql = sSaveSql + oSaveSqls["LhsRoutes"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["BranchVasuliAdvances"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["BranchVasuliAdvances"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["BranchVasuliAdvances"].UpdateSql;

            /* Setup template for post save once all dynamics insert,update, delete are generated */

            sPostSaveSql = "";
            sPostSaveSql += $@"
    EXEC lgt_sp_postsaveBranchVasuli
  @nEntityRowId = {oPreProcessedLhsEntity.branchVasuliHead.RowId},
            @sAddedRowIds ='{oPreSaveLhsData["AddedRowIds"]}',
@sDeletedRowIds ='{oPreSaveLhsData["DeletedRowIds"]}'";

            //sPostSaveSql = String.Format(sPostSaveSql,
            //        oPreProcessedLhsEntity.branchVasuliHead.RowId, (@lIsNewLhsEntry ? "1" : "0"),
            //        oLogisticSessionData.LoginBranch.Code, sFinancialYear,
            //        oPreSaveLhsData["AddedGdmRowIds"], oPreSaveLhsData["DeletedGdmRowIds"]
            //    );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            oBigParmValues.Add("sLhsJsonEntity", JsonConvert.SerializeObject(oPreProcessedLhsEntity));
            ApiLogService.writeApiLog(LogType.Debug, "saveLhsEntityGraphByOrm() 02",
                String.Format("About to exec SQL generated block: \n{0}\n{1}", oBigParmValues["sLhsJsonEntity"].Length, sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock, oBigParmValues);
            oSavedLhsEntity = getEntityGraph(oPreProcessedLhsEntity.branchVasuliHead.RowId, oLogisticSessionData);

            ApiLogService.writeApiLog(LogType.Debug, "saveLhsEntityGraphByOrm() 03",
                String.Format("Save Done. Row Id, Lhs No are {0} {1}", oSavedLhsEntity.branchVasuliHead.RowId, oSavedLhsEntity.branchVasuliHead.ConsolidateEwayBills));

            return oSavedLhsEntity;
        }
    }

}


