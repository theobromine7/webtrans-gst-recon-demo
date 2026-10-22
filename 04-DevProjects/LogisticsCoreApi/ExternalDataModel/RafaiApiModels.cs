using System;
using System.Collections;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.IO;
using System.Linq;
using System.Reflection;
using System.Reflection.Emit;
using System.Threading;
using Newtonsoft.Json;
using Newtonsoft.Json.Converters;
using System.ComponentModel;
using System.ComponentModel.DataAnnotations;
//using System.Web.SessionState;
using RafaiWFCore.CoreDesign;
using RafaiWFOrm.RafaiWFOrm.Configuration;

namespace LogisticsCoreApi.ExternalDataModel
{
    public enum DataType { Integer, Varchar, Bit, Date, Predefined, Custom }
    public delegate string GetCustomParameterValue(string sSqlText, string sCustomParameterName);

    public class apiDataInWrap
    {
        public byte component { get; set; }
        public byte context { get; set; }
        //public string sessionID { get; set; }
        public ClientSessionInfo ClientSessionInfo { get; set; }
        public List<string> dataInPacket { get; set; }
    }

    public class apiDataOutWrap
    {
        public sbyte Result { get; set; }
        public string ErrorMsg { get; set; }
        public List<string> dataOutPacket { get; set; }

        public static apiDataOutWrap getApiExceptionResponse(Exception oException)
        {
            ApiException oApiException = ApiException.getNewApiException(oException);
            return new apiDataOutWrap() { Result = (sbyte)oApiException.ErrorCode, ErrorMsg = "Error in '" + oApiException.Module + "' " + oApiException.Message, dataOutPacket = null };
        }
    }

    public class BaseDataObject
    {
        public DataState DataState { get; set; }
    }

    public class BaseDataEntity
    {
        public Boolean ReadOnly { get; set; }
        public string LockedByUserId { get; set; }
        public string CargoData { get; set; }
    }

    [Serializable()]
    public class RowIdTimeoutException : System.Exception
    {
        public RowIdTimeoutException() : base() { }
        public RowIdTimeoutException(string message) : base(message) { }
        public RowIdTimeoutException(string message, System.Exception inner) : base(message, inner) { }

        protected RowIdTimeoutException(System.Runtime.Serialization.SerializationInfo info,
            System.Runtime.Serialization.StreamingContext context)
            : base(info, context) { }
    }

    public class ApiException : System.Exception
    {
        public string Module { get; set; }
        public int ErrorCode { get; set; }

        public ApiException(string sModule, int nErrorCode, string message)
            : base(message)
        {
            Module = sModule;
            ErrorCode = nErrorCode;
        }

        public static ApiException getNewApiException(Exception oException)
        {
            //ModelServices.apiDebugInfo("Exception Occured", oException.Message + "\n" + oException.StackTrace, true);
            return (oException.GetType().ToString().IndexOf("Api") > -1) ? (ApiException)oException : new ApiException("Base", -1, oException.Message);
        }

        // A constructor is needed for serialization when an exception propagates from a remoting server to the client. 
        protected ApiException(System.Runtime.Serialization.SerializationInfo info,
            System.Runtime.Serialization.StreamingContext context) { }
    }

    public class ClientSessionInfo
    {
        public string GuiSessionId { get; set; }
        public string DotNetSessionId { get; set; }
        public string LoginUserId { get; set; }
        public string LoginBranchRowId { get; set; }
        public string LoginBusAccRowId { get; set; }
        public string LoginUserRowId { get; set; }
        public string LoginBusDeptRowId { get; set; }
        
    }


    public static class UTIL
    {
        public static string isNullObject(object oValue, string sRetValue)
        {
            return (oValue == null) ? sRetValue : oValue.ToString();
        }

        public static string replaceTokens(string sPatternStr, string[] aTokens, string[] aValues)
        {
            string sRetValue = sPatternStr;
            for (var nIndex = 0; nIndex < aTokens.Length; nIndex++)
            {
                sRetValue = sRetValue.Replace(aTokens[nIndex], aValues[nIndex]);
            }
            return sRetValue;
        }

    }

    public static class ApiGlobals
    {
        //public const string apiSQLConnection = "Data Source=server;Initial Catalog=WEBTRANS_ACPL;User ID=webtrans;Password=webtrans;Connect Timeout=60;";
        //public static string apiSQLConnection = "Data Source=138.201.80.216;Initial Catalog=webtrans_acpltest;User ID=rcplwebtrans;Password=rcpl@9876;Connect Timeout=60;";
        public static string apiSQLConnection = "Data Source=%server%;Initial Catalog=%db%;User ID=%user%;Password=%pass%;Connect Timeout=60;";
        public static Dictionary<string, string> APP_GLOBAL_CONFIG = new Dictionary<string, string>();

        public const string API_LOG_PATH = @"C:\JwfWebApiLog\";
        public const Boolean API_LOG_DEVMODE = true;

        public static string CONTRACT_MASTER_ENTITY = "CONTRACT-MASTER";
        public static apiDataOutWrap defaultApiResult = new apiDataOutWrap() { Result = 0, ErrorMsg = "default", dataOutPacket = new List<string> { "default" } };
        //public static int LOGIN_USER_ROWID = 0;
        //public static int BUS_ACC_ROWID = 0;
        public const string apiStdErrorMsg = "Error occurred at web application server, kindly retry operation and if error repeats contact administrator.";

        public const sbyte DATA_STATE_NO_CHANGE = 0;
        public const sbyte DATA_STATE_UPDATE = 1;
        public const sbyte DATA_STATE_INSERT = 2;
        public const sbyte DATA_STATE_DELETE = -1;

        public const int OBJ_FIELD_TYPE_INT = 0;
        public const int OBJ_FIELD_TYPE_STRING = 1;
        public const int OBJ_FIELD_TYPE_DATETIME = 2;
        public const int OBJ_FIELD_TYPE_BOOLEAN = 3;
        public const int OBJ_FIELD_TYPE_DOUBLE = 4;
        public const int OBJ_FIELD_TYPE_DATASTATE = 5;
        public const int OBJ_FIELD_TYPE_OBJREF = 6;
        public const int OBJ_FIELD_TYPE_LIST = 7;
        public const int OBJ_FIELD_TYPE_BYTE = 8;
        public const int OBJ_FIELD_TYPE_PARENT_ROWID = -1;
        public const int OBJ_FIELD_IGNORE = 99;

        public const string OBJ_FIELD_ROWID = "RowId";
        public const string OBJ_FIELD_PARENT_ROWID = "ParentRowId";
        public const string OBJ_FIELD_CREATED = "CreatedDate";
        public const string OBJ_FIELD_UPDATED = "UpdatedDate";

        public static string UPDATE_SQL_TEMPLATE = @"		
	
	update tbl_%OBJECT%
	set
		%COLUMN-VALUES%
	where row_id = %ROW-ID%;
	";
        public const string INSERT_SQL_TEMPLATE = @"
		
	insert into tbl_%OBJECT%
		(%COLUMN-LIST%)
	values
		(%VALUE-LIST%);
	";
        public const string DELETE_SQL_TEMPLATE = "\tdelete from tbl_%OBJECT% where row_id in (%ROW-IDS%);\n\n";

        public const string SAVE_SQL_TEMPLATE = @"
begin try
	declare @sErrMsg as nvarchar(1000), @nErrServ as smallint, @nErrState as smallint;
	%CUSTOM-PRE-SQL%
	begin transaction;
	%SAVE-SQL%
	%CUSTOM-POST-SQL%
	commit transaction;
end try
begin catch
	select @sErrMsg = error_message(), @nErrServ = error_severity(), @nErrState = error_state();
	rollback transaction;
	raiserror (@sErrMsg, @nErrServ, @nErrState) with nowait;
end catch;   
";

        /* 

        public static void getWebtransSessionData(int nBusAccRowId, int nUseRowId)
        {
           BUS_ACC_ROWID = nBusAccRowId;
           LOGIN_USER_ROWID = nUseRowId;
        }
        */

        // Assumption parameter root path contains ending '\'
        public static string getApiSQLConnection(string sApiConn, string sRootPath)
        {
            string[] aLines = System.IO.File.ReadAllLines(sRootPath + @"dbking.cfg");
            //string sApiConn = "Data Source=%server%;Initial Catalog=%db%;User ID=%user%;Password=%pass%;Connect Timeout=60;";

            foreach (string sLine in aLines)
            {
                string[] aTokens = sLine.Split(new char[] { '=' });

                switch (aTokens[0])
                {
                    case "sql_server":
                        sApiConn = sApiConn.Replace("%server%", aTokens[1]);
                        break;
                    case "sql_database":
                        sApiConn = sApiConn.Replace("%db%", aTokens[1]);
                        break;
                    case "sql_user":
                        sApiConn = sApiConn.Replace("%user%", aTokens[1]);
                        break;
                    case "sql_usr_password":
                        sApiConn = sApiConn.Replace("%pass%", aTokens[1]);
                        break;
                }
            }
            return sApiConn;
        }
    }

