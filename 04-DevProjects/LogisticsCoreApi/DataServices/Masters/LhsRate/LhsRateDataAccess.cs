using LogisticsCoreApi.DataModel.DotNetCoreOrm.Transactions.LhsRate;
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
using LogisticsCoreApi.DomainDesign;
using System;
using System.Collections.Generic;
using System.Data;
using System.IO;
using System.Linq;

namespace LogisticsCoreApi.DataServices.Transactions.LhsRate
{
    /*
       LHS purchase rate sheet. Shares the Route Master tables and is told apart by
       record_type = 'LHS_RATE'; see 05-SqlScripts/03-Migration/LhsRateMaster/01_lhs_rate_master.sql.
       Modelled on RouteDataAccess, minus the route detail collection which the rate sheet does not use.
    */
    public class LhsRateDataAccess
    {
        private const string RECORD_TYPE = "LHS_RATE";

        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata =
                UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            LhsRateEntity oEntity = getEntityGraph(nEntityRowId);

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
            oRetValue.Add("ChargesEmptyRecord", JsonConvert.SerializeObject(getChargesEmptyRecord()));
            oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));

            return oRetValue;
        }

        private static LhsRateCharges getChargesEmptyRecord()
        {
            LhsRateCharges oRetValue = (LhsRateCharges)RafaiWFOrmImplementation.getNewDataObject(typeof(LhsRateCharges));
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }

        private static LhsRateEntity getEntityGraph(int nEntityRowId)
        {
            LhsRateEntity oEntity = new LhsRateEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;

            try
            {
                if (nEntityRowId < 0)
                {
                    oEntity.lhsRateMaster = (LhsRateMaster)RafaiWFOrmImplementation.getNewDataObject(typeof(LhsRateMaster));
                    oEntity.lhsRateMaster.DataState.DBAction = DBActionState.Create;
                    oEntity.lhsRateMaster.RecordType = RECORD_TYPE;
                    oEntity.lhsRateCharges = new List<LhsRateCharges>();
                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getLhsRateEntityGraph", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@nRateRowId", nEntityRowId);

                        oSqlConn.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LhsRateMaster), typeof(LhsRateMaster).GetProperties(), oSqlReader);

                        if (aDataObjects.Count > 0)
                        {
                            oEntity.lhsRateMaster = (LhsRateMaster)aDataObjects[0];
                            oEntity.lhsRateMaster.DataState.DBAction = DBActionState.Update;

                            oSqlReader.NextResult();
                            aDataObjects = new List<object>();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LhsRateCharges), typeof(LhsRateCharges).GetProperties(), oSqlReader);
                            oEntity.lhsRateCharges = aDataObjects.Cast<LhsRateCharges>().ToList();
                            oEntity.lhsRateCharges.ForEach(x => x.DataState.DBAction = DBActionState.Update);
                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in LhsRate getEntityGraph()", oException);
            }

            return oEntity;
        }

        public static ApiOutputWrap getEntityGraph(string sEntityRowId, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            int nEntityRowId;

            int.TryParse(sEntityRowId, out nEntityRowId);
            oRetData.Add("DataEntity", JsonConvert.SerializeObject(getEntityGraph(nEntityRowId)));

            return new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
        }

        public static ApiOutputWrap saveEntityGraphMain(string sUserEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();

            LhsRateEntity? oUserEntryEntity = null;
            LhsRateEntity? oSavedEntity = null;

            try
            {
                LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<LhsRateEntity>(sUserEntryEntityGraph);
                Boolean lIsNewEntry = (oUserEntryEntity!.lhsRateMaster.DataState.DBAction == DBActionState.Create);

                string sValidationMsg = validate(oUserEntryEntity);
                if (sValidationMsg.Length > 0)
                {
                    oRetData.Add("StatusMsg", sValidationMsg);
                    return new ApiOutputWrap() { Result = -1, ErrorMsg = sValidationMsg, DataOutPackets = oRetData };
                }

                oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity, lIsNewEntry);

                string sStatusMsg = lIsNewEntry
                    ? "New LHS rate sheet created successfully for '{0}'."
                    : "LHS rate sheet '{0}' saved successfully.";

                oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.lhsRateMaster.RowId));
                oRetData.Add("DocEntityId", oSavedEntity.lhsRateMaster.RouteId ?? "");
                oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.lhsRateMaster.RouteName));
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(lIsNewEntry ? getEntityGraph(-1) : oSavedEntity));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("LhsRate saveEntityGraphMain()", oException);
            }

            return oRetResponse;
        }

        /* Server side guard: the combination is what the LHS lookup keys on, so it has to be complete. */
        private static string validate(LhsRateEntity oEntity)
        {
            LhsRateMaster oHead = oEntity.lhsRateMaster;

            if (Int32.Parse(oHead.FromBranch?.Code ?? "-1") < 1) return "Select the From Branch.";
            if (Int32.Parse(oHead.ToCity?.Code ?? "-1") < 1) return "Select the To City.";

            List<LhsRateCharges> aLiveCharges = (oEntity.lhsRateCharges ?? new List<LhsRateCharges>())
                .Where(x => x.DataState.DBAction != DBActionState.Delete).ToList();

            if (aLiveCharges.Count < 1) return "Add at least one charge head.";

            foreach (LhsRateCharges oCharge in aLiveCharges)
            {
                if (Int32.Parse(oCharge.RouteChargToChargHead?.Code ?? "-1") < 1) return "Select the charge head on every row.";
                if ((oCharge.Amount1 ?? 0) <= 0) return "Enter an amount greater than zero on every charge row.";
            }

            /* One live sheet per From Branch + To City + Vehicle Type, otherwise the lookup is ambiguous. */
            if (isDuplicateCombination(oHead)) return "A rate sheet already exists for this From Branch, To City and Vehicle Type.";

            return "";
        }

        private static bool isDuplicateCombination(LhsRateMaster oHead)
        {
            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            using (SqlCommand oSqlCmd = new SqlCommand(@"
                select count(*) from tbl_route_master
                 where record_type = @sRecordType
                   and frombr2site = @nFromBranch
                   and isnull(to_city2city, -1) = @nToCity
                   and isnull(vehicle_type2vehicle_type, -1) = @nVehicleType
                   and row_id <> @nRowId;", oSqlConn))
            {
                oSqlCmd.Parameters.AddWithValue("@sRecordType", RECORD_TYPE);
                oSqlCmd.Parameters.AddWithValue("@nFromBranch", Int32.Parse(oHead.FromBranch?.Code ?? "-1"));
                oSqlCmd.Parameters.AddWithValue("@nToCity", Int32.Parse(oHead.ToCity?.Code ?? "-1"));
                oSqlCmd.Parameters.AddWithValue("@nVehicleType", Int32.Parse(oHead.VehicleType?.Code ?? "-1"));
                oSqlCmd.Parameters.AddWithValue("@nRowId", oHead.RowId);

                oSqlConn.Open();
                return Convert.ToInt32(oSqlCmd.ExecuteScalar()) > 0;
            }
        }

        private static LhsRateEntity saveEntityGraphByOrm(LhsRateEntity oPreProcessedEntity, Boolean lIsNewEntry)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            string sSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "LHS Rate Save Block");

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", "");

            /* Never trust the client for the discriminator - a rate sheet must never be saved as a route. */
            oPreProcessedEntity.lhsRateMaster.RecordType = RECORD_TYPE;

            if (lIsNewEntry)
            {
                oPreProcessedEntity.lhsRateMaster.RouteId = Path.GetRandomFileName().Replace(".", "");
            }
            if (String.IsNullOrWhiteSpace(oPreProcessedEntity.lhsRateMaster.RouteName))
            {
                oPreProcessedEntity.lhsRateMaster.RouteName = buildRateName(oPreProcessedEntity.lhsRateMaster);
            }

            object[] aTableObjects = new List<LhsRateMaster>() { oPreProcessedEntity.lhsRateMaster! }.ToArray();
            oSaveSqls.Add("LhsRateMaster",
                RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(LhsRateMaster)),
                    aTableObjects,
                    typeof(LhsRateMaster).GetProperties(), -1));

            aTableObjects = (oPreProcessedEntity.lhsRateCharges ?? new List<LhsRateCharges>()).ToArray();
            oSaveSqls.Add("LhsRateCharges",
                RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(LhsRateCharges)),
                    aTableObjects,
                    typeof(LhsRateCharges).GetProperties(), oPreProcessedEntity.lhsRateMaster.RowId));

            sSaveSql = sSaveSql + oSaveSqls["LhsRateMaster"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["LhsRateMaster"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["LhsRateMaster"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["LhsRateCharges"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["LhsRateCharges"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["LhsRateCharges"].UpdateSql;

            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);

            return getEntityGraph(oPreProcessedEntity.lhsRateMaster.RowId);
        }

        private static string buildRateName(LhsRateMaster oHead)
        {
            string sName = String.Format("{0} - {1}",
                (oHead.FromBranch?.Text ?? "").Trim(),
                (oHead.ToCity?.Text ?? "").Trim());

            string sVehicleType = (oHead.VehicleType?.Text ?? "").Trim();
            if (sVehicleType.Length > 0) sName = sName + " - " + sVehicleType;

            return sName;
        }
    }
}
