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
using System.Runtime.InteropServices;

namespace LogisticsCoreApi.DataServices.Transactions.Gdm
{
    public class GdmDataAccess
    {
        public static Dictionary<string, string> getGdmEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            GdmEntity oGdmEntity = new GdmEntity();

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oGdmEntity = getGdmEntityGraph(nEntityRowId);

            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("GdmDataEntity", JsonConvert.SerializeObject(oGdmEntity));
            oRetValue.Add("GdmDetailEmptyRecord", JsonConvert.SerializeObject(getGdmDetailEmptyRecord()));
            oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));

            return oRetValue;
        }

        private static GdmScreenDetail getGdmDetailEmptyRecord()
        {
            GdmScreenDetail oRetValue = new GdmScreenDetail();
            
            ApiLogService.writeApiLog(LogType.Debug, "getGdmDetailEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        /* The method gets called (a) Page load method above (b) cancel button from UI (c) post save reload data back to UI */
        private static GdmEntity getGdmEntityGraph(int nEntityRowId)
        {
            GdmEntity oGdmEntity = new GdmEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            AppDropdownListElement oAppDropdownListElement = new AppDropdownListElement();
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = new Dictionary<string, List<AppDropdownListElement>>();

            try
            {
                if (nEntityRowId < 0)
                {
                    oGdmEntity.gdmHead = (GdmHead)RafaiWFOrmImplementation.getNewDataObject(typeof(GdmHead));
                  //  oGdmEntity.gdmHead.CreatedDate = DateTime.Now.ToString("yyyy/MM/dd");
                    oGdmEntity.gdmHead.CreatedDate = DateTime.UtcNow;
                    oGdmEntity.gdmHead.EntryDate = DateTime.Now;
                    oGdmEntity.gdmHead.ReportingDate = DateTime.Now.ToString("yyyy/MM/dd");

                    /* For building new entity need to fetch own copy of 3 dropdown lists */
                    if (nEntityRowId < 0)
                    {
                        oDropdownListData = UtilityDataAccess.getPageDropdownLists("GDM_STATE,GDM_OPS_STATUS,GDM_TYPE,VASULI_MEMO_TYPE");
                        oAppDropdownListElement = UtilityDataAccess.getAppDropdownListElementByRefText(oDropdownListData, "GDM_STATE", "NEW_GDM");
                        oGdmEntity.gdmHead.GdmState.Code = oAppDropdownListElement.Code;
                        oGdmEntity.gdmHead.GdmState.Text = oAppDropdownListElement.Text;

                        oAppDropdownListElement = UtilityDataAccess.getAppDropdownListElementByRefText(oDropdownListData, "GDM_OPS_STATUS", "LOADING");
                        oGdmEntity.gdmHead.GdmStatus.Code = oAppDropdownListElement.Code;
                        oGdmEntity.gdmHead.GdmStatus.Text = oAppDropdownListElement.Text;

                        oAppDropdownListElement = UtilityDataAccess.getAppDropdownListElementByRefText(oDropdownListData, "GDM_TYPE", "REGULAR_GDM");
                        oGdmEntity.gdmHead.GdmType.Code = oAppDropdownListElement.Code;
                        oGdmEntity.gdmHead.GdmType.Text = oAppDropdownListElement.Text;

                        oAppDropdownListElement = UtilityDataAccess.getAppDropdownListElementByRefText(oDropdownListData, "VASULI_MEMO_TYPE", "CROSSING_VM");
                        oGdmEntity.gdmHead.VmType.Code = oAppDropdownListElement.Code;
                        oGdmEntity.gdmHead.VmType.Text = oAppDropdownListElement.Text;
                    }
                    oGdmEntity.gdmScreenDetail = new List<GdmScreenDetail>();
                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getGdmEntityGraph", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(GdmHead), typeof(GdmHead).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                oGdmEntity.gdmHead = (GdmHead)aDataObjects[0];
                                oGdmEntity.gdmHead.LhsNoToLink.Code = null;

                                // Read 2nd result i.e. GdmScreenDetails i.e. summarized Gdm Details one LR wise
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(GdmScreenDetail), typeof(GdmScreenDetail).GetProperties(), oSqlReader);
                                oGdmEntity.gdmScreenDetail = aDataObjects.Cast<GdmScreenDetail>().ToList();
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
            return oGdmEntity;
        }

        public static ApiOutputWrap getNewGdmEntityGraph(CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };

            oRetResponse.DataOutPackets.Add("StatusMsg", "New GDM entry loaded on screen, please enter data and save");
            oRetResponse.DataOutPackets.Add("DataEntity", JsonConvert.SerializeObject(getGdmEntityGraph(-1)));

            return oRetResponse;
        }

        /*
            exec lgt_sp_getControllingReportingBranches

            @nTopRows = 10000, @sUserSearchText = '%', 	@sUmbrellaSearchText = '%', @sExcludeRowIds = '',
		    @sContext = 'GDM', @sLoginBranchRowId = '268436333', @sControllingBranchRowId = '268436224'   
        */

        public static ApiOutputWrap getReportingBranchesForSelectingGcs(Dictionary<string, string> oUiParms, CoreSessionData oCoreSessionData)
        {
            List<QueryParameter> aQryParameters = new List<QueryParameter>();
            List<List<Hashtable>> aQryResult = null!;
            List<ObjectReference> aReportingBranches = new List<ObjectReference>();
            Dictionary<string, string> oParms = null!;
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() };
            string sStatusMsg = "No of reporting branches found for selected controlling branch are {0}";

            try
            {
                oParms = JsonConvert.DeserializeObject<Dictionary<string, string>>(oUiParms["ReportingBranchesParms"])!;
                ApiLogService.writeApiLog(LogType.Debug, "getReportingBranchesForSelectingGcs() 01", JsonConvert.SerializeObject(oParms));

                aQryParameters.Add(new QueryParameter() { Name = "@sLoginBranchRowId", Value = oParms["sLoginBranchRowId"] });
                aQryParameters.Add(new QueryParameter() { Name = "@sControllingBranchRowId", Value = oParms["sControllingBranchRowId"] });
                aQryParameters.Add(new QueryParameter() { Name = "@sContext", Value = "GDM" });

                aQryParameters.Add(new QueryParameter() { Name = "@nTopRows", Value = 10000 });
                aQryParameters.Add(new QueryParameter() { Name = "@sUserSearchText", Value = "%" });
                aQryParameters.Add(new QueryParameter() { Name = "@sUmbrellaSearchText", Value = "" });
                aQryParameters.Add(new QueryParameter() { Name = "@sExcludeRowIds", Value = "" });

                aQryResult = RafaiWFOrmImplementation.getSqlQueryResults("lgt_sp_getControllingReportingBranches", CommandType.StoredProcedure, aQryParameters, 1);
                if (aQryResult[0].Count > 0)
                {
                    foreach (Hashtable oResultRow in aQryResult[0])
                    {
                        aReportingBranches.Add(new ObjectReference() { Code = oResultRow["Code"].ToString(), Text = oResultRow["Text"].ToString() });
                    }
                    oRetResponse.DataOutPackets["ReportingBranchList"] = JsonConvert.SerializeObject(aReportingBranches);
                }
                else
                {
                    oRetResponse.DataOutPackets["ReportingBranchList"] = "";
                }
                oRetResponse.DataOutPackets["StatusMsg"] = String.Format(sStatusMsg, aQryResult[0].Count);
            }
            catch (Exception oException)
            {
                oRetResponse = new ApiOutputWrap()
                {
                    Result = -1,
                    ErrorMsg = "Error while fetching reporting branches",
                    DataOutPackets = new Dictionary<string, string>()
                };
                ApiLogService.writeExceptionApiLog("getReportingBranchesForSelectingGcs()", oException);
            }
            ApiLogService.writeApiLog(LogType.Debug, "getReportingBranchesForSelectingGcs() 02", String.Format(sStatusMsg, aQryResult[0].Count));
            return oRetResponse;
        }

        public static ApiOutputWrap getExtendedInfoForScannedGcs(Dictionary<string, string> oUiParms, CoreSessionData oCoreSessionData)
        {
            List<Dictionary<string, string>>? aResultDataRows = new List<Dictionary<string, string>>();
            List<Dictionary<string, string>>? aValidResultDataRows = new List<Dictionary<string, string>>();
            List<QueryParameter> aQueryParameter = new List<QueryParameter>();
            Dictionary<string, string> oSqlParms = JsonConvert.DeserializeObject<Dictionary<string, string>>(oUiParms["getExtendedInfoForScannedGcs"])!;
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };

            string sStatusMsg = ""; int nRejectedGcCount = 0; int nTotalGcCount = 0; List<string> aRejectedGcNos = new List<string>();

            ApiLogService.writeApiLog(LogType.Debug, "getExtendedInfoForScannedGcs() 01", JsonConvert.SerializeObject(oSqlParms));

            try
            {
                using (SqlConnection oConnection = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_SelectGcListAvailableForGdmByScan", oConnection))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@nTopRows", Int32.Parse(oSqlParms["nTopRows"]));
                        oSqlCmd.Parameters.AddWithValue("@sUserSearchText", "%");
                        oSqlCmd.Parameters.AddWithValue("@sExcludeRowIds", "");
                        oSqlCmd.Parameters.AddWithValue("@sUmbrellaSearchText", "");
                        oSqlCmd.Parameters.AddWithValue("@sLoginBranchRowId", oSqlParms["sLoginBranchRowId"]);
                        oSqlCmd.Parameters.AddWithValue("@sGdmFromBranchRowId", oSqlParms["sGdmFromBranchRowId"]);
                        oSqlCmd.Parameters.AddWithValue("@sGdmToBranchRowId", oSqlParms["sGdmToBranchRowId"]);
                        oSqlCmd.Parameters.AddWithValue("@sGdmTypeRefText", oSqlParms["sGdmTypeRefText"]);
                        oSqlCmd.Parameters.AddWithValue("@sScannedGcNos", oSqlParms["sScannedGcNos"]);
                        //oSqlCmd.Parameters.AddWithValue("@sReportingBranchRowIds", "");
                        oSqlCmd.Parameters.Add("@sReportingBranchRowIds", SqlDbType.VarChar, -1).Value = "";

                        oConnection.Open();
                        SqlDataReader oSqlReader = oSqlCmd.ExecuteReader();
                        string[] aSqlColumns = Enumerable.Range(0, oSqlReader.FieldCount).Select(i => oSqlReader.GetName(i)).ToArray();

                        while (oSqlReader.Read())
                        {
                            Dictionary<string, string> oResultRow = new Dictionary<string, string>();
                            for (int i = 0; i < oSqlReader.FieldCount; i++)
                            {
                                oResultRow.Add(aSqlColumns[i], String.Format("{0}", oSqlReader.GetValue(i))); // framework filter passed 
                            }
                            aResultDataRows.Add(oResultRow);
                        }
                        oConnection.Close();
                    }
                }

                // StatusMsg, RejectedGcCount, Data
                nTotalGcCount = aResultDataRows.Count;
                foreach (Dictionary<string, string> oResultRow in aResultDataRows)
                {
                    if (oResultRow["IsVerified"] == "0")
                    {
                        nRejectedGcCount++;
                        aRejectedGcNos.Add(oResultRow["ScannedGcId"]);
                    }
                    else
                    {
                        aValidResultDataRows.Add(oResultRow);
                    }
                }
                if (nRejectedGcCount < 1)
                {
                    sStatusMsg = String.Format("All scanned {0} GCs are verified, added into GDM", nTotalGcCount);
                }
                else
                {
                    sStatusMsg = String.Format("Out of {0} scanned GCs {1} ({2}) are not valid to add to GDM, Do you want to add {3} valid GCs to GDM?",
                            nTotalGcCount, nRejectedGcCount,
                            String.Join(',', aRejectedGcNos), aValidResultDataRows.Count);
                }
                oRetResponse.DataOutPackets.Add("StatusMsg", sStatusMsg);
                oRetResponse.DataOutPackets.Add("RejectedGcCount", String.Format("{0}", nRejectedGcCount));
                oRetResponse.DataOutPackets.Add("Data", JsonConvert.SerializeObject(aValidResultDataRows));
            }
            catch (Exception oException)
            {
                oRetResponse = new ApiOutputWrap()
                {
                    Result = -1,
                    ErrorMsg = "Error while fetching additonal information for scanned GC to add into GDM",
                    DataOutPackets = new Dictionary<string, string>()
                };
                ApiLogService.writeExceptionApiLog("getExtendedInfoForScannedGcs()", oException);
            }

            ApiLogService.writeApiLog(LogType.Debug, "getExtendedInfoForScannedGcs() 02", sStatusMsg);
            return oRetResponse;
        }

        public static ApiOutputWrap isGdmRoutesConfigured(string sParms)
        {
            List<QueryParameter> aQryParameters = new List<QueryParameter>();
            List<List<Hashtable>> aQryResult = null!;
            Dictionary<string, string> oParms = new Dictionary<string, string>();
            int nGdmFromBranchRowId = 0; int nGdmToBranchRowId = 0;
            ApiOutputWrap oRetResponse = new ApiOutputWrap()
            {
                Result = 1,
                ErrorMsg = "",
                DataOutPackets = new Dictionary<string, string>() { { "GdmRouteCount", "0" }, { "GdmRouteStatusMsg", "" } }
            };

            try
            {
                oParms = JsonConvert.DeserializeObject<Dictionary<string, string>>(sParms)!;
                nGdmFromBranchRowId = Int32.Parse(oParms["sGdmFromBranchRowId"]);
                nGdmToBranchRowId = Int32.Parse(oParms["sGdmToBranchRowId"]);

                aQryParameters.Add(new QueryParameter() { Name = "@nGdmFromBranchRowId", Value = nGdmFromBranchRowId });
                aQryParameters.Add(new QueryParameter() { Name = "@nGdmToBranchRowId", Value = nGdmToBranchRowId });

                aQryResult = RafaiWFOrmImplementation.getSqlQueryResults("lgt_sp_getRouteConfigToBranchList", CommandType.StoredProcedure, aQryParameters, 1);
                oRetResponse.DataOutPackets["GdmRouteCount"] = String.Format("{0}", aQryResult[0].Count);
                if (aQryResult[0].Count > 0)
                {
                    oRetResponse.DataOutPackets["GdmRouteStatusMsg"] = String.Format("Route(s) found ('{0}') for to branch, only GCs on configured routes can be added to GDM", aQryResult[0].Count);
                }
                else
                {
                    oRetResponse.DataOutPackets["GdmRouteStatusMsg"] = "Route(s) NOT found for to branch, so multi routes GCs can be added to GDM";
                }
            }
            catch (Exception oException)
            {
                oRetResponse = new ApiOutputWrap()
                {
                    Result = -1,
                    ErrorMsg = "Error while fetching Configured Gdm Routes",
                    DataOutPackets = new Dictionary<string, string>()
                };
                ApiLogService.writeExceptionApiLog("isGdmRoutesConfigured()", oException);
            }
            ApiLogService.writeApiLog(LogType.Debug, "isGdmRoutesConfigured() 01",
                    String.Format("No of GDM configured routes, from branch {0} to branch {1} = {2}",
                    nGdmFromBranchRowId, nGdmToBranchRowId, aQryResult[0].Count)
                );
            return oRetResponse;
        }

        /* Pradeep 25-07-2024 
         * Only called from UI i.e. data service dispatcher only 'lCalledFromPreSaveValidations' reserved for future
         * not used as of now.  If any pre save validations needed in future it can get used.
         */
        public static ApiOutputWrap getLhsNoToLinkGdm(string sParms, Boolean lCalledFromPreSaveValidations = false)
        {
            List<QueryParameter> aQryParameters = new List<QueryParameter>();
            List<List<Hashtable>> aQryResult = null!;
            Dictionary<string, string> oParms = new Dictionary<string, string>();
            int nVehicleNoRowId = 0; int nLoginBranchRowId = 0; int nGdmBranchRowId=0;

            string sLhsCode = ""; string sLhsText = "";
            string sStatusMsg1 = "Lhs No '{0}' found. current new GDM will be added to LHS while saving.";
            string sStatusMsg2 = "Lhs No not found, current new GDM will not be linked to any LHS while saving";

            /* Empty result */
            ApiOutputWrap oRetResponse = new ApiOutputWrap()
            {
                Result = 1,
                ErrorMsg = "",
                DataOutPackets = new Dictionary<string, string>() { { "LhsNo", "" }, { "StatusMsg", "" } }
            };
            try
            {
                oParms = JsonConvert.DeserializeObject<Dictionary<string, string>>(sParms)!;
                nVehicleNoRowId = Int32.Parse(oParms["sVehicleNoRowId"]);
                nLoginBranchRowId = Int32.Parse(oParms["sLoginBranchRowId"]);
                nGdmBranchRowId= Int32.Parse(oParms["GdmBranchRowId"]);
                ApiLogService.writeApiLog(LogType.Debug, "getLhsNoToLinkGdm() 01", String.Format("Input parameters {0},{1}", nVehicleNoRowId, nLoginBranchRowId, nGdmBranchRowId));

                aQryParameters.Add(new QueryParameter() { Name = "@nVehicleNoRowId", Value = nVehicleNoRowId });
                aQryParameters.Add(new QueryParameter() { Name = "@nLoginBranchRowId", Value = nLoginBranchRowId });
                aQryParameters.Add(new QueryParameter() { Name = "@GdmBranchRowId", Value = nGdmBranchRowId });
                aQryResult = RafaiWFOrmImplementation.getSqlQueryResults("lgt_sp_getLhsNoToLinkGdm", CommandType.StoredProcedure, aQryParameters, 1);

                if (aQryResult[0].Count > 0)
                {
                    sLhsCode = String.Format("{0}", aQryResult[0][0]["Code"]);
                    sLhsText = String.Format("{0}", aQryResult[0][0]["Text"]);
                    oRetResponse.DataOutPackets["LhsNo"] = String.Format("{{ 'Code': '{0}', 'Text': '{1}' }}", sLhsCode, sLhsText).Replace("'", "\"");
                    oRetResponse.DataOutPackets["StatusMsg"] = String.Format(sStatusMsg1, sLhsText);
                }
                else
                {
                    oRetResponse.DataOutPackets["LhsNo"] = "";
                    oRetResponse.DataOutPackets["StatusMsg"] = sStatusMsg2;
                }
            }
            catch (Exception oException)
            {
                oRetResponse = new ApiOutputWrap()
                {
                    Result = -1,
                    ErrorMsg = "Error while fetching Lhs No",
                    DataOutPackets = new Dictionary<string, string>()
                };
                ApiLogService.writeExceptionApiLog("getLhsNoToLinkGdm()", oException);
            }
            ApiLogService.writeApiLog(LogType.Debug, "getLhsNoToLinkGdm() 02", String.Format("Result {0}", JsonConvert.SerializeObject(oRetResponse)));

            return oRetResponse;
        }

        public static ApiOutputWrap saveGdmEntityGraphMain(string sUserEntryGdmEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveGdmData = new Dictionary<string, string>();

            GdmEntity? oUserEntryGdmEntity = null;
            GdmEntity? oSavedGdmEntity = null;
            string sStatusMsg = "";
            string sStatusMsgConsolidate = ""; int nEwayBillResultFlag = 0;
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewGdmEntry = false;
            Boolean lIsEwayBillApplicable = Int32.Parse(AppGlobalConfigData.CATCHED_APP_VAR_DATA["CHECKGDM_EWAYBILL"]) > 0 ? true : false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryGdmEntity = JsonConvert.DeserializeObject<GdmEntity>(sUserEntryGdmEntityGraph);
                lIsNewGdmEntry = (oUserEntryGdmEntity.gdmHead.DataState.DBAction == DBActionState.Create) ? true : false;

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  
                oRetResponse = managePreSaveValidations(oUserEntryGdmEntity, lIsNewGdmEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (oUserEntryGdmEntity.gdmHead.DataState.DBAction == DBActionState.Create) ?
                        "New Gdm Entry created successfully with Gdm Id as '{0}'." : "Existing Gdm Entry with Id '{0}' saved successfully.";

                    oPreSaveGdmData = managePreSaveGdmData(oUserEntryGdmEntity!, oLogisticSessionData);
                    if (oPreSaveGdmData.ContainsKey("ChallanNotFinalError"))
                    {
                        oRetData.Add("StatusMsg", oPreSaveGdmData["ChallanNotFinalError"]);
                        return new ApiOutputWrap() { Result = -1, ErrorMsg = oPreSaveGdmData["ChallanNotFinalError"], DataOutPackets = oRetData };
                    }
                    if (oPreSaveGdmData.ContainsKey("VehicleLoadError"))
                    {
                        oRetData.Add("StatusMsg", oPreSaveGdmData["VehicleLoadError"]);
                        return new ApiOutputWrap() { Result = -1, ErrorMsg = oPreSaveGdmData["VehicleLoadError"], DataOutPackets = oRetData };
                    }
                    if (oPreSaveGdmData.ContainsKey("GdmNotInRoute"))
                    {
                        oRetData.Add("StatusMsg", oPreSaveGdmData["GdmNotInRoute"]);
                        return new ApiOutputWrap() { Result = -1, ErrorMsg = oPreSaveGdmData["GdmNotInRoute"], DataOutPackets = oRetData };
                    }
                    if (oPreSaveGdmData.ContainsKey("LRAlreadyUsedError"))
                    {
                        oRetData.Add("StatusMsg", oPreSaveGdmData["LRAlreadyUsedError"]);
                        return new ApiOutputWrap() { Result = -1, ErrorMsg = oPreSaveGdmData["LRAlreadyUsedError"], DataOutPackets = oRetData };
                    }
                    string priviousvehicletext = oUserEntryGdmEntity.gdmHead.PriviousRtoNo;
                    oSavedGdmEntity = saveGdmEntityGraphByOrm(oUserEntryGdmEntity!, oPreSaveGdmData, oLogisticSessionData);

                    /* Pradeep 02-07-2024 eway bill generation made app variable 'CHECKGDM_EWAYBILL' based nEwayBillResultFlag = 0
                     * if app variable set to bypass eway bill else result of eway bill generation as value 
                    */
                    if (lIsEwayBillApplicable)
                    {
                        nEwayBillResultFlag = ConsolidateEwaybillMain(oPreSaveGdmData["AddedGcRowIds"], priviousvehicletext , oSavedGdmEntity, lIsNewGdmEntry, oLogisticSessionData, ref sStatusMsgConsolidate);
                    }
                    ApiLogService.writeApiLog(LogType.Debug, "saveGdmEntityGraphMain() 01",
                        String.Format("Is Way Bill API called?, GdmId, Eway Bill Result, eway bill status msg = '{0}', '{1}', '{2}', '{3}'",
                            (lIsEwayBillApplicable) ? "Yes" : "No", oSavedGdmEntity.gdmHead.GdmId, nEwayBillResultFlag, sStatusMsgConsolidate));

                    if (nEwayBillResultFlag > 1)  // It means save success and consolidate ewaybill failed
                    {
                        //oRetData.Add("DocRowId", String.Format("{0}", "-1"));
                        //oRetData.Add("DocEntityId", "");
                        oRetData.Add("DocRowId", String.Format("{0}", oSavedGdmEntity.gdmHead.RowId));
                        oRetData.Add("DocEntityId", oSavedGdmEntity.gdmHead.GdmId!);
                        //  oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedGdmEntity.gdmHead.GdmId!));
                        // Assuming sStatusMsg has one {0}
                        oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedGdmEntity.gdmHead.GdmId!) + " " + sStatusMsgConsolidate);


                        //oRetData.Add("DataEntity", JsonConvert.SerializeObject(oPreSaveGdmData));

                        // oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sStatusMsgConsolidate, DataOutPackets = oRetData };
                        if (lIsNewGdmEntry)
                        {
                            oRetData.Add("DataEntity", JsonConvert.SerializeObject(getGdmEntityGraph(-1)));
                        }
                        else
                        {
                            oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedGdmEntity));
                        }
                        oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
                    }
                    else                        // else it means save and eway bill generation both success 
                    {
                        oRetData.Add("DocRowId", String.Format("{0}", oSavedGdmEntity.gdmHead.RowId));
                        oRetData.Add("DocEntityId", oSavedGdmEntity.gdmHead.GdmId!);
                        oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedGdmEntity.gdmHead.GdmId!) + " " + sStatusMsgConsolidate);

                        if (lIsNewGdmEntry)
                        {
                            oRetData.Add("DataEntity", JsonConvert.SerializeObject(getGdmEntityGraph(-1)));
                        }
                        else
                        {
                            oRetData.Add("DataEntity", JsonConvert.SerializeObject(oSavedGdmEntity));
                        }
                        oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
                    }
                }
            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** saveGdmEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("saveGdmEntityGraphMain()", oException);
            }
            return oRetResponse;
        }

        /* Pradeep 25-07-2024 
         * Previous version TUR + Vehicle MUST be in ready for loading as pre save validation removed 
         * as of now it is just empty success if need to add in future just add here pre save validation(s) 
         */
        private static ApiOutputWrap managePreSaveValidations(GdmEntity oUserEntryGdmEntity, Boolean lIsNewGdm, LogisticSessionData oLogisticSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };
            /* Add pre save validations as needed in future ... */
            return oRetResponse;
        }

        /* 
         * This function manage pre save data issues like and returns 
         * (a) (return value) pre save data like list of added and deleted lrs  
         * (b) (by ref update to entity instance) manual updates like sum weight, gdm id etc 
         * (c) If new GDM calls new num scheme setup for each new save and GDM id field is set to new GDM id
        */
        private static Dictionary<string, string> managePreSaveGdmData(GdmEntity oUserEntryGdmEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            GdmHead oGdmHead = oUserEntryGdmEntity.gdmHead!;
            double? dWeigtht = 0;
            string sAddedGcRowIds = "", sDeletedGcRowIds = "";

            //ApiLogService.writeApiLog(LogType.Debug, "managePreSaveGdmData() 01",
            //    String.Format("{0} {1}", oGdmHead.DataState.DBAction, JsonConvert.SerializeObject(oGdmHead.LhsNoToLink)));

            // Gdm can be added to LHS only during new GDM save else ignore value from UI by sending Lhs head row id = -1
            // Edit loads clear this optional reference. Never emit an empty SQL argument.
            int linkedLhsRowId;
            oRetValues.Add("LhsHeadRowId", int.TryParse(oGdmHead.LhsNoToLink?.Code, out linkedLhsRowId)
                && linkedLhsRowId > 0 ? linkedLhsRowId.ToString() : "-1");

            // Update manual fields 1st create specific 
            if (oGdmHead.DataState.DBAction == DBActionState.Create)
            {
                // Pradeep 12-Jan-2024 Now one time script will migrate all branches at go live
                // migrateBranchToNewGdmIdScheme(oLogisticSessionData); 

                oGdmHead.CreatedByBranch.Code = oLogisticSessionData.LoginBranch.Code;
                oGdmHead.FromBranch.Code = oLogisticSessionData.LoginBranch.Code;
                oGdmHead.CreatedByUser.Code = oLogisticSessionData.LoginUser.Code;
                oGdmHead.CreatedForAccount.Code = oLogisticSessionData.LoginAccount.Code;
                oGdmHead.CreatedByDept.Code = oLogisticSessionData.LoginDept.Code;
            }

            // Applicable for create and update both, make sure no GDM head field changed still gdm should be updated in SQL
            foreach (GdmScreenDetail oGdmDetail in oUserEntryGdmEntity.gdmScreenDetail)
            {
                dWeigtht = dWeigtht + ((oGdmDetail.DataState.DBAction != DBActionState.Delete) ? oGdmDetail.LrActualWeight : 0);
            }
            oGdmHead.GdmWeight = dWeigtht;
            oGdmHead.DataState.DBAction = (oGdmHead.DataState.DBAction == DBActionState.Create) ? oGdmHead.DataState.DBAction : DBActionState.Update;

            // get added and deleted GC nos as comma seprated list
            List<string> aAddedGcRowIds = new List<string>(); List<string> aDeletedGcRowIds = new List<string>();

            foreach (GdmScreenDetail oGdmDetail in oUserEntryGdmEntity.gdmScreenDetail)
            {
                if (oGdmDetail.DataState.DBAction == DBActionState.Create)
                {
                    aAddedGcRowIds.Add(oGdmDetail.DispatchedLr.Code!);
                }
                else if (oGdmDetail.DataState.DBAction == DBActionState.Delete)
                {
                    aDeletedGcRowIds.Add(oGdmDetail.DispatchedLr.Code!);
                }
            }
            sAddedGcRowIds = string.Join(",", aAddedGcRowIds.ToArray());
            sDeletedGcRowIds = string.Join(",", aDeletedGcRowIds.ToArray());

            oRetValues.Add("AddedGcRowIds", sAddedGcRowIds);
            oRetValues.Add("DeletedGcRowIds", sDeletedGcRowIds);

           
            if (!string.IsNullOrWhiteSpace(sAddedGcRowIds))
            {
                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_checkChallanFinalStatus", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@sAddedGcRowIds", sAddedGcRowIds);

                        try
                        {
                            oSqlConn.Open();
                            using (SqlDataReader reader = oSqlCmd.ExecuteReader())
                            {
                                List<string> notFinalLrIds = new List<string>();

                                while (reader.Read())
                                {
                                    string lrId = reader["lr_id"]?.ToString();
                                    if (!string.IsNullOrEmpty(lrId))
                                    {
                                        notFinalLrIds.Add(lrId);
                                    }
                                }

                                if (notFinalLrIds.Any())
                                {
                                    string resultMessage = "Please remove LR(s): " + string.Join(", ", notFinalLrIds) + " because their challan is not finalized.";
                                    oRetValues["ChallanNotFinalError"] = resultMessage;
                                    return oRetValues;
                                }
                            }
                        }
                        catch (SqlException ex)
                        {
                            throw new Exception("Unexpected SQL error during challan check: " + ex.Message);
                        }
                    }
                }
            }

            string nLoginBranch = oLogisticSessionData.LoginBranch.Code;
            string nVehicleId = oUserEntryGdmEntity.gdmHead.VehicleRtoNo.Code;
            //string lhsCode = oUserEntryGdmEntity.gdmHead.LhsNoToLink.Code;
            int lhsCode = 0;
            int.TryParse(oUserEntryGdmEntity.gdmHead.LhsNoToLink?.Code, out lhsCode);
            if (lhsCode <= 0)
            {

                if (oUserEntryGdmEntity.gdmHead.RowId <= 0 || oUserEntryGdmEntity.gdmHead.PriviousRtoNo != oUserEntryGdmEntity.gdmHead.VehicleRtoNo.Text)
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_isvehiclereadytoload", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@sLoginBranch", nLoginBranch);
                            oSqlCmd.Parameters.AddWithValue("@sRtoNo", nVehicleId);
                            // oSqlCmd.Parameters.AddWithValue("@lhsCode", lhsCode);

                            try
                            {
                                oSqlConn.Open();
                                using (SqlDataReader reader = oSqlCmd.ExecuteReader())
                                {
                                    if (reader.Read())
                                    {
                                        string rtoNo = reader["rto_no"]?.ToString();
                                        string lhsNo = reader["LhsNo"]?.ToString();
                                        string branchName = reader["BranchName"]?.ToString();
                                        string statusName = reader["VehicleStatus"]?.ToString();

                                        string errorMsg = $"Selected RTO No '{rtoNo}' is already used in LHS '{lhsNo}' and is marked '{statusName}' at branch '{branchName}'. Please unload the vehicle before reuse.";
                                        oRetValues["VehicleLoadError"] = errorMsg;
                                        return oRetValues;
                                    }
                                }
                            }
                            catch (SqlException ex)
                            {
                                throw new Exception("Error during vehicle readiness validation: " + ex.Message);
                            }
                        }
                    }
                }
                  }

            if (lhsCode > 0)
            {
                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_checkGdmExistsInLhsRouteForGdm", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;

                        oSqlCmd.Parameters.AddWithValue("@GdmToBranchId", oUserEntryGdmEntity.gdmHead.ToBranch.Code);
                        oSqlCmd.Parameters.AddWithValue("@lhsRowId", oUserEntryGdmEntity.gdmHead.LhsNoToLink?.Code);

                        try
                        {
                            oSqlConn.Open();

                            using (SqlDataReader reader = oSqlCmd.ExecuteReader())
                            {
                                string toBranchId = null;
                                string errorMessage = null;

                                if (reader.Read())
                                {
                                    toBranchId = reader["ToBranchId"] != DBNull.Value
                                        ? reader["ToBranchId"].ToString()
                                        : null;

                                    errorMessage = reader["ErrorMessage"] != DBNull.Value
                                        ? reader["ErrorMessage"].ToString()
                                        : null;
                                }

                                // If SP returned an error
                                if (!string.IsNullOrEmpty(errorMessage))
                                {
                                    string resultMessage =
                                        $"Branch {toBranchId} is not present in selected LHS route sequence. " +
                                        $"{errorMessage}";

                                    oRetValues["GdmNotInRoute"] = resultMessage;
                                    return oRetValues;
                                }
                            }

                        }
                        catch (SqlException ex)
                        {
                            throw new Exception("Unexpected SQL error during GDM route validation: " + ex.Message);
                        }
                    }
                }
            }

            if (!string.IsNullOrWhiteSpace(sAddedGcRowIds))
            {
                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_SP_CheckLRAlreadyUsedIn_GDM", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@LR_ROWIDS", sAddedGcRowIds);

                        try
                        {
                            oSqlConn.Open();

                            using (SqlDataReader reader = oSqlCmd.ExecuteReader())
                            {
                                List<string> usedLRs = new List<string>();


                                while (reader.Read())
                                {
                                    string lrNo = reader["lr_id"]?.ToString();

                                    if (!string.IsNullOrEmpty(lrNo))
                                    {
                                        usedLRs.Add(lrNo);
                                    }
                                }

                                if (usedLRs.Any())
                                {

                                    string resultMessage =
                                           "These LR(s) : " + string.Join(", ", usedLRs) + " are already added in another GDM please Remove or Refresh";

                                    oRetValues["LRAlreadyUsedError"] = resultMessage;
                                    return oRetValues;
                                }
                            }
                        }
                        catch (SqlException ex)
                        {
                            throw new Exception("Unexpected SQL error during LR check: " + ex.Message);
                        }
                    }
                }
            }


            return oRetValues;
        }

        private static void populateGdmDetailPocoList(GdmEntity oInSaveProcessGdmEntity, Dictionary<string, string> oPreSaveGdmData)
        {
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;

            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            {
                using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_populateGdmDetailPocoList", oSqlConn))
                {
                    oSqlCmd.CommandType = CommandType.StoredProcedure;
                    oSqlCmd.Parameters.AddWithValue("@nGdmHeadRowId", oInSaveProcessGdmEntity.gdmHead.RowId); /* oInSaveProcessGdmEntity.gdmHead.RowId);*/
                    //oSqlCmd.Parameters.AddWithValue("@sDeletedGcRowIds", oPreSaveGdmData["DeletedGcRowIds"]);
                    //oSqlCmd.Parameters.AddWithValue("@sAddedGcRowIds", oPreSaveGdmData["AddedGcRowIds"]);
                    oSqlCmd.Parameters.Add("@sDeletedGcRowIds", SqlDbType.VarChar, -1).Value = oPreSaveGdmData["DeletedGcRowIds"];
                    oSqlCmd.Parameters.Add("@sAddedGcRowIds", SqlDbType.VarChar, -1).Value = oPreSaveGdmData["AddedGcRowIds"];

                    oSqlConn.Open();
                    oSqlReader = oSqlCmd.ExecuteReader();
                    aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(GdmDetail), typeof(GdmDetail).GetProperties(), oSqlReader);
                    oInSaveProcessGdmEntity.gdmDetail = aDataObjects.Cast<GdmDetail>().ToList();
                    oSqlConn.Close();

                    foreach (GdmDetail oGdmDetail in oInSaveProcessGdmEntity.gdmDetail)
                    {
                        oGdmDetail.DataState.DBAction = (DBActionState)oGdmDetail.DbAction;
                    }
                }
                //ApiLogService.writeApiLog(LogType.Debug, "populateGdmDetailPocoList()", JsonConvert.SerializeObject(oInSaveProcessGdmEntity.gdmDetail));
            }
        }

        private static GdmEntity saveGdmEntityGraphByOrm(GdmEntity oPreProcessedGdmEntity, Dictionary<string, string> oPreSaveGdmData, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewGdmEntry = (oPreProcessedGdmEntity.gdmHead.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);

            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "GDM Save Block");

            object[] aTableObjects = { };
            GdmEntity oRetValue = new GdmEntity();
             Boolean lIsAdminUser = (oLogisticSessionData.LoginUserAccessClass.Text.ToUpper() == "ADMIN") ? true : false;
       //     bool lIsAdminUser =
       //string.Equals(
       //    oLogisticSessionData?.LoginUserAccessClass?.Text,
       //    "ADMIN",
       //    StringComparison.OrdinalIgnoreCase
       //);
            ApiLogService.writeApiLog(LogType.Debug, "saveGdmEntityGraphByOrm() 01", String.Format("Saved Begin. Gdm Entry mode is '{0}'", oPreProcessedGdmEntity.gdmHead.DataState.DBAction));

            /* Name the save block for expection error handling, declare and pre not needed in GDM */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "GDM Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            sPostSaveSql = @"
                    exec lgt_sp_postSaveGdmEntity 
                        @nGdmHeadRowId = {0},
                        @lIsNewGdmEntry = {1},
                        @nLoginBranchRowId = {2},
	                    @sFinancialYear = '{3}',   
                        @sAddedGcRowIds = '{4}', 
                        @sDeletedGcRowIds = '{5}',
                        @nLhsHeadRowId = {6},
                        @lIsAdminUser = {7};";

            if (lIsNewGdmEntry)
            {
                oPreProcessedGdmEntity.gdmHead.GdmId = Path.GetRandomFileName().Replace(".", "");
            }
            aTableObjects = new List<GdmHead>() { oPreProcessedGdmEntity.gdmHead! }.ToArray();
            oSaveSqls.Add("GdmHead",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(GdmHead)),
                        aTableObjects,
                        typeof(GdmHead).GetProperties(), -1)
                    );

            populateGdmDetailPocoList(oPreProcessedGdmEntity, oPreSaveGdmData);

            // The converter can return only changed items. Existing, unchanged
            // CNs still need their physical rows for scan validation/update.
            if (!lIsNewGdmEntry)
            {
                using var scanConnection = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn);
                using var scanCommand = new SqlCommand("SELECT * FROM tbl_gdm_details WHERE gdm_det2gdm_head = @head", scanConnection);
                scanCommand.Parameters.AddWithValue("@head", oPreProcessedGdmEntity.gdmHead.RowId);
                scanConnection.Open();
                using var scanReader = scanCommand.ExecuteReader();
                var savedItems = RafaiWFOrmImplementation.getSqlToObject(typeof(GdmDetail), typeof(GdmDetail).GetProperties(), scanReader).Cast<GdmDetail>();
                foreach (var item in savedItems)
                {
                    if (oPreProcessedGdmEntity.gdmDetail.Any(x => x.RowId == item.RowId)) continue;
                    if (!oPreProcessedGdmEntity.gdmScreenDetail.Any(x => x.DataState.DBAction != DBActionState.Delete
                        && x.DispatchedLr.Code == item.LrHeadRowId.ToString())) continue;
                    item.DataState.DBAction = DBActionState.Read;
                    oPreProcessedGdmEntity.gdmDetail.Add(item);
                }
            }
            // Local quick check: transfer scanned counts before ORM detail save.
            foreach (var screen in oPreProcessedGdmEntity.gdmScreenDetail
                .Where(x => x.DataState.DBAction != DBActionState.Delete))
            {
                int remaining = screen.ScannedQty;
                var rows = oPreProcessedGdmEntity.gdmDetail
                    .Where(x => x.LrHeadRowId.ToString() == screen.DispatchedLr.Code
                             && x.DataState.DBAction != DBActionState.Delete)
                    .OrderBy(x => x.LrDetailsRowId).ToList();
                if (rows.Count == 0 || remaining < 0
                    || remaining > rows.Sum(x => x.LrItemQty ?? 0))
                    throw new InvalidOperationException($"Invalid GDM scanned quantity for LR {screen.DispatchedLr.Text}: scanned {remaining}, detail rows {rows.Count}, detail capacity {rows.Sum(x => x.LrItemQty ?? 0)}.");
                foreach (var row in rows)
                {
                    double qty = row.LrItemQty ?? 0;
                    if (double.IsNaN(qty) || double.IsInfinity(qty)
                        || qty < 0 || qty > int.MaxValue || qty != Math.Truncate(qty))
                        throw new InvalidOperationException("Invalid package quantity.");
                    int count = Math.Min(remaining, (int)qty);
                    remaining -= count;
                    if (row.ScannedQty == count) continue;
                    row.ScannedQty = count;
                    if (row.DataState.DBAction != DBActionState.Create)
                        row.DataState.DBAction = DBActionState.Update;
                }
            }
            //end 
            aTableObjects = oPreProcessedGdmEntity.gdmDetail.ToArray();
            oSaveSqls.Add("GdmDetail",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(GdmDetail)),
                        aTableObjects,
                        typeof(GdmDetail).GetProperties(), oPreProcessedGdmEntity.gdmHead.RowId)
                    );

            sSaveSql = sSaveSql + oSaveSqls["GdmHead"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["GdmHead"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["GdmHead"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["GdmDetail"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["GdmDetail"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["GdmDetail"].UpdateSql;

            sPostSaveSql = String.Format(sPostSaveSql,
                    oPreProcessedGdmEntity.gdmHead.RowId, (@lIsNewGdmEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    oPreSaveGdmData["AddedGcRowIds"], oPreSaveGdmData["DeletedGcRowIds"],
                    oPreSaveGdmData["LhsHeadRowId"], (@lIsAdminUser ? "1" : "0")
                );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "saveGdmEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);
            oRetValue = getGdmEntityGraph(oPreProcessedGdmEntity.gdmHead.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "saveGdmEntityGraphByOrm() 03", String.Format("Save Done. Row Id, Gdm Id are {0} {1}", oRetValue.gdmHead.RowId, oRetValue.gdmHead.GdmId));

            return oRetValue;
        }

        private static GdmEntity saveGdmEntityGraphByStoredProc(GdmEntity oPreProcessedGdmEntity, Dictionary<string, string> oPreSaveGdmData, LogisticSessionData oLogisticSessionData)
        {
            GdmEntity oRetValue = new GdmEntity();
            int nLoginBranchRowId = 0; int nLhsHeadRowId = 0; int nGdmEntityRowId = 0;
            Boolean lIsNewGdmEntry = (oPreProcessedGdmEntity.gdmHead.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);

            ApiLogService.writeApiLog(LogType.Debug, "saveGdmEntityGraphByStoredProc() 01", String.Format("Saved Begin. Gdm Entry mode is '{0}'", oPreProcessedGdmEntity.gdmHead.DataState.DBAction));

            using (SqlConnection oConnection = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            {
                using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_saveGdmEntityGraph", oConnection))
                {
                    Int32.TryParse(oLogisticSessionData.LoginBranch.Code, out nLoginBranchRowId);
                    Int32.TryParse(oPreSaveGdmData["LhsHeadRowId"], out nLhsHeadRowId);

                    oSqlCmd.CommandType = CommandType.StoredProcedure;

                    // Add standard fixed parameters.  @sExcludeRowIds alwyas passed to avoid confusion in SQL coding 
                    oSqlCmd.Parameters.AddWithValue("@sGdmEntityGraphAsJson", JsonConvert.SerializeObject(oPreProcessedGdmEntity));
                    oSqlCmd.Parameters.AddWithValue("@nLoginBranchRowId", nLoginBranchRowId);
                    oSqlCmd.Parameters.AddWithValue("@sFinancialYear", sFinancialYear);
                    oSqlCmd.Parameters.AddWithValue("@sAddedGcRowIds", oPreSaveGdmData["AddedGcRowIds"]);
                    oSqlCmd.Parameters.AddWithValue("@sDeletedGcRowIds", oPreSaveGdmData["DeletedGcRowIds"]);
                    oSqlCmd.Parameters.AddWithValue("@nLhsHeadRowId", nLhsHeadRowId);
                    oSqlCmd.Parameters.AddWithValue("@lIsNewGdmEntry", lIsNewGdmEntry);

                    oConnection.Open();
                    SqlDataReader oSqlReader = oSqlCmd.ExecuteReader();

                    while (oSqlReader.Read())
                    {
                        nGdmEntityRowId = oSqlReader.GetInt32("GdmEntityRowId");
                    }
                    oConnection.Close();
                }
                oRetValue = getGdmEntityGraph(nGdmEntityRowId);
                ApiLogService.writeApiLog(LogType.Debug, "saveGdmEntityGraphByStoredProc() 02", String.Format("Save Done. Row Id, Gdm Id are {0} {1}", oRetValue.gdmHead.RowId, oRetValue.gdmHead.GdmId));
                return oRetValue;
            }
        }

        private static void migrateBranchToNewGdmIdScheme(LogisticSessionData oLogisticSessionData)
        {
            int nLoginBranchRowId = 0;

            try
            {
                Int32.TryParse(oLogisticSessionData.LoginBranch.Code, out nLoginBranchRowId);

                using (SqlConnection oConnection = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_migrateBranchToNewGdmIdScheme", oConnection))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@nLoginBranchRowId", nLoginBranchRowId);

                        oConnection.Open();
                        oSqlCmd.ExecuteNonQuery();
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception inmigrateBranchToNewGdmIdScheme()", oException);
            }
        }

        private static string getNewGdmId(LogisticSessionData oLogisticSessionData)
        {
            int nLoginBranchRowId = 0;
            string sFinancialYear = "";
            string sNewGdmId = "";
            string sFailedMessage = "";

            try
            {
                Int32.TryParse(oLogisticSessionData.LoginBranch.Code, out nLoginBranchRowId);
                sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);

                using (SqlConnection oDBConnection = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getNewGdmId", oDBConnection))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@nLoginBranchRowId", nLoginBranchRowId);
                        oSqlCmd.Parameters.AddWithValue("@sFinancialYear", sFinancialYear);

                        SqlParameter oNewGdmId = oSqlCmd.Parameters.Add("@sNewGdmId", SqlDbType.VarChar, 20);
                        oNewGdmId.Direction = ParameterDirection.Output;

                        if (oDBConnection.State == ConnectionState.Open) { oDBConnection.Close(); }
                        oDBConnection.Open();
                        oSqlCmd.ExecuteNonQuery();

                        sNewGdmId = (string)(oNewGdmId.Value);

                        oDBConnection.Close();

                        if (sFailedMessage.Trim().Length > 0)
                        {
                            throw new Exception(sFailedMessage);
                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception getNewGdmId()", oException);
            }
            return sNewGdmId;
        }

        private static int ConsolidateEwaybillMain(string sAddedRowIds, string priviousvehicletext, GdmEntity oSavedGdmEntity, Boolean lIsNewGdmEntry, LogisticSessionData oLogisticSessionData, ref string sEwayBillResultMsg)
        {
            int nRetResultFlag = 0;
          string sLrRowIds = sAddedRowIds;
           //string sLrRowIds = "12345";
            //foreach (GdmScreenDetail oLr in oSavedGdmEntity.gdmScreenDetail)
            //{
            //    if (oLr.DataState.DBAction == DBActionState.Create)
            //    {
            //        if (sLrRowIds == "") { sLrRowIds += oLr.DispatchedLr.Code; } else { sLrRowIds += "," + oLr.DispatchedLr.Code; }
            //    }
            //}
            string sConsolidateEwaybillResult = " ";
            if (sLrRowIds.Length > 4 || priviousvehicletext != oSavedGdmEntity.gdmHead.VehicleRtoNo.Text)
            {
                sConsolidateEwaybillResult = GenerateConsolidateEwaybill(oSavedGdmEntity.gdmHead.RowId.ToString(), oLogisticSessionData.LoginBranch.Code!, "GDM");
            }
            sConsolidateEwaybillResult = sConsolidateEwaybillResult.Replace("\"", "");
            if (sConsolidateEwaybillResult != " ")
            {
                if (sConsolidateEwaybillResult.Contains("Generated Succussfully"))
                {
                    nRetResultFlag = 1;
                    sEwayBillResultMsg += "  - " + sConsolidateEwaybillResult;

                }
                else
                {
                    nRetResultFlag = 2;
                    sEwayBillResultMsg += "'Generating Consoledate Ewaybill is failed'  " + sConsolidateEwaybillResult;

                    //if (!RevertGDM_details(Convert.ToString(oSavedGdmEntity.gdmHead.RowId), sLrRowIds, lIsNewGdmEntry ? "Insert" : "Update"))
                    //{
                    //    sEwayBillResultMsg += "'Generating Consoledate Ewaybill is failed, Reverting Gdm details is failed'  " + sConsolidateEwaybillResult;
                    //}
                    //else
                    //{
                    //    sEwayBillResultMsg += "Please Remove lr and save gdm again.!!! 'Problem in Generating consoledate Ewaybill no. ' " + sConsolidateEwaybillResult;
                    //}
                }
            }
            return nRetResultFlag;
        }

        private static string GenerateConsolidateEwaybill(string sGdmRowId, string sLoginBranchRowid, string DocType)
        {
            ApiLogService.writeApiLog(LogType.Debug, "GenerateConsolidateEwaybill() 01", String.Format("Consolidate Ewb Start. GDM Row Id - {0}, Branch - {1} , DocType {2}", sGdmRowId, sLoginBranchRowid, DocType));

            ConsolidateEwaybillRequest oRequest = new ConsolidateEwaybillRequest();
            oRequest.DocRowId = sGdmRowId;
            oRequest.LoginBranchRowId = sLoginBranchRowid;
            oRequest.DocType = DocType;
            string sResult = "";
            //string apiUrl = AppConfig.ConsolidateEwaybillApiUrl;
            string apiUrl = AppGlobalConfigData.ConsolidateEwaybillApiUrl;

            // JSON payload to send in the request body (replace with your actual payload)
            string jsonPayload = JsonConvert.SerializeObject(oRequest);// "{ \"key\": \"value\" }";

            // Create an instance of HttpClient
            using (HttpClient client = new HttpClient())
            {
                try
                {
                    // Set the content type of the request
                    client.DefaultRequestHeaders.Accept.Add(new System.Net.Http.Headers.MediaTypeWithQualityHeaderValue("application/json"));

                    // Create the HTTP content with JSON payload
                    HttpContent content = new StringContent(jsonPayload, Encoding.UTF8, "application/json");

                    // Make the POST request and get the Task
                    Task<HttpResponseMessage> task = client.PostAsync(apiUrl, content);

                    // Block and get the result synchronously
                    HttpResponseMessage response = task.Result;

                    // Check if the request was successful (status code 2xx)
                    if (response.IsSuccessStatusCode)
                    {
                        // Read and print the response content
                        sResult = response.Content.ReadAsStringAsync().Result;
                    }
                    else
                    {
                        sResult = response.StatusCode.ToString();
                        // Print the error status code
                        //Console.WriteLine("Error: " + response.StatusCode);
                    }
                }
                catch (Exception ex)
                {
                    sResult = "Exception: " + ex.Message;
                    ApiLogService.writeExceptionApiLog("Exception GenerateConsolidateEwaybill()", ex);
                }
            }
            ApiLogService.writeApiLog(LogType.Debug, "GenerateConsolidateEwaybill() 02", String.Format("Consolidate Ewb Done. GDM Row Id - {0}, Branch - {1} , DocType {2}, Resut = {3}", sGdmRowId, sLoginBranchRowid, DocType, sResult));

            return sResult;
        }

        public static bool RevertGDM_details(string gdmrowid, string lrrow_id, string sMode)
        {
            try
            {
                using (SqlConnection oDBConnection = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("GetRevert_GDMDetails_Failuer_Consoledate", oDBConnection))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@gdm_id", gdmrowid.ToString());
                        oSqlCmd.Parameters.AddWithValue("@mode", sMode);
                        oSqlCmd.Parameters.AddWithValue("@lr_row_id", lrrow_id);

                        if (oDBConnection.State == ConnectionState.Closed) { oDBConnection.Open(); }

                        oSqlCmd.ExecuteNonQuery();

                        oDBConnection.Close();
                    }
                }
                return true;
            }
            catch (Exception ex)
            {
                ApiLogService.writeExceptionApiLog("Exception RevertGDM_details()", ex);

                return false;
            }
        }
    
    }
}