    public class ObjectInfoAttribute : Attribute
    {
        public string DataAttributes { get; private set; }
        public ObjectInfoAttribute(string attrValue)
        {
            this.DataAttributes = attrValue;
        }
    }

    public class ColumnInfoAttribute : Attribute
    {
        public string DataAttributes { get; private set; }
        public ColumnInfoAttribute(string attrValue)
        {
            this.DataAttributes = attrValue;
        }
    }

    public class DBTableAttribute : Attribute
    {
        public string Name { get; private set; }
        public DBTableAttribute(string name)
        {
            this.Name = name;
        }
    }

    public class DBColumnAttribute : Attribute
    {
        public string Name { get; private set; }
        public DBColumnAttribute(string name)
        {
            this.Name = name;
        }
    }

    public class DataState
    {
        public sbyte DBAction { get; set; }
        public Boolean Valid { get; set; }
        public Boolean Filtered { get; set; }

        public DataState()
        {
            DBAction = ApiGlobals.DATA_STATE_INSERT;
            Valid = false;
            Filtered = false;
        }
    }

    public class DataValidation
    {
        public string Object { get; set; }
        public string Field { get; set; }
        public string ErrorText { get; set; }
        public Boolean Setfocus { get; set; }
    }

    public class QueryParameter
    {
        public string Name { get; set; }
        public object Value { get; set; }
    }

    public class JwfSqlParameter
    {
        public DataType DataType { get; set; }
        public string Name { get; set; }
        public string Value { get; set; }
    }

    public class JwfSqlSpecification
    {
        public string SqlText { get; set; }
        public char SqlType { get; set; }
        public List<JwfSqlParameter> SqlParameters { get; set; }
    }

    public class ObjectReference
    {
        public string Code { get; set; }
        public string Text { get; set; }

        public ObjectReference()
        {
            Code = "-1";
            Text = null;
        }
    }

    public class ObjectListReference
    {
        public string Code { get; set; }
        public string Text { get; set; }
        public string RefText { get; set; }
    }

    public class FlatListData
    {
        public int RowId { get; set; }
        public string ListName { get; set; }
        public string Code { get; set; }
        public string Text { get; set; }
        public string RefText { get; set; }
    }

    public class ListData
    {
        public string ListName { get; set; }
        public List<ObjectListReference> ListOptions { get; set; }
    }

    public class NewRowIdsMap
    {
        public int ClientRowId { get; set; }
        public int DbRowId { get; set; }
    }

    //public class SaveSql
    //{
    //    public string DeleteSql { get; set; }
    //    public string UpdateSql { get; set; }
    //    public string InsertSql { get; set; }
    //    public List<NewRowIdsMap> NewRowIdsMaps { get; set; }
    //}

    public class ModelServices
    {
        //    public static Hashtable getDataAttributes(string sDataAttributes)
        //    {
        //        // Create and return new Hashtable.
        //        Hashtable hashtable = new Hashtable();
        //        if (!String.IsNullOrEmpty(sDataAttributes))
        //        {

        //            string[] aAttributes = sDataAttributes.Split(';');

        //            foreach (var sAttribute in aAttributes)
        //            {
        //                string[] aKeyValue = sAttribute.Split(':');
        //                if (aKeyValue.GetLength(0) > 1) { hashtable.Add(aKeyValue[0].Trim(), aKeyValue[1].Trim()); }
        //            }
        //        }
        //        return hashtable;
        //    }

        //    public static string getObjectInfo(Type oType)
        //    {
        //        System.Attribute[] aAttributes = System.Attribute.GetCustomAttributes(oType);
        //        string sObjectInfo = null;

        //        foreach (var oAttribute in aAttributes)
        //        {
        //            if (oAttribute.GetType().Name.IndexOf("ObjectInfo") > -1)
        //            {
        //                ObjectInfoAttribute objectInfo = oAttribute as ObjectInfoAttribute;
        //                sObjectInfo = objectInfo.DataAttributes;
        //                break;
        //            }
        //        }
        //        return sObjectInfo;
        //    }

        //    public static string getTableName(Type oType)
        //    {
        //        System.Attribute[] aAttributes = System.Attribute.GetCustomAttributes(oType);
        //        string sTblName = null;

        //        foreach (var oAttribute in aAttributes)
        //        {
        //            if (oAttribute.GetType().Name.IndexOf("DBTableAttribute") > -1)
        //            {
        //                DBTableAttribute tblAttr = oAttribute as DBTableAttribute;
        //                sTblName = tblAttr.Name;
        //                break;
        //            }
        //        }
        //        return sTblName;
        //    }

        //    public static string getDbColumn(PropertyInfo oProperty)
        //    {
        //        string sDbColumn = null;

        //        /* Assume no custom attribute for this field, so inital values to null */
        //        var aAttributes = oProperty.GetCustomAttributes(false);

        //        foreach (var oAttribute in aAttributes)
        //        {
        //            if (oAttribute.GetType().Name.IndexOf("DBColumnAttribute") > -1)
        //            {
        //                DBColumnAttribute oAttr = oAttribute as DBColumnAttribute;
        //                sDbColumn = oAttr.Name;
        //                break;
        //            }
        //        }
        //        return sDbColumn;
        //    }

        //    public static int getCustomType(string reflectionType)
        //    {
        //        List<string> aTypes = new List<string>() { "Int", "String", "DateTime", "Boolean", "Double", "DataState", "ObjectReference", "List", "Byte" };
        //        int nRetType = -1;
        //        Boolean lFound = false;

        //        foreach (string sType in aTypes)
        //        {
        //            ++nRetType;
        //            if (reflectionType.IndexOf(sType) > 0)
        //            {
        //                lFound = true;
        //                break;
        //            }
        //        }

        //        if (!lFound) { nRetType = -1; }
        //        return nRetType;
        //    }

        //    public static string getNewDataEntity(Type oEntity)
        //    {
        //        PropertyInfo[] aPropertyInfo = oEntity.GetProperties(); PropertyInfo oProperty = null;
        //        object oEntityInstance = Activator.CreateInstance(oEntity); string sType = null; int nFieldType = 0;

        //        try
        //        {
        //            for (var i = 0; i < aPropertyInfo.Length; i++)
        //            {
        //                oProperty = aPropertyInfo[i];
        //                sType = oProperty.PropertyType.FullName;
        //                nFieldType = ModelServices.getCustomType(sType);

        //                switch (nFieldType)
        //                {
        //                    case ApiGlobals.OBJ_FIELD_TYPE_DATASTATE:
        //                        oProperty.SetValue(oEntityInstance, new DataState(), null);
        //                        break;

        //                    case ApiGlobals.OBJ_FIELD_TYPE_OBJREF:
        //                        oProperty.SetValue(oEntityInstance, new ObjectReference(), null);
        //                        break;
        //                    default:
        //                        break;
        //                }
        //            }
        //        }
        //        catch (Exception oException)
        //        {
        //            ModelServices.apiDebugInfo("getNewEmptyObjects() 99", "Exception occurred: " + oException.Message);
        //            throw;
        //        }
        //        return JsonConvert.SerializeObject(oEntityInstance);
        //    }

        //    public static object getNewDataObject(Type oEntity)
        //    {
        //        PropertyInfo[] aPropertyInfo = oEntity.GetProperties(); PropertyInfo oProperty = null;
        //        object oEntityInstance = Activator.CreateInstance(oEntity); string sType = null; int nFieldType = 0;

        //        try
        //        {
        //            for (var i = 0; i < aPropertyInfo.Length; i++)
        //            {
        //                oProperty = aPropertyInfo[i];
        //                sType = oProperty.PropertyType.FullName;
        //                nFieldType = ModelServices.getCustomType(sType);

        //                switch (nFieldType)
        //                {
        //                    case ApiGlobals.OBJ_FIELD_TYPE_DATASTATE:
        //                        oProperty.SetValue(oEntityInstance, new DataState(), null);
        //                        break;

        //                    case ApiGlobals.OBJ_FIELD_TYPE_OBJREF:
        //                        oProperty.SetValue(oEntityInstance, new ObjectReference(), null);
        //                        break;
        //                    default:
        //                        break;
        //                }
        //            }
        //        }
        //        catch (Exception oException)
        //        {
        //            ModelServices.apiDebugInfo("getNewEmptyObjects() 99", "Exception occurred: " + oException.Message);
        //            throw;
        //        }
        //        return oEntityInstance;
        //    }

