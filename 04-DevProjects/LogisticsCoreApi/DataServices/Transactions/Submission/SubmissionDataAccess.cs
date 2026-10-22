
using LogisticsCoreApi.DataModel.RafaiWFOrm.Transactions.Submission;
using LogisticsCoreApi.DataServices.Domain;
using Microsoft.Data.SqlClient;
using Newtonsoft.Json;
using RafaiWFCore.CoreDesign;
using RafaiWFCore.DataModel.Utility;
using RafaiWFCore.Utility;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Implementation;
using System;
using System.Data;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using RafaiWFCore.ApiLogger;
using LogisticsCoreApi.DomainDesign;
using RafaiWFOrm.RafaiWFOrm.Design;




namespace LogisticsCoreApi.DataServices.Transactions.Submission
{
    public class SubmissionDataAccess
    {

        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            SubmissionEntity oSubmissionEntity = new SubmissionEntity();

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);

            oSubmissionEntity = getSubmissionEntityGraph(nEntityRowId);

            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("SubmissionDataEntity", JsonConvert.SerializeObject(oSubmissionEntity));
            oRetValue.Add("BillSubmRemarkEmptyRecord", JsonConvert.SerializeObject(getBillSubmRemarkEmptyRecord()));
            oRetValue.Add("SubmissionUploadImageEmptyRecord", JsonConvert.SerializeObject(getSubmissionUploadImageEmptyRecord()));
            oRetValue.Add("SubmissionListUploadImageEmptyRecord", JsonConvert.SerializeObject(getSubmissionListUploadImageEmptyRecord()));

            oRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));

            return oRetValue;

        }

        private static UploadImage getSubmissionUploadImageEmptyRecord()
        {
            UploadImage oRetValue = new UploadImage();
            ApiLogService.writeApiLog(LogType.Debug, "getSubmissionUploadImageEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        private static List<UploadImage> getSubmissionListUploadImageEmptyRecord()
        {
            List<UploadImage> oRetValue = new List<UploadImage>();
            ApiLogService.writeApiLog(LogType.Debug, "getSubmissionListUploadImageEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }



        private static BillSubmRemark getBillSubmRemarkEmptyRecord()
        {
            BillSubmRemark oRetValue = new BillSubmRemark();
            ApiLogService.writeApiLog(LogType.Debug, "getBillSubmRemarkEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }


        public static SubmissionEntity getSubmissionEntityGraph(int nEntityRowId)
        {
            SubmissionEntity oSubmissionEntity = new SubmissionEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;
            AppDropdownListElement oAppDropdownList = new AppDropdownListElement();
            Dictionary<string, List<AppDropdownListElement>> oDropdownListData = new Dictionary<string, List<AppDropdownListElement>>();

            try
            {
                if (nEntityRowId < 0)
                {
                    oSubmissionEntity.billsubmissionHead = (BillSubmissionHead)RafaiWFOrmImplementation.getNewDataObject(typeof(BillSubmissionHead));
                    oSubmissionEntity.billsubmissionHead.SubmissionDate = DateTime.Now;



                    oSubmissionEntity.billsubmissionRemark = new List<BillSubmRemark>();
                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getSubmissionEntityGraph", oSqlConn))
                        {

                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(BillSubmissionHead), typeof(BillSubmissionHead).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                oSubmissionEntity.billsubmissionHead = (BillSubmissionHead)aDataObjects[0];

                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(BillSubmRemark), typeof(BillSubmRemark).GetProperties(), oSqlReader);
                                oSubmissionEntity.billsubmissionRemark = aDataObjects.Cast<BillSubmRemark>().ToList();
                            }
                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getSubmissionEntityGraph", oException);
            }
            return oSubmissionEntity;

        }


        private static Dictionary<string, string> managePreSaveSubmissionData(SubmissionEntity oUserEntrySubmissionEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            BillSubmissionHead obillsubmissionHead = oUserEntrySubmissionEntity.billsubmissionHead!;
            double? dWeigtht = 0;
            List<SUBMISSIONLRSTATUS> oSUBMISSIONLRSTATUS = new List<SUBMISSIONLRSTATUS>();
            string sLRLastStatusIDs = "", sDeletedInvRowIds = "", sAddedInvRowIds = "",
           sDeletedChargesRowIds = "", sJSONData = ""; ;


            if (obillsubmissionHead.DataState.DBAction == DBActionState.Create)
            {
                obillsubmissionHead.CreatedByBranch.Code = oLogisticSessionData.LoginBranch.Code;
            }

            obillsubmissionHead.DataState.DBAction = (obillsubmissionHead.DataState.DBAction == DBActionState.Create) ? obillsubmissionHead.DataState.DBAction : DBActionState.Update;

            // get added and deleted GC nos as comma seprated list
            List<string> aLRLastStatusIDs = new List<string>(); List<string> aDeletedInvRowIds = new List<string>();
            List<string> aAddedinvRowIds = new List<string>();
            List<string> aDeletedChargesRowIds = new List<string>();


            foreach (BillSubmRemark oSubmissionDetail in oUserEntrySubmissionEntity.billsubmissionRemark)
            {
                if (oSubmissionDetail.DataState.DBAction == DBActionState.Delete)
                {
                    SUBMISSIONLRSTATUS ooSUBMISSIONLRSTATUS = new SUBMISSIONLRSTATUS();
                    ooSUBMISSIONLRSTATUS.ChallenRowId = Convert.ToInt32(oSubmissionDetail.InvoiceNo.Code);
                    ooSUBMISSIONLRSTATUS.DbAction = "Delete";
                    oSUBMISSIONLRSTATUS.Add(ooSUBMISSIONLRSTATUS);
                    aDeletedInvRowIds.Add(oSubmissionDetail.InvoiceNo.Code!);

                }
                if (oSubmissionDetail.DataState.DBAction == DBActionState.Create)
                {
                    aAddedinvRowIds.Add(oSubmissionDetail.InvoiceNo.Code.ToString()!);

                }
                if (oSubmissionDetail.DataState.DBAction == DBActionState.Read)
                {
                    oSubmissionDetail.DataState.DBAction = DBActionState.Update;

                }
            }

            if (oSUBMISSIONLRSTATUS.Count > 0)
            {
                sJSONData = JsonConvert.SerializeObject(oSUBMISSIONLRSTATUS);
            }
            sLRLastStatusIDs = string.Join(",", aLRLastStatusIDs.ToArray());
            sDeletedInvRowIds = string.Join(",", aDeletedInvRowIds.ToArray());

            sAddedInvRowIds = string.Join(",", aAddedinvRowIds.ToArray());
            sDeletedChargesRowIds = string.Join(",", aDeletedChargesRowIds.ToArray());


            oRetValues.Add("DeletedInvRowIds", sDeletedInvRowIds);
            oRetValues.Add("AddedInvRowIds", sAddedInvRowIds);

            return oRetValues;

        }

        public static ApiOutputWrap saveSubmissionEntityGraphMain(string sUserEntrySubmissionEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSavesubmissionData = new Dictionary<string, string>();

            SubmissionEntity? oUserEntrySubmissionEntity = null;
            SubmissionEntity? oSavedSubmissionEntity = null;
            string sStatusMsg = "";
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewSubmissionEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

                oUserEntrySubmissionEntity = JsonConvert.DeserializeObject<SubmissionEntity>(sUserEntrySubmissionEntityGraph);
                lIsNewSubmissionEntry = (oUserEntrySubmissionEntity.billsubmissionHead.DataState.DBAction == DBActionState.Create) ? true : false;

                //Result = -1 failure and Result = 1 success, proceed further on CRUD.  UI knows how to process failure and success, what Response contains

                sStatusMsg = (oUserEntrySubmissionEntity.billsubmissionHead.DataState.DBAction == DBActionState.Create) ?
                    " New Submission  Entry created successfully with submission  as '{0}'." : "Existing  submission  Entry with Id '{0}' saved successfully.";


                oPreSavesubmissionData = managePreSaveSubmissionData(oUserEntrySubmissionEntity!, oLogisticSessionData);
                oSavedSubmissionEntity = saveSubmissionEntityGraphByOrm(oUserEntrySubmissionEntity!, oPreSavesubmissionData, oLogisticSessionData);

                oRetData.Add("DocRowId", String.Format("{0}", oSavedSubmissionEntity.billsubmissionHead.RowId));
                oRetData.Add("DocEntityId", String.Format("{0}", oSavedSubmissionEntity.billsubmissionHead.SubmissionID));
                oRetData.Add("StatusMsg", String.Format(sStatusMsg, oSavedSubmissionEntity.billsubmissionHead.SubmissionID!));


                if (lIsNewSubmissionEntry)
                {
                    oRetData.Add("DataEntity", JsonConvert.SerializeObject(getSubmissionEntityGraph(-1)));
                }
                else
                {
                    oRetData.Add("DataEntity", JsonConvert.SerializeObject(getSubmissionEntityGraph(oSavedSubmissionEntity.billsubmissionHead.RowId)));
                }

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };

            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** savesubmissionEntityGraphMain() Exception Info **", oException.Message);

                oRetData.Add("StatusMsg", String.Format(sErrorMsg + "'{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("savesubmissionEntityGraphMain()", oException);
            }
            return oRetResponse;
        }

        private static SubmissionEntity saveSubmissionEntityGraphByOrm(SubmissionEntity oPreProcessedSubmissionEntity, Dictionary<string, string> oPreSaveSubmissionData, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewSubmissionEntry = (oPreProcessedSubmissionEntity.billsubmissionHead.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear = oLogisticSessionData.FinancialYearObj.Text.Substring(oLogisticSessionData.FinancialYearObj.Text.Length - 2);

            string sSaveSql = "", sPostSaveSql = "";
            string sSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "submission Save Block");


            object[] aTableObjects = { };
            SubmissionEntity oRetValue = new SubmissionEntity();

            ApiLogService.writeApiLog(LogType.Debug, "saveSubmissionEntityGraphByOrm() 01", String.Format("Saved Begin. Submission Entry mode is '{0}'", oPreProcessedSubmissionEntity.billsubmissionHead.DataState.DBAction));


            /* Name the save block for expection error handling, declare and pre not needed in submission */
            sSaveBlock = sSaveBlock.Replace("%SAVE-BLOCK-ID%", "Submission Save Block");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            sSaveBlock = sSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");


            /* Setup template for post save once all dynamics insert,update, delete are generated */
            sPostSaveSql = @"
            exec lgt_sp_postSaveSubmissionEntity
                @SubHDID = {0},
                @LoginBranchID = {1},
                @isNew = {2},
                @sDeletedInvRowIds = '{3}',
                @sAddedInvRowIds = '{4}',
                @finYearID = '{5}'";


            if (lIsNewSubmissionEntry)
            {
                oPreProcessedSubmissionEntity.billsubmissionHead.SubmissionID = Path.GetRandomFileName().Replace(".", "");

            }

            aTableObjects = new List<BillSubmissionHead>() { oPreProcessedSubmissionEntity.billsubmissionHead! }.ToArray();
            oSaveSqls.Add("BillSubmiision",
                RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(BillSubmissionHead)),
                        aTableObjects,
                        typeof(BillSubmissionHead).GetProperties(), -1)

                );

            aTableObjects = oPreProcessedSubmissionEntity.billsubmissionRemark.ToArray();
            oSaveSqls.Add("BillSubmRemarks",
                 RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(BillSubmRemark)),
                        aTableObjects,
                        typeof(BillSubmRemark).GetProperties(), oPreProcessedSubmissionEntity.billsubmissionHead.RowId)
                 );


            sSaveSql = sSaveSql + oSaveSqls["BillSubmiision"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["BillSubmiision"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["BillSubmiision"].UpdateSql;

            sSaveSql = sSaveSql + oSaveSqls["BillSubmRemarks"].DeleteSql;
            sSaveSql = sSaveSql + oSaveSqls["BillSubmRemarks"].InsertSql;
            sSaveSql = sSaveSql + oSaveSqls["BillSubmRemarks"].UpdateSql;



            sPostSaveSql = String.Format(sPostSaveSql, oPreProcessedSubmissionEntity.billsubmissionHead.RowId,
                oLogisticSessionData.LoginBranch.Code,
                (lIsNewSubmissionEntry ? "1" : "0"), oPreSaveSubmissionData["DeletedInvRowIds"], oPreSaveSubmissionData["AddedInvRowIds"], oLogisticSessionData.FinancialYearObj.Code
                );

            sSaveBlock = sSaveBlock.Replace("%CUSTOM-POST-SQL%", sPostSaveSql);
            sSaveBlock = sSaveBlock.Replace("%SAVE-SQL%", sSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "saveSubmissionEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", sSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref sSaveBlock);



            oRetValue = getSubmissionEntityGraph(oPreProcessedSubmissionEntity.billsubmissionHead.RowId);


            return oRetValue;
        }

    }
}
