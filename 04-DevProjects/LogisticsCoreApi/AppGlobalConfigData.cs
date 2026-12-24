using RafaiWFCore.CoreDesign;
using System;
using System.IO;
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
using LogisticsCoreApi.DomainDesign;
using ExtendedApiLogger;
using Microsoft.AspNetCore.Http;
using LogisticsCoreApi.DataServices.Reports;
using LogisticsCoreApi.DataServices.Domain;

namespace LogisticsCoreApi
{
    public class AppGlobalConfigData
    {
        public static string WEB_ROOT_FOLDER = "";
        public static string BASE_URL = "";
        public static string DOWNLOAD_FILES_FOLDER = @"\DownloadFiles";
        public static string Webtrans_Main_MSSQL_Conn = "";
        // Optional second database for the reconciliation module. When blank,
        // reconciliation uses Webtrans_Main_MSSQL_Conn (current behaviour).
        public static string Webtrans_Recon_MSSQL_Conn = "";
        public static string Webtrans_Recon_Label = "MAIN";
        public static Dictionary<string, string> APP_GLOBAL_CONFIG = new Dictionary<string, string>();
        public static Dictionary<string, LogisticSessionData> LogisticSessionData = new Dictionary<string, LogisticSessionData>();
        public static Dictionary<string, string> CATCHED_APP_VAR_DATA = new Dictionary<string, string>();
        public static string ConsolidateEwaybillApiUrl = "";
        public static string JWFApiUrl = "";
        public static MigrationDataModelStatus oMigrationDataModelStatus = GlobalDataAccess.getMigrationDataModelStatus();

