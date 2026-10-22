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
using System.Reflection;
using Microsoft.AspNetCore.Http;
using Microsoft.SqlServer.Server;
using System.Globalization;
using Microsoft.AspNetCore.Components;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Contract;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Lr;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Lhs;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Settlement;

namespace LogisticsCoreApi.DataServices.Contract
{  
    public class ContractDataAccess
    {
        public const string CASH_MEMO_CHARGE_TMPL = "LRCS";
        public string[] SETTLEMENT_BATCO_CHARGES = new string[] { "HML", "DDR" };

        /* =========================  DRS settlement contract apply portion ======================== */

        public static List<ChallenData> getDrsSettlementContractChargesMain(int nDrsRowId, int nLoginBranchRowId, List<ChallenData> aUnprocessedChallenData)
        {
            List<DrsSettlementContractChargeRate> aContractChargeRates = new List<DrsSettlementContractChargeRate>();
            Dictionary<string, BaseAppliedChargeTmpl> oRetResult = new Dictionary<string, BaseAppliedChargeTmpl>();
            List<LrDetailForSettlementApplyContract> aLrDetailsForSettlement = new List<LrDetailForSettlementApplyContract>();
            Dictionary<int, int> oChallenDataMap = new Dictionary<int, int>();
            int nApplicableChargeIndex = -1, nLrHeadRowId = 0, nChallenIndex = 0;

            try
            {
                // Create map of indexs to update challen data direclty via index
                for (int i = 0; i < aUnprocessedChallenData.Count; i++) {
                    oChallenDataMap.Add(aUnprocessedChallenData[i].lr_head, i);
                }

                // get other contract and LR details data set to apply settlement contract rates
                aContractChargeRates = getDrsSettlementContractCharges(nDrsRowId, nLoginBranchRowId);
                aLrDetailsForSettlement = getLrDetailsForSettlement(nDrsRowId);

                foreach (LrDetailForSettlementApplyContract oLrDetailForSettlementApplyContract in aLrDetailsForSettlement) {
                    nApplicableChargeIndex = getIndexOfApplicableSettlementCharge(aContractChargeRates, oLrDetailForSettlementApplyContract, "HML");
                    if (nApplicableChargeIndex > -1) {
                        nLrHeadRowId = oLrDetailForSettlementApplyContract.LrHeadRowId;
                        nChallenIndex = oChallenDataMap[nLrHeadRowId];

                        aUnprocessedChallenData[nChallenIndex].ChargeDetailsRowId = aContractChargeRates[nApplicableChargeIndex].ChargeDetailsRowId;
                        if (aContractChargeRates[nApplicableChargeIndex].ChargesUnits.Text.ToUpper() == "FLAT")
                        {
                            aUnprocessedChallenData[nChallenIndex].HamaliAmount = aContractChargeRates[nApplicableChargeIndex].AmountRate;
                        }
                        else
                        {
                            aUnprocessedChallenData[nChallenIndex].HamaliAmount =
                            aContractChargeRates[nApplicableChargeIndex].AmountRate * oLrDetailForSettlementApplyContract.ItemQty;
                        }
                    }
                    nApplicableChargeIndex = getIndexOfApplicableSettlementCharge(aContractChargeRates, oLrDetailForSettlementApplyContract, "DDR");
                    if (nApplicableChargeIndex > -1)
                    {
                        nLrHeadRowId = oLrDetailForSettlementApplyContract.LrHeadRowId;
                        nChallenIndex = oChallenDataMap[nLrHeadRowId];

                        aUnprocessedChallenData[nChallenIndex].ChargeDetailsRowId = aContractChargeRates[nApplicableChargeIndex].ChargeDetailsRowId;
                        if (aUnprocessedChallenData[nChallenIndex].LrDeliveryType.ToLower().Contains("door")) { //door delivery applicable only if lr delivery type is door delivery
                            if (aContractChargeRates[nApplicableChargeIndex].ChargesUnits.Text.ToUpper() == "FLAT")
                            {
                                aUnprocessedChallenData[nChallenIndex].DoorDeliveryAmount = aContractChargeRates[nApplicableChargeIndex].AmountRate;
                            }
                            else { 
                            aUnprocessedChallenData[nChallenIndex].DoorDeliveryAmount =
                            aContractChargeRates[nApplicableChargeIndex].AmountRate * oLrDetailForSettlementApplyContract.ItemQty;
                            }
                        }
                    }
                }
                ApiLogService.writeApiLog(LogType.Debug, "getDrsSettlementContractChargesMain() 01", String.Format("{0},{1},{2}", nDrsRowId, nLoginBranchRowId, JsonConvert.SerializeObject(aUnprocessedChallenData)));
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("getDrsSettlementContractChargesMain()", oException);
            }
            return aUnprocessedChallenData;
        }

