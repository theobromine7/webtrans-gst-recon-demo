using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.CustomerTicket;
using LogisticsCoreApi.DataServices.Domain;
using Microsoft.Data.SqlClient;
using Newtonsoft.Json;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.CoreDesign;
using RafaiWFCore.DataModel.Utility;
using RafaiWFCore.Utility;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Design;
using RafaiWFOrm.RafaiWFOrm.Implementation;
using System.Data;

namespace LogisticsCoreApi.DataServices.Masters.CustomerTicket
{
    public class CustomerTicketDataAccess
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();
            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int oEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);
            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            CustomerTicketEntity oEntity = new CustomerTicketEntity();
            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oEntity = getEntityGraph(oEntityRowId);
            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
            oRetValue.Add("CommentEmptyRecord", JsonConvert.SerializeObject(getCommentEmptyRecord()));
            return oRetValue;
        }
        private static CustomerTicketCommentDataModel getCommentEmptyRecord()
        {
            CustomerTicketCommentDataModel oRetValue = (CustomerTicketCommentDataModel)RafaiWFOrmImplementation.getNewDataObject(typeof(CustomerTicketCommentDataModel));
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }
        public static ApiOutputWrap getEntityGraph(string oEntityRowId, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            int nEntityRowId;

            try
            {
                int.TryParse(oEntityRowId, out nEntityRowId);
                CustomerTicketEntity oEntity = getEntityGraph(nEntityRowId);
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }
            catch (Exception oException)
            {
                string oErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "*Customer Ticket saveEntityGraphMain() Exception Info *", oException.Message);
                oRetData.Add("StatusMsg", String.Format(oErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = oErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("Customer Ticket saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }
        private static CustomerTicketEntity getEntityGraph(int oEntityRowId)
        {
            CustomerTicketEntity oEntity = new CustomerTicketEntity();
            List<object> oDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;

            try
            {
                if (oEntityRowId < 0)
                {
                    oEntity.customerticket = (CustomerTicketDataModel)RafaiWFOrmImplementation.getNewDataObject(typeof(CustomerTicketDataModel));
                    oEntity.customerticket.DataState.DBAction = DBActionState.Create;
                    oEntity.Comments = new List<CustomerTicketCommentDataModel>();
                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand userSqlCmd = new SqlCommand("lgt_sp_getEntityGraphCustomerTicket", oSqlConn))
                        {
                            userSqlCmd.CommandType = CommandType.StoredProcedure;
                            userSqlCmd.Parameters.AddWithValue("@nEntityRowId", oEntityRowId);
                            oSqlConn.Open();
                            oSqlReader = userSqlCmd.ExecuteReader();
                            oDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(CustomerTicketDataModel), typeof(CustomerTicketDataModel).GetProperties(), oSqlReader);

                            if (oDataObjects.Count > 0)
                            {
                                oEntity.customerticket = (CustomerTicketDataModel)oDataObjects[0];
                                oEntity.customerticket.DataState.DBAction = DBActionState.Update;

                                if (oSqlReader.NextResult())
                                {
                                    oDataObjects = RafaiWFOrmImplementation.getSqlToObject(
                                        typeof(CustomerTicketCommentDataModel),
                                        typeof(CustomerTicketCommentDataModel).GetProperties(),
                                        oSqlReader);
                                    oEntity.Comments = oDataObjects.Cast<CustomerTicketCommentDataModel>().ToList();
                                    oEntity.Comments.ForEach(oComment => oComment.DataState.DBAction = DBActionState.Update);
                                }
                            }
                        }
                    }
                }

                oEntity.Comments ??= new List<CustomerTicketCommentDataModel>();
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getEntityGraph()", oException);
            }

            return oEntity;
        }
        public static ApiOutputWrap saveEntityGraphMain(string oEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();
            CustomerTicketEntity? oEntryEntity = null;
            CustomerTicketEntity? oSavedEntity = null;
            string oStatusMsg = "";
            Boolean lIsNewEntry = false;

            try
            {
                oEntryEntity = JsonConvert.DeserializeObject<CustomerTicketEntity>(oEntryEntityGraph);
                lIsNewEntry = (oEntryEntity.customerticket.DataState.DBAction == DBActionState.Create) ? true : false;

                oRetResponse = managePreSaveValidations(oEntryEntity, lIsNewEntry, oCoreSessionData);

                if (oRetResponse.Result == 1)
                {
                    oStatusMsg = (oEntryEntity.customerticket.DataState.DBAction == DBActionState.Create) ?
                        "New Customer Ticket Entry created successfully with Id. as '{0}'." : "Existing Customer Ticket with ID '{0}' updated successfully.";

                    oPreSaveData = managePreSaveData(oEntryEntity!, oCoreSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oEntryEntity!, oPreSaveData, oCoreSessionData);
                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.customerticket.RowId));
                    oRetData.Add("DocEntityId", oSavedEntity.customerticket.TicketId!);
                    oRetData.Add("StatusMsg", String.Format(oStatusMsg, oSavedEntity.customerticket.TicketId!));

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
                else
                {
                    oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = oRetResponse.ErrorMsg, DataOutPackets = oRetData };
                }

            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "* Customer Ticket saveEntityGraphMain() Exception Info *", oException.Message);
                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("Customer Ticket saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }
        private static ApiOutputWrap managePreSaveValidations(CustomerTicketEntity oEntryEntity, Boolean lIsNewEntity, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() };
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            try
            {
                if (oEntryEntity?.customerticket == null)
                {
                    return new ApiOutputWrap()
                    {
                        Result = -1,
                        ErrorMsg = "Customer Ticket data is missing.",
                        DataOutPackets = oRetData
                    };
                }

                if (oEntryEntity.Comments != null && oEntryEntity.Comments.Any(oComment =>
                    oComment.DataState.DBAction != DBActionState.Delete &&
                    string.IsNullOrWhiteSpace(oComment.CommentText)))
                {
                    return new ApiOutputWrap()
                    {
                        Result = -1,
                        ErrorMsg = "Comment text cannot be empty.",
                        DataOutPackets = oRetData
                    };
                }

                string jsonString = JsonConvert.SerializeObject(oEntryEntity);

                // Logged-in user comes from the trusted API session (same source saveEntityGraphByOrm uses), never from the UI
                LogisticSessionData oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);
                string sLoginUserRowId = oLogisticSessionData?.LoginUser?.Code ?? "";

                using (SqlConnection con = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))

                using (SqlCommand cmd = new SqlCommand("lgt_sp_PreSave_Validation_Customer_Ticket", con))
                {
                    cmd.CommandType = CommandType.StoredProcedure;
                    cmd.Parameters.Add("@JsonData", SqlDbType.NVarChar).Value = jsonString;
                    cmd.Parameters.Add("@nLoginUserRowId", SqlDbType.VarChar, 50).Value = sLoginUserRowId;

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

                    if (oRetResponse.Result == 1)
                    {
                        foreach (CustomerTicketCommentDataModel oComment in oEntryEntity.Comments ?? new List<CustomerTicketCommentDataModel>())
                        {
                            if (oComment.DataState.DBAction == DBActionState.Create)
                            {
                                continue;
                            }

                            using (SqlCommand commentCmd = new SqlCommand(
                                @"SELECT created_by, comment_text, created_date
                                  FROM tbl_customer_ticket_comment
                                  WHERE row_id = @nCommentRowId
                                    AND ticket2customer_ticket = @nTicketRowId", con))
                            {
                                commentCmd.Parameters.Add("@nCommentRowId", SqlDbType.Int).Value = oComment.RowId;
                                commentCmd.Parameters.Add("@nTicketRowId", SqlDbType.Int).Value = oEntryEntity.customerticket.RowId;

                                using (SqlDataReader commentReader = commentCmd.ExecuteReader())
                                {
                                    if (!commentReader.Read())
                                    {
                                        oRetResponse.Result = -1;
                                        oRetResponse.ErrorMsg = "A comment does not belong to this Customer Ticket.";
                                        break;
                                    }

                                    string sCommentOwnerRowId = Convert.ToString(commentReader["created_by"]) ?? "";
                                    string sStoredCommentText = Convert.ToString(commentReader["comment_text"]) ?? "";
                                    DateTime? dCreatedDate = commentReader["created_date"] == DBNull.Value
                                        ? null
                                        : Convert.ToDateTime(commentReader["created_date"]);
                                    bool lCommentTextChanged = !String.Equals(
                                        sStoredCommentText,
                                        oComment.CommentText ?? "",
                                        StringComparison.Ordinal);

                                    if (oComment.DataState.DBAction == DBActionState.Delete)
                                    {
                                        if (!String.Equals(sCommentOwnerRowId, sLoginUserRowId, StringComparison.Ordinal))
                                        {
                                            oRetResponse.Result = -1;
                                            oRetResponse.ErrorMsg = "You can only remove comments that you created.";
                                            break;
                                        }
                                    }
                                    else if (oComment.DataState.DBAction == DBActionState.Update)
                                    {
                                        if (lCommentTextChanged &&
                                            !String.Equals(sCommentOwnerRowId, sLoginUserRowId, StringComparison.Ordinal))
                                        {
                                            oRetResponse.Result = -1;
                                            oRetResponse.ErrorMsg = "You can only edit comments that you created.";
                                            break;
                                        }

                                        if (lCommentTextChanged)
                                        {
                                            oComment.CreatedBy = new ObjectReference() { Code = sCommentOwnerRowId };
                                            oComment.CreatedDate = dCreatedDate;
                                        }
                                        else
                                        {
                                            oComment.DataState.DBAction = DBActionState.Read;
                                        }
                                    }
                                }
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
        private static Dictionary<string, string> managePreSaveData(CustomerTicketEntity oEntryEntity, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            CustomerTicketDataModel hsnhead = oEntryEntity.customerticket!;

            List<string> oAddedRowIds = new List<string>();
            List<string> oDeletedRowIds = new List<string>();

            foreach (CustomerTicketCommentDataModel oComment in oEntryEntity.Comments ?? new List<CustomerTicketCommentDataModel>())
            {
                if (oComment.DataState.DBAction == DBActionState.Create)
                {
                    oAddedRowIds.Add(oComment.RowId.ToString());
                }
                else if (oComment.DataState.DBAction == DBActionState.Delete)
                {
                    oDeletedRowIds.Add(oComment.RowId.ToString());
                }
            }

            if (hsnhead.DataState.DBAction == DBActionState.Create)
            {

            }

            string AddedIssueRowIds = string.Join(",", oAddedRowIds.ToArray());
            string DeletedIssueRowIds = string.Join(",", oDeletedRowIds.ToArray());
            oRetValues.Add("AddedRowIds", AddedIssueRowIds);
            oRetValues.Add("DeletedRowIds", DeletedIssueRowIds);
            return oRetValues;
        }
        private static CustomerTicketEntity saveEntityGraphByOrm(CustomerTicketEntity oPreProcessedEntity, Dictionary<string, string> oPreSaveData, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();

            oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            Boolean lIsNewEntry = (oPreProcessedEntity.customerticket.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear = "";
            oPreProcessedEntity.Comments ??= new List<CustomerTicketCommentDataModel>();

            string sLoginUserRowId = oLogisticSessionData?.LoginUser?.Code ?? "";
            foreach (CustomerTicketCommentDataModel oComment in oPreProcessedEntity.Comments)
            {
                oComment.ParentRowId = oPreProcessedEntity.customerticket.RowId;

                if (oComment.DataState.DBAction == DBActionState.Create)
                {
                    oComment.CreatedBy = new ObjectReference() { Code = sLoginUserRowId };
                    oComment.CreatedDate = DateTime.Now;
                }
                else if (oComment.DataState.DBAction == DBActionState.Update)
                {
                    oComment.ModifiedBy = new ObjectReference() { Code = sLoginUserRowId };
                    oComment.ModifiedDate = DateTime.Now;
                }
            }

            string oSaveSql = "", oPostSaveSql = "";
            string oSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "Customer Ticket Save Block");

            object[] oTableObjects = { };
            CustomerTicketEntity oRetValue = new CustomerTicketEntity();

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 01", String.Format("Saved Begin. Customer Ticket Entry mode is '{0}'", oPreProcessedEntity.customerticket.DataState.DBAction));

            oSaveBlock = oSaveBlock.Replace("%SAVE-BLOCK-ID%", "Customer Ticket Save Block");
            oSaveBlock = oSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            oSaveBlock = oSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");
            oPostSaveSql = @"

             exec lgt_sp_postSaveCustomerTicket 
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
                oPreProcessedEntity.customerticket.TicketId = Path.GetRandomFileName().Replace(".", "");

            }
            else
            {

            }

            oTableObjects = new List<CustomerTicketDataModel>() { oPreProcessedEntity.customerticket! }.ToArray();
            oSaveSqls.Add("customerticket",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(CustomerTicketDataModel)),
                        oTableObjects,
                        typeof(CustomerTicketDataModel).GetProperties(), -1)
                    );

            oSaveSql = oSaveSql + oSaveSqls["customerticket"].DeleteSql;
            oSaveSql = oSaveSql + oSaveSqls["customerticket"].InsertSql;
            oSaveSql = oSaveSql + oSaveSqls["customerticket"].UpdateSql;

            oTableObjects = oPreProcessedEntity.Comments.ToArray();
            oSaveSqls.Add("ticketcomments",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(CustomerTicketCommentDataModel)),
                        oTableObjects,
                        typeof(CustomerTicketCommentDataModel).GetProperties(),
                        oPreProcessedEntity.customerticket.RowId)
                    );
            oSaveSql = oSaveSql + oSaveSqls["ticketcomments"].DeleteSql;
            oSaveSql = oSaveSql + oSaveSqls["ticketcomments"].InsertSql;
            oSaveSql = oSaveSql + oSaveSqls["ticketcomments"].UpdateSql;


            oPostSaveSql = String.Format(
            oPostSaveSql,
            oPreProcessedEntity.customerticket.RowId,
            (lIsNewEntry ? "1" : "0"),
            string.IsNullOrWhiteSpace(oLogisticSessionData?.LoginBranch?.Code) ? "0" : oLogisticSessionData.LoginBranch.Code,
            sFinancialYear,
            oPreSaveData["AddedRowIds"],
            oPreSaveData["DeletedRowIds"],
            JsonConvert.SerializeObject(oPreProcessedEntity).Replace("'", "''")
   );

            oSaveBlock = oSaveBlock.Replace("%CUSTOM-POST-SQL%", oPostSaveSql);
            oSaveBlock = oSaveBlock.Replace("%SAVE-SQL%", oSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", oSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref oSaveBlock);
            oRetValue = getEntityGraph(oPreProcessedEntity.customerticket.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 03", String.Format("Save Done. Row Id are {0} {1}", oRetValue.customerticket.RowId, oRetValue.customerticket.RowId));

            return oRetValue;
        }
    }
}