        //    public static string getNewDataEntities(Hashtable oObjects)
        //    {
        //        PropertyInfo[] aPropertyInfo = null; PropertyInfo oProperty = null; string sType = null; int nFieldType = 0;
        //        ICollection aEntityKeys = oObjects.Keys; Hashtable oEntityCollection = new Hashtable();

        //        try
        //        {
        //            foreach (string sKey in aEntityKeys)
        //            {
        //                Type oEntity = ((Type)oObjects[sKey]);
        //                aPropertyInfo = oEntity.GetProperties();
        //                object objInstance = Activator.CreateInstance(oEntity);

        //                for (var i = 0; i < aPropertyInfo.Length; i++)
        //                {
        //                    oProperty = aPropertyInfo[i];
        //                    sType = oProperty.PropertyType.FullName;
        //                    nFieldType = ModelServices.getCustomType(sType);

        //                    switch (nFieldType)
        //                    {
        //                        case ApiGlobals.OBJ_FIELD_TYPE_DATASTATE:
        //                            oProperty.SetValue(objInstance, new DataState(), null);
        //                            break;

        //                        case ApiGlobals.OBJ_FIELD_TYPE_OBJREF:
        //                            oProperty.SetValue(objInstance, new ObjectReference(), null);
        //                            break;

        //                        /*case ApiGlobals.OBJ_FIELD_TYPE_LIST:
        //                           oProperty.SetValue(objInstance, new List<Hashtable>());
        //                           break; */
        //                        default:
        //                            break;
        //                    }
        //                }
        //                oEntityCollection.Add(sKey, objInstance);
        //            }
        //        }
        //        catch (Exception oException)
        //        {
        //            ModelServices.apiDebugInfo("getNewEmptyObjects() 99", "Exception occurred: " + oException.Message);
        //            throw;
        //        }
        //        return JsonConvert.SerializeObject(oEntityCollection);
        //    }

        //    public static List<List<Hashtable>> getSqlQueryResults(string sSqlQry, CommandType oType, List<QueryParameter> aQryParameters, byte nNoOfResults)
        //    {
        //        List<List<Hashtable>> aQueryResults = new List<List<Hashtable>>();
        //        aQryParameters = (aQryParameters == null) ? new List<QueryParameter>() : aQryParameters;

        //        using (SqlConnection oDBConn = new SqlConnection(ApiGlobals.apiSQLConnection))
        //        {
        //            oDBConn.Open();
        //            using (SqlCommand oSqlCommand = new SqlCommand(sSqlQry, oDBConn))
        //            {
        //                oSqlCommand.CommandType = oType;
        //                foreach (QueryParameter oSqlParm in aQryParameters) { oSqlCommand.Parameters.AddWithValue(oSqlParm.Name, oSqlParm.Value); }
        //                SqlDataReader oSqlReader = oSqlCommand.ExecuteReader();

        //                for (byte nResult = 1; nResult <= nNoOfResults; nResult++)
        //                {
        //                    //List<string> aSqlColumns = getSqlQueryColumns(oSqlReader);
        //                    string[] aSqlColumns = Enumerable.Range(0, oSqlReader.FieldCount).Select(i => oSqlReader.GetName(i)).ToArray();
        //                    List<Hashtable> aResultRecords = new List<Hashtable>();

        //                    while (oSqlReader.Read())
        //                    {
        //                        Hashtable oResultRecord = new Hashtable();
        //                        for (int i = 0; i < aSqlColumns.Length; i++)
        //                        {
        //                            oResultRecord.Add(aSqlColumns[i], oSqlReader.GetValue(i));
        //                        }
        //                        aResultRecords.Add(oResultRecord);
        //                    }
        //                    aQueryResults.Add(aResultRecords);
        //                    oSqlReader.NextResult();

        //                }
        //                oSqlReader.Close();
        //                oDBConn.Close();
        //            }
        //        }
        //        return aQueryResults;
        //    }

        public static DataSet getSqlToDataset(JwfSqlSpecification oSqlSpec, CoreSessionData oCoreSessionData, GetCustomParameterValue oGetCustomParameterValue = null)
        {
            DataSet oRetDataSet = new DataSet();
            SqlConnection oDBConn = null;
            SqlCommand oSqlCommand = null;
            string sGenericValue = "";
            int nGenericValue = 0;
            oDBConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn);
            // oDBConn = new SqlConnection(ApiGlobals.apiSQLConnection);
            if (oDBConn.State == ConnectionState.Closed) { oDBConn.Open(); }
            try
            {


                oSqlCommand = new SqlCommand(oSqlSpec.SqlText, oDBConn);
                oSqlCommand.CommandType = (oSqlSpec.SqlType == 'P') ? CommandType.StoredProcedure : CommandType.Text;

                foreach (JwfSqlParameter oSqlParm in oSqlSpec.SqlParameters)
                {
                    switch (oSqlParm.DataType)
                    {
                        case DataType.Integer:
                            oSqlCommand.Parameters.AddWithValue("@" + oSqlParm.Name, Int32.Parse(oSqlParm.Value.ToString()));
                            break;
                        case DataType.Varchar:
                            sGenericValue = (String.IsNullOrEmpty(oSqlParm.Value)) ? "" : oSqlParm.Value;
                            oSqlCommand.Parameters.AddWithValue("@" + oSqlParm.Name, sGenericValue);
                            break;
                        case DataType.Bit:
                            oSqlCommand.Parameters.AddWithValue("@" + oSqlParm.Name, Boolean.Parse(oSqlParm.Value.ToString()));
                            break;
                        case DataType.Date:
                            oSqlCommand.Parameters.AddWithValue("@" + oSqlParm.Name, oSqlParm.Value.ToString());
                            break;

                        /* Pradeep 19/06/2019 Predefined values can be either integer or varchar mostly */
                        case DataType.Predefined:
                            sGenericValue = getWebtransPredefinedValue(oSqlParm.Name, oCoreSessionData);

                            if (Int32.TryParse(sGenericValue, out nGenericValue))
                            {
                                oSqlCommand.Parameters.AddWithValue("@" + oSqlParm.Name, nGenericValue);
                            }
                            else
                            {
                                oSqlCommand.Parameters.AddWithValue("@" + oSqlParm.Name, sGenericValue);
                            }
                            break;

                        /* Pradeep 07/06/2019 Custom values should be always string */
                        case DataType.Custom:
                            if (oGetCustomParameterValue != null)
                            {
                                sGenericValue = oGetCustomParameterValue(oSqlSpec.SqlText, oSqlParm.Name);
                            }
                            oSqlCommand.Parameters.AddWithValue("@" + oSqlParm.Name, sGenericValue);
                            break;
                    }
                }
                SqlDataAdapter oDataAdaptor = new SqlDataAdapter(oSqlCommand);
                oDataAdaptor.Fill(oRetDataSet);
            }
            catch (Exception oException)
            {
                oRetDataSet = new DataSet();
               // ModelServices.apiDebugInfo("*** Error Occured in getSqlToDataset() ", "\nException message" + oException.Message + "\n" + oException.StackTrace);
            }
            finally
            {
                if (oDBConn.State == ConnectionState.Open) { oDBConn.Close(); }
            }
            return oRetDataSet;
        }

        public static string getWebtransPredefinedValue(string sPredefinedName, CoreSessionData oCoreSessionData)
        {
            string[] aPredfinedNames = new string[] { "LoginUserRowId", "LoginUserId", "LoginBranchRowId", "LoginBranchName", "LoginBusAccRowId" };
            string[] aWebtransNames = new string[] { "g_user_rowid", "UserName", "g_curr_branch_rowid", "CurrBranch", "g_bus_acc_rowid" };
            string sRetValue = "";
            int nIndex = Array.IndexOf(aPredfinedNames, sPredefinedName);

            // if (nIndex > -1) { sRetValue = oCoreSessionData.[aWebtransNames[nIndex]].ToString(); }

            return sRetValue;
        }

        //    public static List<object> getSqlToObject(Type oCastToType, PropertyInfo[] aPropertyInfo, SqlDataReader oSqlReader)
        //    {
        //        int nFieldType = 0; string sFieldName = null; string sType = null; string sDBField = null; PropertyInfo oProperty = null; int nSqlPos = 0;
        //        List<object> aObjectList = new List<object>();

        //        int[] aNonSqlTypes = new int[2] { ApiGlobals.OBJ_FIELD_TYPE_DATASTATE, ApiGlobals.OBJ_FIELD_TYPE_OBJREF };
        //        string[] aSqlColumns = Enumerable.Range(0, oSqlReader.FieldCount).Select(i => oSqlReader.GetName(i)).ToArray();