        private static int getIndexOfApplicableSettlementCharge(List<DrsSettlementContractChargeRate> aContractChargeRates, 
                LrDetailForSettlementApplyContract oLrDetailForSettlementApplyContract, string sChargeCode)
        {
            int nRetIndex = -1;

            for (int nIndexCtr = 0; nIndexCtr < aContractChargeRates.Count; nIndexCtr++)
            {
                if (
                    aContractChargeRates[nIndexCtr].ConsigneeRowId == oLrDetailForSettlementApplyContract.ConsigneeRowId &&
                    aContractChargeRates[nIndexCtr].ChargeCode == sChargeCode 
                   ) {
                    if (
                        oLrDetailForSettlementApplyContract.ItemQty >= aContractChargeRates[nIndexCtr].FromRange &&
                        oLrDetailForSettlementApplyContract.ItemQty <= aContractChargeRates[nIndexCtr].ToRange
                       ) { 
                        nRetIndex = nIndexCtr;
                        break;
                    }
                }
            }

            return nRetIndex;
        }

        public static List<DrsSettlementContractChargeRate> getDrsSettlementContractCharges(int nDrsRowId, int nLoginBranchRowId)
        {
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            List<DrsSettlementContractChargeRate> aContractChargeRates = new List<DrsSettlementContractChargeRate>();

            ApiLogService.writeApiLog(LogType.Debug, "getDrsSettlementContractCharges() 01", String.Format("{0},{1}", nDrsRowId, nLoginBranchRowId));
            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            {
                using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getDrsSettlementContractCharges", oSqlConn))
                {
                    oSqlCmd.CommandType = CommandType.StoredProcedure;
                    oSqlCmd.Parameters.AddWithValue("@nDrsRowId", nDrsRowId);
                    oSqlCmd.Parameters.AddWithValue("@nLoginBranchRowId", nLoginBranchRowId);

                    oSqlConn.Open();
                    oSqlReader = oSqlCmd.ExecuteReader();
                    aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(DrsSettlementContractChargeRate), typeof(DrsSettlementContractChargeRate).GetProperties(), oSqlReader);
                    aContractChargeRates = aDataObjects.Cast<DrsSettlementContractChargeRate>().ToList();
                    oSqlConn.Close();
                }
                ApiLogService.writeApiLog(LogType.Debug, "getDrsContractChargeRates() 02", JsonConvert.SerializeObject(aContractChargeRates));
            }
            return aContractChargeRates;
        }

