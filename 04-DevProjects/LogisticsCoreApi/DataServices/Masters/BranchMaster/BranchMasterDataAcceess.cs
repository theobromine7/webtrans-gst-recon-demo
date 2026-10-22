using System;
using System.Data;
using Microsoft.Data.SqlClient;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.BranchMaster;
using LogisticsCoreApi.DataServices.Domain;
using Newtonsoft.Json;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.CoreDesign;
using RafaiWFCore.DataModel.Utility;
using RafaiWFCore.Utility;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Design;
using RafaiWFOrm.RafaiWFOrm.Implementation;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.VehicleMaster;

namespace LogisticsCoreApi.DataServices.Masters.BranchMaster
{
    public class BranchMasterDataAcceess
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValue = new Dictionary<string, string>();

            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int nEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);

            Dictionary<string, List<AppDropdownListElement>> oDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            BranchEntity oEntity = new BranchEntity();

            oDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            oEntity = getEntityGraph(nEntityRowId);

            oRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            oRetValue.Add("DataEntity", JsonConvert.SerializeObject(oEntity));
            oRetValue.Add("DropdownList", JsonConvert.SerializeObject(oDropdownListdata));
            oRetValue.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDetailEmptyRecord()));
            oRetValue.Add("BookingEmptyRecord", JsonConvert.SerializeObject(getBookingEmptyRecord()));
            oRetValue.Add("DeliveryEmptyRecord", JsonConvert.SerializeObject(getDeliveryEmptyRecord()));
            oRetValue.Add("AreaEmptyRecord", JsonConvert.SerializeObject(getAreaEmptyRecord()));
            oRetValue.Add("BranchTargetEmptyRecord", JsonConvert.SerializeObject(getBranchTargetEmptyRecord()));

            //oRetValue.Add("AddressEmptyRecord", JsonConvert.SerializeObject(getBranchAddressDetailEmptyRecord()));
            oRetValue.Add("BusinessDeptDetailEmptyRecord", JsonConvert.SerializeObject(getBussDeptEmptyRecord()));
            return oRetValue;
        }
        private static BranchTarget getBranchTargetEmptyRecord()
        {
            BranchTarget oRetValue = new BranchTarget();
            oRetValue = (BranchTarget)RafaiWFOrmImplementation.getNewDataObject(typeof(BranchTarget));
            oRetValue.DataState.DBAction = DBActionState.Create;
            ApiLogService.writeApiLog(LogType.Debug, "getBranchTargetEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        private static BranchAddress getDetailEmptyRecord()
        {
            BranchAddress oRetValue = new BranchAddress();
            oRetValue = (BranchAddress)RafaiWFOrmImplementation.getNewDataObject(typeof(BranchAddress));
            oRetValue.DataState.DBAction = DBActionState.Create;

            ApiLogService.writeApiLog(LogType.Debug, "getDetailEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }
        private static BookingAgent getBookingEmptyRecord()
        {
            BookingAgent oRetValue = new BookingAgent();
            oRetValue = (BookingAgent)RafaiWFOrmImplementation.getNewDataObject(typeof(BookingAgent));
            oRetValue.DataState.DBAction = DBActionState.Create;

            ApiLogService.writeApiLog(LogType.Debug, "BookingEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }
        private static DeliveryAgent getDeliveryEmptyRecord()
        {
            DeliveryAgent oRetValue = new DeliveryAgent();
            oRetValue = (DeliveryAgent)RafaiWFOrmImplementation.getNewDataObject(typeof(DeliveryAgent));
            oRetValue.DataState.DBAction = DBActionState.Create;

            ApiLogService.writeApiLog(LogType.Debug, "DeliveryEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }
        private static MultiArea getAreaEmptyRecord()
        {
            MultiArea oRetValue = new MultiArea();
            oRetValue = (MultiArea)RafaiWFOrmImplementation.getNewDataObject(typeof(MultiArea));
            oRetValue.DataState.DBAction = DBActionState.Create;

            ApiLogService.writeApiLog(LogType.Debug, "AreaEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        private static BusinessDepartments getBussDeptEmptyRecord()
        {
            BusinessDepartments oRetValue = new BusinessDepartments();
            oRetValue = (BusinessDepartments)RafaiWFOrmImplementation.getNewDataObject(typeof(BusinessDepartments));
            oRetValue.DataState.DBAction = DBActionState.Create;

            //ApiLogService.writeApiLog(LogType.Debug, "getDepartmentEmptyRecord() 01", JsonConvert.SerializeObject(oRetValue));
            return oRetValue;
        }

        


        private static BranchEntity getEntityGraph(int nEntityRowId)
        {
            BranchEntity oEntity = new BranchEntity();
            List<object> aDataObjects = new List<object>();
            SqlDataReader oSqlReader = null!;

            try
            {
                if (nEntityRowId < 0)
                {
                    oEntity.branchHead = (BranchHead)RafaiWFOrmImplementation.getNewDataObject(typeof(BranchHead));
                    oEntity.branchHead.DataState.DBAction = DBActionState.Create;
                    oEntity.branchAddress = new List<BranchAddress>();
                    oEntity.branchAddress.Add((BranchAddress)RafaiWFOrmImplementation.getNewDataObject(typeof(BranchAddress)));
                    oEntity.businessdepartments = new List<BusinessDepartments>();
                    oEntity.bookingagent = new List<BookingAgent>();
                    oEntity.deliveryagent = new List<DeliveryAgent>();
                    oEntity.multiarea = new List<MultiArea>();
                    oEntity.branchTarget = new List<BranchTarget>();
                //    oEntity.branchTarget.Add((BranchTarget)RafaiWFOrmImplementation.getNewDataObject(typeof(BranchTarget)));


                    //oEntity.businessdepartments.Add((BusinessDepartments)RafaiWFOrmImplementation.getNewDataObject(typeof(BusinessDepartments)));
                }
                else
                {
                    using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_getBranchMasterEntityGraph", oSqlConn))
                        {
                            oSqlCmd.CommandType = CommandType.StoredProcedure;
                            oSqlCmd.Parameters.AddWithValue("@nEntityRowId", nEntityRowId);

                            oSqlConn.Open();
                            oSqlReader = oSqlCmd.ExecuteReader();
                            aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(BranchHead), typeof(BranchHead).GetProperties(), oSqlReader);

                            if (aDataObjects.Count > 0)
                            {
                                oEntity.branchHead = (BranchHead)aDataObjects[0];
                                oEntity.branchHead.DataState.DBAction = DBActionState.Update;

                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(BranchAddress), typeof(BranchAddress).GetProperties(), oSqlReader);
                                oEntity.branchAddress = aDataObjects.Cast<BranchAddress>().ToList();
                                oEntity.branchAddress.ForEach(detail => detail.DataState.DBAction = DBActionState.Update);

                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(BusinessDepartments), typeof(BusinessDepartments).GetProperties(), oSqlReader);
                                oEntity.businessdepartments = aDataObjects.Cast<BusinessDepartments>().ToList();
                                oEntity.businessdepartments.ForEach(detail => detail.DataState.DBAction = DBActionState.Update);

                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(BookingAgent), typeof(BookingAgent).GetProperties(), oSqlReader);
                                oEntity.bookingagent = aDataObjects.Cast<BookingAgent>().ToList();
                                oEntity.bookingagent.ForEach(detail => detail.DataState.DBAction = DBActionState.Update);

                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(DeliveryAgent), typeof(DeliveryAgent).GetProperties(), oSqlReader);
                                oEntity.deliveryagent = aDataObjects.Cast<DeliveryAgent>().ToList();
                                oEntity.deliveryagent.ForEach(detail => detail.DataState.DBAction = DBActionState.Update);

                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(MultiArea), typeof(MultiArea).GetProperties(), oSqlReader);
                                oEntity.multiarea = aDataObjects.Cast<MultiArea>().ToList();
                                oEntity.multiarea.ForEach(detail => detail.DataState.DBAction = DBActionState.Update);

                                oSqlReader.NextResult();
                                aDataObjects = new List<object>();
                                aDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(BranchTarget), typeof(BranchTarget).GetProperties(), oSqlReader);
                                oEntity.branchTarget = aDataObjects.Cast<BranchTarget>().ToList();
                                oEntity.branchTarget.ForEach(detail => detail.DataState.DBAction = DBActionState.Update);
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

                BranchEntity oEntity = getEntityGraph(nEntityRowId);
                oRetData.Add("DataEntity", JsonConvert.SerializeObject(oEntity));

                oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = oRetData };
            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "** POC saveEntityGraphMain() Exception Info **", oException.Message);
                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("ROUT saveEntityGraphMain()", oException);
            }

            return oRetResponse;
        }
        public static ApiOutputWrap saveEntityGraphMain(string oEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap();
            Dictionary<string, string> oRetData = new Dictionary<string, string>();
            Dictionary<string, string> oPreSaveData = new Dictionary<string, string>();
            BranchEntity? oEntryEntity = null;
            BranchEntity? oSavedEntity = null;
            string oStatusMsg = "";
            Boolean lIsNewEntry = false;

            try
            {
                oEntryEntity = JsonConvert.DeserializeObject<BranchEntity>(oEntryEntityGraph);
                lIsNewEntry = (oEntryEntity.branchHead.DataState.DBAction == DBActionState.Create) ? true : false;

                oRetResponse = managePreSaveValidations(oEntryEntity, lIsNewEntry, oCoreSessionData);

                if (oRetResponse.Result == 1)
                {
                    oStatusMsg = (oEntryEntity.branchHead.DataState.DBAction == DBActionState.Create) ?
                        "New Branch Master Entry created successfully with Branch Id. as '{0}'." : "Existing Branch Master with Branch Id '{0}' updated successfully.";

                    oPreSaveData = managePreSaveData(oEntryEntity!, oCoreSessionData);
                    oSavedEntity = saveEntityGraphByOrm(oEntryEntity!, oPreSaveData, oCoreSessionData);
                    oRetData.Add("DocRowId", String.Format("{0}", oSavedEntity.branchHead.RowId));

                    oRetData.Add("StatusMsg", String.Format(oStatusMsg, oSavedEntity.branchHead.BranchId!));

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
                ApiLogService.writeApiLog(LogType.Debug, "* Branch Master saveEntityGraphMain() Exception Info *", oException.Message);
                oRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                oRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = oRetData };
                ApiLogService.writeExceptionApiLog("Branch Master saveEntityGraphMain()", oException);
            }
            return oRetResponse;
        }
        //private static ApiOutputWrap managePreSaveValidations(BranchEntity oEntryEntity, Boolean lIsNewEntity, CoreSessionData oCoreSessionData)
        //{
        //    ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };

        //    if ((lIsNewEntity))
        //    {
        //        try
        //        {

        //        }
        //        catch (Exception ex)
        //        {
        //            ApiLogService.writeApiLog(LogType.Debug, "Database error during validation", ex.Message);
        //            oRetResponse.Result = -1;
        //            oRetResponse.ErrorMsg = "An internal error occurred during validation.";
        //        }
        //    }
        //    else
        //    {
        //        ApiLogService.writeApiLog(LogType.Debug, "managePreSaveValidations() 01 Edit mode", "Branch Master managePreSaveValidations edit mode");
        //    }

        //    return oRetResponse;
        //}
        private static ApiOutputWrap managePreSaveValidations(BranchEntity oUserEntryEntity, bool lIsNewEntity, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap oRetResponse = new ApiOutputWrap()
            {
                Result = 1,
                ErrorMsg = "",
                DataOutPackets = new Dictionary<string, string>()
            };

            try
            {
                if (oUserEntryEntity?.branchHead == null)
                    return Error("Branch data is missing.");

                string branchid = oUserEntryEntity.branchHead.BranchId?.Trim();
                string branchname = oUserEntryEntity.branchHead.BranchName?.Trim();
                long rowId = oUserEntryEntity.branchHead.RowId;



                using (SqlConnection oSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                using (SqlCommand oSqlCmd = new SqlCommand("lgt_sp_CheckDuplicateBranch", oSqlConn))
                {
                    oSqlCmd.CommandType = CommandType.StoredProcedure;
                    oSqlCmd.Parameters.AddWithValue("@branch_id", branchid);
                    oSqlCmd.Parameters.AddWithValue("@branch_name", branchname);
                    oSqlCmd.Parameters.AddWithValue("@row_id", rowId);

                    try
                    {
                        oSqlConn.Open();
                        using (SqlDataReader reader = oSqlCmd.ExecuteReader())
                        {
                            //if (reader.Read() && reader["DuplicateBranchId"] != DBNull.Value)
                            //{
                            //    string duplicateBranchId = reader["DuplicateBranchId"]?.ToString();
                            //    if (!string.IsNullOrEmpty(duplicateBranchId))
                            //    {
                            //        oRetResponse.Result = -1;
                            //        oRetResponse.ErrorMsg = $"Branch with Branch ID '{duplicateBranchId}' already exists. Please use a unique Branch ID.";
                            //        return oRetResponse;
                            //    }
                            //}
                            if (reader.Read() && reader["DuplicateType"] != DBNull.Value)
                            {
                                string duplicateType = reader["DuplicateType"].ToString();
                                string dupId = reader["DuplicateBranchId"]?.ToString();
                                string dupName = reader["DuplicateBranchName"]?.ToString();

                                oRetResponse.Result = -1;

                                if (duplicateType == "BRANCH_ID")
                                    oRetResponse.ErrorMsg = $"Branch ID '{dupId}' already exists. Please use a unique Branch ID.";

                                else if (duplicateType == "BRANCH_NAME")
                                    oRetResponse.ErrorMsg = $"Branch Name '{dupName}' already exists. Please use a unique Branch Name.";

                                else if (duplicateType == "BOTH")
                                    oRetResponse.ErrorMsg = $"Branch ID '{dupId}' and Branch Name '{dupName}' already exist. Please use unique values.";

                                return oRetResponse;
                            }

                        }
                    }
                    catch (SqlException ex)
                    {
                        throw new Exception("Database error during duplicate Branch validation: " + ex.Message);
                    }
                }

            }
            catch (Exception ex)
            {
                oRetResponse.Result = -1;
                oRetResponse.ErrorMsg = "Error during validation: " + ex.Message;
            }

            return oRetResponse;

            // --- Local helper for early exit on errors ---
            ApiOutputWrap Error(string message) => new ApiOutputWrap
            {
                Result = -1,
                ErrorMsg = message,
                DataOutPackets = new Dictionary<string, string>()
            };
        }

        private static Dictionary<string, string> managePreSaveData(BranchEntity oEntryEntity, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> oRetValues = new Dictionary<string, string>();
            BranchHead hsnhead = oEntryEntity.branchHead!;

            List<string> oAddedRowIds = new List<string>();
            List<string> oDeletedRowIds = new List<string>();

            if (hsnhead.DataState.DBAction == DBActionState.Create)
            {

            }

            string AddedIssueRowIds = string.Join(",", oAddedRowIds.ToArray());
            string DeletedIssueRowIds = string.Join(",", oDeletedRowIds.ToArray());
            oRetValues.Add("AddedRowIds", AddedIssueRowIds);
            oRetValues.Add("DeletedRowIds", DeletedIssueRowIds);
            return oRetValues;
        }
        private static BranchEntity saveEntityGraphByOrm(BranchEntity oPreProcessedEntity, Dictionary<string, string> oPreSaveData, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, SaveSql> oSaveSqls = new Dictionary<string, SaveSql>();
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();

            oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);

            Boolean lIsNewEntry = (oPreProcessedEntity.branchHead.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear = "";

            string oSaveSql = "", oPostSaveSql = "";
            string oSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "Branch Master Save Block");

            object[] oTableObjects = { };
            BranchEntity oRetValue = new BranchEntity();

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 01", String.Format("Saved Begin. Branch Master Entry mode is '{0}'", oPreProcessedEntity.branchHead.DataState.DBAction));

            oSaveBlock = oSaveBlock.Replace("%SAVE-BLOCK-ID%", "Branch Master Save Block");
            oSaveBlock = oSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            oSaveBlock = oSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");
            oPostSaveSql = @"

             exec lgt_sp_postSaveBranchMasterEntity 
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
                oPreProcessedEntity.branchHead.CreateDate = DateTime.Now;
            }
            else
            {
                oPreProcessedEntity.branchHead.UpdateDate = DateTime.Now;
            }

            oTableObjects = oPreProcessedEntity.branchAddress.ToArray();
            oSaveSqls.Add("branchAddress",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(BranchAddress)),
                        oTableObjects,
                        typeof(BranchAddress).GetProperties(), -1)
                    );
        

            oTableObjects = new List<BranchHead>() { oPreProcessedEntity.branchHead! }.ToArray();
            oSaveSqls.Add("branchHead",
                RafaiWFOrmImplementation.getSaveSql(
                    RafaiWFOrmImplementation.getObjectInfo(typeof(BranchHead)),
                    oTableObjects,
                    typeof(BranchHead).GetProperties(),
                    oPreProcessedEntity.branchAddress.FirstOrDefault()?.RowId ?? -1
                )
            );

            oTableObjects = oPreProcessedEntity.businessdepartments.ToArray();
            oSaveSqls.Add("businessdepartments",
                       RafaiWFOrmImplementation.getSaveSql(
                       RafaiWFOrmImplementation.getObjectInfo(typeof(BusinessDepartments)),
                       oTableObjects,
                       typeof(BusinessDepartments).GetProperties(), oPreProcessedEntity.branchHead.RowId)
                   );


            oTableObjects = oPreProcessedEntity.bookingagent.ToArray();
            oSaveSqls.Add("bookingagent",
                       RafaiWFOrmImplementation.getSaveSql(
                       RafaiWFOrmImplementation.getObjectInfo(typeof(BookingAgent)),
                       oTableObjects,
                       typeof(BookingAgent).GetProperties(), oPreProcessedEntity.branchHead.RowId)
                   );


            oTableObjects = oPreProcessedEntity.deliveryagent.ToArray();
            oSaveSqls.Add("deliveryagent",
                       RafaiWFOrmImplementation.getSaveSql(
                       RafaiWFOrmImplementation.getObjectInfo(typeof(DeliveryAgent)),
                       oTableObjects,
                       typeof(DeliveryAgent).GetProperties(), oPreProcessedEntity.branchHead.RowId)
                   );

            oTableObjects = oPreProcessedEntity.multiarea.ToArray();
            oSaveSqls.Add("multiarea",
                       RafaiWFOrmImplementation.getSaveSql(
                       RafaiWFOrmImplementation.getObjectInfo(typeof(MultiArea)),
                       oTableObjects,
                       typeof(MultiArea).GetProperties(), oPreProcessedEntity.branchHead.RowId)
                   );

            oTableObjects = oPreProcessedEntity.branchTarget.ToArray();
            oSaveSqls.Add("branchTarget",
                       RafaiWFOrmImplementation.getSaveSql(
                       RafaiWFOrmImplementation.getObjectInfo(typeof(BranchTarget)),
                       oTableObjects,
                       typeof(BranchTarget).GetProperties(), oPreProcessedEntity.branchHead.RowId)
                   );


            oSaveSql = oSaveSql + oSaveSqls["branchAddress"].DeleteSql;
            oSaveSql = oSaveSql + oSaveSqls["branchAddress"].InsertSql;
            oSaveSql = oSaveSql + oSaveSqls["branchAddress"].UpdateSql;

            oSaveSql = oSaveSql + oSaveSqls["branchHead"].DeleteSql;
            oSaveSql = oSaveSql + oSaveSqls["branchHead"].InsertSql;
            oSaveSql = oSaveSql + oSaveSqls["branchHead"].UpdateSql;

            oSaveSql = oSaveSql + oSaveSqls["bookingagent"].DeleteSql;
            oSaveSql = oSaveSql + oSaveSqls["bookingagent"].InsertSql;
            oSaveSql = oSaveSql + oSaveSqls["bookingagent"].UpdateSql;

            oSaveSql = oSaveSql + oSaveSqls["deliveryagent"].DeleteSql;
            oSaveSql = oSaveSql + oSaveSqls["deliveryagent"].InsertSql;
            oSaveSql = oSaveSql + oSaveSqls["deliveryagent"].UpdateSql;

            oSaveSql = oSaveSql + oSaveSqls["multiarea"].DeleteSql;
            oSaveSql = oSaveSql + oSaveSqls["multiarea"].InsertSql;
            oSaveSql = oSaveSql + oSaveSqls["multiarea"].UpdateSql;

            oSaveSql = oSaveSql + oSaveSqls["businessdepartments"].DeleteSql;
            oSaveSql = oSaveSql + oSaveSqls["businessdepartments"].InsertSql;
            oSaveSql = oSaveSql + oSaveSqls["businessdepartments"].UpdateSql;


            oSaveSql = oSaveSql + oSaveSqls["branchTarget"].DeleteSql;
            oSaveSql = oSaveSql + oSaveSqls["branchTarget"].InsertSql;
            oSaveSql = oSaveSql + oSaveSqls["branchTarget"].UpdateSql;

            oPostSaveSql = String.Format(oPostSaveSql,
                    oPreProcessedEntity.branchHead.RowId, (lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,

                    oPreSaveData["AddedRowIds"], oPreSaveData["DeletedRowIds"],
                    JsonConvert.SerializeObject(oPreProcessedEntity)
                );

            oSaveBlock = oSaveBlock.Replace("%CUSTOM-POST-SQL%", oPostSaveSql);
            oSaveBlock = oSaveBlock.Replace("%SAVE-SQL%", oSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", oSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref oSaveBlock);
            oRetValue = getEntityGraph(oPreProcessedEntity.branchHead.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 03", String.Format("Save Done. Row Id are {0} {1}", oRetValue.branchHead.RowId, oRetValue.branchHead.RowId));

            return oRetValue;
        }
    }
}
