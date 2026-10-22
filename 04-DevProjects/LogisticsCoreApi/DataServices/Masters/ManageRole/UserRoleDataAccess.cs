using System.Data;
using LogisticsCoreApi.DataModel.RafaiWFOrm.Masters.ManageRole;
using LogisticsCoreApi.DataServices.Domain;
using Newtonsoft.Json;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.CoreDesign;
using RafaiWFCore.DataModel.Utility;
using RafaiWFCore.Utility;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using RafaiWFOrm.RafaiWFOrm.Design;
using RafaiWFOrm.RafaiWFOrm.Implementation;
using Microsoft.Data.SqlClient;
using LogisticsCoreApi.DomainDesign;

namespace LogisticsCoreApi.DataServices.Masters.ManageRole
{
    public class UserRoleDataAccess
    {
        public static Dictionary<string, string> getEntryPageData(Dictionary<string, string> oPageDataSpec, CoreSessionData oCoreSessionData)
        {
           // LogisticSessionData oLogisticSessionData = new LogisticSessionData();
           // oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);
            Dictionary<string, string> userRetValue = new Dictionary<string, string>();
            string sAppVariableNames = oPageDataSpec["AppVariableNames"];
            string sAppListRefNames = oPageDataSpec["AppListRefNames"];
            int userEntityRowId = Int32.Parse(oPageDataSpec["EntityRowId"]);
            Dictionary<string, List<AppDropdownListElement>> userDropdownListdata = new Dictionary<string, List<AppDropdownListElement>>();
            UserRoleEntity userEntity = new UserRoleEntity();
            userDropdownListdata = UtilityDataAccess.getPageDropdownLists(sAppListRefNames);
            userEntity = getEntityGraph(userEntityRowId);
            userRetValue.Add("AppVariables", AppDataAccess.getAppVariables(sAppVariableNames));
            userRetValue.Add("DropdownList", JsonConvert.SerializeObject(userDropdownListdata));
            userRetValue.Add("DataEntity", JsonConvert.SerializeObject(userEntity));
            userRetValue.Add("DetailEmptyRecord", JsonConvert.SerializeObject(getDetailEmptyRecord()));           
            //userRetValue.Add("LogisticSessionData", JsonConvert.SerializeObject(AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData)));
            return userRetValue;
        }
        private static ComponentRoleMapping getDetailEmptyRecord()
        {
            ComponentRoleMapping userRetValue = new ComponentRoleMapping();
            userRetValue = (ComponentRoleMapping)RafaiWFOrmImplementation.getNewDataObject(typeof(ComponentRoleMapping));
            userRetValue.DataState.DBAction = DBActionState.Create;
            return userRetValue;
        }
        public static ApiOutputWrap getEntityGraph(string userEntityRowId, CoreSessionData oCoreSessionData)
        {
            ApiOutputWrap userRetResponse = new ApiOutputWrap();
            Dictionary<string, string> userRetData = new Dictionary<string, string>();
            int nUserEntityRowId;
           // LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            try
            {
               // oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);
                int.TryParse(userEntityRowId, out nUserEntityRowId);
                UserRoleEntity userEntity = getEntityGraph(nUserEntityRowId);
                userRetData.Add("DataEntity", JsonConvert.SerializeObject(userEntity));
                userRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = userRetData };
            }
            catch (Exception oException)
            {
                string userErrorMsg = oException.Message;
                ApiLogService.writeApiLog(LogType.Debug, "* User Role saveEntityGraphMain() Exception Info *", oException.Message);
                userRetData.Add("StatusMsg", String.Format(userErrorMsg + " '{0}'", oException.Message));
                userRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = userErrorMsg, DataOutPackets = userRetData };
                ApiLogService.writeExceptionApiLog("User Role saveEntityGraphMain()", oException);
            }
            return userRetResponse;
        }
        private static UserRoleEntity getEntityGraph(int userEntityRowId)
        {
            UserRoleEntity userEntity = new UserRoleEntity();
            List<object> userDataObjects = new List<object>();
            SqlDataReader userSqlReader = null!;

            try
            {
                if (userEntityRowId < 0)
                {
                    userEntity.userrole = (UserRoleMaster)RafaiWFOrmImplementation.getNewDataObject(typeof(UserRoleMaster));
                    userEntity.userrole.CreatedDate = DateTime.Now;
                    userEntity.userrole.Status = true;
                    userEntity.userrole.DataState.DBAction = DBActionState.Create;
                    userEntity.compoRolemapping = new List<ComponentRoleMapping>();                   
                }
                else
                {
                    using (SqlConnection userSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                    {
                        using (SqlCommand userSqlCmd = new SqlCommand("lgt_sp_getEntityGraphUserRole", userSqlConn))
                        {
                            userSqlCmd.CommandType = CommandType.StoredProcedure;
                            userSqlCmd.Parameters.AddWithValue("@nEntityRowId", userEntityRowId);
                            userSqlConn.Open();
                            userSqlReader = userSqlCmd.ExecuteReader();
                            userDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(UserRoleMaster), typeof(UserRoleMaster).GetProperties(), userSqlReader);

                            if (userDataObjects.Count > 0)
                            {
                                userEntity.userrole = (UserRoleMaster)userDataObjects[0];

                                if (userEntityRowId > 0)
                                {
                                    userEntity.userrole.DataState.DBAction = DBActionState.Update;                                    
                                    userSqlReader.NextResult();
                                    userDataObjects = new List<object>();
                                    userDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(ComponentRoleMapping), typeof(ComponentRoleMapping).GetProperties(), userSqlReader);
                                    userEntity.compoRolemapping = userDataObjects.Cast<ComponentRoleMapping>().ToList();
                                    userEntity.compoRolemapping.ForEach(det => det.DataState.DBAction = DBActionState.Update);
                                }
                                else
                                {
                                    userEntity.userrole.DataState.DBAction = DBActionState.Create;
                                    userEntity.userrole.CreatedDate = DateTime.Now;
                                    userSqlReader.NextResult();
                                    userDataObjects = new List<object>();
                                    userDataObjects = RafaiWFOrmImplementation.getSqlToObject(typeof(ComponentRoleMapping), typeof(ComponentRoleMapping).GetProperties(), userSqlReader);
                                    userEntity.compoRolemapping = userDataObjects.Cast<ComponentRoleMapping>().ToList();
                                    userEntity.compoRolemapping.ForEach(det => det.DataState.DBAction = DBActionState.Create);                                
                                }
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
            UserRoleEntity? UserEntryEntity = null;
            UserRoleEntity? userSavedEntity = null;
            string userStatusMsg = "";
            LogisticSessionData oLogisticSessionData = new LogisticSessionData();
            Boolean lIsNewEntry = false;

            try
            {
                oLogisticSessionData = AppDataAccess.retrieveLegacyLoginSessionData(oCoreSessionData);
                UserEntryEntity = JsonConvert.DeserializeObject<UserRoleEntity>(UserEntryEntityGraph);
                lIsNewEntry = (UserEntryEntity.userrole.DataState.DBAction == DBActionState.Create) ? true : false;
                userRetResponse = managePreSaveValidations(UserEntryEntity, lIsNewEntry, oLogisticSessionData);

                if (userRetResponse.Result == 1)
                {
                    userStatusMsg = (UserEntryEntity.userrole.DataState.DBAction == DBActionState.Create) ?
                        "New User Entry created successfully with Role as '{0}'." : "Existing User with Role '{0}' updated successfully.";

                    userPreSaveData = managePreSaveData(UserEntryEntity!, oLogisticSessionData);
                    userSavedEntity = saveEntityGraphByOrm(UserEntryEntity!, userPreSaveData, oLogisticSessionData);
                    userRetData.Add("DocRowId", String.Format("{0}", userSavedEntity.userrole.RowId));
                    userRetData.Add("StatusMsg", String.Format(userStatusMsg, userSavedEntity.userrole.Title!));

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
                ApiLogService.writeApiLog(LogType.Debug, "* User Role saveEntityGraphMain() Exception Info *", oException.Message);
                userRetData.Add("StatusMsg", String.Format(sErrorMsg + " '{0}'", oException.Message));
                userRetResponse = new ApiOutputWrap() { Result = -1, ErrorMsg = sErrorMsg, DataOutPackets = userRetData };
                ApiLogService.writeExceptionApiLog("User Role saveEntityGraphMain()", oException);
            }
            return userRetResponse;
        }
        private static ApiOutputWrap managePreSaveValidations(UserRoleEntity userEntryEntity, Boolean lIsNewEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> oParms = new Dictionary<string, string>();

            SqlDataReader custInvSqlReader = null!;

            ApiOutputWrap oRetResponse = new ApiOutputWrap() { Result = 1, ErrorMsg = "", DataOutPackets = new Dictionary<string, string>() { } };
            userEntryEntity.userrole.ReadOnly = true;
            string title = userEntryEntity.userrole.Title;

            if (lIsNewEntity)
            {
                using (SqlConnection custInvSqlConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
                {
                    using (SqlCommand custInvSqlCmd = new SqlCommand("lgt_sp_validate_UserRole", custInvSqlConn))
                    {
                        custInvSqlCmd.CommandType = CommandType.StoredProcedure;
                        custInvSqlCmd.Parameters.AddWithValue("@nTitle", title);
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
                                    oRetResponse.ErrorMsg = "Role already Created [" + status + "] remove and try again!";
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
                ApiLogService.writeApiLog(LogType.Debug, "managePreSaveValidations() 01 Edit mode", "User Role managePreSaveValidations edit mode");
            }

            return oRetResponse;
        }
       
        private static Dictionary<string, string> managePreSaveData(UserRoleEntity userEntryEntity, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, string> userRetValues = new Dictionary<string, string>();
            UserRoleMaster ouserHead = userEntryEntity.userrole!;
            List<string> userAddedRowIds = new List<string>();
            List<string> userDeletedRowIds = new List<string>();

            if (ouserHead.DataState.DBAction == DBActionState.Create)
            {

            }

            foreach (ComponentRoleMapping oDetail in userEntryEntity.compoRolemapping)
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
        private static UserRoleEntity saveEntityGraphByOrm(UserRoleEntity userPreProcessedEntity, Dictionary<string, string> userPreSaveData, LogisticSessionData oLogisticSessionData)
        {
            Dictionary<string, SaveSql> userSaveSqls = new Dictionary<string, SaveSql>();
            Boolean lIsNewEntry = (userPreProcessedEntity.userrole.DataState.DBAction == DBActionState.Create) ? true : false;
            string sFinancialYear = "";

            string userSaveSql = "", userPostSaveSql = "";
            string userSaveBlock = RafaiWFOrmConfig.SAVE_SQL_TEMPLATE.Replace("%SAVE-BLOCK-ID%", "User Role Save Block");
            object[] userTableObjects = { };
            UserRoleEntity custInvRetValue = new UserRoleEntity();
            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 01", String.Format("Saved Begin. User Role Entry mode is '{0}'", userPreProcessedEntity.userrole.DataState.DBAction));
            userSaveBlock = userSaveBlock.Replace("%SAVE-BLOCK-ID%", "User Save Block");
            userSaveBlock = userSaveBlock.Replace("%CUSTOM-DECLARE-SQL%", "");
            userSaveBlock = userSaveBlock.Replace("%CUSTOM-PRE-SQL%", "");

            userPostSaveSql = @"
             exec lgt_sp_postSaveUserRole 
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

            }
            else
            {
                userPreProcessedEntity.userrole.UpdatedDate = DateTime.Now;
            }

            userTableObjects = new List<UserRoleMaster>() { userPreProcessedEntity.userrole! }.ToArray();
            userSaveSqls.Add("userrole",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(UserRoleMaster)),
                        userTableObjects,
                        typeof(UserRoleMaster).GetProperties(), -1)
                    );
            userTableObjects = userPreProcessedEntity.compoRolemapping.ToArray();
            userSaveSqls.Add("compoRolemapping",
                        RafaiWFOrmImplementation.getSaveSql(
                        RafaiWFOrmImplementation.getObjectInfo(typeof(ComponentRoleMapping)),
                        userTableObjects,
                        typeof(ComponentRoleMapping).GetProperties(), userPreProcessedEntity.userrole.RowId)
                    );           
            userSaveSql = userSaveSql + userSaveSqls["userrole"].DeleteSql;
            userSaveSql = userSaveSql + userSaveSqls["userrole"].InsertSql;
            userSaveSql = userSaveSql + userSaveSqls["userrole"].UpdateSql;
            userSaveSql = userSaveSql + userSaveSqls["compoRolemapping"].DeleteSql;
            userSaveSql = userSaveSql + userSaveSqls["compoRolemapping"].InsertSql;
            userSaveSql = userSaveSql + userSaveSqls["compoRolemapping"].UpdateSql;

           // RafaiWFOrmImplementation.CleanjsonStringsInObject(userPreProcessedEntity);

            userPostSaveSql = String.Format(userPostSaveSql,
                    userPreProcessedEntity.userrole.RowId, (lIsNewEntry ? "1" : "0"),
                    oLogisticSessionData.LoginBranch.Code, sFinancialYear,
                    userPreSaveData["AddedRowIds"], userPreSaveData["DeletedRowIds"],
                    JsonConvert.SerializeObject(userPreProcessedEntity) 
                );
             
            userSaveBlock = userSaveBlock.Replace("%CUSTOM-POST-SQL%", userPostSaveSql);
            userSaveBlock = userSaveBlock.Replace("%SAVE-SQL%", userSaveSql);

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 02", String.Format("About to exec SQL generated block: \n{0}", userSaveBlock));

            RafaiWFOrmImplementation.execSaveSql(ref userSaveBlock);
            custInvRetValue = getEntityGraph(userPreProcessedEntity.userrole.RowId);

            ApiLogService.writeApiLog(LogType.Debug, "saveEntityGraphByOrm() 03", String.Format("Save Done. Row Id, User Id are {0} {1}", custInvRetValue.userrole.RowId, custInvRetValue.userrole.RowId));

            return custInvRetValue;
        }
    }
}