        public static List<LrDetailForSettlementApplyContract> getLrDetailsForSettlement(int nDrsRowId)
        {
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            List<LrDetailForSettlementApplyContract> aLrDetailForSettlementApplyContract = new List<LrDetailForSettlementApplyContract>();

            ApiLogService.writeApiLog(LogType.Debug, "getLrDetailsForSettlement() 01", String.Format("{0}", nDrsRowId));
            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            {
                using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getLrDetailsForSettlementCharges", oSqlConn))
                {
                    oSqlCmd.CommandType = CommandType.StoredProcedure;
                    oSqlCmd.Parameters.AddWithValue("@nDrsRowId", nDrsRowId);

                    oSqlConn.Open();
                    oSqlReader = oSqlCmd.ExecuteReader();
                    aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LrDetailForSettlementApplyContract), typeof(LrDetailForSettlementApplyContract).GetProperties(), oSqlReader);
                    if (aDataObjects.Count > 0) {
                        aLrDetailForSettlementApplyContract = aDataObjects.Cast<LrDetailForSettlementApplyContract>().ToList();
                    }
                    oSqlConn.Close();
                }
                ApiLogService.writeApiLog(LogType.Debug, "getLrDetailsForSettlement() 02", 
                    String.Format("Found no of LR for DRS row id {0} {1}", aLrDetailForSettlementApplyContract.Count, JsonConvert.SerializeObject(aLrDetailForSettlementApplyContract)));
            }
            return aLrDetailForSettlementApplyContract;
        }

        // By default this function return true i.e. apply contract even if app var not found any other exception etc
        public static Boolean isApplyContractToDrsSettlement(int nDrsRowId)
        {
            List<QueryParameter> aQryParameters = new List<QueryParameter>();
            List<List<Hashtable>> aQryResult = null!;
            Dictionary<string, string> oParms = new Dictionary<string, string>();
            string sRetValue = ""; Boolean lRetValue = false;

            try
            {
                aQryParameters.Add(new QueryParameter() { Name = "@nDrsRowId", Value = nDrsRowId });

                aQryResult = RafaiWFOrmImplementation.getSqlQueryResults("lgt_sp_IsApplyContractToDrsSettlement", CommandType.StoredProcedure, aQryParameters, 1);
                if (aQryResult[0].Count > 0) {
                    sRetValue = aQryResult[0][0]["ApplySettlementContract"].ToString()!;
                } else {
                    sRetValue = "true"; // default apply contract
                }
            } catch (Exception oException) {
                ApiLogService.writeExceptionApiLog("isApplyContractToDrsSettlement() 99", oException);
                sRetValue = "true";
            }
            lRetValue = Boolean.Parse(sRetValue!);
            return lRetValue;
        }


        /* =========================  Cash Memo and DRS contract apply portion ======================== */
        public static Dictionary<string, BaseAppliedChargeTmpl> getDrsContractChargesMain(string sGcRowIds, int nLoginBranchRowId, int nPartyRowId)
        {
            List<BaseContractChargeRate> aContractChargeRates = new List<BaseContractChargeRate>();
            Dictionary<string, BaseAppliedChargeTmpl> oRetResult = new Dictionary<string, BaseAppliedChargeTmpl>();
            
            try {
                aContractChargeRates = getDrsContractChargeRates(sGcRowIds, nLoginBranchRowId, nPartyRowId);
                oRetResult = getAppliedDrsContractChargesToLr(Int32.Parse(sGcRowIds), aContractChargeRates);
            } catch (Exception oException) {
                ApiLogService.writeExceptionApiLog("getCashMemoContractChargesMain()", oException);
            }
            return oRetResult;
        }

        public static List<BaseContractChargeRate> getDrsContractChargeRates(string sGcRowIds, int nLoginBranchRowId, int nPartyRowId)
        {
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;            
            List<BaseContractChargeRate> aContractChargeRates = new List<BaseContractChargeRate>();

            ApiLogService.writeApiLog(LogType.Debug, "getDrsContractChargeRates() 01", String.Format("{0},{1}", sGcRowIds, nLoginBranchRowId));
            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            {
                using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getDrsContractCharges", oSqlConn))
                {
                    oSqlCmd.CommandType = CommandType.StoredProcedure;
                    oSqlCmd.Parameters.Add("@sGcRowIds", SqlDbType.VarChar, -1).Value = sGcRowIds;
                    oSqlCmd.Parameters.AddWithValue("@nLoginBranchRowId", nLoginBranchRowId);
                    oSqlCmd.Parameters.AddWithValue("@nPartyRowId", nPartyRowId);                        

                    oSqlConn.Open();
                    oSqlReader = oSqlCmd.ExecuteReader();                    
                    aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(BaseContractChargeRate), typeof(BaseContractChargeRate).GetProperties(), oSqlReader);
                    aContractChargeRates = aDataObjects.Cast<BaseContractChargeRate>().ToList();
                    oSqlConn.Close();
                }                    
                ApiLogService.writeApiLog(LogType.Debug, "getDrsContractChargeRates() 02", JsonConvert.SerializeObject(aContractChargeRates));
            }
            return aContractChargeRates;
        }

        public static Dictionary<string, BaseAppliedChargeTmpl> getAppliedDrsContractChargesToLr(int nLrRowId, List<BaseContractChargeRate> aBaseContractChargeRates)
        {
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            List<LrDetail> aLrDetails = new List<LrDetail>();
            List<BaseAppliedChargeTmpl> aBaseAppliedChargeTmpl = new List<BaseAppliedChargeTmpl>();
            Dictionary<string, BaseAppliedChargeTmpl> oAppliedCashMemoCharges = new Dictionary<string, BaseAppliedChargeTmpl>();

            ApiLogService.writeApiLog(LogType.Debug, "getAppliedDrsContractChargesToLr() 01", String.Format("{0},{1}", nLrRowId, aBaseContractChargeRates.Count));
            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            {
                using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getLrDetailsAndChrgTmpl", oSqlConn))
                {
                    oSqlCmd.CommandType = CommandType.StoredProcedure;
                    oSqlCmd.Parameters.AddWithValue("@nLrHeadRowId", nLrRowId);
                    oSqlCmd.Parameters.AddWithValue("@sChrgTmplId", CASH_MEMO_CHARGE_TMPL);

                    oSqlConn.Open();
                    oSqlReader = oSqlCmd.ExecuteReader();
                    aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(LrDetail), typeof(LrDetail).GetProperties(), oSqlReader);
                    aLrDetails = aDataObjects.Cast<LrDetail>().ToList();

                    if (oSqlReader.NextResult()) {
                        aDataObjects = new List<object>();
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(BaseAppliedChargeTmpl), typeof(BaseAppliedChargeTmpl).GetProperties(), oSqlReader);
                        aBaseAppliedChargeTmpl = aDataObjects.Cast<BaseAppliedChargeTmpl>().ToList();
                    }
                    oSqlConn.Close();
                }                
            }

            foreach (BaseAppliedChargeTmpl oBaseChargeTmpl in aBaseAppliedChargeTmpl) {
                double? dAppliedChargeAmount = 0, dAppliedContractRate = 0;
                int nFoundChargeIndex = -1;
                double? dIemValue = 0.0;  string sChargeUnitsText = "";

                foreach (LrDetail oLrDetail in aLrDetails) {
                    nFoundChargeIndex = getApplicableChargeIndex(oBaseChargeTmpl.ChargeHead.Code, aBaseContractChargeRates, oLrDetail, ref dIemValue);        
                    
                    if (nFoundChargeIndex > -1) {                      
                        dAppliedContractRate = aBaseContractChargeRates[nFoundChargeIndex].AmountRate;
                        sChargeUnitsText = aBaseContractChargeRates[nFoundChargeIndex].ChargesUnits.Text!;

                        if (sChargeUnitsText.ToUpper() == "FLAT") {
                            dAppliedChargeAmount = dAppliedChargeAmount + dAppliedContractRate;
                        } else {
                            dAppliedChargeAmount = dAppliedChargeAmount + (dIemValue * dAppliedContractRate);
                        }
                        oBaseChargeTmpl.ChargeDetailsRowId = aBaseContractChargeRates[nFoundChargeIndex].ChargeDetailsRowId;
                    }
                }
                oBaseChargeTmpl.AppliedAmount = dAppliedChargeAmount;
                oAppliedCashMemoCharges.Add(oBaseChargeTmpl.ChargeCode!, oBaseChargeTmpl);
            }
            ApiLogService.writeApiLog(LogType.Debug, "getAppliedDrsContractChargesToLr() 02", JsonConvert.SerializeObject(oAppliedCashMemoCharges));
            return oAppliedCashMemoCharges;
        }

        private static int getApplicableChargeIndex(string? sChargeCode, List<BaseContractChargeRate> aBaseContractChargeRates, 
            LrDetail oLrDetail, ref double? dLrItemDetailValue) {            
            int nRetIndex = -1;            
            for (int i = 0; i < aBaseContractChargeRates.Count; i++) {
                dLrItemDetailValue = getLrItemFieldValue(oLrDetail, aBaseContractChargeRates[i]);
                if (
                     (aBaseContractChargeRates[i].ChargeHead.Code == sChargeCode) && 
                     isLrItemAndPackingTypeMatch(oLrDetail, aBaseContractChargeRates[i]) &&
                     isItemValueFallInRange(dLrItemDetailValue, aBaseContractChargeRates[i])
                   ) {
                        nRetIndex = i; break;
                }
            }
            return nRetIndex;
        }

        private static double? getLrItemFieldValue(LrDetail oLrItemDetailRecord, BaseContractChargeRate oBaseContractChargeRate)
        {
            double? dRetValue = 0.0;
            string sGeneralUnitsText = oBaseContractChargeRate.GeneralUnits.Text!;

            if (sGeneralUnitsText == "NOS.") {
                dRetValue = oLrItemDetailRecord.ItemQty;
            }
            else if (Array.IndexOf(new string[] { "KG", "POUND", "LITERS", "TONNES" }, sGeneralUnitsText) > -1) {
                dRetValue = oLrItemDetailRecord.ItemChargedWeight;
            }
            else if (Array.IndexOf(new string[] { "KM", "MILES" }, sGeneralUnitsText) > -1) {
                dRetValue = oLrItemDetailRecord.ItemDistance;
            } else if (sGeneralUnitsText == "VOLUME_CFT") {
                dRetValue = oLrItemDetailRecord.ItemLength * oLrItemDetailRecord.ItemHeight * oLrItemDetailRecord.ItemWidth;
            }
            return dRetValue;
        }

        // 'FOR' then 1, when 'ABOVE' then 2, when 'LESS_THAN' then 3, when 'EACH' then 4
        private static Boolean isItemValueFallInRange(double? nItemValue, BaseContractChargeRate oBaseContractChargeRate)
        {
            int nChargeScopeType = oBaseContractChargeRate.ChargeScopeTypeAsInt;
            Boolean lMatchFound = false;
            switch (nChargeScopeType)
            {
                case 1:
                    lMatchFound = ((nItemValue >= oBaseContractChargeRate.FromRange && nItemValue <= oBaseContractChargeRate.ToRange)) ? true : false;
                    break;
                case 2:
                    lMatchFound = (nItemValue > oBaseContractChargeRate.FromRange) ? true : false;
                    break;
                case 3:
                    lMatchFound = (nItemValue < oBaseContractChargeRate.FromRange) ? true : false;
                    break;
                case 4:
                    lMatchFound = (nItemValue == oBaseContractChargeRate.FromRange) ? true : false;
                    break;
            }
            return lMatchFound;
        }

        private static Boolean isLrItemAndPackingTypeMatch(LrDetail oLrItemDetailRecord, BaseContractChargeRate oBaseContractChargeRate)
        {
            Boolean lMatchFound = false;

            if ((oBaseContractChargeRate.ItemType.Text != "ANY_ITEM") && (oBaseContractChargeRate.PackingType.Text != "ANY_PCK")) {
                if (
                    (oBaseContractChargeRate.ItemType.Text == oLrItemDetailRecord.ItemType.Text) &&
                    (oBaseContractChargeRate.PackingType.Text == oLrItemDetailRecord.PackingType.Text)
                   ) { lMatchFound = true; }
            }
            else if ((oBaseContractChargeRate.ItemType.Text == "ANY_ITEM") && (oBaseContractChargeRate.PackingType.Text != "ANY_PCK")) {
                if (oBaseContractChargeRate.PackingType.Text == oLrItemDetailRecord.PackingType.Text) { lMatchFound = true; }
            }
            else if ((oBaseContractChargeRate.PackingType.Text == "ANY_PCK") && (oBaseContractChargeRate.ItemType.Text != "ANY_ITEM")) {
                if (oBaseContractChargeRate.ItemType.Text == oLrItemDetailRecord.ItemType.Text) { lMatchFound = true; }
            }
            else if ((oBaseContractChargeRate.ItemType.Text == "ANY_ITEM") && (oBaseContractChargeRate.PackingType.Text == "ANY_PCK")) {
                lMatchFound = true;
            }
            return lMatchFound;
        }
    }
}