        //        try
        //        {
        //            while (oSqlReader.Read())
        //            {
        //                object oObjInstance = Activator.CreateInstance(oCastToType);

        //                for (var i = 0; i < aPropertyInfo.Length; i++)
        //                {
        //                    oProperty = aPropertyInfo[i];
        //                    sFieldName = oProperty.Name;
        //                    sDBField = ModelServices.getDbColumn(oProperty);
        //                    if (String.IsNullOrEmpty(sDBField)) { sDBField = sFieldName; }

        //                    sType = oProperty.PropertyType.FullName;
        //                    nFieldType = ModelServices.getCustomType(sType);
        //                    nSqlPos = Array.IndexOf(aSqlColumns, sDBField);

        //                    /* Pradeep 03/01/2017
        //                       If type is NOT (data state or lookup) and also DB field not in SQL result then ignore property as
        //                       for basic data types fields - if ignored via continue then C# language takes care of setting it as null

        //                       If type is (data state or lookup), SQL result will never contain it, still property need to be processed as 
        //                       Data state header fields - need to be set to fresh retrieve mode
        //                       Lookup field - both keys 'Code'/'Text' need to be in JSON string result with value as -1/null							
        //                    */
        //                    if ((Array.IndexOf(aNonSqlTypes, nFieldType) < 0) & (nSqlPos < 0)) { continue; }

        //                    switch (nFieldType)
        //                    {
        //                        case ApiGlobals.OBJ_FIELD_TYPE_INT:
        //                            if (!oSqlReader.IsDBNull(nSqlPos))
        //                            {
        //                                oProperty.SetValue(oObjInstance, (int)oSqlReader[sDBField], null);
        //                            }
        //                            break;
        //                        case ApiGlobals.OBJ_FIELD_TYPE_BYTE:
        //                            if (!oSqlReader.IsDBNull(nSqlPos))
        //                            {
        //                                oProperty.SetValue(oObjInstance, Convert.ToSByte(oSqlReader[sDBField]), null);
        //                            }
        //                            break;
        //                        case ApiGlobals.OBJ_FIELD_TYPE_STRING:
        //                            oProperty.SetValue(oObjInstance, oSqlReader[sDBField].ToString(), null);
        //                            break;
        //                        case ApiGlobals.OBJ_FIELD_TYPE_DATETIME:
        //                            if (!oSqlReader.IsDBNull(nSqlPos))
        //                            {
        //                                oProperty.SetValue(oObjInstance, oSqlReader.GetDateTime(nSqlPos), null);
        //                            }
        //                            break;
        //                        case ApiGlobals.OBJ_FIELD_TYPE_BOOLEAN:
        //                            if (oSqlReader[sDBField].GetType().ToString().IndexOf("Boolean") > -1)
        //                            {
        //                                oProperty.SetValue(oObjInstance, oSqlReader[sDBField]);
        //                            }
        //                            else
        //                            {
        //                                oProperty.SetValue(oObjInstance, ((int)oSqlReader[sDBField] == 0) ? false : true, null);
        //                            }
        //                            break;
        //                        case ApiGlobals.OBJ_FIELD_TYPE_DOUBLE:
        //                            if (oSqlReader.IsDBNull(nSqlPos))
        //                            {
        //                                oProperty.SetValue(oObjInstance, null, null);
        //                            }
        //                            else
        //                            {
        //                                oProperty.SetValue(oObjInstance, oSqlReader[sDBField], null);
        //                            }
        //                            break;
        //                        case ApiGlobals.OBJ_FIELD_TYPE_DATASTATE:
        //                            DataState oFreshState = new DataState();
        //                            oFreshState.DBAction = 0;
        //                            oFreshState.Valid = true;
        //                            oProperty.SetValue(oObjInstance, oFreshState, null);
        //                            break;

        //                        case ApiGlobals.OBJ_FIELD_TYPE_OBJREF:
        //                            ObjectReference oNewReference = new ObjectReference();
        //                            if (aSqlColumns.Contains(sFieldName + "_Code"))
        //                            {
        //                                oNewReference.Code = oSqlReader[sFieldName + "_Code"].ToString();
        //                                oNewReference.Text = oSqlReader[sFieldName + "_Text"].ToString();
        //                                oNewReference.Code = (String.IsNullOrEmpty(oNewReference.Code)) ? "-1" : oNewReference.Code;
        //                                oNewReference.Code = (int.Parse(oNewReference.Code) == 0) ? "-1" : oNewReference.Code;
        //                            }
        //                            oProperty.SetValue(oObjInstance, oNewReference, null);
        //                            break;
        //                        default:
        //                            break;
        //                    }
        //                }
        //                aObjectList.Add(oObjInstance);
        //            }
        //        }
        //        catch (Exception oException)
        //        {
        //            ModelServices.apiDebugInfo("*** Error Occured for ", "Type of object: " + oCastToType.FullName
        //               + "Field name: " + sFieldName
        //               + " \nException message" + oException.Message
        //               + oException.StackTrace);
        //            throw oException;
        //        }
        //        return aObjectList;
        //    }

        //    public static object getSqlToObject(Type type, SqlDataReader reader)
        //    {
        //        PropertyInfo[] aPropertyInfo = type.GetProperties();
        //        object objInstance = Activator.CreateInstance(type);
        //        //DateTime? nullDateTime = null;
        //        Hashtable oObjectInfo = ModelServices.getDataAttributes(ModelServices.getObjectInfo(type));
        //        string sIgnoreSelect = (oObjectInfo.Contains("select-ignore")) ? oObjectInfo["select-ignore"].ToString() : "undefined";
        //        sIgnoreSelect = sIgnoreSelect + " ,ignore";

        //        int nFieldType = 0;
        //        string sFieldName = null;
        //        string sType = null;
        //        string sDBField = null;
        //        PropertyInfo oProperty = null;
        //        int nSqlPos = 0;

        //        try
        //        {
        //            for (var i = 0; i < aPropertyInfo.Length; i++)
        //            {
        //                oProperty = aPropertyInfo[i];
        //                sFieldName = oProperty.Name;
        //                sType = oProperty.PropertyType.FullName;
        //                nFieldType = ModelServices.getCustomType(sType);

        //                /* Assume no custom attribute for this field, so inital values to null */
        //                sDBField = ModelServices.getDbColumn(oProperty);
        //                if (String.IsNullOrEmpty(sDBField)) { sDBField = sFieldName; }
        //                nFieldType = (sIgnoreSelect.IndexOf(sDBField) >= 0) ? ApiGlobals.OBJ_FIELD_IGNORE : nFieldType;

        //                switch (nFieldType)
        //                {
        //                    case ApiGlobals.OBJ_FIELD_TYPE_INT:
        //                        nSqlPos = reader.GetOrdinal(sDBField);
        //                        if (!reader.IsDBNull(nSqlPos))
        //                        {
        //                            oProperty.SetValue(objInstance, (int)reader[sDBField], null);
        //                        }
        //                        break;
        //                    case ApiGlobals.OBJ_FIELD_TYPE_STRING:
        //                        oProperty.SetValue(objInstance, reader[sDBField].ToString(), null);
        //                        break;
        //                    case ApiGlobals.OBJ_FIELD_TYPE_DATETIME:
        //                        nSqlPos = reader.GetOrdinal(sDBField);
        //                        if (!reader.IsDBNull(nSqlPos))
        //                        {
        //                            oProperty.SetValue(objInstance, reader.GetDateTime(nSqlPos), null);
        //                        }
        //                        break;
        //                    case ApiGlobals.OBJ_FIELD_TYPE_BOOLEAN:
        //                        nSqlPos = reader.GetOrdinal(sDBField);
        //                        if (reader.IsDBNull(nSqlPos))
        //                        {
        //                            oProperty.SetValue(objInstance, false, null);
        //                        }
        //                        else if (reader.GetFieldType(nSqlPos).ToString().IndexOf("Int") > -1)
        //                        {
        //                            oProperty.SetValue(objInstance, ((int)reader[sDBField] == 0) ? false : true, null);
        //                        }
        //                        else
        //                        {
        //                            oProperty.SetValue(objInstance, reader.GetBoolean(nSqlPos), null);
        //                        }
        //                        break;
        //                    case ApiGlobals.OBJ_FIELD_TYPE_DOUBLE:
        //                        nSqlPos = reader.GetOrdinal(sDBField);
        //                        if (!reader.IsDBNull(nSqlPos))
        //                        {
        //                            oProperty.SetValue(objInstance, reader[sDBField], null);
        //                        }
        //                        break;
        //                    case ApiGlobals.OBJ_FIELD_TYPE_DATASTATE:
        //                        DataState oFreshState = new DataState();
        //                        oFreshState.DBAction = 0;
        //                        oFreshState.Valid = true;
        //                        oProperty.SetValue(objInstance, oFreshState, null);
        //                        break;

