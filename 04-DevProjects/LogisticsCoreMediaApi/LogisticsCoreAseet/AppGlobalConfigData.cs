using RafaiWFCore.CoreDesign;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Reflection;
using System.Text;
using System.Threading.Tasks;
using RafaiWFCore.ApiLogger;
using RafaiWFCore.BaseDataServices;
using Microsoft.Extensions.Configuration;
using RafaiWFOrm;
using RafaiWFOrm.RafaiWFOrm.Configuration;
using LogisticsCoreAseet.DomainDesign;


namespace LogisticsCoreAseet
{
    public class AppGlobalConfigData
    {
        public static string WEB_ROOT_FOLDER = "";
        public static string Webtrans_Main_MSSQL_Conn = "";
        public static Dictionary<string, string> APP_GLOBAL_CONFIG = new Dictionary<string, string>();
        public static Dictionary<string, LogisticSessionData> LogisticSessionData = new Dictionary<string, LogisticSessionData>();
        public static Dictionary<string, string> CATCHED_APP_VAR_DATA = new Dictionary<string, string>();

        /* We need discussion for making component list and names in refined manner. Though we making decision that  
         * (a) LogisticsCoreApi.dll (this assembly) will contain domain oriented data services 
         * (b) RafaiWFCore.dll will contain framework or non domain oriented API data services 
        */
        public static List<Component> APP_COMPONENTS_LIST = new List<Component>()
        {
            new Component() { ComponentId = "SYS_COMBO_DIALOGS", ApiDataServiceClass = "RafaiWFCore.DataServices.ComboDialogs.ComboDialogsService", IsSystemComponent = true },
            new Component() { ComponentId = "APP_SERVICES", ApiDataServiceClass = "LogisticsCoreAseet.DataServices.Domain.AppDataService", Active = true },
            new Component() { ComponentId = "LGT_MEDIA", ApiDataServiceClass = "LogisticsCoreAseet.DataServices.Transactions.MEDIA.MEDIADataService", Active = true },
              new Component() { ComponentId = "LGT_POD", ApiDataServiceClass = "LogisticsCoreAseet.DataServices.Transactions.POD.PODDataService", Active = true },

        };

        public static Dictionary<string, UiApiService> UI_API_SERVICE_CACHE = new Dictionary<string, UiApiService>();
        public static Dictionary<string, IntegrationApiService> INTEGRATION_API_SERVICE_CACHE = new Dictionary<string, IntegrationApiService>();
        public static Dictionary<string, BulkApiService> BULK_API_SERVICE_CACHE = new Dictionary<string, BulkApiService>();

        /* Configuration setting method here in API DLL - it is called from UI web project's program.cs app startup code */
        public static void initializeAppGlobalConfigurations(string sAppWebRootPath, ConfigurationManager oConfiguration)
        {
            WEB_ROOT_FOLDER = sAppWebRootPath;
            string sApiLogPath = oConfiguration["ApiLogPath"];
            ApiLogService.sApiLogPath = (sApiLogPath != null) ? sApiLogPath : (sAppWebRootPath + "\\ApiLog");
            Webtrans_Main_MSSQL_Conn = oConfiguration["Webtrans_Main_MSSQL_Conn"];
            ConfigKey.LARIMGPATH= oConfiguration["LARIMGPATH"];
            ConfigKey.PODIMGPATH= oConfiguration["PODIMGPATH"];
            RafaiWFOrmConfig.Main_MSSQL_Conn = Webtrans_Main_MSSQL_Conn;

            initializeUiDataServicesCache();
        }

        private static void initializeUiDataServicesCache()
        {
            Type? oType = null;
            ConstructorInfo? oConstructor = null;
            object? oClassObject = null;
            MethodInfo? oServiceMethodInfo = null;
            List<Component> aComponentList = getComponentListFromDatabase();

            foreach (Component oComponent in aComponentList)
            {
                UiApiService oUiApiService = new UiApiService();

                if (oComponent.Active)
                {
                    oType = (oComponent.IsSystemComponent)
                        ? (CoreDesign.getCoreDesignAssembly()).GetType(oComponent.ApiDataServiceClass)
                        : Type.GetType(oComponent.ApiDataServiceClass);

                    if (oType != null)
                    {
                        oConstructor = oType.GetConstructor(Type.EmptyTypes);
                        oClassObject = oConstructor.Invoke(new object[] { });
                        oServiceMethodInfo = oType.GetMethod("invokeDataService");

                        oUiApiService.UiServiceObject = oClassObject;
                        oUiApiService.UiServiceMethod = oServiceMethodInfo;
                        UI_API_SERVICE_CACHE.Add(oComponent.ComponentId, oUiApiService);
                    }
                }
            }
            ApiLogService.writeApiLog(LogType.Debug, "initializeUiDataServicesCache()", UI_API_SERVICE_CACHE.ToArray().Length.ToString());
        }

        /* Wrapper function to hide location of list as later we will move component list to DB 
        * as of now return from local from code file 
        */
        private static List<Component> getComponentListFromDatabase()
        {
            return APP_COMPONENTS_LIST;
        }
    }
}
