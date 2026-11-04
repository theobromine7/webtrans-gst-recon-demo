using LogisticsCoreApi.DataModel.RafaiWFOrm.Lr;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.CreditInvoice;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Lhs;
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



namespace LogisticsCoreApi.DataServices.Transactions.CreditInvoice
{
    public class CreditInvoiceDataAccess
    {
        public static Dictionary<string, string> CalulateGST(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            GSTCalulationDATAEntity oGSTCalulationDATAEntity = new GSTCalulationDATAEntity();

            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            try
            {
                int JWF_GST_STATE_COMPARE = Int32.Parse(oPageDataSpec["JWF_GST_STATE_COMPARE"]);
                int JWF_BUS_ACC_STATE = Int32.Parse(oPageDataSpec["JWF_BUS_ACC_STATE"]);
                int transportmode = Int32.Parse(oPageDataSpec["transportmode"]);
                int partystate = Int32.Parse(oPageDataSpec["partystate"]);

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
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_CalculateGSTLRWiseForCreditInvoice", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@JWF_GST_STATE_COMPARE", JWF_GST_STATE_COMPARE);
                            oSqlCmd.Parameters.AddWithValue("@JWF_BUS_ACC_STATE", JWF_BUS_ACC_STATE);
                            oSqlCmd.Parameters.AddWithValue("@LRSstr", LRSstr);
                            oSqlCmd.Parameters.AddWithValue("@transportmode", transportmode);
                            oSqlCmd.Parameters.AddWithValue("@partystate", partystate);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(CREDITINVOICEGSTDATA), typeof(CREDITINVOICEGSTDATA).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                oGSTCalulationDATAEntity.oCREDITINVOICEGSTDATA = aDataObjects.Cast<CREDITINVOICEGSTDATA>().ToList();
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

        public static Dictionary<string, string> getBookingChargesByLR(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            CreditInvoiceBookingChargesEntity oCreditInvoiceBookingChargesEntity = new CreditInvoiceBookingChargesEntity();

            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            try
            {
                int lr_row_id = Int32.Parse(oPageDataSpec["lr_row_id"]);
                if (lr_row_id > 0)
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getBookingChargesListByLR", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@lr_row_id", lr_row_id);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();

                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(CreditInvoiceChargesDetails), typeof(CreditInvoiceChargesDetails).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {

                                oCreditInvoiceBookingChargesEntity.oCreditInvoiceChargesDetails = aDataObjects.Cast<CreditInvoiceChargesDetails>().ToList();

                            }
                        }
                    }
                }
                oRetValue.Add("BookingChargesByLRDataEntity", JsonConvert.SerializeObject(oCreditInvoiceBookingChargesEntity));
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getBookingChargesByLR()", oException);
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
            CreditInvoiceEntity oCreditInvoiceEntity = new CreditInvoiceEntity();

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            oCreditInvoiceEntity = getCreditInvoiceEntityGraph(nEntityRowId, oLogisticSessionData);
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
            //List<CreditInvoiceChallenChargeSales> auxcharges = new List<CreditInvoiceChallenChargeSales>();
            //if (oPageDataSpec["Type"]=="1")
            //{

            //    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            //    {
            //        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getAuxBillCharges", oSqlConn))
            //        {
            //            oSqlCmd.CommandType = CommandType.StoredProcedure;
            //            oSqlConn.Open();
            //            using (SqlDataReader oSqlReader = oSqlCmd.ExecuteReader())
            //            {
            //                auxcharges = RafaiWFOrmImplementation.getSqlToObject(
            //                    typeof(CreditInvoiceChallenChargeSales),
            //                    typeof(CreditInvoiceChallenChargeSales).GetProperties(),
            //                    oSqlReader
            //                ).Cast<CreditInvoiceChallenChargeSales>().ToList();
            //            }
            //        }
            //    }
            //    //chargeHeadKeys = auxcharges.Select(charge => new
            //    //{
            //    //    ChargeHead = charge.ChargeHead.Text,
            //    //    ChargeCode = charge.ChargeHead.Code
            //    //}).ToList();

            //}


            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("CreditInvoiceDataEntity", JsonConvert.SerializeObject(oCreditInvoiceEntity));
            oRetValue.Add("CreditInvoiceDetailsEmptyRecord", JsonConvert.SerializeObject(getCreditInvoiceDetailEmptyRecord()));
            oRetValue.Add("CreditInvoiceChargeDetailEmptyRecord", JsonConvert.SerializeObject(getCreditInvoiceChallenChargesEmptyRecord()));
            oRetValue.Add("CreditInvoiceDeductionEmptyRecord", JsonConvert.SerializeObject(getCreditInvoiceChallenDeductionEmptyRecord()));
            oRetValue.Add("DeductionChargeHeads", JsonConvert.SerializeObject(getDeductionChargeHeads()));
            oRetValue.Add("AttachmentDetailEmptyRecord", JsonConvert.SerializeObject(getCreditInvoiceAttachmentEmptyRecord()));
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
                        ApiLogService.writeExceptionApiLog("Exception in getCreditInvoiceEntityGraph()GetBillingState", oException);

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
                        ApiLogService.writeExceptionApiLog("Exception in getCreditInvoiceEntityGraph()CheckUserAdmin", oException);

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