        //                    case ApiGlobals.OBJ_FIELD_TYPE_OBJREF:
        //                        ObjectReference oNewReference = new ObjectReference();
        //                        oNewReference.Code = reader[sFieldName + "_Code"].ToString();
        //                        oNewReference.Text = reader[sFieldName + "_Text"].ToString();
        //                        oNewReference.Code = (String.IsNullOrEmpty(oNewReference.Code)) ? "-1" : oNewReference.Code;
        //                        oNewReference.Code = (int.Parse(oNewReference.Code) == 0) ? "-1" : oNewReference.Code;
        //                        oProperty.SetValue(objInstance, oNewReference, null);
        //                        break;
        //                    default:
        //                        break;
        //                }
        //            }
        //        }
        //        catch (Exception ex)
        //        {
        //            ModelServices.apiDebugInfo("getSqlToObject() 99", "Message: " + ex.Message + "StackTrace: " + ex.StackTrace + " Source: " + sFieldName + "Type: " + type.Name);
        //        }
        //        return objInstance;
        //    }

        //    public static string getPageDropdownLists(string sAppListNames, string sCustomListNames, int nLoginBusAccRowId)
        //    {
        //        string sAllListNames = (sAppListNames + "," + sCustomListNames).Replace(" ", "");
        //        string[] aListNames = sAllListNames.Split(",".ToCharArray(), StringSplitOptions.RemoveEmptyEntries);

        //        List<object> aObjectList = new List<object>();
        //        List<FlatListData> aFlatListData = new List<FlatListData>();
        //        ListData oListData = null;
        //        List<ListData> aListData = new List<ListData>();

        //        string sDropdownLists = "";
        //        SqlConnection connection = new SqlConnection(ApiGlobals.apiSQLConnection);

        //        try
        //        {
        //            using (SqlCommand cmd = new SqlCommand("jwf_sp_getPageDropdownLists1", connection))
        //            {
        //                cmd.CommandType = CommandType.StoredProcedure;
        //                cmd.Parameters.AddWithValue("@sAppListNames", sAppListNames);
        //                cmd.Parameters.AddWithValue("@sCustomListNames", sCustomListNames);
        //                cmd.Parameters.AddWithValue("@nLoginBusAccRowId", nLoginBusAccRowId);

        //                connection.Open();
        //                SqlDataReader oSqlReader = cmd.ExecuteReader();

        //                aObjectList = ModelServices.getSqlToObject(typeof(FlatListData), typeof(FlatListData).GetProperties(), oSqlReader);
        //                aFlatListData = aObjectList.Cast<FlatListData>().ToList();

        //                foreach (string sListName in aListNames)
        //                {
        //                    var aListFiltered = from FlatListData in aFlatListData
        //                                        where FlatListData.ListName == sListName
        //                                        select FlatListData;

        //                    List<FlatListData> aSingleList = aListFiltered.ToList();
        //                    List<ObjectListReference> aObjRecords = new List<ObjectListReference>();

        //                    for (var i = 0; i < aSingleList.Count; i++)
        //                    {
        //                        ObjectListReference oObjRecord = new ObjectListReference() { Code = aSingleList[i].Code.ToString(), Text = aSingleList[i].Text, RefText = aSingleList[i].RefText };
        //                        aObjRecords.Add(oObjRecord);
        //                    }
        //                    oListData = new ListData() { ListName = sListName, ListOptions = aObjRecords };
        //                    aListData.Add(oListData);
        //                }
        //                sDropdownLists = JsonConvert.SerializeObject(aListData);
        //            }
        //        }
        //        catch (Exception oException)
        //        {
        //            sDropdownLists = oException.Message;
        //        }
        //        finally
        //        {
        //            if (connection.State == ConnectionState.Open) { connection.Close(); }
        //        }
        //        return sDropdownLists;
        //    }

        //    public static string getAppVariables(string sAppVarList, string sSaveToGlobalList, string sLoginUserId)
        //    {
        //        List<QueryParameter> aQryParameters = new List<QueryParameter>();
        //        List<List<Hashtable>> aQryResult = null;
        //        Dictionary<string, string> aAppVars = new Dictionary<string, string>();
        //        string sAppListJson = "";
        //        string sAppVarName = "";

        //        try
        //        {
        //            aQryParameters.Add(new QueryParameter() { Name = "@sAppVarList", Value = sAppVarList });
        //            aQryParameters.Add(new QueryParameter() { Name = "@sLoginUserId", Value = sLoginUserId });
        //            aQryResult = ModelServices.getSqlQueryResults("jwf_sp_getAppVariables", CommandType.StoredProcedure, aQryParameters, 1);

        //            for (int i = 0; i < aQryResult[0].Count; i++)
        //            {
        //                sAppVarName = (string)aQryResult[0][i]["name"];
        //                if (!aAppVars.ContainsKey(sAppVarName)) { aAppVars.Add(sAppVarName, (string)aQryResult[0][i]["value"]); }
        //            }
        //            aAppVars.Add("PrintURL", ApiGlobals.APP_GLOBAL_CONFIG["PrintURL"]);

        //            if (!String.IsNullOrEmpty(sSaveToGlobalList))
        //            {
        //                foreach (string sSaveToGlobal in sSaveToGlobalList.Split(','))
        //                {
        //                    if (ApiGlobals.APP_GLOBAL_CONFIG.ContainsKey(sSaveToGlobal))
        //                    {
        //                        ApiGlobals.APP_GLOBAL_CONFIG[sSaveToGlobal] = aAppVars[sSaveToGlobal];
        //                    }
        //                    else
        //                    {
        //                        ApiGlobals.APP_GLOBAL_CONFIG.Add(sSaveToGlobal, aAppVars[sSaveToGlobal]);
        //                    }
        //                }
        //            }
        //            sAppListJson = JsonConvert.SerializeObject(aAppVars);
        //        }
        //        catch (Exception oException)
        //        {
        //            string sMoreInfo = oException.Message + "\n" + oException.StackTrace + "\n" + JsonConvert.SerializeObject(aAppVars);
        //            throw oException;
        //        }
        //        return sAppListJson;
        //    }

        //    public static SaveSql getSaveSql(string sObjectInfo, object[] aObjects, PropertyInfo[] aPropertyInfo, int nParentRowId)
        //    {
        //        SaveSql oSaveSql = new SaveSql();
        //        int nNoOfRecs = aObjects.GetLength(0); int nIndex = 0; sbyte nDataState = 0;
        //        PropertyInfo oDataStateProperty = null; DataState oDataState = null;
        //        Hashtable oObjectInfo = ModelServices.getDataAttributes(sObjectInfo);
        //        int nClientRowId = 0; int nDBRowId = 0; PropertyInfo oRowIdProperty = null;

        //        // Set all SQLs to blank strings
        //        oSaveSql.DeleteSql = "";
        //        oSaveSql.UpdateSql = "";
        //        oSaveSql.InsertSql = "";
        //        oSaveSql.NewRowIdsMaps = new List<NewRowIdsMap>();

        //        try
        //        {
        //            if (nNoOfRecs > 0) { oDataStateProperty = aObjects[0].GetType().GetProperty("DataState"); }

        //            // Get update and insert SQLs
        //            for (nIndex = 0; nIndex < nNoOfRecs; nIndex++)
        //            {
        //                oDataState = (DataState)oDataStateProperty.GetValue(aObjects[nIndex], null);
        //                nDataState = oDataState.DBAction;

        //                switch (nDataState)
        //                {
        //                    case ApiGlobals.DATA_STATE_UPDATE:
        //                        oSaveSql.UpdateSql = oSaveSql.UpdateSql + ModelServices.getUpdateSQL(oObjectInfo, aObjects[nIndex], aPropertyInfo);
        //                        break;
        //                    case ApiGlobals.DATA_STATE_INSERT:
        //                        oRowIdProperty = aObjects[nIndex].GetType().GetProperty("RowId");
        //                        nClientRowId = (int)oRowIdProperty.GetValue(aObjects[nIndex], null);

        //                        oSaveSql.InsertSql = oSaveSql.InsertSql + ModelServices.getInsertSQL(oObjectInfo, aObjects[nIndex], aPropertyInfo, nParentRowId);

        //                        nDBRowId = (int)oRowIdProperty.GetValue(aObjects[nIndex], null);
        //                        oSaveSql.NewRowIdsMaps.Add(new NewRowIdsMap() { ClientRowId = nClientRowId, DbRowId = nDBRowId });
        //                        break;
        //                    default:
        //                        break;
        //                }
        //            }
        //            oSaveSql.DeleteSql = ModelServices.getDeleteSQL(oObjectInfo, aObjects, aPropertyInfo);
        //        }
        //        catch (Exception oEx)
        //        {
        //            ModelServices.apiDebugInfo("getSaveSql 99", oObjectInfo["db-object"].ToString() + " Exception occured: " + oEx.Message);
        //            throw oEx;
        //        }
        //        return oSaveSql;
        //    }

