const runtimeConfigKeys = [
  'CTS_JwfLrEntry_C',
  'CTS_JwfLrEntry_NonGST',
  'CTS_jwfCntrMst',
  'CTS_New_vmaster_Migration',
  'CTS_tracking_lrNew',
  'CTS_New_credit_challen_head_arco',
  'CTS_New_TripClosing_Head_OKARAPRCEL',
  'CTS_New_DieselImport_challen_head',
  'CTS_frmLedger_data_prevent',
  'CTS_Short_expence',
  'CTS_Bank_RECONCILIATION',
  'CTS_EwayBill_UpdateVehicle',
  'CTS_EwayBillDateWise_Report',
  'CTS_EwayBillExtension_log',
  'CTS_DashBoard',
  'CTS_AuditLog',
  'CTS_New_ExemptedPartBLR',
  'CTS_Lr_Branch_update',
  'CTS_FrmExport',
  'CTS_Sticker_Printing',
  'CTS_New_Regular_Report',
  'CTS_frmveh_profit',
  'CTS_LR_WISE_LAR_DETAILS',
  'CTS_Tally_Sales_Report',
  'CTS_GST_REPORT_NEW',
  'CTS_FrmTallyREPORTS',
  'CTS_ALL_PRINT_EXPORT_REPORTS',
  'CTS_DataCorrection',
  'CTS_frmRateEnquiry',
  'CTS_New_Pending_Reports',
  'CTS_New_HO_Reports',
  'CTS_NonGSTBookingRestrictedBranch',
  'CTS_LoadingSheetRpt',
  'CTS_BHAVNAMAIL',
  'CTS_VEHICLE_TONNAGE',
  'CTS_TALLYREPORTS',
  'JwfIndentEntry_BD',
  'JwfLrEntry_BD',
  'jwfCntrMst_BD',
  'New_vmaster_Migration_BD',
  'New_Regular_Report_BD',
  'New_HO_Reports_BD',
  'New_Pending_Reports_BD',
  'UploadNCloseEway_BD',
  'Consolidated_BD',
  'JwfIndentEntry_FTL',
  'JwfLrEntry_FTL',
  'jwfCntrMst_FTL',
  'New_vmaster_Migration_FTL',
  'SHREE_JwfLrEntryCustom1',
  'NCC_JwfLrEntry',
  'SME_JwfLrEntry',
] as const;

export type RuntimeConfig = Record<(typeof runtimeConfigKeys)[number], string>;

declare global {
  interface Window {
    webtransRuntimeConfig?: RuntimeConfig;
  }
}

export let runtimeConfig: RuntimeConfig;

export function loadRuntimeConfig(production: boolean): Promise<void> {
  const configName = production ? 'runtime-config.prod.js' : 'runtime-config.local.js';
  const configUrl = new URL(`runtime-config/${configName}`, document.baseURI);
  configUrl.searchParams.set('_', String(Date.now()));

  return new Promise((resolve, reject) => {
    const script = document.createElement('script');
    script.src = configUrl.toString();
    script.onload = () => {
      const config = window.webtransRuntimeConfig;
      if (!config) {
        reject(new Error(`Runtime config did not initialize: ${configName}`));
        return;
      }

      const invalidKey = runtimeConfigKeys.find((key) => typeof config[key] !== 'string');
      if (invalidKey) {
        reject(new Error(`Runtime config is missing a string value for "${invalidKey}"`));
        return;
      }

      runtimeConfig = config;
      resolve();
    };
    script.onerror = () => reject(new Error(`Unable to load runtime config: ${configUrl}`));
    document.head.appendChild(script);
  });
}