        private static CreditInvoiceChallenDetailSales getCreditInvoiceDetailEmptyRecord()
        {
            CreditInvoiceChallenDetailSales oRetValue = new CreditInvoiceChallenDetailSales();
            ApiLogService.writeApiLog(LogType.Debug, "getCreditInvoiceDetailEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        private static CreditInvoiceChallenChargeSales getCreditInvoiceChallenChargesEmptyRecord()
        {
            CreditInvoiceChallenChargeSales oRetValue = new CreditInvoiceChallenChargeSales();
            ApiLogService.writeApiLog(LogType.Debug, "getCreditInvoiceChallenChargesEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        private static CreditInvoiceChallenDeductionSales getCreditInvoiceChallenDeductionEmptyRecord()
        {
            CreditInvoiceChallenDeductionSales oRetValue =
                (CreditInvoiceChallenDeductionSales)RafaiWFOrmImplementation.getNewDataObject(typeof(CreditInvoiceChallenDeductionSales));
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }

        private static List<object> getDeductionChargeHeads()
        {
            List<object> oRetValue = new List<object>();
            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            using (SqlCommand oSqlCmd = new SqlCommand(@"
                select
                    (detail.rank * -1) as RowId,
                    cast(head.row_id as varchar) as ChargeHead_Code,
                    head.title as ChargeHead_Text,
                    substring(head.chrg_code, 2, len(head.chrg_code)) as ChargeCode,
                    detail.rank as Rank
                from TBL_CHRG_TMPL_DEF definition with(nolock)
                inner join TBL_CHRG_TMPL_DET detail with(nolock)
                    on detail.chrg_tmpl_det2chrg_tmpl_def = definition.row_id
                inner join TBL_CHRG_HEAD head with(nolock)
                    on head.row_id = detail.chrg_tmpl_det2chrg_head
                where definition.tml_id = 'DEDUCTIONCS'
                order by detail.rank;", oSqlConn))
            {
                oSqlConn.Open();
                using (SqlDataReader oSqlReader = oSqlCmd.ExecuteReader())
                {
                    while (oSqlReader.Read())
                    {
                        oRetValue.Add(new
                        {
                            RowId = Convert.ToInt32(oSqlReader["RowId"]),
                            Amount = 0.0,
                            TransporterAmount = 0.0,
                            Code = Convert.ToString(oSqlReader["ChargeHead_Code"]),
                            Text = Convert.ToString(oSqlReader["ChargeHead_Text"]),
                            ChargeCode = Convert.ToString(oSqlReader["ChargeCode"]),
                            Rank = Convert.ToInt32(oSqlReader["Rank"])
                        });
                    }
                }
            }
            return oRetValue;
        }

        private static CreditInvoiceAttachment getCreditInvoiceAttachmentEmptyRecord()
        {
            CreditInvoiceAttachment oRetValue = new CreditInvoiceAttachment();
            oRetValue = (CreditInvoiceAttachment)RafaiWFOrmImplementation.getNewDataObject(typeof(CreditInvoiceAttachment));
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }

        private static CreditInvoiceEntity getCreditInvoiceEntityGraph(int nEntityRowId, LogisticSessionData oLogisticSessionData)
        {
            CreditInvoiceEntity oCreditInvoiceEntity = new CreditInvoiceEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            AppDropdownListElement oAppDropdownList = new AppDropdownListElement();
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = new Dictionary<string, List<AppDropdownListElement>>();

            try
            {
                int IsAdmin = 0;
                CheckUserAdmin(Convert.ToInt32(oLogisticSessionData.LoginUser.Code), out IsAdmin);
                List<object> aGSTDataObjects = new List<object>();
                aGSTDataObjects = GetGstDetails("lgt_sp_getGST");
                oCreditInvoiceEntity.creditinvoicegstDetails = (CreditInvoiceGstDetails)aGSTDataObjects[0];

                List<object> aChargeDataObjects = new List<object>();
                aChargeDataObjects = GetChargesDetails("lgt_sp_getChargesListForCreditInvoice");
                oCreditInvoiceEntity.creditinvoicechargesDetails = aChargeDataObjects.Cast<CreditInvoiceChargesDetails>().ToList();

                if (nEntityRowId < 0)
                {
                    oCreditInvoiceEntity.creditinvoicechallenHead = (CreditInvoiceCallenHeadSales)RafaiWFOrmImplementation.getNewDataObject(typeof(CreditInvoiceCallenHeadSales));

                    oCreditInvoiceEntity.creditinvoicechallenHead.CEntryDate = DateTime.Now;
                    oCreditInvoiceEntity.creditinvoicechallenHead.isFinal = 0;
                    oCreditInvoiceEntity.creditinvoicechallenHead.isAdmin = IsAdmin;

                    int BsId = 0; string StateName = "";
                    GetBillingState(Convert.ToInt32(oLogisticSessionData.LoginBranch.Code), out BsId, out StateName);
                    oCreditInvoiceEntity.creditinvoicechallenHead.BillingState.Code = BsId.ToString();
                    oCreditInvoiceEntity.creditinvoicechallenHead.BillingState.Text = StateName.ToString();
                    oDropdownListData = UtilityDataAccess.getPageDropdownLists("CHALLEN_TYPE");
                    oAppDropdownList = UtilityDataAccess.getAppDropdownListElementByRefText(oDropdownListData, "CHALLEN_TYPE", "CREDITINVOICE");
                    oCreditInvoiceEntity.creditinvoicechallenHead.CashType.Code = oAppDropdownList.Code;
                    oCreditInvoiceEntity.creditinvoicechallenHead.CashType.Text = oAppDropdownList.Text;

                    oCreditInvoiceEntity.creditinvoicechallenCharges = new List<CreditInvoiceChallenChargeSales>();
                    oCreditInvoiceEntity.creditinvoicechallenDeductions = new List<CreditInvoiceChallenDeductionSales>();
                    oCreditInvoiceEntity.creditinvoicechallendetailSales = new List<CreditInvoiceChallenDetailSales>();
                    oCreditInvoiceEntity.creditInvoiceAttachment = new List<CreditInvoiceAttachment>();

                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getCreditInvoiceEntityGraph", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(CreditInvoiceCallenHeadSales), typeof(CreditInvoiceCallenHeadSales).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                oCreditInvoiceEntity.creditinvoicechallenHead = (CreditInvoiceCallenHeadSales)aDataObjects[0];
                                oCreditInvoiceEntity.creditinvoicechallenHead.DataState.DBAction = DBActionState.Update;
                                oCreditInvoiceEntity.creditinvoicechallenHead.isAdmin = IsAdmin;

                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(CreditInvoiceChallenDetailSales), typeof(CreditInvoiceChallenDetailSales).GetProperties(), oSqlReader);
                                oCreditInvoiceEntity.creditinvoicechallendetailSales = aDataObjects.Cast<CreditInvoiceChallenDetailSales>().ToList();
                                oCreditInvoiceEntity.creditinvoicechallendetailSales.ForEach(detail => detail.DataState.DBAction = DBActionState.Update);


                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(CreditInvoiceChallenChargeSales), typeof(CreditInvoiceChallenChargeSales).GetProperties(), oSqlReader);
                                oCreditInvoiceEntity.creditinvoicechallenCharges = aDataObjects.Cast<CreditInvoiceChallenChargeSales>().ToList();
                                oCreditInvoiceEntity.creditinvoicechallenCharges.ForEach(detail => detail.DataState.DBAction = DBActionState.Update);

                                // Deductions are loaded explicitly after this reader is closed.
                                // Do not map this optional result set here: older deployed SPs have
                                // different result-set layouts and an ORM mapping error would skip
                                // the reliable direct loader below.
                                oCreditInvoiceEntity.creditinvoicechallenDeductions = new List<CreditInvoiceChallenDeductionSales>();

                                //oSqlReader.NextResult();
                                //aDataObjects = new List<object>();
                                //aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(CreditInvoiceAttachment), typeof(CreditInvoiceAttachment).GetProperties(), oSqlReader);
                                //oCreditInvoiceEntity.creditInvoiceAttachment = aDataObjects.Cast<CreditInvoiceAttachment>().ToList();
                                //oCreditInvoiceEntity.creditInvoiceAttachment.ForEach(detail => detail.DataState.DBAction = DBActionState.Update);

                            }
                        }
                    }

                    loadCreditInvoiceAttachments(nEntityRowId, oCreditInvoiceEntity);
                    // Always reload deductions directly. This makes edit mode independent
                    // of older deployed entity-graph result-set ordering.
                    loadCreditInvoiceDeductions(nEntityRowId, oCreditInvoiceEntity);
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getCreditInvoiceEntityGraph()", oException);

            }
            return oCreditInvoiceEntity;
        }

        private static void loadCreditInvoiceDeductions(int nEntityRowId, CreditInvoiceEntity oCreditInvoiceEntity)
        {
            oCreditInvoiceEntity.creditinvoicechallenDeductions = new List<CreditInvoiceChallenDeductionSales>();
            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            using (SqlCommand oSqlCmd = new SqlCommand(@"
                select d.row_id, d.chal_deduction2chal_head,
                       d.chal_deduction2challr_head, d.deduction2chrg_head,
                       d.deduction_amount, d.deduction_scope, d.remark,
                       ch.title as ChargeHeadText,
                       case when d.deduction_scope = 'BILL' then 'Entire Bill'
                            else isnull(cast(lr.lr_id as varchar(100)), cast(d.chal_deduction2challr_head as varchar(30)))
                       end as LrText
                from TBL_CHALLEN_DEDUCTION_SALES d with(nolock)
                left join TBL_CHRG_HEAD ch with(nolock) on ch.row_id = d.deduction2chrg_head
                left join TBL_LR_HEAD lr with(nolock) on lr.row_id = d.chal_deduction2challr_head
                where d.chal_deduction2chal_head = @nEntityRowId
                order by d.row_id;", oSqlConn))
            {
                oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);
                oSqlConn.Open();

                // This API is shared by clients that may not have opted into the
                // detailed deduction feature or installed its table yet.
                using (SqlCommand oTableCheck = new SqlCommand(
                    "select case when object_id('dbo.TBL_CHALLEN_DEDUCTION_SALES', 'U') is null then 0 else 1 end;",
                    oSqlConn))
                {
                    if (Convert.ToInt32(oTableCheck.ExecuteScalar()) == 0)
                    {
                        return;
                    }
                }

                using (SqlDataReader oSqlReader = oSqlCmd.ExecuteReader())
                {
                    while (oSqlReader.Read())
                    {
                        CreditInvoiceChallenDeductionSales oDeduction =
                            (CreditInvoiceChallenDeductionSales)RafaiWFOrmImplementation.getNewDataObject(
                                typeof(CreditInvoiceChallenDeductionSales));

                        oDeduction.RowId = Convert.ToInt32(oSqlReader["row_id"]);
                        oDeduction.ParentRowId = Convert.ToInt32(oSqlReader["chal_deduction2chal_head"]);
                        oDeduction.LrRowId = oSqlReader["chal_deduction2challr_head"] == DBNull.Value
                            ? (int?)null
                            : Convert.ToInt32(oSqlReader["chal_deduction2challr_head"]);
                        oDeduction.ChargeHeadRowId = Convert.ToInt32(oSqlReader["deduction2chrg_head"]);
                        oDeduction.DeductionAmount = Convert.ToDouble(oSqlReader["deduction_amount"]);
                        oDeduction.DeductionScope = Convert.ToString(oSqlReader["deduction_scope"]) ?? "";
                        oDeduction.Remark = oSqlReader["remark"] == DBNull.Value
                            ? ""
                            : Convert.ToString(oSqlReader["remark"]);
                        oDeduction.ChargeHeadText = oSqlReader["ChargeHeadText"] == DBNull.Value
                            ? ""
                            : Convert.ToString(oSqlReader["ChargeHeadText"]);
                        oDeduction.LrText = oSqlReader["LrText"] == DBNull.Value
                            ? ""
                            : Convert.ToString(oSqlReader["LrText"]);
                        oDeduction.DataState.DBAction = DBActionState.Update;

                        oCreditInvoiceEntity.creditinvoicechallenDeductions.Add(oDeduction);
                    }
                }
            }
        }

        private static void loadCreditInvoiceAttachments(int nEntityRowId, CreditInvoiceEntity oCreditInvoiceEntity)
        {
            try
            {
                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    oSqlConn.Open();

                    using (SqlCommand oSqlCmd = new SqlCommand(@"
                        select isnull(attachment_id, '') as AttachmentId
                        from TBL_CHALLEN_HEAD_SALES with(nolock)
                        where row_id = @nEntityRowId;

                        select row_id, receipt_attachment2receipt_head, linked_dt, img_name, attachmentid, img_extension
                        from TBL_CHALLEN_ATTACHMENT with(nolock)
                        where receipt_attachment2receipt_head = @nEntityRowId
                        order by row_id;", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.Text;
                        oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                        using (SqlDataReader oSqlReader = oSqlCmd.ExecuteReader())
                        {
                            if (oSqlReader.Read() && oCreditInvoiceEntity.creditinvoicechallenHead != null)
                            {
                                string sAttachmentId = Convert.ToString(oSqlReader["AttachmentId"]) ?? "";
                                if (!String.IsNullOrWhiteSpace(sAttachmentId))
                                {
                                    oCreditInvoiceEntity.creditinvoicechallenHead.Attachmentid = sAttachmentId;
                                }
                            }

                            oSqlReader.NextResult();
                            List<object> aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(CreditInvoiceAttachment), typeof(CreditInvoiceAttachment).GetProperties(), oSqlReader);
                            oCreditInvoiceEntity.creditInvoiceAttachment = aDataObjects.Cast<CreditInvoiceAttachment>().ToList();
                            oCreditInvoiceEntity.creditInvoiceAttachment.ForEach(detail => detail.DataState.DBAction = DBActionState.Update);
                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getCreditInvoiceEntityGraph() loadCreditInvoiceAttachments", oException);
                oCreditInvoiceEntity.creditInvoiceAttachment = new List<CreditInvoiceAttachment>();
            }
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
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(CreditInvoiceGstDetails), typeof(CreditInvoiceGstDetails).GetProperties(), oSqlReader);
                    }
                    catch (Exception oException)
                    {
                        ApiLogService.writeExceptionApiLog("Exception in getCreditInvoiceEntityGraph() GetGstDetails", oException);
                    }
                }
                return aDataObjects;
            }
        }

        private static List<object> GetChargesDetails(string ProcName)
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
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(CreditInvoiceChargesDetails), typeof(CreditInvoiceChargesDetails).GetProperties(), oSqlReader);
                    }
                    catch (Exception oException)
                    {
                        ApiLogService.writeExceptionApiLog("Exception in getCreditInvoiceEntityGraph() GetChargesDetails", oException);

                    }
                }
            }
            return aDataObjects;
        }

        private static Dictionary<string, string> managePreSaveCreditInvoiceData(CreditInvoiceEntity oUserEntryCreditInvoiceEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            CreditInvoiceCallenHeadSales ocreditinvoicechallenHead = oUserEntryCreditInvoiceEntity.creditinvoicechallenHead!;
            double? dWeigtht = 0;
            List<CREDITINVOICELRSTATUS> oCREDITINVOICELRSTATUS = new List<CREDITINVOICELRSTATUS>();
            string sLRLastStatusIDs = "", sDeletedGcRowIds = "", sAddedGCRowIds = "",
            sDeletedChargesRowIds = "", sJSONData = ""; ;


            if (ocreditinvoicechallenHead.DataState.DBAction == DBActionState.Create)
            {
                ocreditinvoicechallenHead.CreatedByBranch.Code = oLogisticSessionData.LoginBranch.Code;

                ocreditinvoicechallenHead.CreatedByUser.Code = oLogisticSessionData.LoginUser.Code;
                ocreditinvoicechallenHead.CreatedForAccount.Code = oLogisticSessionData.LoginAccount.Code;
                ocreditinvoicechallenHead.CreatedByDept.Code = oLogisticSessionData.LoginDept.Code;
            }

            ocreditinvoicechallenHead.DataState.DBAction = (ocreditinvoicechallenHead.DataState.DBAction == DBActionState.Create) ? ocreditinvoicechallenHead.DataState.DBAction : DBActionState.Update;

            // get added and deleted GC nos as comma seprated list
            List<string> aLRLastStatusIDs = new List<string>(); List<string> aDeletedGcRowIds = new List<string>();
            List<string> aAddedGCRowIds = new List<string>();
            List<string> aDeletedChargesRowIds = new List<string>();

            foreach (CreditInvoiceChallenDetailSales oCreditInvoiceDetail in oUserEntryCreditInvoiceEntity.creditinvoicechallendetailSales)
            {
                if (oCreditInvoiceDetail.DataState.DBAction == DBActionState.Delete)
                {
                    CREDITINVOICELRSTATUS ooCREDITINVOICELRSTATUS = new CREDITINVOICELRSTATUS();
                    ooCREDITINVOICELRSTATUS.LrRowId = oCreditInvoiceDetail.LrID;
                    ooCREDITINVOICELRSTATUS.StatusRowId = oCreditInvoiceDetail.LastLrOpsStatus2AppElm;
                    ooCREDITINVOICELRSTATUS.DbAction = "Delete";
                    oCREDITINVOICELRSTATUS.Add(ooCREDITINVOICELRSTATUS);
                    aDeletedGcRowIds.Add(oCreditInvoiceDetail.LrID.ToString()!);
                    aLRLastStatusIDs.Add(oCreditInvoiceDetail.LastLrOpsStatus2AppElm.ToString()!);
                }
                if (oCreditInvoiceDetail.DataState.DBAction == DBActionState.Create)
                {
                    aAddedGCRowIds.Add(oCreditInvoiceDetail.LrID.ToString()!);
                }
            }

            if (oCREDITINVOICELRSTATUS.Count > 0)
            {

                sJSONData = JsonConvert.SerializeObject(oCREDITINVOICELRSTATUS);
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

        public static ApiOutputWrap saveEntityGraph(string sUserEntryCreditInvoiceEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSavecreditinvoiceData = new Dictionary<string, string>();

            CreditInvoiceEntity? oUserEntryCreditInvoiceEntity = null;
            CreditInvoiceEntity? oSavedCreditInvoiceEntity = null;
            string sStatusMsg = "";
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewCreditInvoiceEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);


                oUserEntryCreditInvoiceEntity = JsonConvert.DeserializeObject<CreditInvoiceEntity>(sUserEntryCreditInvoiceEntityGraph);
                if (oUserEntryCreditInvoiceEntity == null || oUserEntryCreditInvoiceEntity.creditinvoicechallenHead == null)
                {
                    throw new InvalidOperationException("Credit invoice data is missing.");
                }
                oUserEntryCreditInvoiceEntity.creditinvoicechallendetailSales ??= new List<CreditInvoiceChallenDetailSales>();
                oUserEntryCreditInvoiceEntity.creditinvoicechallenCharges ??= new List<CreditInvoiceChallenChargeSales>();
                oUserEntryCreditInvoiceEntity.creditinvoicechallenDeductions ??= new List<CreditInvoiceChallenDeductionSales>();
                validateAndApplyDeductions(oUserEntryCreditInvoiceEntity);
                lIsNewCreditInvoiceEntry = (oUserEntryCreditInvoiceEntity.creditinvoicechallenHead.DataState.DBAction == DBActionState.Create) ? true : false;


                sStatusMsg = (oUserEntryCreditInvoiceEntity.creditinvoicechallenHead.DataState.DBAction == DBActionState.Create) ?
                      "New Credit Invoice Entry created successfully with Credit Invoice as '{0}'." : "Existing Credit Invoice Entry with Id '{0}' saved successfully.";
                string sForChkLrIDs = " ";
                int IsValid = 1; string InvalidLrs = "";
                if (lIsNewCreditInvoiceEntry)
                {
                    for (int i = 0; i < oUserEntryCreditInvoiceEntity.creditinvoicechallendetailSales.Count; i++)
                    {
                        sForChkLrIDs = sForChkLrIDs + oUserEntryCreditInvoiceEntity.creditinvoicechallendetailSales[i].LrID + ",";
                    }
                    if (sForChkLrIDs != "")
                    {
                        sForChkLrIDs = sForChkLrIDs.TrimEnd(',');

                        ChekLrNtBilled(sForChkLrIDs, out IsValid, out InvalidLrs);
                    }
                }
                if (IsValid == 1)
                {
                    oPreSavecreditinvoiceData = managePreSaveCreditInvoiceData(oUserEntryCreditInvoiceEntity!, oLogisticSessionData);
                    oSavedCreditInvoiceEntity = saveEntityGraphByOrm(oUserEntryCreditInvoiceEntity!, oPreSavecreditinvoiceData, oLogisticSessionData);

                    oRetData.Add("DocRowId", String.Format("{0}", oSavedCreditInvoiceEntity.creditinvoicechallenHead.RowId));
                    oRetData.Add("DocEntityId", String.Format("{0}", oSavedCreditInvoiceEntity.creditinvoicechallenHead.InvoiceNo));
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedCreditInvoiceEntity.creditinvoicechallenHead.InvoiceNo!));

                    if (lIsNewCreditInvoiceEntry)
                    {
                        oRetData.Add("DataEntity", JsonConvert.SerializeObject(getCreditInvoiceEntityGraph(-1, oLogisticSessionData)));
                    }
                    else
                    {
                        oRetData.Add("DataEntity", JsonConvert.SerializeObject(getCreditInvoiceEntityGraph(oSavedCreditInvoiceEntity.creditinvoicechallenHead.RowId, oLogisticSessionData)));
                    }
                    oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
                }
                else
                {
                    string sErrorMsg = "Lrs already Billed : " + InvalidLrs;
                    oRetData.Add("StatusMsg", sErrorMsg);
                    oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                }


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

        private static void validateAndApplyDeductions(CreditInvoiceEntity oEntity)
        {
            List<CreditInvoiceChallenDeductionSales> aDeductions = (oEntity.creditinvoicechallenDeductions ?? new List<CreditInvoiceChallenDeductionSales>())
                .Where(x => x.DataState.DBAction != DBActionState.Delete)
                .ToList();

            if (aDeductions.Count == 0)
            {
                return; // Preserve the legacy Discount fields for invoices not using detailed deductions.
            }

            HashSet<int> aValidChargeHeadIds = getValidDeductionChargeHeadIds();
            HashSet<string> aUsedDeductionKeys = new HashSet<string>();
            foreach (CreditInvoiceChallenDeductionSales oDeduction in aDeductions)
            {
                oDeduction.DeductionScope = (oDeduction.DeductionScope ?? "").Trim().ToUpperInvariant();
                if (oDeduction.DeductionScope != "LR" && oDeduction.DeductionScope != "BILL")
                    throw new InvalidOperationException("Deduction type must be LR-wise or Bill-wise.");
                if (oDeduction.DeductionAmount <= 0)
                    throw new InvalidOperationException("Deduction amount must be greater than zero.");
                if (oDeduction.ChargeHeadRowId <= 0 || !aValidChargeHeadIds.Contains(oDeduction.ChargeHeadRowId))
                    throw new InvalidOperationException("Please select a valid deduction charge head.");
                if (oDeduction.DeductionScope == "LR" && (!oDeduction.LrRowId.HasValue || oDeduction.LrRowId <= 0))
                    throw new InvalidOperationException("Please select an LR for every LR-wise deduction.");
                if (oDeduction.DeductionScope == "BILL")
                    oDeduction.LrRowId = null;
                oDeduction.Remark = (oDeduction.Remark ?? string.Empty).Trim();
                if (oDeduction.Remark.Length > 500)
                    throw new InvalidOperationException("Deduction remark cannot exceed 500 characters.");

                string sDeductionKey = $"{oDeduction.DeductionScope}|{oDeduction.LrRowId ?? 0}|{oDeduction.ChargeHeadRowId}";
                if (!aUsedDeductionKeys.Add(sDeductionKey))
                    throw new InvalidOperationException("The same charge head cannot be entered twice for the same LR or bill.");
            }

            foreach (IGrouping<int, CreditInvoiceChallenDeductionSales> oGroup in aDeductions
                .Where(x => x.DeductionScope == "LR" && x.LrRowId.HasValue)
                .GroupBy(x => x.LrRowId!.Value))
            {
                CreditInvoiceChallenDetailSales? oLr = oEntity.creditinvoicechallendetailSales!
                    .FirstOrDefault(x => x.DataState.DBAction != DBActionState.Delete && x.LrID == oGroup.Key);
                if (oLr == null)
                    throw new InvalidOperationException($"The LR selected for deduction ({oGroup.Key}) is not present in this invoice.");

                double dLrDeduction = oGroup.Sum(x => x.DeductionAmount);
                double dLrTaxable = oLr.CSAmount ?? 0;
                if (dLrDeduction > dLrTaxable + 0.001)
                    throw new InvalidOperationException($"LR-wise deduction for {oLr.LrText ?? oGroup.Key.ToString()} cannot exceed its taxable amount {dLrTaxable:0.00}.");
            }

            double dTotalDeduction = aDeductions.Sum(x => x.DeductionAmount);
            double dBillTaxable = oEntity.creditinvoicechallenHead!.TotalAmount ?? 0;
            if (dTotalDeduction > dBillTaxable + 0.001)
                throw new InvalidOperationException($"Total deduction {dTotalDeduction:0.00} cannot exceed the bill taxable amount {dBillTaxable:0.00}.");

            foreach (CreditInvoiceChallenDetailSales oLr in oEntity.creditinvoicechallendetailSales!
                .Where(x => x.DataState.DBAction != DBActionState.Delete))
            {
                double dLrDeduction = aDeductions
                    .Where(x => x.DeductionScope == "LR" && x.LrRowId == oLr.LrID)
                    .Sum(x => x.DeductionAmount);
                oLr.Discount = dLrDeduction;
                oLr.RecievedAmount = (oLr.CSAmount ?? 0) - dLrDeduction;
            }
            oEntity.creditinvoicechallenHead.Discount = dTotalDeduction;
        }

        private static HashSet<int> getValidDeductionChargeHeadIds()
        {
            HashSet<int> oRetValue = new HashSet<int>();
            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            using (SqlCommand oSqlCmd = new SqlCommand(@"
                select distinct head.row_id
                from TBL_CHRG_TMPL_DEF definition with(nolock)
                inner join TBL_CHRG_TMPL_DET detail with(nolock)
                    on detail.chrg_tmpl_det2chrg_tmpl_def = definition.row_id
                inner join TBL_CHRG_HEAD head with(nolock)
                    on head.row_id = detail.chrg_tmpl_det2chrg_head
                where definition.tml_id = 'DEDUCTIONCS';", oSqlConn))
            {
                oSqlConn.Open();
                using (SqlDataReader oSqlReader = oSqlCmd.ExecuteReader())
                {
                    while (oSqlReader.Read())
                        oRetValue.Add(Convert.ToInt32(oSqlReader["row_id"]));
                }
            }
            return oRetValue;
        }

        private static void ChekLrNtBilled(string LrIds, out int IsValid, out string InvalidLrs)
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
                        oSqlCmd.Parameters["@LrJson"].Value = LrIds;
                        oSqlConn.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();
                        IsValid = Convert.ToInt32(oSqlCmd.Parameters["@IsValid"].Value);
                        InvalidLrs = Convert.ToString(oSqlCmd.Parameters["@InvalidLrs"].Value);
                    }
                    catch (Exception oException)
                    {
                        ApiLogService.writeExceptionApiLog("Exception in getCreditInvoiceEntityGraph()ChekLrNtBilled", oException);

                    }
                }
            }
        }
        private static CreditInvoiceEntity saveEntityGraphByOrm(CreditInvoiceEntity oPreProcessedCreditInvoiceEntity, Dictionary<string, string> oPreSavecreditinvoiceData, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewCreditInvoiceEntry = (oPreProcessedCreditInvoiceEntity.creditinvoicechallenHead.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear = oLogisticSessionData.FinancialYearObj.Text.Substring(oLogisticSessionData.FinancialYearObj.Text.Length - 2);

            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "credit invoice Save Block");

            object[] aTableObjects = { };
            CreditInvoiceEntity oRetValue = new CreditInvoiceEntity();

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 01", String.Format("Saved Begin. credit invoice Entry mode is '{0}'", oPreProcessedCreditInvoiceEntity.creditinvoicechallenHead.DataState.DBAction));


            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "CreditInvoice Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            sPostSaveSql = @"
            exec lgt_sp_postSaveCreditInvoiceEntity 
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
                @finYearID = '{10}',
                @ManualInvoiceNo = {11},
                @InvoiceNo = '{12}'";


            if (lIsNewCreditInvoiceEntry && !oPreProcessedCreditInvoiceEntity.creditinvoicechallenHead.IsManualInvoiceNo)
            {
                oPreProcessedCreditInvoiceEntity.creditinvoicechallenHead.InvoiceNo = Path.GetRandomFileName().Replace(".", "");
            }
            // Ensure TransportMode has default values if missing
            if (oPreProcessedCreditInvoiceEntity?.creditinvoicechallenHead?.TransportMode != null)
            {
                if (string.IsNullOrWhiteSpace(oPreProcessedCreditInvoiceEntity.creditinvoicechallenHead.TransportMode.Code) &&
                    string.IsNullOrWhiteSpace(oPreProcessedCreditInvoiceEntity.creditinvoicechallenHead.TransportMode.Text))
                {
                    oPreProcessedCreditInvoiceEntity.creditinvoicechallenHead.TransportMode.Code = "-1";
                    oPreProcessedCreditInvoiceEntity.creditinvoicechallenHead.TransportMode.Text = "";
                }
            }
            else
            {
                // If TransportMode itself is null, create it with default values
                oPreProcessedCreditInvoiceEntity.creditinvoicechallenHead.TransportMode = new ObjectReference
                {
                    Code = "-1",
                    Text = ""
                };
            }

            aTableObjects = new List<CreditInvoiceCallenHeadSales>()
{
    oPreProcessedCreditInvoiceEntity.creditinvoicechallenHead!
}.ToArray();

            oSaveSqls.Add("ChallenHeadSales",
                RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(CreditInvoiceCallenHeadSales)),
                    aTableObjects,
                    typeof(CreditInvoiceCallenHeadSales).GetProperties(),
                    -1
                )
            );

            //aTableObjects = new List<CreditInvoiceCallenHeadSales>() { oPreProcessedCreditInvoiceEntity.creditinvoicechallenHead! }.ToArray();
            //oSaveSqls.Add("ChallenHeadSales",
            //    RafaiWFOrmImplementation.getSaveSql(
            //        RafaiWFOrmImplementation.getObjectInfo(typeof(CreditInvoiceCallenHeadSales)),
            //         aTableObjects,
            //         typeof(CreditInvoiceCallenHeadSales).GetProperties(), -1)
            //    );


            aTableObjects = oPreProcessedCreditInvoiceEntity.creditinvoicechallendetailSales.ToArray();
            oSaveSqls.Add("ChallenDetailsSales",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(CreditInvoiceChallenDetailSales)),
                        aTableObjects,
                        typeof(CreditInvoiceChallenDetailSales).GetProperties(), oPreProcessedCreditInvoiceEntity.creditinvoicechallenHead.RowId)
                    );


            aTableObjects = oPreProcessedCreditInvoiceEntity.creditinvoicechallenCharges.ToArray();

            oSaveSqls.Add("ChallenChargesSales",
                    RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(CreditInvoiceChallenChargeSales)),
                    aTableObjects,
                    typeof(CreditInvoiceChallenChargeSales).GetProperties(), oPreProcessedCreditInvoiceEntity.creditinvoicechallenHead.RowId)
                );

            aTableObjects = (oPreProcessedCreditInvoiceEntity.creditinvoicechallenDeductions ?? new List<CreditInvoiceChallenDeductionSales>()).ToArray();
            oSaveSqls.Add("ChallenDeductionsSales",
                    RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(CreditInvoiceChallenDeductionSales)),
                    aTableObjects,
                    typeof(CreditInvoiceChallenDeductionSales).GetProperties(), oPreProcessedCreditInvoiceEntity.creditinvoicechallenHead.RowId)
                );

            aTableObjects = (oPreProcessedCreditInvoiceEntity.creditInvoiceAttachment ?? new List<CreditInvoiceAttachment>()).ToArray();
            oSaveSqls.Add("CreditInvoiceAttachment",
                    RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(CreditInvoiceAttachment)),
                    aTableObjects,
                    typeof(CreditInvoiceAttachment).GetProperties(), oPreProcessedCreditInvoiceEntity.creditinvoicechallenHead.RowId)
                );

            sSaveSql = sSaveSql + oSaveSqls["ChallenHeadSales"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["ChallenHeadSales"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["ChallenHeadSales"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["ChallenDetailsSales"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["ChallenDetailsSales"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["ChallenDetailsSales"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["ChallenChargesSales"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["ChallenChargesSales"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["ChallenChargesSales"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["ChallenDeductionsSales"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["ChallenDeductionsSales"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["ChallenDeductionsSales"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["CreditInvoiceAttachment"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["CreditInvoiceAttachment"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["CreditInvoiceAttachment"].UpdateSql;



            sPostSaveSql = String.Format(sPostSaveSql, oPreProcessedCreditInvoiceEntity.creditinvoicechallenHead.RowId,
                oLogisticSessionData.LoginBranch.Code, oLogisticSessionData.LoginAccount.Code,
                oLogisticSessionData.LoginUser.Code, oLogisticSessionData.LoginDept.Code,
                (@lIsNewCreditInvoiceEntry ? "1" : "0"), oPreSavecreditinvoiceData["LRLastStatusIDs"], oPreSavecreditinvoiceData["DeletedGcRowIds"], oPreSavecreditinvoiceData["AddedGCRowIds"], oPreSavecreditinvoiceData["JsonData"], oLogisticSessionData.FinancialYearObj.Code
                , (oPreProcessedCreditInvoiceEntity.creditinvoicechallenHead.IsManualInvoiceNo ? "1" : "0"),
                (oPreProcessedCreditInvoiceEntity.creditinvoicechallenHead.InvoiceNo ?? string.Empty).Replace("'", "''")
              );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);

            oRetValue = getCreditInvoiceEntityGraph(oPreProcessedCreditInvoiceEntity.creditinvoicechallenHead.RowId, oLogisticSessionData);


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
                int nLrRowId = Int32.Parse(oPageDataSpec["LRID"]);

                if (nLrRowId != 0)
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_GetSelectedGcDetailsForCrediInvoice", oSqlConn))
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

        public static ApiOutputWrap CancelCreditInvoiceData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            List<LRData> oLRData = new List<LRData>();
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            try
            {
                string sStatusMsg = "Existing Credit Invoice Entry with Id '{0}' deleted successfully.";
                //int LRID = Int32.Parse(oPageDataSpec["LRID"]);
                int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);
                string InvoiceNo = Convert.ToString(oPageDataSpec["InvoiceNo"]);
                string CancelNote = Convert.ToString(oPageDataSpec["CancelNote"]);

                if (nEntityRowId > 0)
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_DeleteCreditInvoice", oSqlConn))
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
                ApiLogService.writeExceptionApiLog("Exception in CancelCreditInvoiceData()", oException);

                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** CancelCreditInvoiceData() Exception Info **", oException.Message);

                oRetValue.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetValue };
                ApiLogService.writeExceptionApiLog("CancelCreditInvoiceData()", oException);
            }
            return oRetResponse;
        }


        public static ApiOutputWrap RevertCreditInvoiceData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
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
                string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "RevertCreditInvoiceData Save Block");

                /* Name the save block for expection error handling, declare and pre not needed in cash */
                sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "RevertCreditInvoiceData Save Block");
                sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
                sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

                /* Setup template for post save once all dynamics insert,update, delete are generated */
                sPostSaveSql = @"
            exec lgt_sp_RevertCreditInvoiceEntity 
                @ChHDID = {0},
                @LoginBranchID = '{1}'";

                sPostSaveSql = String.Format(sPostSaveSql, ChHDID,
                 oLogisticSessionData.LoginBranch.Code
             );

                sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
                sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);


                ApiLogService.writeApiLog(LogType.Debug, "RevertCreditInvoiceData() 02", String.Format("About to exec SQL generated block: \n{0}", sSaveBlock));

                RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);

                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);


                // oRetData.Add("DataEntity", JsonConvert.SerializeObject(GetPArkDispatchList(oPageDataSpec1,oCoreSessionData)));
                oRetData.Add("StatusMsg", "Successfully Reverted Entry.");
                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };

            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** RevertCreditInvoiceData() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("RevertCreditInvoiceData()", oException);
            }
            return oRetResponse;
        }




    }
}