        //    public static string getUpdateSQL(Hashtable oObjectInfo, object oInstance, PropertyInfo[] aPropertyInfo)
        //    {
        //        string sObjectName = (oObjectInfo.Contains("db-object")) ? oObjectInfo["db-object"].ToString() : "undefined";
        //        string sDBColumn = ""; string sObjColumn = ""; string sType = ""; int nColumnType = 0; string sColumnValue = "";
        //        DateTime? oDate = null; int nRowId = 0; string sSqlStr = ""; PropertyInfo oRowIdProperty = null;
        //        string sIgoreUpdateColumns = (oObjectInfo.Contains("update-ignore")) ? oObjectInfo["update-ignore"].ToString() : "Undefined";

        //        sIgoreUpdateColumns = sIgoreUpdateColumns + "," + ApiGlobals.OBJ_FIELD_ROWID + "," + ApiGlobals.OBJ_FIELD_CREATED + "," + ApiGlobals.OBJ_FIELD_UPDATED;
        //        oRowIdProperty = oInstance.GetType().GetProperty("RowId");
        //        nRowId = (int)oRowIdProperty.GetValue(oInstance, null);

        //        try
        //        {
        //            foreach (var oProperty in aPropertyInfo)
        //            {
        //                sDBColumn = getDbColumn(oProperty);
        //                sType = oProperty.PropertyType.FullName;
        //                sObjColumn = oProperty.Name;
        //                nColumnType = ModelServices.getCustomType(sType);

        //                // if C# object do not have DB name defined or value is null ignore column
        //                if (String.IsNullOrEmpty(sDBColumn) || sIgoreUpdateColumns.IndexOf(sObjColumn) > -1) { continue; }

        //                switch (nColumnType)
        //                {
        //                    case ApiGlobals.OBJ_FIELD_TYPE_INT:
        //                        //sColumnValue = oProperty.GetValue(oInstance).ToString();
        //                        sColumnValue = (oProperty.GetValue(oInstance, null) == null) ? "null" : oProperty.GetValue(oInstance, null).ToString();
        //                        sSqlStr = sSqlStr + sDBColumn + " = " + sColumnValue + ",";
        //                        break;
        //                    case ApiGlobals.OBJ_FIELD_TYPE_STRING:
        //                        //sColumnValue = oProperty.GetValue(oInstance, null).ToString();
        //                        if (oProperty.GetValue(oInstance, null) == null)
        //                        {
        //                            sColumnValue = "null";
        //                        }
        //                        else
        //                        {
        //                            sColumnValue = "'" + oProperty.GetValue(oInstance, null).ToString() + "'";
        //                        }
        //                        sSqlStr = sSqlStr + sDBColumn + " = " + sColumnValue + ",";
        //                        break;
        //                    case ApiGlobals.OBJ_FIELD_TYPE_DATETIME:
        //                        oDate = (DateTime?)oProperty.GetValue(oInstance, null);
        //                        if (oDate.HasValue)
        //                        {
        //                            // sColumnValue = oDate.ToString();
        //                            // sColumnValue = ((DateTime)oDate).ToString("yyyy/MM/dd HH:mm:ss");
        //                            sColumnValue = ((DateTime)oDate).ToLocalTime().ToString("yyyy/MM/dd HH:mm:ss");
        //                            sSqlStr = sSqlStr + sDBColumn + " = '" + sColumnValue + "',";
        //                        }
        //                        break;
        //                    case ApiGlobals.OBJ_FIELD_TYPE_BOOLEAN:
        //                        sColumnValue = (Boolean)(oProperty.GetValue(oInstance, null) == null) ? "0" : (Boolean)oProperty.GetValue(oInstance, null) ? "1" : "0";
        //                        sSqlStr = sSqlStr + sDBColumn + " = " + sColumnValue + ",";
        //                        break;
        //                    case ApiGlobals.OBJ_FIELD_TYPE_DOUBLE:
        //                        //sColumnValue = oProperty.GetValue(oInstance).ToString();
        //                        sColumnValue = (oProperty.GetValue(oInstance, null) == null) ? "null" : oProperty.GetValue(oInstance, null).ToString();
        //                        sSqlStr = sSqlStr + sDBColumn + " = " + sColumnValue + ",";
        //                        break;
        //                    case ApiGlobals.OBJ_FIELD_TYPE_OBJREF:
        //                        ObjectReference oNewReference = (ObjectReference)oProperty.GetValue(oInstance, null);
        //                        if (!String.IsNullOrEmpty(oNewReference.Code))
        //                        {
        //                            sColumnValue = oNewReference.Code.ToString();
        //                            sColumnValue = (sColumnValue.IndexOf("-1") > -1) ? "null" : sColumnValue;
        //                            sSqlStr = sSqlStr + sDBColumn + " = " + sColumnValue + ",";
        //                        }
        //                        break;
        //                    default:
        //                        Console.WriteLine("Default case");
        //                        break;
        //                }
        //            }

        //            if (!String.IsNullOrEmpty(sSqlStr))
        //            {
        //                // Remove last comma character added for last column
        //                sSqlStr = sSqlStr.Substring(0, sSqlStr.Length - 1);

        //                sSqlStr = ApiGlobals.UPDATE_SQL_TEMPLATE.Replace("%COLUMN-VALUES%", sSqlStr);
        //                sSqlStr = sSqlStr.Replace("%OBJECT%", sObjectName);
        //                sSqlStr = sSqlStr.Replace("%ROW-ID%", nRowId.ToString());
        //            }
        //        }
        //        catch (Exception oEx)
        //        {
        //            ModelServices.apiDebugInfo("getUpdateSQL 99", oObjectInfo["db-object"].ToString() + " Exception occured: " + oEx.Message);
        //            throw oEx;
        //        }
        //        return sSqlStr;
        //    }

        //    public static string getInsertSQL(Hashtable oObjectInfo, object oInstance, PropertyInfo[] aPropertyInfo, int nParentRowId)
        //    {
        //        string sObjectName = (oObjectInfo.Contains("db-object")) ? oObjectInfo["db-object"].ToString() : "undefined";
        //        string sIgoreInsertColumns = (oObjectInfo.Contains("insert-ignore")) ? oObjectInfo["insert-ignore"].ToString() : "Undefined";

        //        string sSqlStr = ""; string sDBColumn = ""; string sType = ""; int nColumnType = 0; string sColumnValue = "";
        //        DateTime? oDate = null; string sColumnList = ""; string sValueList = "";

        //        PropertyInfo oRowIdProperty = null; string sColumnName = "";
        //        string sDefaultDates = ApiGlobals.OBJ_FIELD_CREATED + "," + ApiGlobals.OBJ_FIELD_UPDATED;

        //        oRowIdProperty = oInstance.GetType().GetProperty("RowId");

        //        try
        //        {
        //            /* JWF-42 Pradeep 25-06-2019 moved inside try ..catch previously it was just before try */
        //            oRowIdProperty.SetValue(oInstance, ModelServices.getNewRowId(sObjectName), null);

        //            foreach (var oProperty in aPropertyInfo)
        //            {
        //                sDBColumn = getDbColumn(oProperty);
        //                sType = oProperty.PropertyType.FullName;
        //                nColumnType = ModelServices.getCustomType(sType);
        //                sColumnName = oProperty.Name;

        //                // if C# object do not have DB name defined or in list of ignore columns then bypass
        //                if (String.IsNullOrEmpty(sDBColumn) || sIgoreInsertColumns.IndexOf(sDBColumn) > -1) { continue; }
        //                if (sColumnName.IndexOf("ParentRowId") > -1) { nColumnType = ApiGlobals.OBJ_FIELD_TYPE_PARENT_ROWID; }

