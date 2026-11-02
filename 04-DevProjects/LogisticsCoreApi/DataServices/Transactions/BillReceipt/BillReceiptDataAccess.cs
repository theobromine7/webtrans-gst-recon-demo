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
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Receipt;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Lhs;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Poc;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.ManageUser;
using LogisticsCoreApi.DataServices.Tools;


namespace LogisticsCoreApi.DataServices.Transactions.BillReceipt
{
    public class BillReceiptDataAccess
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            BillReceiptEntity oEntity = new BillReceiptEntity();

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oEntity = getEntityGraph(nEntityRowId);

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
            oRetValue.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDetailEmptyRecord()));
            oRetValue.Add("DeductionMapingEmptyRecord", JsonConvert.SerializeObject(getDeductionMapingDetailEmptyRecord()));
            oRetValue.Add("AccReferenceEmptyRecord", JsonConvert.SerializeObject(getAccReferenceDetailEmptyRecord()));
            oRetValue.Add("AttachmentDetailEmptyRecord", JsonConvert.SerializeObject(getReceiptAttachmentEmptyRecord()));
            oRetValue.Add("ReceiptDeductionEmptyRecord", JsonConvert.SerializeObject(getReceiptDeductionEmptyRecord()));
            oRetValue.Add("DeductionChargeHeads", JsonConvert.SerializeObject(getDeductionChargeHeads()));

            oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));

            return oRetValue;
        }

        private static BillReceiptDetail getDetailEmptyRecord()
        {
            BillReceiptDetail oRetValue = new BillReceiptDetail();
            oRetValue.ChallanId = new ObjectReference();
            oRetValue.PayType = new ObjectReference();

            ApiLogService.writeApiLog(LogType.Debug, "getReceiptDetailEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            oRetValue.DataState.DBAction = DBActionState.Create;

            return oRetValue;
        }

        private static DeductionAccessMapping getDeductionMapingDetailEmptyRecord()
        {
            DeductionAccessMapping oRetValue = new DeductionAccessMapping();
            oRetValue = (DeductionAccessMapping)RafaiWFOrmImplementation.getNewDataObject(typeof(DeductionAccessMapping));
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }
        private static OnAccountReference getAccReferenceDetailEmptyRecord()
        {
            OnAccountReference oRetValue = new OnAccountReference();
            oRetValue = (OnAccountReference)RafaiWFOrmImplementation.getNewDataObject(typeof(OnAccountReference));
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }

        private static ReceiptAttachment getReceiptAttachmentEmptyRecord()
        {
            ReceiptAttachment oRetValue = new ReceiptAttachment();
            oRetValue = (ReceiptAttachment)RafaiWFOrmImplementation.getNewDataObject(typeof(ReceiptAttachment));
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }

        private static ReceiptDeduction getReceiptDeductionEmptyRecord()
        {
            ReceiptDeduction oRetValue = (ReceiptDeduction)RafaiWFOrmImplementation.getNewDataObject(typeof(ReceiptDeduction));
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }

        private static List<object> getDeductionChargeHeads()
        {
            List<object> oRetValue = new List<object>();
            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            using (SqlCommand oSqlCmd = new SqlCommand(@"
                select cast(head.row_id as varchar) as Code, head.title as Text,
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
                            Code = Convert.ToString(oSqlReader["Code"]),
                            Text = Convert.ToString(oSqlReader["Text"]),
                            ChargeCode = Convert.ToString(oSqlReader["ChargeCode"]),
                            Rank = Convert.ToInt32(oSqlReader["Rank"])
                        });
                    }
                }
            }
            return oRetValue;
        }

        /* The method gets called (a) Page load method above (b) cancel button from UI (c) post save reload data back to UI */
        private static BillReceiptEntity getEntityGraph(int nEntityRowId)
        {
            BillReceiptEntity oEntity = new BillReceiptEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;


            try
            {
                if (nEntityRowId < 0)
                {
                    oEntity.billReceiptHead = (BillReceiptHead)RafaiWFOrmImplementation.getNewDataObject(typeof(BillReceiptHead));
                    oEntity.billReceiptHead.DataState.DBAction = DBActionState.Create;
                    oEntity.billReceiptHead.BillDate = DateTime.Now;
                    oEntity.billReceiptHead.EntryDate = DateTime.Now;
                    //oEntity.billReceiptHead.EntryDate = DateTime.Now;
                    oEntity.billReceiptDetails = new List<BillReceiptDetail>();
                    oEntity.deductionAccessMapping = new List<DeductionAccessMapping>();
                    oEntity.onAccountReferences = new List<OnAccountReference>();
                    oEntity.receiptAttachment = new List<ReceiptAttachment>();
                    oEntity.receiptDeductions = new List<ReceiptDeduction>();



                }
                else
                {

                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getBillReceiptEntityGraph", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(BillReceiptHead), typeof(BillReceiptHead).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {


                                oEntity.billReceiptHead = (BillReceiptHead)aDataObjects[0];
                                oEntity.billReceiptHead.DataState.DBAction = DBActionState.Update;
                                // Read 2nd result i.e. reciptDetails
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(BillReceiptDetail), typeof(BillReceiptDetail).GetProperties(), oSqlReader);

                                oEntity.billReceiptDetails = aDataObjects.Cast<BillReceiptDetail>().ToList();
                                oEntity.billReceiptDetails.ForEach(detail => detail.DataState.DBAction = DBActionState.Update);

                                //deduct
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(DeductionAccessMapping), typeof(DeductionAccessMapping).GetProperties(), oSqlReader);

                                oEntity.deductionAccessMapping = aDataObjects.Cast<DeductionAccessMapping>().ToList();
                                oEntity.deductionAccessMapping.ForEach(detail => detail.DataState.DBAction = DBActionState.Update);

                                //accountref
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(OnAccountReference), typeof(OnAccountReference).GetProperties(), oSqlReader);

                                oEntity.onAccountReferences = aDataObjects.Cast<OnAccountReference>().ToList();
                                oEntity.onAccountReferences.ForEach(detail => detail.DataState.DBAction = DBActionState.Update);

                                //attachement
                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(ReceiptAttachment), typeof(ReceiptAttachment).GetProperties(), oSqlReader);

                                oEntity.receiptAttachment = aDataObjects.Cast<ReceiptAttachment>().ToList();
                                oEntity.receiptAttachment.ForEach(detail => detail.DataState.DBAction = DBActionState.Update);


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
            oEntity.receiptDeductions = nEntityRowId < 0
                ? new List<ReceiptDeduction>()
                : getReceiptDeductions(nEntityRowId);
            return oEntity;
        }

        private static List<ReceiptDeduction> getReceiptDeductions(int nReceiptRowId)
        {
            List<ReceiptDeduction> oRows = new List<ReceiptDeduction>();
            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            {
                oSqlConn.Open();
                using (SqlCommand oExistsCmd = new SqlCommand("select case when object_id('dbo.TBL_RECEIPT_DEDUCTION','U') is null then 0 else 1 end", oSqlConn))
                {
                    if (Convert.ToInt32(oExistsCmd.ExecuteScalar()) == 0)
                        return oRows;
                }

                using (SqlCommand oSqlCmd = new SqlCommand(@"
                select d.row_id, d.receipt_deduction2receipt_head, d.receipt_deduction2bill_reference,
                       d.receipt_deduction2chrg_head, d.amount, d.remarks, d.createddate, d.updateddate,
                       h.title ChargeHeadText, r.referenceid BillText
                from dbo.TBL_RECEIPT_DEDUCTION d
                left join dbo.TBL_CHRG_HEAD h on h.row_id=d.receipt_deduction2chrg_head
                left join dbo.TBL_REFERENCE r on r.row_id=d.receipt_deduction2bill_reference
                where d.receipt_deduction2receipt_head=@ReceiptRowId
                order by d.row_id;", oSqlConn))
                {
                    oSqlCmd.Parameters.Add("@ReceiptRowId", SqlDbType.Int).Value = nReceiptRowId;
                    using (SqlDataReader r = oSqlCmd.ExecuteReader())
                    {
                        while (r.Read())
                        {
                            ReceiptDeduction d = (ReceiptDeduction)RafaiWFOrmImplementation.getNewDataObject(typeof(ReceiptDeduction));
                            d.RowId = Convert.ToInt32(r["row_id"]);
                            d.ParentRowId = Convert.ToInt32(r["receipt_deduction2receipt_head"]);
                            d.BillRowId = Convert.ToInt32(r["receipt_deduction2bill_reference"]);
                            d.ChargeHeadRowId = Convert.ToInt32(r["receipt_deduction2chrg_head"]);
                            d.Amount = Convert.ToDouble(r["amount"]);
                            d.Remarks = r["remarks"] == DBNull.Value ? null : Convert.ToString(r["remarks"]);
                            d.CreatedDate = r["createddate"] == DBNull.Value ? null : Convert.ToDateTime(r["createddate"]);
                            d.UpdatedDate = r["updateddate"] == DBNull.Value ? null : Convert.ToDateTime(r["updateddate"]);
                            d.ChargeHeadText = Convert.ToString(r["ChargeHeadText"]);
                            d.BillText = Convert.ToString(r["BillText"]);
                            d.DataState.DBAction = DBActionState.Update;
                            oRows.Add(d);
                        }
                    }
                }
            }
            return oRows;
        }

        public static ApiOutputWrap saveEntityGraphMain(string sUserEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();

            BillReceiptEntity? oUserEntryEntity = null;
            BillReceiptEntity? oSavedEntity = null;
            string sStatusMsg = "";

            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntryEntity = JsonConvert.DeserializeObject<BillReceiptEntity>(sUserEntryEntityGraph);
                lIsNewEntry = (oUserEntryEntity.billReceiptHead.DataState.DBAction == DBActionState.Create) ? true : false;

                // Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains  
                oRetResponse = managePreSaveValidations(oUserEntryEntity, lIsNewEntry, oLogisticSessionData);
                if (oRetResponse.Result == 1)
                {
                    sStatusMsg = (oUserEntryEntity.billReceiptHead.DataState.DBAction == DBActionState.Create) ?
                        "New Receipt Entry created successfully with ID as '{0}'." : "Existing Receipt Entry with ID '{0}' saved successfully.";

                    oPreSaveData = managePreSaveData(oUserEntryEntity!, oLogisticSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oUserEntryEntity!, oPreSaveData, oLogisticSessionData);

                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.billReceiptHead.RowId));
                    oRetData.Add("DocEntityId", oSavedEntity.billReceiptHead.BillNumber!);
                    oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedEntity.billReceiptHead.BillNumber!));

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
            //catch (Exception oException)
            //{
            //    string sErrorMsg = oException.Message;
            //    ApiLogService.writeApiLog(LogType.Debug, "** Bill Receipt saveEntityGraphMain() Exception Info **", oException.Message);

            //    oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
            //    oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
            //    ApiLogService.writeExceptionApiLog("Bill Receipt saveEntityGraphMain()", oException);
            //}
            //catch (Exception oException)
            //{
            //    string oMsg = oException; // default friendly message
            //    ApiLogService.writeExceptionApiLog("Bill Receipt saveEntityGraphMain()", oException);
            //    // Send friendly message to frontend
            //    oRetData.Add("StatusMsg", oException);
            //    oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = oException.Message, DataOutPackets = oRetData };
            //}
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Bill Receipt saveEntityGraphMain()", oException);

                string oMsg = oException.Message; // or oException.ToString() for full stack

                oRetData.Add("StatusMsg", oMsg);

                oRetResponse = new ApiOutputWrap()
                {
                    Result = -1,
                    ErrorMsg = oMsg,
                    DataOutPackets = oRetData
                };
            }

            return oRetResponse;
        }

        private static ApiOutputWrap managePreSaveValidations(BillReceiptEntity oUserEntryEntity, Boolean lIsNewEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oParms = new Dictionary<string, string>();
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };
            //Boolean lLockGdmSaveForTurChecking = Int32.Parse(AppGlobalConfigData.CATCHED_APP_VAR_DATA["GDM-LOCK-IN-TRANSIT-VEHICLE"]) > 0 ? true : false;

            /* As of now Lhs no and TUR validation done before new Gdm save is proceeeded to CRUD save */


            if ((lIsNewEntity))
            {

            }
            else
            {

                ApiLogService.writeApiLog(LogType.Debug, "managePreSaveValidations() 01 Edit mode", "Bill Receipt managePreSaveValidations edit mode");
            }
            List<ReceiptDeduction> aActiveDeductions = (oUserEntryEntity.receiptDeductions ?? new List<ReceiptDeduction>())
                .Where(x => x.DataState.DBAction != DBActionState.Delete).ToList();
            if (oUserEntryEntity.IsChargeWiseDeductionEnabled)
            {
                HashSet<int> aValidBills = oUserEntryEntity.billReceiptDetails
                    .Where(x => x.DataState.DBAction != DBActionState.Delete)
                    .Select(x => Convert.ToInt32(x.ChallanId.Code)).ToHashSet();

                if (aActiveDeductions.Any(x => !aValidBills.Contains(x.BillRowId) || x.ChargeHeadRowId <= 0 || x.Amount <= 0))
                    throw new Exception("Each receipt deduction requires a selected bill/reference, charge head and amount greater than zero.");
                HashSet<int> aValidChargeHeads = getDeductionChargeHeadIds();
                if (aActiveDeductions.Any(x => !aValidChargeHeads.Contains(x.ChargeHeadRowId)))
                    throw new Exception("One or more selected deduction charge heads are not configured in DEDUCTIONCS.");
                if (aActiveDeductions.Any(x => (x.Remarks ?? "").Length > 500))
                    throw new Exception("Receipt deduction remarks cannot exceed 500 characters.");
                if (aActiveDeductions.GroupBy(x => new { x.BillRowId, x.ChargeHeadRowId }).Any(x => x.Count() > 1))
                    throw new Exception("The same deduction charge head cannot be added twice for one bill/reference.");

                foreach (BillReceiptDetail oDetail in oUserEntryEntity.billReceiptDetails.Where(x => x.DataState.DBAction != DBActionState.Delete))
                {
                    int nBillRowId = Convert.ToInt32(oDetail.ChallanId.Code);
                    double nDeduction = aActiveDeductions.Where(x => x.BillRowId == nBillRowId).Sum(x => x.Amount);
                    if ((oDetail.Deduction ?? 0) > 0 && nDeduction <= 0)
                        throw new Exception("Select the charge-head breakup for the existing deduction on reference " + oDetail.ChallanId.Text + ".");
                    if ((oDetail.ReceivedAmount ?? 0) + (oDetail.Tds ?? 0) + nDeduction > (oDetail.Amount ?? 0) + 0.001)
                        throw new Exception("Receipt amount, TDS and deduction cannot exceed the available amount for reference " + oDetail.ChallanId.Text + ".");
                    oDetail.Deduction = nDeduction;
                }
            }

            return oRetResponse;
        }

        private static HashSet<int> getDeductionChargeHeadIds()
        {
            HashSet<int> oIds = new HashSet<int>();
            using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            using (SqlCommand oSqlCmd = new SqlCommand(@"
                select head.row_id
                from TBL_CHRG_TMPL_DEF definition
                inner join TBL_CHRG_TMPL_DET detail on detail.chrg_tmpl_det2chrg_tmpl_def=definition.row_id
                inner join TBL_CHRG_HEAD head on head.row_id=detail.chrg_tmpl_det2chrg_head
                where definition.tml_id='DEDUCTIONCS';", oSqlConn))
            {
                oSqlConn.Open();
                using (SqlDataReader r = oSqlCmd.ExecuteReader())
                    while (r.Read()) oIds.Add(Convert.ToInt32(r[0]));
            }
            return oIds;
        }

        /* 
         * This function manage pre save data issues like and returns 
         * (a) (return value) pre save data like list of added and deleted lrs  
         * (b) (by ref update to entity instance) manual updates like sum weight, gdm id etc 
         * (c) If new GDM calls new num scheme setup for each new save and GDM id field is set to new GDM id
        */
        private static Dictionary<string, string> managePreSaveData(BillReceiptEntity oUserEntryEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            BillReceiptHead oLhsHead = oUserEntryEntity.billReceiptHead!;
            double? dWeigtht = 0;
            string sAddedGcRowIds = "", sDeletedGcRowIds = "";

            List<string> aAddedRowIds = new List<string>(); List<string> aDeletedRowIds = new List<string>();



            if (oLhsHead.DataState.DBAction == DBActionState.Create)
            {
                // Pradeep 12-Jan-2024 Now one time script will migrate all branches at go live
                // migrateBranchToNewGdmIdScheme(oLogisticSessionData); 

                //oReceiptHead.BillRecForBranch.Code = oLogisticSessionData.LoginBranch.Code;



            }

            foreach (ReceiptDeduction oDeduction in oUserEntryEntity.receiptDeductions ?? new List<ReceiptDeduction>())
            {
                if (oUserEntryEntity.IsChargeWiseDeductionEnabled)
                {
                    if (oDeduction.DataState.DBAction == DBActionState.Create)
                        oDeduction.CreatedDate = DateTime.Now;
                    else if (oDeduction.DataState.DBAction == DBActionState.Update)
                        oDeduction.UpdatedDate = DateTime.Now;
                }
            }

            foreach (BillReceiptDetail oDetail in oUserEntryEntity.billReceiptDetails)
            {
                if (oDetail.DataState.DBAction == DBActionState.Create)
                {
                    aAddedRowIds.Add(oDetail.RowId.ToString());
                }
                else if (oDetail.DataState.DBAction == DBActionState.Delete)
                {
                    aDeletedRowIds.Add(oDetail.ChallanId.Code.ToString());
                }


            }

            string sAddedGdmRowIds = string.Join(",", aAddedRowIds.ToArray());
            string sDeletedGdmRowIds = string.Join(",", aDeletedRowIds.ToArray());


            oRetValues.Add("AddedRowIds", sAddedGdmRowIds);
            oRetValues.Add("DeletedRowIds", sDeletedGdmRowIds);


            return oRetValues;
        }


        private static BillReceiptEntity saveEntityGraphByOrm(BillReceiptEntity oPreProcessedEntity, Dictionary<string, string> oPreSaveData, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewEntry = (oPreProcessedEntity.billReceiptHead.DataState.DBAction == DBActionState.Create) ? true : false;
         //   string sFinancialYear = "25"; //oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);
            string sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);

            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "BillReceipt Save Block");

            object[] aTableObjects = { };
            BillReceiptEntity oRetValue = new BillReceiptEntity();

            ApiLogService.writeApiLog(LogType.Debug, "saveBillReceiptEntityGraphByOrm() 01", String.Format("Saved Begin. BillReceipt Entry mode is '{0}'", oPreProcessedEntity.billReceiptHead.DataState.DBAction));

            /* Name the save block for expection error handling, declare and pre not needed in BillReceipt */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "BillReceipt Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            /* Setup template for post save once all dynamics insert,update, delete are generated */
            sPostSaveSql = @"
                    exec lgt_sp_postSaveBillReceiptEntity 
                        @nRowId = {0},
                        @lIsNewEntry = {1},
                        @nLoginBranchRowId = {2},
	                    @sFinancialYear = '{3}',   
                        @sAddedGcRowIds = '{4}', 
                        @sDeletedGcRowIds = '{5}',
                        @sJsonEntity ='{6}'
                     ,@nLoginuserRowId ='{7}';
                        ";

            if (lIsNewEntry)
            {
                oPreProcessedEntity.billReceiptHead.BillNumber = Path.GetRandomFileName().Replace(".", "");
            }
            aTableObjects = new List<BillReceiptHead>() { oPreProcessedEntity.billReceiptHead! }.ToArray();
            oSaveSqls.Add("BillReceiptHead",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(BillReceiptHead)),
                        aTableObjects,
                        typeof(BillReceiptHead).GetProperties(), -1)
                    );


            aTableObjects = oPreProcessedEntity.billReceiptDetails.ToArray();
            oSaveSqls.Add("BillReceiptDetail",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(BillReceiptDetail)),
                        aTableObjects,
                        typeof(BillReceiptDetail).GetProperties(), oPreProcessedEntity.billReceiptHead.RowId)
                    );
            aTableObjects = oPreProcessedEntity.deductionAccessMapping.ToArray();
            oSaveSqls.Add("DeductionAccessMapping",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(DeductionAccessMapping)),
                        aTableObjects,
                        typeof(DeductionAccessMapping).GetProperties(), oPreProcessedEntity.billReceiptHead.RowId)
                    );
            aTableObjects = oPreProcessedEntity.onAccountReferences.ToArray();
            oSaveSqls.Add("OnAccountReference",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(OnAccountReference)),
                        aTableObjects,
                        typeof(OnAccountReference).GetProperties(), oPreProcessedEntity.billReceiptHead.RowId)
                    );

            aTableObjects = oPreProcessedEntity.receiptAttachment.ToArray();
            oSaveSqls.Add("ReceiptAttachment",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(ReceiptAttachment)),
                        aTableObjects,
                        typeof(ReceiptAttachment).GetProperties(), oPreProcessedEntity.billReceiptHead.RowId)
                    );
            aTableObjects = (oPreProcessedEntity.receiptDeductions ?? new List<ReceiptDeduction>()).ToArray();
            oSaveSqls.Add("ReceiptDeduction",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(ReceiptDeduction)),
                        aTableObjects,
                        typeof(ReceiptDeduction).GetProperties(), oPreProcessedEntity.billReceiptHead.RowId)
                    );
            sSaveSql = sSaveSql + oSaveSqls["BillReceiptHead"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["BillReceiptHead"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["BillReceiptHead"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["BillReceiptDetail"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["BillReceiptDetail"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["BillReceiptDetail"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["DeductionAccessMapping"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["DeductionAccessMapping"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["DeductionAccessMapping"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["OnAccountReference"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["OnAccountReference"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["OnAccountReference"].UpdateSql;


            sSaveSql = sSaveSql + oSaveSqls["ReceiptAttachment"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["ReceiptAttachment"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["ReceiptAttachment"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["ReceiptDeduction"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["ReceiptDeduction"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["ReceiptDeduction"].UpdateSql;

            sPostSaveSql = String.Format(sPostSaveSql,
                    oPreProcessedEntity.billReceiptHead.RowId, (lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    //oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    oPreSaveData["AddedRowIds"], oPreSaveData["DeletedRowIds"],
                    JsonConvert.SerializeObject(oPreProcessedEntity)
                    , oLogisticSessionData.LoginUser.Code

                );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);


            ApiLogService.writeApiLog(LogType.Debug, "saveBillReceiptEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);
            oRetValue = getEntityGraph(oPreProcessedEntity.billReceiptHead.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "saveBillReceiptEntityGraphByOrm() 03", String.Format("Save Done. Row Id, BillReceipt Id are {0} {1}", oRetValue.billReceiptHead.RowId, oRetValue.billReceiptHead.BillNumber));

            return oRetValue;
        }


        private static string getNewBillReceiptId(LogisticSessionData oLogisticSessionData)
        {
            int nLoginBranchRowId = 0;
            string sFinancialYear = "";
            string sNewBillReceiptId = "";
            string sFailedMessage = "";

            try
            {
                Int32.TryParse(oLogisticSessionData.LoginBranch.Code, out nLoginBranchRowId);
                sFinancialYear = oLogisticSessionData.FinancialYear.Substring(oLogisticSessionData.FinancialYear.Length - 2);

                using (SqlConnection oDBConnection = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getNewBillReceiptId", oDBConnection))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@nLoginBranchRowId", nLoginBranchRowId);
                        oSqlCmd.Parameters.AddWithValue("@sFinancialYear", sFinancialYear);

                        SqlParameter oNewId = oSqlCmd.Parameters.Add("@sNewId", SqlDbType.VarChar, 20);
                        oNewId.Direction = ParameterDirection.Output;

                        if (oDBConnection.State == ConnectionState.Open) { oDBConnection.Close(); }
                        oDBConnection.Open();
                        oSqlCmd.ExecuteNonQuery();

                        sNewBillReceiptId = (string)(oNewId.Value);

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
                ApiLogService.writeExceptionApiLog("Exception getNewBillReceiptId()", oException);
            }
            return sNewBillReceiptId;
        }

        public static ApiOutputWrap GetViewList(string sViewListSearchParms, CoreSessionData oCoreSessionData)
        {

            ApiOutputWrap oApiOutputWrap = new ApiOutputWrap();
            Dictionary<string, string>? oViewListSearchParms = new Dictionary<string, string>();
            string sUmbrellaSearchText = ""; Boolean lIsShowOpenList = false;

            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            List<GdmList> oResult = new List<GdmList>();
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();

            try
            {
                oViewListSearchParms = JsonConvert.DeserializeObject<Dictionary<string, string>>(sViewListSearchParms);
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                ApiLogService.writeApiLog(LogType.Debug, "Bill receipt GetList() 01", JsonConvert.SerializeObject(oViewListSearchParms));

                sUmbrellaSearchText = oViewListSearchParms["sUmbrellaSearchText"];
                sUmbrellaSearchText = String.IsNullOrWhiteSpace(sUmbrellaSearchText) ? "%" : String.Format("%{0}%", sUmbrellaSearchText);
                lIsShowOpenList = Boolean.Parse(oViewListSearchParms["lIsShowOpenList"]);

                ApiLogService.writeApiLog(LogType.Debug, "Bill receipt GetViewList() 02", String.Format("{0} {1} {2}", oLogisticSessionData.LoginBranch.Code, sUmbrellaSearchText, lIsShowOpenList));

                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getBillReceiptList", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@nLoginBranch", oLogisticSessionData.LoginBranch.Code);
                        oSqlCmd.Parameters.AddWithValue("@sUmbrellaSearchText", sUmbrellaSearchText);
                        oSqlCmd.Parameters.AddWithValue("@lIsShowOpenList", lIsShowOpenList);

                        oSqlConn.Open();
                        oSqlReader = oSqlCmd.ExecuteReader();
                        aDataObjects = new List<object>();
                        aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(GdmList), typeof(GdmList).GetProperties(), oSqlReader);
                        oResult = aDataObjects.Cast<GdmList>().ToList();
                    }
                }

                oApiOutputWrap.DataOutPackets.Add("ViewList", JsonConvert.SerializeObject(oResult));
                ApiLogService.writeApiLog(LogType.Debug, "Bill receipt GetViewList() 03", String.Format("No of Gdm Entries selected {0}", oResult.Count));
            }
            catch (Exception oException)
            {
                string sExceptionMsg = "Error in Bill receipt GetViewList() API Service Handler";
                ApiLogService.writeExceptionApiLog(sExceptionMsg, oException);
                oApiOutputWrap = new ApiOutputWrap() { Result = -1, ErrorMsg = sExceptionMsg, DataOutPackets = new Dictionary<string, string>() };
                oApiOutputWrap.DataOutPackets.Add("ViewList", sExceptionMsg);
            }

            return oApiOutputWrap;
        }

        //public static Dictionary<string, string> getReceiptList(string sReceiptSearchParms, CoreSessionData oCoreSessionData)
        //{
        //    Dictionary<string, string> oRetValue = new Dictionary<string, string>();
        //    Dictionary<string, string>? oReceiptSearchDict = new Dictionary<string, string>();
        //    SqlDataReader oSqlReader = null!;
        //    List<object> aDataObjects = new List<object>();
        //    List<BillReceiptHead> aReceiptViewList = new List<BillReceiptHead>();
        //    LogisticSessionData oLogisticSessionData = new LogisticSessionData();

        //    try
        //    {
        //        oReceiptSearchDict = JsonConvert.DeserializeObject<Dictionary<string, string>>(sReceiptSearchParms);
        //        oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

        //        string sUmbrellaSearchText = oReceiptSearchDict["sUmbrellaSearchText"];
        //        sUmbrellaSearchText = String.IsNullOrWhiteSpace(sUmbrellaSearchText) ? "%" : String.Format("%{0}%", sUmbrellaSearchText);
        //        bool lIsShowOpenReceiptList = Boolean.Parse(oReceiptSearchDict["lIsShowOpenReceiptList"]);
        //        int nLoginBranch = Convert.ToInt32(oReceiptSearchDict["nLoginBranch"]);

        //        ApiLogService.writeApiLog(LogType.Debug, "getReceiptList() 01", JsonConvert.SerializeObject(oReceiptSearchDict));

        //        using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
        //        {
        //            using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getBillReceiptList", oSqlConn))
        //            {
        //                oSqlCmd.CommandType = CommandType.StoredProcedure;
        //                oSqlCmd.CommandTimeout = 500;

        //                oSqlCmd.Parameters.AddWithValue("@sUmbrellaSearchText", sUmbrellaSearchText);
        //                oSqlCmd.Parameters.AddWithValue("@nLoginBranch", nLoginBranch);
        //                oSqlCmd.Parameters.AddWithValue("@lIsShowOpenReceiptList", lIsShowOpenReceiptList);

        //                oSqlConn.Open();
        //                oSqlReader = oSqlCmd.ExecuteReader();

        //                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(BillReceiptHead), typeof(BillReceiptHead).GetProperties(), oSqlReader);
        //                aReceiptViewList = aDataObjects.Cast<BillReceiptHead>().ToList();
        //            }
        //        }

        //        oRetValue.Add("Result1", JsonConvert.SerializeObject(aReceiptViewList));
        //        ApiLogService.writeApiLog(LogType.Debug, "getReceiptList() 02", $"Fetched {aReceiptViewList.Count} receipt entries.");
        //    }
        //    catch (Exception oException)
        //    {
        //        ApiLogService.writeExceptionApiLog("Error in getReceiptList()", oException);
        //    }

        //    return oRetValue;
        //}
        public static Dictionary<string, string> getReceiptList(string sReceiptSearchParms, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            Dictionary<string, string>? oReceiptSearchDict = JsonConvert.DeserializeObject<Dictionary<string, string>>(sReceiptSearchParms);

            LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            string sUmbrellaSearchText = oReceiptSearchDict["sUmbrellaSearchText"];
            sUmbrellaSearchText = string.IsNullOrWhiteSpace(sUmbrellaSearchText) ? "%" : $"%{sUmbrellaSearchText}%";
            bool lIsShowOpenReceiptList = bool.Parse(oReceiptSearchDict["lIsShowOpenReceiptList"]);
            int nLoginBranch = Convert.ToInt32(oReceiptSearchDict["nLoginBranch"]);

            List<Dictionary<string, object>> listDynamicResult = new List<Dictionary<string, object>>();

            try
            {
                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getBillReceiptList", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@sUmbrellaSearchText", sUmbrellaSearchText);
                        oSqlCmd.Parameters.AddWithValue("@nLoginBranch", nLoginBranch);
                        oSqlCmd.Parameters.AddWithValue("@lIsShowOpenReceiptList", lIsShowOpenReceiptList);

                        oSqlConn.Open();
                        using (SqlDataReader reader = oSqlCmd.ExecuteReader())
                        {
                            while (reader.Read())
                            {
                                var row = new Dictionary<string, object>();
                                for (int i = 0; i < reader.FieldCount; i++)
                                {
                                    row.Add(reader.GetName(i), reader.GetValue(i));
                                }
                                listDynamicResult.Add(row);
                            }
                        }
                    }
                }

                // Convert to JSON and return
                oRetValue.Add("Result1", JsonConvert.SerializeObject(listDynamicResult));
            }
            catch (Exception ex)
            {
                ApiLogService.writeExceptionApiLog("Error in getReceiptList()", ex);
            }

            return oRetValue;
        }


        public static Dictionary<string, string> getExhRate(Dictionary<string, string> oParams, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            int nTopRows = Convert.ToInt32(oParams["nTopRows"]);
            DateTime rateDate = Convert.ToDateTime(oParams["RateDate"]);
            int currency = Convert.ToInt32(oParams["Currency"]);
            decimal exhRate = 0;
            try
            {
                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getExh_Rate", oSqlConn))
                    {
                        oSqlCmd.CommandType = CommandType.StoredProcedure;
                        oSqlCmd.Parameters.AddWithValue("@nTopRows", nTopRows);
                        oSqlCmd.Parameters.AddWithValue("@RateDate", rateDate);
                        oSqlCmd.Parameters.AddWithValue("@Currency", currency);

                        oSqlConn.Open();
                        using (SqlDataReader reader = oSqlCmd.ExecuteReader())
                        {
                            if (reader.Read())
                            {
                                exhRate = reader["exchange_rate"] != DBNull.Value
                                    ? Convert.ToDecimal(reader["exchange_rate"])
                                    : 0;
                            }
                        }
                    }
                }

                oRetValue.Add("ExchangeRate", exhRate.ToString());
            }
            catch (Exception ex)
            {
                ApiLogService.writeExceptionApiLog("Error in getExhRate()", ex);
                oRetValue.Add("ExchangeRate", "0");
            }

            return oRetValue;
        }

    }
}
