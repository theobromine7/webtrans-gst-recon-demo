using System.Data;
using LogisticsCoreApi.DataServices.Domain;
using LogisticsCoreApi.DomainDesign;
using Newtonsoft.Json;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.CoreDesign;
using RafaiWFCore.DataModel.Utility;
using RafaiWFCore.Utility;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Design;
using RafaiWFOrm.RafaiWFOrm.Implementation;
using Microsoft.Data.SqlClient;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.ManageUser;
using LogisticsCoreApi.DataServices.Tools;

namespace LogisticsCoreApi.DataServices.Masters
{
    public class UserDataAccess
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
            Dictionary<string, string> userRetValue = new Dictionary<string, string>();
            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int userEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);
            Dictionary<string, List<AppDropdownListElement>> userDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            UserEntity userEntity = new UserEntity();
            userDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            userEntity = getEntityGraph(userEntityRowId);
            userRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            userRetValue.Add("DropdownList", JsonConvert.SerializeObject(userDropdownListdata));
            userRetValue.Add("DataEntity", JsonConvert.SerializeObject(userEntity));
            userRetValue.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getUserRoleDetailEmptyRecord()));
            userRetValue.Add("LocationEmptyRecord", JsonConvert.SerializeObject(getLocationEmptyRecord()));
            userRetValue.Add("BranchEmptyRecord", JsonConvert.SerializeObject(getBranchEmptyRecord()));
            userRetValue.Add("DepartmentEmptyRecord", JsonConvert.SerializeObject(getDepartmentEmptyRecord()));
            //userRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));
            return userRetValue;
        }
        private static UserRoleMapping getUserRoleDetailEmptyRecord()   
        {
            UserRoleMapping userRetValue = new UserRoleMapping();
            userRetValue = (UserRoleMapping)RafaiWFOrmImplementation.getNewDataObject(typeof(UserRoleMapping));
            userRetValue.DataState.DBAction = DBActionState.Create;
            return userRetValue;
        }
        private static UsrLocation getLocationEmptyRecord()
        {
            UsrLocation oRetValue = new UsrLocation();
            oRetValue = (UsrLocation)RafaiWFOrmImplementation.getNewDataObject(typeof(UsrLocation));
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }
        private static Branch getBranchEmptyRecord()
        {
            Branch oRetValue = new Branch();
            oRetValue = (Branch)RafaiWFOrmImplementation.getNewDataObject(typeof(Branch));
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }
        private static UsrDepartment getDepartmentEmptyRecord()
        {
            UsrDepartment oRetValue = new UsrDepartment();
            oRetValue = (UsrDepartment)RafaiWFOrmImplementation.getNewDataObject(typeof(UsrDepartment));
            oRetValue.DataState.DBAction = DBActionState.Create;
            return oRetValue;
        }
        public static ApiOutputWrap getEntityGraph(string userEntityRowId, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap userRetResponse = new ApiOutputWrap();
            Dictionary<string, string> userRetData = new Dictionary<string, string>();    
            int nUserEntityRowId;

            try
            {
                int.TryParse(userEntityRowId, out nUserEntityRowId);
                UserEntity userEntity = getEntityGraph(nUserEntityRowId);
                userRetData.Add("DataEntity", JsonConvert.SerializeObject(userEntity));
                userRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = userRetData };
            }
            catch (Exception oException)
            {
                string userErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "* User saveEntityGraphMain() Exception Info *", oException.Message);
                userRetData.Add("StatusMsg", String.Format(userErrorMsg + " '{0}'", oException.Message));
                userRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = userErrorMsg, DataOutPackets = userRetData };
                ApiLogService.writeExceptionApiLog("User saveEntityGraphMain()", oException);
            }
            return userRetResponse;
        }   
        private static UserEntity getEntityGraph(int userEntityRowId)
        {
            UserEntity userEntity = new UserEntity();
            List<object> userDataObjects = new List<object>();
            SqlDataReader userSqlReader = null!;
            ToolsDataAccess toolsDataAccess = new ToolsDataAccess(); 

            try
            {
                if (userEntityRowId < 0)
                {
                    userEntity.user = (User)RafaiWFOrmImplementation.getNewDataObject(typeof(User));
                    userEntity.user.CreateDate = DateTime.Now;
                    userEntity.user.DataState.DBAction = DBActionState.Create;
                    userEntity.user.IsActive = true;
                    userEntity.userRolemapping = new List<UserRoleMapping>();
                    userEntity.location = new List<UsrLocation>();
                    userEntity.branch = new List<Branch>();
                    userEntity.department = new List<UsrDepartment>();
                }
                else
                {
                    using (SqlConnection userSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand userSqlCmd = new SqlCommand("lgt_sp_getEntityGraphUser", userSqlConn))
                        {
                            userSqlCmd.CommandType = CommandType.StoredProcedure;
                            userSqlCmd.Parameters.AddWithValue("@nEntityRowId", userEntityRowId);
                            userSqlConn.Open();
                            userSqlReader = userSqlCmd.ExecuteReader();
                            userDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(User), typeof(User).GetProperties(), userSqlReader);

                            if (userDataObjects.Count > 0)
                            {
                                userEntity.user = (User)userDataObjects[0];

                                // **Decrypt the user's password before returning**
                                if (!string.IsNullOrEmpty(userEntity.user.Password))
                                {
                                    userEntity.user.Password = toolsDataAccess.GetDecryptedPassword(userEntity.user.Password);
                                    userEntity.user.Retypepassword = userEntity.user.Password;
                                }
                                
                                userEntity.user.DataState.DBAction = DBActionState.Update;
                                userSqlReader.NextResult();
                                userDataObjects = new List<object>();
                                userDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(UserRoleMapping), typeof(UserRoleMapping).GetProperties(), userSqlReader);
                                userEntity.userRolemapping = userDataObjects.Cast<UserRoleMapping>().ToList();
                                userEntity.userRolemapping.ForEach(det => det.DataState.DBAction = DBActionState.Update);
                                userSqlReader.NextResult();
                                userDataObjects = new List<object>();
                                userDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(UsrLocation), typeof(UsrLocation).GetProperties(), userSqlReader);
                                userEntity.location = userDataObjects.Cast<UsrLocation>().ToList();
                                userEntity.location.ForEach(det => det.DataState.DBAction = DBActionState.Update);
                                userSqlReader.NextResult();
                                userDataObjects = new List<object>();
                                userDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(Branch), typeof(Branch).GetProperties(), userSqlReader);
                                userEntity.branch = userDataObjects.Cast<Branch>().ToList();
                                userEntity.branch.ForEach(det => det.DataState.DBAction = DBActionState.Update);
                                userSqlReader.NextResult();
                                userDataObjects = new List<object>();
                                userDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(UsrDepartment), typeof(UsrDepartment).GetProperties(), userSqlReader);
                                userEntity.department = userDataObjects.Cast<UsrDepartment>().ToList();
                                userEntity.department.ForEach(det => det.DataState.DBAction = DBActionState.Update);

                            }
                        }
                    }
                }
            }
            catch (Exception oException)
            {
                ApiLogService.writeExceptionApiLog("Exception in getEntityGraph()", oException);
            }

            ApiLogService.writeApiLog(LogType.Debug, "getEntityGraph() 01", JsonConvert.SerializeObject(userEntity));

            return userEntity;
        }

        public static ApiOutputWrap saveEntityGraphMain(string UserEntryEntityGraph, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap userRetResponse = new ApiOutputWrap();
            Dictionary<string, string> userRetData = new Dictionary<string, string>();
            Dictionary<string, string> userPreSaveData = new Dictionary<string, string>();
            UserEntity? UserEntryEntity = null;
            UserEntity? userSavedEntity = null;
            string userStatusMsg = "";
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);
                UserEntryEntity = JsonConvert.DeserializeObject<UserEntity>(UserEntryEntityGraph);
                lIsNewEntry = (UserEntryEntity.user.DataState.DBAction == DBActionState.Create) ? true : false;
                userRetResponse = managePreSaveValidations(UserEntryEntity, lIsNewEntry, oLogisticSessionData);

                if (userRetResponse.Result == 1)
                {
                    userStatusMsg = (UserEntryEntity.user.DataState.DBAction == DBActionState.Create) ?
                        "New User Entry created successfully with Name as '{0}'." : "Existing User with Name '{0}' updated successfully.";

                    userPreSaveData = managePreSaveData(UserEntryEntity!, oLogisticSessionData);
                    userSavedEntity = saveEntityGraphByOrm(UserEntryEntity!, userPreSaveData, oLogisticSessionData);
                    userRetData.Add("DocRowId", String.Format("{0}", userSavedEntity.user.RowId));                 
                    userRetData.Add("StatusMsg", String.Format(userStatusMsg, userSavedEntity.user.LoginId!));

                    if (lIsNewEntry)
                    {
                        userRetData.Add("DataEntity", JsonConvert.SerializeObject(getEntityGraph(-1)));
                    }
                    else
                    {
                    userRetData.Add("DataEntity", JsonConvert.SerializeObject(userSavedEntity));
                    }

                    userRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = userRetData };

                }
                else
                {
                    userRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = userRetResponse.ErrorMsg, DataOutPackets = userRetData };
                }

            }
            catch (Exception oException)
            {
                string sErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "* User saveEntityGraphMain() Exception Info *", oException.Message);
                userRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                userRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = userRetData };
                ApiLogService.writeExceptionApiLog("User saveEntityGraphMain()", oException);
            }
            return userRetResponse;
        }
        private static ApiOutputWrap managePreSaveValidations(UserEntity userEntryEntity, Boolean lIsNewEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oParms = new Dictionary<string, string>();
            SqlDataReader custInvSqlReader = null!;

            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };

            string userName = userEntryEntity.user.LoginId;

            if (lIsNewEntity)
            {
                using (SqlConnection custInvSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand custInvSqlCmd = new SqlCommand("lgt_sp_validate_User", custInvSqlConn))
                    {
                        custInvSqlCmd.CommandType = CommandType.StoredProcedure;
                        custInvSqlCmd.Parameters.AddWithValue("@nUsername", userName);
                        custInvSqlConn.Open();
                        custInvSqlReader = custInvSqlCmd.ExecuteReader();

                        if (custInvSqlReader.HasRows)
                        {
                            if (custInvSqlReader.Read())
                            {
                                string status = custInvSqlReader["status"].ToString().Trim();

                                if (string.IsNullOrEmpty(status))
                                {
                                    oRetResponse.Result = 1;
                                }
                                else
                                {
                                    oRetResponse.Result = -1;
                                    oRetResponse.ErrorMsg = "LoginId already Exists [" + status + "] remove and try again!";

                                }
                            }
                        }
                        else
                        {
                            oRetResponse.Result = 1;
                        }
                    }
                }
            }
            else
            {
                ApiLogService.writeApiLog(LogType.Debug, "managePreSaveValidations() 01 Edit mode", "User managePreSaveValidations edit mode");
            }

            return oRetResponse;
        }
        private static Dictionary<string, string> managePreSaveData(UserEntity userEntryEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> userRetValues = new Dictionary<string, string>();
            User ouserHead = userEntryEntity.user!;

            List<string> userAddedRowIds = new List<string>();
            List<string> userDeletedRowIds = new List<string>();

            if (ouserHead.DataState.DBAction == DBActionState.Create)
            {

            }

            foreach (UserRoleMapping oDetail in userEntryEntity.userRolemapping)
            {
                if (oDetail.DataState.DBAction == DBActionState.Create)
                {
                    userAddedRowIds.Add(oDetail.RowId.ToString());
                }
                else if (oDetail.DataState.DBAction == DBActionState.Delete)
                {
                    userDeletedRowIds.Add(oDetail.RowId.ToString());
                }
            }

            string AddedUserRowIds = string.Join(",", userAddedRowIds.ToArray());
            string DeletedUserRowIds = string.Join(",", userDeletedRowIds.ToArray());
            userRetValues.Add("AddedRowIds", AddedUserRowIds);
            userRetValues.Add("DeletedRowIds", DeletedUserRowIds);
            return userRetValues;
        }
        private static UserEntity saveEntityGraphByOrm(UserEntity userPreProcessedEntity, Dictionary<string, string> userPreSaveData, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> userSaveSqls = new Dictionary<string, SaveSql>();
            ToolsDataAccess toolsDataAccess = new ToolsDataAccess();

            Boolean lIsNewEntry = (userPreProcessedEntity.user.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear = "";

            string userSaveSql = "", userPostSaveSql = "";
            string userSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "User Save Block");

            object[] userTableObjects = { };
            UserEntity custInvRetValue = new UserEntity();

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 01", String.Format("Saved Begin. User Entry mode is '{0}'", userPreProcessedEntity.user.DataState.DBAction));

            userSaveBlock = userSaveBlock.Replace("%SAVE-BLOCK-ID%", "User Save Block");
            userSaveBlock = userSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            userSaveBlock = userSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            userPostSaveSql = @"
             exec lgt_sp_postSaveUser 
                 @nRowId = {0},
                 @lIsNewEntry = {1},
                 @nLoginBranchRowId = {2},
                 @sFinancialYear = '{3}',   
                 @sAddedRowIds = '{4}', 
                 @sDeletedRowIds = '{5}',
                 @sJsonEntity ='{6}';
                 ";

            if (!string.IsNullOrEmpty(userPreProcessedEntity.user.Password))
            {
                userPreProcessedEntity.user.Password = toolsDataAccess.EncryptedPassword(userPreProcessedEntity.user.Password);
            }
            else
            {
                userPreProcessedEntity.user.UpdateDate = DateTime.Now;
                userPreProcessedEntity.user.ResetPassword = DateTime.Now;
            }

            userTableObjects = new List<User>() { userPreProcessedEntity.user! }.ToArray();
            userSaveSqls.Add("user",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(User)),
                        userTableObjects,
                        typeof(User).GetProperties(), -1)
                    );
            userTableObjects = userPreProcessedEntity.userRolemapping.ToArray();
            userSaveSqls.Add("userRolemapping",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(UserRoleMapping)),
                        userTableObjects,
                        typeof(UserRoleMapping).GetProperties(), userPreProcessedEntity.user.RowId)
                    );
            userTableObjects = userPreProcessedEntity.location.ToArray();
            userSaveSqls.Add("location",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(UsrLocation)),
                        userTableObjects,
                        typeof(UsrLocation).GetProperties(), userPreProcessedEntity.user.RowId)
                    );
            userTableObjects = userPreProcessedEntity.branch.ToArray();
            userSaveSqls.Add("branch",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(Branch)),
                        userTableObjects,
                        typeof(Branch).GetProperties(), userPreProcessedEntity.user.RowId)

                    );
            userTableObjects = userPreProcessedEntity.department.ToArray();
            userSaveSqls.Add("department",
                       RafaiWFOrmImplementation.getSaveSql(
                       RafaiWFOrmImplementation.getObjectInfo(typeof(UsrDepartment)),
                       userTableObjects,
                       typeof(UsrDepartment).GetProperties(), userPreProcessedEntity.user.RowId)

                   );
            userSaveSql = userSaveSql + userSaveSqls["user"].DeleteSql;
            userSaveSql = userSaveSql + userSaveSqls["user"].InsertSql;
            userSaveSql = userSaveSql + userSaveSqls["user"].UpdateSql;
            userSaveSql = userSaveSql + userSaveSqls["userRolemapping"].DeleteSql;
            userSaveSql = userSaveSql + userSaveSqls["userRolemapping"].InsertSql;
            userSaveSql = userSaveSql + userSaveSqls["userRolemapping"].UpdateSql;
            userSaveSql = userSaveSql + userSaveSqls["location"].DeleteSql;
            userSaveSql = userSaveSql + userSaveSqls["location"].InsertSql;
            userSaveSql = userSaveSql + userSaveSqls["location"].UpdateSql;
            userSaveSql = userSaveSql + userSaveSqls["branch"].DeleteSql;
            userSaveSql = userSaveSql + userSaveSqls["branch"].InsertSql;
            userSaveSql = userSaveSql + userSaveSqls["branch"].UpdateSql;
            userSaveSql = userSaveSql + userSaveSqls["department"].DeleteSql;
            userSaveSql = userSaveSql + userSaveSqls["department"].InsertSql;
            userSaveSql = userSaveSql + userSaveSqls["department"].UpdateSql;
           // RafaiWFOrmImplementation.CleanjsonStringsInObject(userPreProcessedEntity);

            userPostSaveSql = String.Format(userPostSaveSql,
                    userPreProcessedEntity.user.RowId, (lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    userPreSaveData["AddedRowIds"], userPreSaveData["DeletedRowIds"],
                    JsonConvert.SerializeObject(userPreProcessedEntity)
                );

            userSaveBlock = userSaveBlock.Replace("%CUSTOM-POST-SQL%", userPostSaveSql);
            userSaveBlock = userSaveBlock.Replace("%SAVE-SQL%", userSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", userSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref userSaveBlock);
            custInvRetValue = getEntityGraph(userPreProcessedEntity.user.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 03", String.Format("Save Done. Row Id, User Id are {0} {1}", custInvRetValue.user.RowId, custInvRetValue.user.RowId));

            return custInvRetValue;
        }
    }
}