        //                switch (nColumnType)
        //                {
        //                    case ApiGlobals.OBJ_FIELD_TYPE_INT:
        //                        sColumnValue = (oProperty.GetValue(oInstance, null) == null) ? "null" : oProperty.GetValue(oInstance, null).ToString();
        //                        sColumnList = sColumnList + sDBColumn + ",";
        //                        sValueList = sValueList + sColumnValue + ",";
        //                        break;
        //                    case ApiGlobals.OBJ_FIELD_TYPE_STRING:
        //                        //sColumnValue = oProperty.GetValue(oInstance).ToString();
        //                        sColumnList = sColumnList + sDBColumn + ",";
        //                        sColumnValue = (oProperty.GetValue(oInstance, null) == null) ? "null" : "'" + oProperty.GetValue(oInstance, null).ToString() + "'";
        //                        sValueList = sValueList + sColumnValue + ",";
        //                        break;
        //                    case ApiGlobals.OBJ_FIELD_TYPE_DATETIME:
        //                        if (sDefaultDates.IndexOf(sColumnName) > -1)
        //                        {
        //                            sColumnList = sColumnList + sDBColumn + ",";
        //                            sValueList = sValueList + "SYSDATETIME(),";
        //                        }
        //                        else
        //                        {
        //                            oDate = (DateTime?)oProperty.GetValue(oInstance, null);
        //                            if (oDate.HasValue)
        //                            {
        //                                // sColumnValue = ((DateTime)oDate).ToString("yyyy/MM/dd HH:mm:ss");
        //                                //sColumnValue = String.Format("{0}", ((DateTime)oDate).ToLocalTime());
        //                                sColumnValue = ((DateTime)oDate).ToLocalTime().ToString("yyyy/MM/dd HH:mm:ss");
        //                                sColumnList = sColumnList + sDBColumn + ",";
        //                                sValueList = sValueList + "'" + sColumnValue + "',";
        //                            }
        //                        }
        //                        break;
        //                    case ApiGlobals.OBJ_FIELD_TYPE_BOOLEAN:
        //                        sColumnValue = (Boolean)(oProperty.GetValue(oInstance, null) == null) ? "0" : (Boolean)oProperty.GetValue(oInstance, null) ? "1" : "0";
        //                        sColumnList = sColumnList + sDBColumn + ",";
        //                        sValueList = sValueList + sColumnValue + ",";
        //                        break;
        //                    case ApiGlobals.OBJ_FIELD_TYPE_DOUBLE:
        //                        //sColumnValue = oProperty.GetValue(oInstance).ToString();
        //                        sColumnValue = (oProperty.GetValue(oInstance, null) == null) ? "null" : oProperty.GetValue(oInstance, null).ToString();
        //                        sColumnList = sColumnList + sDBColumn + ",";
        //                        sValueList = sValueList + sColumnValue + ",";
        //                        break;
        //                    case ApiGlobals.OBJ_FIELD_TYPE_OBJREF:
        //                        ObjectReference oNewReference = (ObjectReference)oProperty.GetValue(oInstance, null);
        //                        if (!String.IsNullOrEmpty(oNewReference.Code))
        //                        {
        //                            sColumnValue = oNewReference.Code.ToString();
        //                            sColumnValue = (sColumnValue.IndexOf("-1") > -1) ? "null" : sColumnValue;
        //                            sColumnList = sColumnList + sDBColumn + ",";
        //                            sValueList = sValueList + sColumnValue + ",";
        //                        }
        //                        break;
        //                    case ApiGlobals.OBJ_FIELD_TYPE_PARENT_ROWID:
        //                        sColumnValue = (nParentRowId > 0) ? nParentRowId.ToString() : oProperty.GetValue(oInstance, null).ToString();
        //                        sColumnList = sColumnList + sDBColumn + ",";
        //                        sValueList = sValueList + sColumnValue + ",";
        //                        break;
        //                    default:
        //                        Console.WriteLine("Default case");
        //                        break;
        //                }
        //            }

        //            if (!String.IsNullOrEmpty(sColumnList))
        //            {
        //                sColumnList = sColumnList.Substring(0, sColumnList.Length - 1);
        //                sValueList = sValueList.Substring(0, sValueList.Length - 1);
        //                sSqlStr = ApiGlobals.INSERT_SQL_TEMPLATE.Replace("%OBJECT%", sObjectName);
        //                sSqlStr = sSqlStr.Replace("%COLUMN-LIST%", sColumnList);
        //                sSqlStr = sSqlStr.Replace("%VALUE-LIST%", sValueList);
        //            }
        //        }
        //        catch (Exception oEx)
        //        {
        //            ModelServices.apiDebugInfo("getInsertSQL 99", oObjectInfo["db-object"].ToString() + " column " + sColumnName + " Exception occured: " + oEx.Message);
        //            throw oEx;
        //        }
        //        return sSqlStr;
        //    }

        //    public static string getDeleteSQL(Hashtable oObjectInfo, object[] aObjects, PropertyInfo[] aPropertyInfo)
        //    {
        //        string sObjectName = ""; string sSqlStr = ""; int nRowId = 0; DataState oDataState = null;
        //        int nNoOfRecs = aObjects.GetLength(0); int nIndex = 0; string sRowIds = null;
        //        PropertyInfo oRowIdProperty = null; PropertyInfo oDataStateProperty = null;

        //        string sDebugObject = (oObjectInfo.Contains("db-object")) ? oObjectInfo["db-object"].ToString() : "undefined";

        //        if (nNoOfRecs > 0)
        //        {
        //            oRowIdProperty = aObjects[0].GetType().GetProperty("RowId");
        //            oDataStateProperty = aObjects[0].GetType().GetProperty("DataState");
        //        }

        //        try
        //        {
        //            sObjectName = (oObjectInfo.Contains("db-object")) ? oObjectInfo["db-object"].ToString() : "undefined";

        //            // starting with sRowIds as null
        //            for (nIndex = 0; nIndex < nNoOfRecs; nIndex++)
        //            {
        //                oDataState = (DataState)oDataStateProperty.GetValue(aObjects[nIndex], null);
        //                if (oDataState.DBAction == ApiGlobals.DATA_STATE_DELETE)
        //                {
        //                    nRowId = (int)oRowIdProperty.GetValue(aObjects[nIndex], null);
        //                    sRowIds = sRowIds + nRowId.ToString() + ",";
        //                }
        //            }

        //            if (!String.IsNullOrEmpty(sRowIds))
        //            {
        //                sRowIds = sRowIds.Substring(0, sRowIds.Length - 1);   // Remove last comma 
        //                sSqlStr = ApiGlobals.DELETE_SQL_TEMPLATE.Replace("%OBJECT%", sObjectName);
        //                sSqlStr = sSqlStr.Replace("%ROW-IDS%", sRowIds);
        //            }
        //        }
        //        catch (Exception oEx)
        //        {
        //            ModelServices.apiDebugInfo("getDeleteSQL 99", oObjectInfo["db-object"].ToString() + " Exception occured: " + oEx.Message);
        //            throw oEx;
        //        }
        //        return sSqlStr;
        //    }

        //    public static int execSaveSql(ref string sSaveSql)
        //    {
        //        int nRowsAffected = 0;
        //        using (SqlConnection oDBConnection = new SqlConnection(ApiGlobals.apiSQLConnection))
        //        {
        //            SqlCommand command = new SqlCommand(sSaveSql, oDBConnection);
        //            if (oDBConnection.State == ConnectionState.Open) { oDBConnection.Close(); }
        //            try
        //            {
        //                command.Prepare();
        //                oDBConnection.Open();
        //                nRowsAffected = command.ExecuteNonQuery();
        //            }
        //            catch (Exception oEx)
        //            {
        //                ModelServices.apiDebugInfo("execSaveSql 99", "Exception occured: " + oEx.Message);
        //                throw oEx;
        //            }
        //            finally { oDBConnection.Close(); }
        //        }
        //        return nRowsAffected;
        //    }

        //    // Sets HeadRowId property to value sent as parameter only if instance of object is new DB insert
        //    public static void setHeadRowId(object oObject, int nRowId)
        //    {
        //        PropertyInfo oHeadRowIdProp = null;

        //        if (ModelServices.isNewDBObject(oObject))
        //        {
        //            oHeadRowIdProp = oObject.GetType().GetProperty("HeadRowId");
        //            oHeadRowIdProp.SetValue(oObject, nRowId, null);
        //        }
        //    }

        //    // Sets HeadRowId property to value sent as parameter only if instance of object is new DB insert
        //    public static Boolean isNewDBObject(object oObject)
        //    {
        //        PropertyInfo oDataStateProp = oObject.GetType().GetProperty("DataState");
        //        DataState oDataState = (DataState)oDataStateProp.GetValue(oObject, null);
        //        return (oDataState.DBAction == ApiGlobals.DATA_STATE_INSERT);
        //    }

        //    public static int getNewRowId(string sDBObject)
        //    {
        //        int nRowId = 0;
        //        using (SqlConnection oDBConnection = new SqlConnection(ApiGlobals.apiSQLConnection))
        //        {
        //            using (SqlCommand oCmd = new SqlCommand("jwf_sp_getNewRowId", oDBConnection))
        //            {
        //                oCmd.CommandType = CommandType.StoredProcedure;
        //                oCmd.Parameters.Add("@sObject", SqlDbType.VarChar).Value = sDBObject;
        //                if (oDBConnection.State == ConnectionState.Open) { oDBConnection.Close(); }
        //                oDBConnection.Open();
        //                object o = oCmd.ExecuteScalar();
        //                if (o != null)
        //                {
        //                    nRowId = Int32.Parse(o.ToString());
        //                }
        //                oDBConnection.Close();
        //            }
        //        }
        //        return nRowId;
        //    }