        /* We need discussion for making component list and names in refined manner. Though we making decision that  
         * (a) LogisticsCoreApi.dll (this assembly) will contain domain oriented data services 
         * (b) RafaiWFCore.dll will contain framework or non domain oriented API data services    
        */
        public static List<Component> APP_COMPONENTS_LIST = new List<Component>()
        {
            new Component() { ComponentId = "SYS_COMBO_DIALOGS", ApiDataServiceClass = "RafaiWFCore.DataServices.ComboDialogs.ComboDialogsService", IsSystemComponent = true },
            new Component() { ComponentId = "APP_SERVICES", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Domain.AppDataService", Active = true },
            new Component() { ComponentId = "POC_COMPONENT", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.Poc.PocDataService" },
            new Component() { ComponentId = "LGT_GDM", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.Gdm.GdmDataService", Active = true },
            new Component() { ComponentId = "LGT_TEMPO_SHEET", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.TempoSheet.TsDataService", Active = false },
            new Component() { ComponentId = "LGT_LHS", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.Lhs.LhsDataService", Active = true },
            new Component() { ComponentId = "LGT_FLEET_LHS", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.FleetLhs.FleetLhsDataService", Active = true },
            new Component() { ComponentId = "LGT_CashMemo", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.CashMemo.CashMemoDataService", Active = true },
            new Component() { ComponentId = "LGT_DRS", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.DRS.DRSDataService", Active = true },
            new Component() { ComponentId = "LGT_SET", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.Settlement.SettlementDataService", Active = true },
            new Component() { ComponentId = "LGT_LAR", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.LAR.LARDataService", Active = true },
            new Component() { ComponentId = "LGT_PARK", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.ParkDispatch.ParkDispatchDataService", Active = true },
            new Component() { ComponentId = "LGT_TACTICAL_MASTERS", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.TacticalMasterDataService", Active = true },
            new Component() { ComponentId = "LGT_TOOLS", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Tools.ToolsDataService", Active = true },
            new Component() { ComponentId = "LGT_DASHBOARD", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Dashboards.DashboardDataService", Active = true },
            new Component() { ComponentId = "LGT_DASHBOARDS_ALL", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Dashboards.DashboardsCommonDataService", Active = true },
            new Component() { ComponentId = "LGT_DOCKETTAT", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.DocketTAT.DocketTATDataService", Active = true },
            new Component() { ComponentId = "LGT_DISTANCE", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.DistanceMaster.DistanceMasterDataService", Active = true },
            new Component() { ComponentId = "LGT_ROUTE", ApiDataServiceClass = " LogisticsCoreApi.DataServices.Transactions.Route.RouteDataService", Active = true },
            new Component() { ComponentId = "LGT_VEHICLETAT", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.VehicleTAT.VehiclemasterDataService", Active = true },

            new Component() { ComponentId = "LGT_TRANSACTION_DATE_LOCK", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.TransactionDateLock.TransactionDateLockDataService", Active = true },
            new Component() { ComponentId = "LGT_CREDIT", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.CreditInvoice.CreditInvoiceDataService", Active = true },
            new Component() { ComponentId = "LGT_SUBMISSION", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.Submission.SubmissionDataService", Active = true },
            new Component() { ComponentId = "LGT_BILLING", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.PendingForBilling.PendingForBillingDataService", Active = true },
            new Component() { ComponentId = "LGT_PRE_CNTR", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.PreContract.PreCntrDataService", Active = true },
            new Component() { ComponentId = "LGT_REPORT_BOOKING_REGISTER", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Reports.BookingRegister.BookingRegisterDataService", Active = true },

            new Component() { ComponentId = "LGT_ADDITIONALCHARGES", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.AdditionalCharges.AdditionalchargesDataService", Active = true },
            new Component() { ComponentId = "LGT_GRN", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.GRN.GRNDataService", Active = true },
            new Component() { ComponentId = "LGT_PURCHASE_ORDER", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.PurchaseOrder.PurchaseOrderDataService", Active = true },
            new Component() { ComponentId = "LGT_ASSET_REPAIR", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.AssetRepair.AssetRepairDataService", Active = true },
            new Component() { ComponentId = "LGT_ASSET_ALLOCATION", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.AssetAllocation.AssetAllocationDataServices", Active = true },
            new Component() { ComponentId = "LGT_ASSET_TRANSFER", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.AssetTransfer.AssetTransferDataServices", Active = true },
            new Component() { ComponentId = "LGT_Auth", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Auth.AuthDataService", Active = true },
            new Component() { ComponentId = "LGT_RECEIPT", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.BillReceipt.BillReceiptDataService", Active = true },
            new Component() { ComponentId = "LGT_REPAIR_RECEIVE", ApiDataServiceClass = " LogisticsCoreApi.DataServices.Transactions.RepairReceive.RepairReceiveDataService" , Active = true },
         new Component() { ComponentId = "LGT_PAYMENTRECEIPT_OLD", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.PaymentReceipt_old.PaymentReceiptDataService", Active = true },
             new Component() { ComponentId = "LGT_RECEIPT_OLD", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.BillReceipt_old.BillReceiptDataService", Active = true },

            new Component() { ComponentId = "LGT_LARC1", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.LARC1.LARC1DataService", Active = true },
            new Component() { ComponentId = "LGT_PAYMENTRECEIPT", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.PaymentReceipt.PaymentReceiptDataService", Active = true },
            new Component() { ComponentId = "LGT_PARTY_MASTER", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.PartyMaster.PartyMasterDataServices", Active = true },
            new Component() { ComponentId = "LGT_REPORTS_ALL", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Reports.ReportsDataService", Active = true },
            new Component() { ComponentId = "LGT_RECON_GST", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Reconciliation.GstReconciliationDataService", Active = true },
            new Component() { ComponentId = "LGT_RECON_TDS", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Reconciliation.TdsReconciliationDataService", Active = true },
            new Component() { ComponentId = "LGT_CREDITRECOVERY", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.CreditRecovery.CreditRecoveryDataService", Active = true },
            new Component() { ComponentId = "LGT_STOCKTRANSFER", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.StockTransfer.StockTransferDataService", Active = true },
            new Component() { ComponentId = "LGT_INDENT", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.Indent.IndentDataService", Active = true },
            new Component() { ComponentId = "LGT_LR", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.Lr.LrDataService", Active = true  },
            new Component() { ComponentId = "LGT_FIRSTMILE", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.Firstmile.FirstmileDataService", Active = true },
            new Component() { ComponentId = "LGT_RFQ", ApiDataServiceClass = " LogisticsCoreApi.DataServices.Transactions.RFQ.RFQDataService" , Active = true },
            new Component() { ComponentId = "LGT_VEHICLE", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.Vehicle.VehicleDataService", Active = true },
            new Component() { ComponentId = "LGT_BATTERY", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.Battery.BatteryDataService", Active = true },
            new Component() { ComponentId = "LGT_TYRE_INVENTORY", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.TyreInventory.TyreInventoryDataService", Active = true },
            new Component() { ComponentId = "LGT_HSN_MASTER", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.HsnMaster.HsnMasterDataService", Active = true },
            new Component() { ComponentId = "LGT_TOLL", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.TollTaxDetail.TollTaxDetailDataService", Active = true  },
            new Component() { ComponentId = "LGT_TRIP", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.TripClosing.TripClosingDataService", Active = true  },
            new Component() { ComponentId = "LGT_PODFWD", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.PodFwd.PodFwdDataService", Active = true  },
            new Component() { ComponentId = "LGT_BILLFWD", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.BillForwarding.BillFwdDataService", Active = true  },
            new Component() { ComponentId = "LGT_PODSUB", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.PodSubmission.PodSubmissionDataService", Active = true  },
            new Component() { ComponentId = "LGT_BILLSUB", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.BillSubmission.BillSubmissionDataService", Active = true  },
            new Component() { ComponentId = "LGT_EMPLOYEE", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.EmployeeMaster.EmployeeMasterDataService", Active = true },
            new Component() { ComponentId = "LGT_PURCHASE", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.PurchaseMaster.PurchaseMasterDataService", Active = true },
            new Component() { ComponentId = "LGT_PART", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.PartMaster.PartMastersDataService", Active = true },
            new Component() { ComponentId = "LGT_REGION", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.Region.RegionDataService", Active = true },
            new Component() { ComponentId = "LGT_CITYZONE", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.CityZone.CityZoneDataService", Active = true },
            new Component() { ComponentId = "LGT_FUEL", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.Fuel.FuelDataService", Active = true },
            new Component() { ComponentId = "LGT_PARTY_DIVISOR", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.PartyDivisor.PartyDivisorDataService", Active = true },
            new Component() { ComponentId = "LGT_FTLLHS", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.LHSFTL.LHSFTLDataService", Active = true },
            new Component() { ComponentId = "LGT_WorkOrder", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.WorkOrder.WorkOrderDataService", Active = true },
            new Component() { ComponentId = "LGT_JOBSUBTYPE", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.JobSubTypeMaster.JobSubTypeDataService", Active = true },
            new Component() { ComponentId = "LGT_SERVICESUBJOB", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.ServiceSubJobMaster.ServiceSubJobDataService", Active = true },
            new Component() { ComponentId = "LGT_ServiceEntry", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.ServiceEntry.ServiceEntryDataService", Active = true },
            new Component() { ComponentId = "LGT_Expense", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.Expense.ExpenseDataService", Active = true },
            new Component() { ComponentId = "LGT_RFQ_TRANS", ApiDataServiceClass = " LogisticsCoreApi.DataServices.Transactions.RFQ.RFQTransDataServices" , Active = true },
            new Component() { ComponentId = "LGT_SALESCONTRACT", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.SalesContract.SalesContractDataService", Active = true },
            new Component() { ComponentId = "LGT_USERROLE", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.ManageRole.UserRoleDataService", Active = true },
            new Component() { ComponentId = "LGT_USER", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.ManageUser.UserDataService", Active = true },
            new Component() { ComponentId = "LGT_CATEGORY", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.Category_Master.ItemCategoryDataService", Active = true },
            new Component() { ComponentId = "LGT_TDS", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.TDS.TDSDataService", Active = true },
            new Component() { ComponentId = "LGT_BRANCH_MASTER", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.BranchMaster.BranchMasterDataService", Active = true },
            new Component() { ComponentId = "LGT_TDS_NATURE", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.TDSNature.TDSNatureDataService", Active = true },
            new Component() { ComponentId = "LGT_MAIN_GROUP_MASTER", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.MainGroup.MainGroupDataService", Active = true },
            new Component() { ComponentId = "LGT_VOUCHER", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.Voucher.VoucherDataService", Active = true },
            new Component() { ComponentId = "LGT_LOADINGSHEET", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.LoadingSheet.LoadingSheetDataService", Active = true },
            new Component() { ComponentId = "LGT_CHARGE_TEMPLATE", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.ChargeTemplate.ChargeTemplateDataService", Active = true  },
            new Component() { ComponentId = "LGT_CHARGE_HEAD", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.ChargeHead.ChargeHeadDataServices", Active = true  },
            new Component() { ComponentId = "LGT_VEHICALTYPE", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.VehicalTypeMaster.VehicalTypeDataService", Active = true },
            new Component() { ComponentId = "LGT_BRVASULI", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.BranchVasuli.BranchVasuliDataService", Active = true  },
            new Component() { ComponentId = "LGT_COSTCENTER", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.CostCenter.CostCenterMasterDataService", Active = true },
            new Component() { ComponentId = "LGT_COSTCATEGORY", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.CostCategory.CoatCategoryDataService", Active = true },
            new Component() { ComponentId = "LGT_PURCHASECONTRACT", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.PurchaseContract.PurchaseContractDataService", Active = true },
            new Component() { ComponentId = "LGT_FRANCHISECONTRACT", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.FranchiseContract.FranchiseContractDataService", Active = true },
            // new Component() { ComponentId = "LGT_VENDOR", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.VendorMaster", Active = true },
            new Component() { ComponentId = "LGT_JobCard", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.JobCard.JobCardDataService", Active = true },
            new Component() { ComponentId = "LGT_TASK_MASTER", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.TaskMaster.TaskMasterDataService", Active = true },
            new Component() { ComponentId = "LGT_LEDGERS", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.Ledgers.LedgersDataService", Active = true },
            new Component() { ComponentId = "LGT_TRIP_CATEGORY", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.TripCategory.TripCategoryDataService", Active = true },
            new Component() { ComponentId = "LGT_CITY_MASTER", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.City.CityDataService", Active = true },
            new Component() { ComponentId = "LGT_VENDOR", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.VendorMaster.VendorDataService", Active = true  },
            //new Component() { ComponentId = "LGT_LOADINGSHEET", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.LoadingSheet.LoadingSheetDataService", Active = true },
            //new Component() { ComponentId = "LGT_TASK_MASTER", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.TaskMaster.TaskMasterDataService", Active = true },
            new Component() { ComponentId = "LGT_APP_VARIABLE", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.AppVariable.AppVariableDataService", Active = true  },
            new Component() { ComponentId = "LGT_REASON_MASTER", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.ReasonMaster.ReasonMasterDataService", Active = true  },
            new Component() { ComponentId = "LGT_STATIONRY_MASTER", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.StationryMaster.StationryMasterDataService", Active = true  },
            new Component() { ComponentId = "LGT_Requisition", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.PartRequisition.PartRequisitionDataService", Active = true },
            new Component() { ComponentId = "LGT_AUXILIARYBILL", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.AuxiliaryBill.AuxiliaryBillDataService", Active = true },
            new Component() { ComponentId = "LGT_AREA_MASTER", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.Area.AreaDataService", Active = true },
            new Component() { ComponentId = "LGT_POD_ENTRY", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.PODEntry.PODEntryDataService", Active = true  },
            new Component() { ComponentId = "LGT_TRANSHIPMENT_ROUTE", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.TranshipmentRoute.TranshipmentRouteDataService", Active = true  },
            new Component() { ComponentId = "LGT_MATHADI_CONTRACT", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.MathadiContract.MathadiContractDataService", Active = true  },
            new Component() { ComponentId = "LGT_OTCINWARD", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.OTCInward.OTCInwardDataService", Active = true },
            new Component() { ComponentId = "LGT_REPORT_MANAGER", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.ReportManager.ReportManagerDataService", Active = true  },
            new Component() { ComponentId = "LGT_MATHADI_ENTRY", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.MathadiEntry.MathadiEntryDataService", Active = true  },
            new Component() { ComponentId = "LGT_COMPONENT_MASTER", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.ComponentMaster.ComponentMasterDataService", Active = true  },
            new Component() { ComponentId = "LGT_LOCAL_ROUTE", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.LocalRoute.LocalRouteDataService", Active = true  },
            new Component() { ComponentId = "LGT_CONTAINER_OFFLOADING", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.ContainerOffloading.ContainerOffloadingDataService", Active = true  },
            new Component() { ComponentId = "LGT_TYRELAYOUT", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.TyreLayout.TyreLayoutDataService", Active = true },
            new Component() { ComponentId = "LGT_MANAGE_VEHICLE_TYRE", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.TyreLayout.ManageVehicleTyreDataService", Active = true },
             new Component() { ComponentId = "LGT_PRINT", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Printing.PrintConfigurationDataService", Active = true },
            new Component() { ComponentId = "LGT_UI_FIELD_CONFIGURATION", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Masters.UiFieldConfiguration.UiFieldConfigurationDataService", Active = true  },

            new Component() { ComponentId = "LGT_LHSRATE", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Transactions.LhsRate.LhsRateDataService", Active = true },

            // AI platform: one component for all AI features (config + chat). See docs/ai-platform-contract.md.
            new Component() { ComponentId = "LGT_AI", ApiDataServiceClass = "LogisticsCoreApi.DataServices.Ai.AiDataService", Active = true },

        };


        public static Dictionary<string, UiApiService> UI_API_SERVICE_CACHE = new Dictionary<string, UiApiService>();
        public static Dictionary<string, IntegrationApiService> INTEGRATION_API_SERVICE_CACHE = new Dictionary<string, IntegrationApiService>();
        public static Dictionary<string, BulkApiService> BULK_API_SERVICE_CACHE = new Dictionary<string, BulkApiService>();

        public static void applicationStartInfo(Dictionary<string, string> oAppStartInfo)
        {
            ApiLogService.writeApiLog(LogType.Debug, "Application start info ", "Got Key / Value settings as: ");
            foreach (KeyValuePair<string, string> oKeyValuePair in oAppStartInfo)
            {
                ApiLogService.writeApiLog(LogType.Debug, oKeyValuePair.Key, oKeyValuePair.Value);
            }
        }

        /* Configuration setting method here in API DLL - it is called from UI web project's program.cs app startup code */
        public static void initializeAppGlobalConfigurations(string sAppWebRootPath, ConfigurationManager oConfiguration)
        {
            WEB_ROOT_FOLDER = sAppWebRootPath;
            string sApiLogPath = oConfiguration["ApiLogPath"];
            ApiLogService.sApiLogPath = (sApiLogPath != null) ? sApiLogPath : (sAppWebRootPath + "\\ApiLog");
            ExtendedApiLogService.sExtendedApiLogPath = ApiLogService.sApiLogPath;

            createApplicationFolders(sAppWebRootPath, ExtendedApiLogService.sExtendedApiLogPath);

            Webtrans_Main_MSSQL_Conn = oConfiguration["Webtrans_Main_MSSQL_Conn"];
            RafaiWFOrmConfig.Main_MSSQL_Conn = Webtrans_Main_MSSQL_Conn;

            Webtrans_Recon_MSSQL_Conn = oConfiguration["Webtrans_Recon_MSSQL_Conn"];
            if (string.IsNullOrWhiteSpace(Webtrans_Recon_MSSQL_Conn))
                Webtrans_Recon_MSSQL_Conn = Webtrans_Main_MSSQL_Conn;
            Webtrans_Recon_Label = oConfiguration["Webtrans_Recon_Label"];
            if (string.IsNullOrWhiteSpace(Webtrans_Recon_Label))
                Webtrans_Recon_Label = "MAIN";
            ConsolidateEwaybillApiUrl = oConfiguration["ConsolidateEwaybillApiUrl"];
            JWFApiUrl = oConfiguration["JWFApiUrl"];

            ApiLogService.writeApiLog(LogType.Debug, "testing API path", ConsolidateEwaybillApiUrl);

            initializeUiDataServicesCache();
            ReportsDataService.initializeReportClassCache();
        }

        private static void createApplicationFolders(string sAppWebRootPath, string sAppApiLogPath)
        {
            string sDownLoadPath = sAppWebRootPath + @"\DownloadFiles";
            DirectoryInfo oDirectoryInfo;

            if (!Directory.Exists(sAppApiLogPath))
            {
                oDirectoryInfo = Directory.CreateDirectory(sAppApiLogPath);
                ApiLogService.writeApiLog(LogType.Debug, "createApplicationFolders() 01", String.Format("Api Log files subdirectory is created {0}", sAppApiLogPath));
            }

            if (!Directory.Exists(sDownLoadPath))
            {
                oDirectoryInfo = Directory.CreateDirectory(sDownLoadPath);
                ApiLogService.writeApiLog(LogType.Debug, "createApplicationFolders() 02", String.Format("Download files subdirectory is created {0}", sDownLoadPath));
            }
            DOWNLOAD_FILES_FOLDER = sDownLoadPath;    // Set global value to be used by doman utility routine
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
