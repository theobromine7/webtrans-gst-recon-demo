using LogisticsCoreApi.DataModel.RafaiWFOrm.Lr;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.AuxiliaryBill;
using LogisticsCoreApi.DataServices.Domain;
using LogisticsCoreApi.DomainDesign;
using Microsoft.Data.SqlClient;
using Newtonsoft.Json;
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
using System.Runtime.InteropServices;
using System.Text;
using System.Threading.Tasks;

namespace LogisticsCoreApi.DataServices.Transactions.AuxiliaryBill
{
    
     public class AuxiliaryBillDataAccess
     {
        public static Dictionary<string, string> CalulateGST(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            GSTCalulationEntity oGSTCalulationDATAEntity = new GSTCalulationEntity();

            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            try
            {
                int JWF_GST_STATE_COMPARE = Int32.Parse(oPageDataSpec["JWF_GST_STATE_COMPARE"]);
                int JWF_BUS_ACC_STATE = Int32.Parse(oPageDataSpec["JWF_BUS_ACC_STATE"]);
                int transportmode = Int32.Parse(oPageDataSpec["transportmode"]);

                string LRSstr = Convert.ToString(oPageDataSpec["LRSstr"]);
                if (!string.IsNullOrEmpty(LRSstr))
                {
                    // 🔥 Step 1: Split and group
                    var lrDict = new Dictionary<int, double>();

                    var items = LRSstr.Split(',');

                    foreach (var item in items)
                    {
                        if (string.IsNullOrWhiteSpace(item)) continue;

                        var parts = item.Split(':');
                        if (parts.Length != 2) continue;

                        int lrId = Convert.ToInt32(parts[0]);
                        double amount = Convert.ToDouble(parts[1]);

                        if (lrDict.ContainsKey(lrId))
                            lrDict[lrId] += amount;
                        else
                            lrDict[lrId] = amount;
                    }


                    LRSstr = string.Join(",", lrDict.Select(x => $"{x.Key}:{x.Value}"));
                }
                if (LRSstr != "")
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_CalculateGSTLRWiseForAuxiliaryBill", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@JWF_GST_STATE_COMPARE", JWF_GST_STATE_COMPARE);
                            oSqlCmd.Parameters.AddWithValue("@JWF_BUS_ACC_STATE", JWF_BUS_ACC_STATE);
                            oSqlCmd.Parameters.AddWithValue("@LRSstr", LRSstr);
                           // oSqlCmd.Parameters.AddWithValue("@transportmode", transportmode);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(AuxiliaryBillGSTDATA), typeof(AuxiliaryBillGSTDATA).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                oGSTCalulationDATAEntity.oAuxiliaryBillGSTDATA = aDataObjects.Cast<AuxiliaryBillGSTDATA>().ToList();
                            }
                        }
                    }
                }
                oRetValue.Add("CalulateGST", JsonConvert.SerializeObject(oGSTCalulationDATAEntity));
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in CalulateGST()", oException);
            }

            return oRetValue;
        }

       
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();

            oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            AuxiliaryBillEntity oAuxiliaryBillEntity = new AuxiliaryBillEntity();

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            oAuxiliaryBillEntity = getAuxiliaryBillEntityGraph(nEntityRowId, oLogisticSessionData);
            List<LrCharge> charges = new List<LrCharge>();
            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            {
                using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getLrCharges", oSqlConn))
                {
                    oSqlCmd.CommandType = CommandType.StoredProcedure;
                    oSqlConn.Open();
                    using (SqlDataReader oSqlReader = oSqlCmd.ExecuteReader())
                    {
                        charges = RafaiWFOrmImplementation.getSqlToObject(
                            typeof(LrCharge),
                            typeof(LrCharge).GetProperties(),
                            oSqlReader
                        ).Cast<LrCharge>().ToList();
                    }
                }
            }

            var chargeHeadKeys = charges.Select(charge => new
            {
                ChargeHead = charge.ChargeHead.Text,
                ChargeCode = charge.ChargeHead.Code
            }).ToList();
            

            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("AuxiliaryBillDataEntity", JsonConvert.SerializeObject(oAuxiliaryBillEntity));
            oRetValue.Add("AuxiliaryBillDetailsEmptyRecord", JsonConvert.SerializeObject(getAuxiliaryBillDetailEmptyRecord()));
          //  oRetValue.Add("AuxiliaryBillChargeDetailEmptyRecord", JsonConvert.SerializeObject(getAuxiliaryBillChallenChargesEmptyRecord()));
            oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));
            oRetValue.Add("LRDetailEmptyRecord", JsonConvert.SerializeObject(getLRDATAEmptyRecord()));
            oRetValue.Add("LRListDetailEmptyRecord", JsonConvert.SerializeObject(getListLRDATAEmptyRecord()));
            oRetValue.Add("ChargeHeadKeys", JsonConvert.SerializeObject(chargeHeadKeys));
            // oRetValue.Add("AuxCharges", JsonConvert.SerializeObject(auxcharges));


            return oRetValue;
        }

        private static void GetBillingState(int LoginBrachID, out int bsID, out string statName)
        {
            bsID = 0;
            statName = "";
            SqlDataReader oSqlReader = null!;
            List<object> aDataObjects = new List<object>();
            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            {
                using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_CheckHoBranch", oSqlConn))
                {
                    oSqlCmd.CommandType = CommandType.StoredProcedure;

                    try
                    {
                        oSqlCmd.Parameters.Add("@LoginBranchId", SqlDbType.Int);
                        oSqlCmd.Parameters.Add("@BiilingStateId", SqlDbType.Int).Direction = ParameterDirection.Output;
                        oSqlCmd.Parameters.Add("@BiilingStateName", SqlDbType.VarChar, 500).Direction = ParameterDirection.Output;

                        // set parameter values
                        oSqlCmd.Parameters["@LoginBranchId"].Value = LoginBrachID;
                        oSqlConn.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();
                        bsID = Convert.ToInt32(oSqlCmd.Parameters["@BiilingStateId"].Value);
                        statName = Convert.ToString(oSqlCmd.Parameters["@BiilingStateName"].Value);
                    }
                    catch (Exception oException)
                    {
                        ApiLogService.writeExceptionApiLog("Exception in getAuxiliaryBillEntityGraph()GetBillingState", oException);

                    }
                }
            }
        }


        private static void CheckUserAdmin(int UserID, out int IsAdmin)
        {
            IsAdmin = 0;

            SqlDataReader oSqlReader = null!;
            List<object> aDataObjects = new List<object>();
            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            {
                using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_CheckUserAdmin", oSqlConn))
                {
                    oSqlCmd.CommandType = CommandType.StoredProcedure;

                    try
                    {
                        oSqlCmd.Parameters.Add("@UserID", SqlDbType.Int);
                        oSqlCmd.Parameters.Add("@IsAdmin", SqlDbType.Int).Direction = ParameterDirection.Output;


                        // set parameter values
                        oSqlCmd.Parameters["@UserID"].Value = UserID;
                        oSqlConn.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();
                        IsAdmin = Convert.ToInt32(oSqlCmd.Parameters["@IsAdmin"].Value);

                    }
                    catch (Exception oException)
                    {
                        ApiLogService.writeExceptionApiLog("Exception in getAuxiliaryBillEntityGraph()CheckUserAdmin", oException);

                    }
                }
            }
        }

        private static LRData getLRDATAEmptyRecord()
        {
            LRData oRetValue = new LRData();
            ApiLogService.writeApiLog(LogType.Debug, "getLRDATAEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }
        private static List<LRData> getListLRDATAEmptyRecord()
        {
            List<LRData> oRetValue = new List<LRData>();
            ApiLogService.writeApiLog(LogType.Debug, "getListLRDATAEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        private static AuxiliaryBillDetails getAuxiliaryBillDetailEmptyRecord()
        {
            AuxiliaryBillDetails oRetValue = new AuxiliaryBillDetails();
            oRetValue.LrNo = new ObjectReference();
            oRetValue.LrChargeHeadId = new ObjectReference();
            oRetValue.LrPaymentType = new ObjectReference();
            ApiLogService.writeApiLog(LogType.Debug, "getAuxiliaryBillDetailEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        //private static AuxiliaryBillChallenChargeSales getAuxiliaryBillChallenChargesEmptyRecord()
        //{
        //    AuxiliaryBillChallenChargeSales oRetValue = new AuxiliaryBillChallenChargeSales();
        //    ApiLogService.writeApiLog(LogType.Debug, "getAuxiliaryBillChallenChargesEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
        //    return oRetValue;
        //}

        private static AuxiliaryBillEntity getAuxiliaryBillEntityGraph(int nEntityRowId, LogisticSessionData oLogisticSessionData)
        {
            AuxiliaryBillEntity oAuxiliaryBillEntity = new AuxiliaryBillEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            AppDropdownListElement oAppDropdownList = new AppDropdownListElement();
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = new Dictionary<string, List<AppDropdownListElement>>();

            try
            {
                int IsAdmin = 0;
                CheckUserAdmin(Convert.ToInt32(oLogisticSessionData.LoginUser.Code), out IsAdmin);
               // List<object> aGSTDataObjects = new List<object>();
               // aGSTDataObjects = GetGstDetails("lgt_sp_getGST");
               // oAuxiliaryBillEntity.AuxiliaryBillgstDetails = (AuxiliaryBillGstDetails)aGSTDataObjects[0];

                //List<object> aChargeDataObjects = new List<object>();
                //aChargeDataObjects = GetChargesDetails("lgt_sp_getChargesListForAuxiliaryBill");
                //oAuxiliaryBillEntity.AuxiliaryBillchargesDetails = aChargeDataObjects.Cast<AuxiliaryBillChargesDetails>().ToList();

                if (nEntityRowId < 0)
                {
                    oAuxiliaryBillEntity.auxiliaryBillHead = (AuxiliaryBillHead)RafaiWFOrmImplementation.getNewDataObject(typeof(AuxiliaryBillHead));

                    oAuxiliaryBillEntity.auxiliaryBillHead.EntryDate = DateTime.Now;
                    oAuxiliaryBillEntity.auxiliaryBillHead.isFinal = 0;
                    oAuxiliaryBillEntity.auxiliaryBillHead.isAdmin = IsAdmin;

                    int BsId = 0; string StateName = "";
                    GetBillingState(Convert.ToInt32(oLogisticSessionData.LoginBranch.Code), out BsId, out StateName);
                    oAuxiliaryBillEntity.auxiliaryBillHead.BillingState.Code = BsId.ToString();
                    oAuxiliaryBillEntity.auxiliaryBillHead.BillingState.Text = StateName.ToString();
                    oDropdownListData = UtilityDataAccess.getPageDropdownLists("CHALLEN_TYPE");
                    oAppDropdownList = UtilityDataAccess.getAppDropdownListElementByRefText(oDropdownListData, "CHALLEN_TYPE", "AuxiliaryBill");
                    oAuxiliaryBillEntity.auxiliaryBillHead.CashType.Code = oAppDropdownList.Code;
                    oAuxiliaryBillEntity.auxiliaryBillHead.CashType.Text = oAppDropdownList.Text;

                   // oAuxiliaryBillEntity.AuxiliaryBillchallenCharges = new List<AuxiliaryBillChallenChargeSales>();
                    oAuxiliaryBillEntity.auxiliaryBillDetails = new List<AuxiliaryBillDetails>();

                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getAuxiliaryBillEntityGraph", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(AuxiliaryBillHead), typeof(AuxiliaryBillHead).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                oAuxiliaryBillEntity.auxiliaryBillHead = (AuxiliaryBillHead)aDataObjects[0];
                                oAuxiliaryBillEntity.auxiliaryBillHead.DataState.DBAction = DBActionState.Update;
                                oAuxiliaryBillEntity.auxiliaryBillHead.isAdmin = IsAdmin;

                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(AuxiliaryBillDetails), typeof(AuxiliaryBillDetails).GetProperties(), oSqlReader);
                                oAuxiliaryBillEntity.auxiliaryBillDetails = aDataObjects.Cast<AuxiliaryBillDetails>().ToList();
                                oAuxiliaryBillEntity.auxiliaryBillDetails.ForEach(detail => detail.DataState.DBAction = DBActionState.Update);


                                //oSqlReader.NextResult();
                                //aDataObjects = new List<object>();
                                //aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(AuxiliaryBillChallenChargeSales), typeof(AuxiliaryBillChallenChargeSales).GetProperties(), oSqlReader);
                                //oAuxiliaryBillEntity.AuxiliaryBillchallenCharges = aDataObjects.Cast<AuxiliaryBillChallenChargeSales>().ToList();
                                //oAuxiliaryBillEntity.AuxiliaryBillchallenCharges.ForEach(detail => detail.DataState.DBAction = DBActionState.Update);

                            }
                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getAuxiliaryBillEntityGraph()", oException);

            }
            return oAuxiliaryBillEntity;
        }

        private static List<object> GetGstDetails(string ProcName)
        {
            SqlDataReader oSqlReader = null!;
            List<object> aDataObjects = new List<object>();
            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            {
                using (SqlCommand oSqlCmd = new SqlCommand(ProcName, oSqlConn))
                {
                    oSqlCmd.CommandType = CommandType.StoredProcedure;

                    try
                    {
                        oSqlConn.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(AuxiliaryBillGSTDATA), typeof(AuxiliaryBillGSTDATA).GetProperties(), oSqlReader);
                    }
                    catch (Exception oException)
                    {
                        ApiLogService.writeExceptionApiLog("Exception in getAuxiliaryBillEntityGraph() GetGstDetails", oException);
                    }
                }
                return aDataObjects;
            }
        }

        //private static List<object> GetChargesDetails(string ProcName)
        //{
        //    SqlDataReader oSqlReader = null!;
        //    List<object> aDataObjects = new List<object>();
        //    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
        //    {
        //        using (SqlCommand oSqlCmd = new SqlCommand(ProcName, oSqlConn))
        //        {
        //            oSqlCmd.CommandType = CommandType.StoredProcedure;

        //            try
        //            {
        //                oSqlConn.Open();
        //                oSqlReader = oSqlCmd.ExecuteReader();
        //                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(AuxiliaryBillChargesDetails), typeof(AuxiliaryBillChargesDetails).GetProperties(), oSqlReader);
        //            }
        //            catch (Exception oException)
        //            {
        //                ApiLogService.writeExceptionApiLog("Exception in getAuxiliaryBillEntityGraph() GetChargesDetails", oException);

        //            }
        //        }
        //    }
        //    return aDataObjects;
        //}

        private static Dictionary<string, string> managePreSaveAuxiliaryBillData(AuxiliaryBillEntity oUserEntryAuxiliaryBillEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            AuxiliaryBillHead oAuxiliaryBillchallenHead = oUserEntryAuxiliaryBillEntity.auxiliaryBillHead!;
            double? dWeigtht = 0;
            List<AuxiliaryBillLRSTATUS> oAuxiliaryBillLRSTATUS = new List<AuxiliaryBillLRSTATUS>();
            string sLRLastStatusIDs = "", sDeletedGcRowIds = "", sAddedGCRowIds = "",
            sDeletedChargesRowIds = "", sJSONData = ""; ;


            if (oAuxiliaryBillchallenHead.DataState.DBAction == DBActionState.Create)
            {
                oAuxiliaryBillchallenHead.CreatedByBranch.Code = oLogisticSessionData.LoginBranch.Code;

                oAuxiliaryBillchallenHead.CreatedByUser.Code = oLogisticSessionData.LoginUser.Code;
                oAuxiliaryBillchallenHead.CreatedForAccount.Code = oLogisticSessionData.LoginAccount.Code;
                oAuxiliaryBillchallenHead.CreatedByDept.Code = oLogisticSessionData.LoginDept.Code;
            }

            oAuxiliaryBillchallenHead.DataState.DBAction = (oAuxiliaryBillchallenHead.DataState.DBAction == DBActionState.Create) ? oAuxiliaryBillchallenHead.DataState.DBAction : DBActionState.Update;

            // get added and deleted GC nos as comma seprated list
            List<string> aLRLastStatusIDs = new List<string>(); List<string> aDeletedGcRowIds = new List<string>();
            List<string> aAddedGCRowIds = new List<string>();
            List<string> aDeletedChargesRowIds = new List<string>();

            foreach (AuxiliaryBillDetails oAuxiliaryBillDetail in oUserEntryAuxiliaryBillEntity.auxiliaryBillDetails)
            {
                if (oAuxiliaryBillDetail.DataState.DBAction == DBActionState.Delete)
                {
                    AuxiliaryBillLRSTATUS ooAuxiliaryBillLRSTATUS = new AuxiliaryBillLRSTATUS();
                    ooAuxiliaryBillLRSTATUS.LrRowId = int.Parse(oAuxiliaryBillDetail?.LrNo?.Code);
                    ooAuxiliaryBillLRSTATUS.StatusRowId = oAuxiliaryBillDetail.LastLrOpsStatus2AppElm;
                    ooAuxiliaryBillLRSTATUS.DbAction = "Delete";
                    oAuxiliaryBillLRSTATUS.Add(ooAuxiliaryBillLRSTATUS);
                    aDeletedGcRowIds.Add(oAuxiliaryBillDetail.LrNo.Code!);
                    aLRLastStatusIDs.Add(oAuxiliaryBillDetail.LastLrOpsStatus2AppElm.ToString()!);
                }
                if (oAuxiliaryBillDetail.DataState.DBAction == DBActionState.Create)
                {
                    aAddedGCRowIds.Add(oAuxiliaryBillDetail.LrNo.Code!);
                }
            }

            if (oAuxiliaryBillLRSTATUS.Count > 0)
            {

                sJSONData = JsonConvert.SerializeObject(oAuxiliaryBillLRSTATUS);
            }
            sLRLastStatusIDs = string.Join(",", aLRLastStatusIDs.ToArray());
            sDeletedGcRowIds = string.Join(",", aDeletedGcRowIds.ToArray());

            sAddedGCRowIds = string.Join(",", aAddedGCRowIds.ToArray());
            sDeletedChargesRowIds = string.Join(",", aDeletedChargesRowIds.ToArray());

            oRetValues.Add("LRLastStatusIDs", sLRLastStatusIDs);
            oRetValues.Add("DeletedGcRowIds", sDeletedGcRowIds);
            oRetValues.Add("AddedGCRowIds", sAddedGCRowIds);
            oRetValues.Add("JsonData", sJSONData);

            return oRetValues;
        }

        public static ApiOutputWrap saveEntityGraph(string sUserEntryAuxiliaryBillEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveAuxiliaryBillData = new Dictionary<string, string>();

            AuxiliaryBillEntity? oUserEntryAuxiliaryBillEntity = null;
            AuxiliaryBillEntity? oSavedAuxiliaryBillEntity = null;
            string sStatusMsg = "";
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewAuxiliaryBillEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);


                oUserEntryAuxiliaryBillEntity = JsonConvert.DeserializeObject<AuxiliaryBillEntity>(sUserEntryAuxiliaryBillEntityGraph);
                lIsNewAuxiliaryBillEntry = (oUserEntryAuxiliaryBillEntity.auxiliaryBillHead.DataState.DBAction == DBActionState.Create) ? true : false;


                sStatusMsg = (oUserEntryAuxiliaryBillEntity.auxiliaryBillHead.DataState.DBAction == DBActionState.Create) ?
                      "New Auxiliary Bill Entry created successfully with Auxiliary Bill as '{0}'." : "Existing Auxiliary Bill Entry with Id '{0}' saved successfully.";
                string sForChkLrNos = " ";
                int IsValid = 1; string InvalidLrs = "";
                //if (lIsNewAuxiliaryBillEntry)
                //{
                //    for (int i = 0; i < oUserEntryAuxiliaryBillEntity.auxiliaryBillDetails.Count; i++)
                //    {
                //        sForChkLrNos = sForChkLrNos + oUserEntryAuxiliaryBillEntity.auxiliaryBillDetails[i].LrNo + ",";
                //    }
                //    if (sForChkLrNos != "")
                //    {
                //        sForChkLrNos = sForChkLrNos.TrimEnd(',');

                //        ChekLrNtBilled(sForChkLrNos, out IsValid, out InvalidLrs);
                //    }
                //}
                //if (IsValid == 1)
                //{
                    oPreSaveAuxiliaryBillData = managePreSaveAuxiliaryBillData(oUserEntryAuxiliaryBillEntity!, oLogisticSessionData);
                    oSavedAuxiliaryBillEntity = saveEntityGraphByOrm(oUserEntryAuxiliaryBillEntity!, oPreSaveAuxiliaryBillData, oLogisticSessionData);

                    oRetData.Add("DocRowId", String.Format("{0}", oSavedAuxiliaryBillEntity.auxiliaryBillHead.RowId));
                    oRetData.Add("DocEntityId", String.Format("{0}", oSavedAuxiliaryBillEntity.auxiliaryBillHead.InvoiceNo));
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedAuxiliaryBillEntity.auxiliaryBillHead.InvoiceNo!));

                    if (lIsNewAuxiliaryBillEntry)
                    {
                        oRetData.Add("DataEntity", JsonConvert.SerializeObject(getAuxiliaryBillEntityGraph(-1, oLogisticSessionData)));
                    }
                    else
                    {
                        oRetData.Add("DataEntity", JsonConvert.SerializeObject(getAuxiliaryBillEntityGraph(oSavedAuxiliaryBillEntity.auxiliaryBillHead.RowId, oLogisticSessionData)));
                    }
                    oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
                //}
                //else
                //{
                //    string sErrorMsg = "Lrs already Billed : " + InvalidLrs;
                //    oRetData.Add("StatusMsg", sErrorMsg);
                //    oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                //}


            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** saveEntityGraph() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("saveEntityGraph()", oException);

            }
            return oRetResponse;
        }

        private static void ChekLrNtBilled(string LrNos, out int IsValid, out string InvalidLrs)
        {
            IsValid = 0;
            InvalidLrs = "";
            SqlDataReader oSqlReader = null!;
            List<object> aDataObjects = new List<object>();
            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            {
                using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_CheckLrStatusBilled", oSqlConn))
                {
                    oSqlCmd.CommandType = CommandType.StoredProcedure;

                    try
                    {
                        oSqlCmd.Parameters.Add("@LrJson", SqlDbType.VarChar, 5000);
                        oSqlCmd.Parameters.Add("@IsValid", SqlDbType.Int).Direction = ParameterDirection.Output;
                        oSqlCmd.Parameters.Add("@InvalidLrs", SqlDbType.VarChar, 500).Direction = ParameterDirection.Output;

                        // set parameter values
                        oSqlCmd.Parameters["@LrJson"].Value = LrNos;
                        oSqlConn.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();
                        IsValid = Convert.ToInt32(oSqlCmd.Parameters["@IsValid"].Value);
                        InvalidLrs = Convert.ToString(oSqlCmd.Parameters["@InvalidLrs"].Value);
                    }
                    catch (Exception oException)
                    {
                        ApiLogService.writeExceptionApiLog("Exception in getAuxiliaryBillEntityGraph()ChekLrNtBilled", oException);

                    }
                }
            }
        }
        private static AuxiliaryBillEntity saveEntityGraphByOrm(AuxiliaryBillEntity oPreProcessedAuxiliaryBillEntity, Dictionary<string, string> oPreSaveAuxiliaryBillData, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewAuxiliaryBillEntry = (oPreProcessedAuxiliaryBillEntity.auxiliaryBillHead.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear = oLogisticSessionData.FinancialYearObj.Text.Substring(oLogisticSessionData.FinancialYearObj.Text.Length - 2);

            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "Auxillary  Save Block");

            object[] aTableObjects = { };
            AuxiliaryBillEntity oRetValue = new AuxiliaryBillEntity();

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 01", String.Format("Saved Begin. auxillary invoice Entry mode is '{0}'", oPreProcessedAuxiliaryBillEntity.auxiliaryBillHead.DataState.DBAction));


            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "AuxiliaryBill Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            sPostSaveSql = @"
            exec lgt_sp_postSaveAuxiliaryBillEntity 
                @ChHDID = {0},
                @LoginBranchID = {1},
                @LoginAccountID = {2},
                @LoginUserID = '{3}',   
                @LoginDeptID = '{4}', 
                @isNew = {5},
                @sLRLastStatusIDs = '{6}', 
                @sDeletedGcRowIds = '{7}',
                @sAddedGCRowIds = '{8}',
                @JsonData = '{9}',
                @finYearID = '{10}'";


            if (lIsNewAuxiliaryBillEntry)
            {
                oPreProcessedAuxiliaryBillEntity.auxiliaryBillHead.InvoiceNo = Path.GetRandomFileName().Replace(".", "");
            }
            // Ensure TransportMode has default values if missing
            if (oPreProcessedAuxiliaryBillEntity?.auxiliaryBillHead?.TransportMode != null)
            {
                if (string.IsNullOrWhiteSpace(oPreProcessedAuxiliaryBillEntity.auxiliaryBillHead.TransportMode.Code) &&
                    string.IsNullOrWhiteSpace(oPreProcessedAuxiliaryBillEntity.auxiliaryBillHead.TransportMode.Text))
                {
                    oPreProcessedAuxiliaryBillEntity.auxiliaryBillHead.TransportMode.Code = "-1";
                    oPreProcessedAuxiliaryBillEntity.auxiliaryBillHead.TransportMode.Text = "";
                }
            }
            else
            {
                // If TransportMode itself is null, create it with default values
                oPreProcessedAuxiliaryBillEntity.auxiliaryBillHead.TransportMode = new ObjectReference
                {
                    Code = "-1",
                    Text = ""
                };
            }

            aTableObjects = new List<AuxiliaryBillHead>(){oPreProcessedAuxiliaryBillEntity.auxiliaryBillHead!}.ToArray();

            oSaveSqls.Add("ChallenHeadSales",
                RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(AuxiliaryBillHead)),
                    aTableObjects,
                    typeof(AuxiliaryBillHead).GetProperties(),
                    -1
                )
            );

           
            aTableObjects = oPreProcessedAuxiliaryBillEntity.auxiliaryBillDetails.ToArray();
            oSaveSqls.Add("ChallenDetailsSales",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(AuxiliaryBillDetails)),
                        aTableObjects,
                        typeof(AuxiliaryBillDetails).GetProperties(), oPreProcessedAuxiliaryBillEntity.auxiliaryBillHead.RowId)
                    );


          //  aTableObjects = oPreProcessedAuxiliaryBillEntity.AuxiliaryBillchallenCharges.ToArray();

            //oSaveSqls.Add("ChallenChargesSales",
            //        RafaiWFOrmImplementation.getSaveSql(
            //        RafaiWFOrmImplementation.getObjectInfo(typeof(AuxiliaryBillChallenChargeSales)),
            //        aTableObjects,
            //        typeof(AuxiliaryBillChallenChargeSales).GetProperties(), oPreProcessedAuxiliaryBillEntity.AuxiliaryBillchallenHead.RowId)
            //    );

            sSaveSql = sSaveSql + oSaveSqls["ChallenHeadSales"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["ChallenHeadSales"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["ChallenHeadSales"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["ChallenDetailsSales"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["ChallenDetailsSales"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["ChallenDetailsSales"].UpdateSql;

            //sSaveSql = sSaveSql + oSaveSqls["ChallenChargesSales"].DeleteSql;
            //sSaveSql = sSaveSql + oSaveSqls["ChallenChargesSales"].InsertSql;
            //sSaveSql = sSaveSql + oSaveSqls["ChallenChargesSales"].UpdateSql;



            sPostSaveSql = String.Format(sPostSaveSql, oPreProcessedAuxiliaryBillEntity.auxiliaryBillHead.RowId,
                oLogisticSessionData.LoginBranch.Code, oLogisticSessionData.LoginAccount.Code,
                oLogisticSessionData.LoginUser.Code, oLogisticSessionData.LoginDept.Code,
                (@lIsNewAuxiliaryBillEntry ? "1" : "0"), oPreSaveAuxiliaryBillData["LRLastStatusIDs"], oPreSaveAuxiliaryBillData["DeletedGcRowIds"],
                oPreSaveAuxiliaryBillData["AddedGCRowIds"], oPreSaveAuxiliaryBillData["JsonData"], oLogisticSessionData.FinancialYearObj.Code
              );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);

            oRetValue = getAuxiliaryBillEntityGraph(oPreProcessedAuxiliaryBillEntity.auxiliaryBillHead.RowId, oLogisticSessionData);


            return oRetValue;
        }

        public static Dictionary<string, string> GetLRData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            List<LRData> oLRData = new List<LRData>();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            try
            {
                int nLrRowId = Int32.Parse(oPageDataSpec["LrNo"]);

                if (nLrRowId != 0)
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_GetSelectedGcDetailsForAuxiliaryBill", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nLrRowId", nLrRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LRData), typeof(LRData).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                if (aDataObjects.Count > 0)
                                {
                                    oLRData = aDataObjects.Cast<LRData>().ToList(); ;

                                }
                            }
                        }
                    }
                }

                oRetValue.Add("LRDetailsData", JsonConvert.SerializeObject(oLRData));

            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in GetLRData()", oException);
            }

            return oRetValue;
        }

        public static ApiOutputWrap CancelAuxiliaryBillData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            List<LRData> oLRData = new List<LRData>();
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            try
            {
                string sStatusMsg = "Existing Credit Invoice Entry with Id '{0}' deleted successfully.";
                //int LrNo = Int32.Parse(oPageDataSpec["LrNo"]);
                int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);
                string InvoiceNo = Convert.ToString(oPageDataSpec["InvoiceNo"]);
                string CancelNote = Convert.ToString(oPageDataSpec["CancelNote"]);

                if (nEntityRowId > 0)
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_DeleteAuxiliaryBill", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);
                            oSqlCmd.Parameters.AddWithValue("@CancelNote", CancelNote);

                            oSqlConn.Open();
                            oSqlCmd.ExecuteNonQuery();

                        }
                    }
                }
                oRetValue.Add("DocRowId", String.Format("{0}", nEntityRowId));
                oRetValue.Add("DocEntityId", String.Format("{0}", InvoiceNo));
                oRetValue.Add("StatusMsg", String.Format(sStatusMsg, InvoiceNo!));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetValue };

            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in CancelAuxiliaryBillData()", oException);

                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** CancelAuxiliaryBillData() Exception Info **", oException.Message);

                oRetValue.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetValue };
                ApiLogService.writeExceptionApiLog("CancelAuxiliaryBillData()", oException);
            }
            return oRetResponse;
        }


        public static ApiOutputWrap RevertAuxiliaryBillData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSavecashData = new Dictionary<string, string>();

            int ChHDID = Int32.Parse(oPageDataSpec["ChHDID"]);
            string sStatusMsg = "";
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();


            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);
                string sSaveSql = "", sPostSaveSql = "";
                string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "RevertAuxiliaryBillData Save Block");

                /* Name the save block for expection error handling, declare and pre not needed in cash */
                sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "RevertAuxiliaryBillData Save Block");
                sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
                sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

                /* Setup template for post save once all dynamics insert,update, delete are generated */
                sPostSaveSql = @"
            exec lgt_sp_RevertAuxiliaryBillEntity 
                @ChHDID = {0},
                @LoginBranchID = '{1}'";

                sPostSaveSql = String.Format(sPostSaveSql, ChHDID,
                 oLogisticSessionData.LoginBranch.Code
             );

                sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
                sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);


                ApiLogService.writeApiLog(LogType.Debug, "RevertAuxiliaryBillData() 02", String.Format("About to exec SQL generated block: \n{0}", sSaveBlock));

                RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);

                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);


                // oRetData.Add("DataEntity", JsonConvert.SerializeObject(GetPArkDispatchList(oPageDataSpec1,oCoreSessionData)));
                oRetData.Add("StatusMsg", "Successfully Reverted Entry.");
                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };

            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** RevertAuxiliaryBillData() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("RevertAuxiliaryBillData()", oException);
            }
            return oRetResponse;
        }




     }
}