        //    private static readonly Object oNewRowIdLock = new object();

        //    public static int getNewRowId_New(string sDBObject)
        //    {
        //        int nRowId = 0, nNewRowIdTimeOut = 50;

        //        if (ApiGlobals.APP_GLOBAL_CONFIG.ContainsKey("JWF-ROW-ID-TIMEOUT"))
        //        {
        //            nNewRowIdTimeOut = int.Parse(ApiGlobals.APP_GLOBAL_CONFIG["JWF-ROW-ID-TIMEOUT"]);
        //            ModelServices.apiDebugInfo("getNewRowId 01", String.Format("Lock timeout value picked up using app variable is {0}", nNewRowIdTimeOut), true);
        //        }

        //        if (Monitor.TryEnter(oNewRowIdLock, nNewRowIdTimeOut))
        //        {
        //            try
        //            {
        //                using (SqlConnection oDBConnection = new SqlConnection(ApiGlobals.apiSQLConnection))
        //                {
        //                    using (SqlCommand oCmd = new SqlCommand("jwf_sp_getNewRowId", oDBConnection))
        //                    {
        //                        oCmd.CommandType = CommandType.StoredProcedure;
        //                        oCmd.Parameters.Add("@sObject", SqlDbType.VarChar).Value = sDBObject;
        //                        if (oDBConnection.State == ConnectionState.Open) { oDBConnection.Close(); }
        //                        oDBConnection.Open();
        //                        object o = oCmd.ExecuteScalar();
        //                        if (o != null)
        //                        {
        //                            nRowId = Int32.Parse(o.ToString());
        //                        }
        //                        oDBConnection.Close();
        //                    }
        //                }
        //            }
        //            finally
        //            {
        //                Monitor.Exit(oNewRowIdLock);
        //            }
        //        }
        //        else
        //        {
        //            throw new RowIdTimeoutException(String.Format("Timeout occured while creating row id for '{0}'", sDBObject));
        //        }
        //        ModelServices.apiDebugInfo("getNewRowId 02", String.Format("Exiting function {0} got new row id for object {1}", nRowId, sDBObject), true);
        //        return nRowId;
        //    }

        //    public static string getApiLogFile(string sDateOfLog)
        //    {
        //        string sLogFile = ApiGlobals.API_LOG_PATH + "WebApi_" + sDateOfLog + ".log";
        //        string sAllLogContent = "File do not exist";

        //        if (File.Exists(sLogFile))
        //        {
        //            sAllLogContent = File.ReadAllText(sLogFile);
        //        }
        //        return sAllLogContent;
        //    }

        //    private static Object oApiLogLock = new Object();

        //    public static void apiDebugInfo(string debugContext, string debugInfo, Boolean lCriticalLog = false)
        //    {
        //        if ((lCriticalLog) || (ApiGlobals.API_LOG_DEVMODE))
        //        {
        //            lock (oApiLogLock)
        //            {
        //                string sLogFile = ApiGlobals.API_LOG_PATH + "WebApi_" + (DateTime.Now).ToString("yyyyMMdd") + ".log";
        //                string sTimeNow = DateTime.Now.ToString("dd-MM-yyyy hh:mm:ss.fff tt");
        //                string sBakLogFile = sLogFile + ".bak." + DateTime.Now.ToString("hhmm");

        //                try
        //                {
        //                    if (File.Exists(sLogFile))
        //                    {
        //                        FileInfo oLogFile = new FileInfo(sLogFile);
        //                        long nLogFileSize = oLogFile.Length;

        //                        if ((nLogFileSize > 2048 * 1000) & (File.Exists(sBakLogFile)))
        //                        {
        //                            File.AppendAllText(sLogFile, "*** Warning - Log file size speed increasing too FAST (less than minute) .. bak file already exists ***");
        //                        }
        //                        else if (nLogFileSize > 2048 * 1000)
        //                        {
        //                            File.Move(sLogFile, sLogFile + ".bak." + DateTime.Now.ToString("hhmm"));
        //                            File.Delete(sLogFile);
        //                        }
        //                    }
        //                    File.AppendAllText(sLogFile, "\n" + sTimeNow + " " + debugContext + ":" + debugInfo);
        //                }
        //                catch (Exception oException)
        //                {
        //                    sTimeNow = "Dummy Code " + oException.Message;
        //                }
        //            }
        //        }
        //    }

        //    private static Object oTraceLogLock = new Object();

        //    public static void appTraceLog(string sLoginUser, string sPageName, string sTraceContext)
        //    {
        //        /*
        //        lock (oTraceLogLock)
        //        {
        //            string sLogFile = ApiGlobals.API_LOG_PATH + "AppTrace_" + (DateTime.Now).ToString("yyyyMMdd") + ".log";
        //            string sTimeNow = DateTime.Now.ToString("dd-MM-yyyy hh:mm:ss.fff tt");
        //            string sTraceLine = "[{LoginUser}][{PageName}] {TraceContext}";

        //            if (File.Exists(sLogFile))
        //            {
        //                FileInfo oLogFile = new FileInfo(sLogFile);
        //                long nLogFileSize = oLogFile.Length;

        //                if (nLogFileSize > 2048 * 1000) {
        //                    File.Move(sLogFile, sLogFile + ".bak." + DateTime.Now.ToString("hhmm"));
        //                    File.Delete(sLogFile); 
        //                }
        //            }
        //            sTraceLine = UTIL.replaceTokens(
        //                    sTraceLine, 
        //                    new string[] { "{LoginUser}", "{PageName}", "{TraceContext}" },
        //                    new string[] { sLoginUser, sPageName, sTraceContext }
        //                    );
        //            File.AppendAllText(sLogFile, "\n" + sTimeNow + " " + sTraceLine);
        //        }
        //        */
        //    }

        public static DataTable getQueryResults(string sSqlQry, CommandType oType, List<QueryParameter> aQryParameters, byte nNoOfResults)
        {
            DataTable aQueryResults = new DataTable();
            aQryParameters = (aQryParameters == null) ? new List<QueryParameter>() : aQryParameters;
            SqlDataAdapter da = new SqlDataAdapter();
            using (SqlConnection oDBConn = new SqlConnection(RafaiWFOrmConfig.Main_MSSQL_Conn))
            {
                oDBConn.Open();
                using (SqlCommand oSqlCommand = new SqlCommand(sSqlQry, oDBConn))
                {
                    try
                    {
                        oSqlCommand.CommandType = oType;
                        foreach (QueryParameter oSqlParm in aQryParameters) { oSqlCommand.Parameters.AddWithValue(oSqlParm.Name, oSqlParm.Value); }
                        SqlDataReader oSqlReader = oSqlCommand.ExecuteReader();
                        aQueryResults.Load(oSqlReader);
                        oSqlReader.Close();
                        oDBConn.Close();
                    }
                    catch (Exception ex)
                    {

                    }
                }
            }
            return aQueryResults;
        }


        //    public static DataSet getQueryResultDs(string sSqlQry, CommandType oType, List<QueryParameter> aQryParameters, byte nNoOfResults)
        //    {
        //        DataSet aQueryResults = new DataSet();
        //        aQryParameters = (aQryParameters == null) ? new List<QueryParameter>() : aQryParameters;
        //        SqlDataAdapter da = new SqlDataAdapter();
        //        using (SqlConnection oDBConn = new SqlConnection(ApiGlobals.apiSQLConnection))
        //        {
        //            oDBConn.Open();
        //            using (SqlCommand oSqlCommand = new SqlCommand(sSqlQry, oDBConn))
        //            {
        //                try
        //                {



        //                    oSqlCommand.CommandType = oType;
        //                    foreach (QueryParameter oSqlParm in aQryParameters) { oSqlCommand.Parameters.AddWithValue(oSqlParm.Name, oSqlParm.Value); }
        //                    // SqlDataReader oSqlReader = oSqlCommand.ExecuteReader();
        //                    SqlDataAdapter da1 = new SqlDataAdapter();
        //                    da1.SelectCommand = oSqlCommand;
        //                    da1.Fill(aQueryResults);
        //                    // aQueryResults.Loads(da1);
        //                    //oSqlReader.Close();
        //                    oDBConn.Close();
        //                }
        //                catch (Exception ex)
        //                {

        //                }
        //            }
        //        }
        //        return aQueryResults;
        //    }

    }

    }