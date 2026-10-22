// This file can be replaced during build by using the `fileReplacements` array.
// `ng build` replaces `environment.ts` with `environment.prod.ts`.
// The list of file replacements can be found in `angular.json`.

export const environment = {
  production: false,
  IsIntegrated:false, //false for fully angular

  CTS_JwfLrEntry_C                                    : 'JwfPages/jwfLrEntry_C.aspx',
  CTS_JwfLrEntry_NonGST                               : 'JwfPages/JwfLrEntry_NonGST.aspx',
  CTS_jwfCntrMst                                      : 'JwfPages/jwfCntrMst.aspx',
  CTS_New_vmaster_Migration                           : 'JwfPages/New_vmaster_Migration.aspx',
  CTS_tracking_lrNew                                  : 'NewPages/tracking/tracking_lrNew.aspx',
  CTS_New_credit_challen_head_arco                    : 'NewPages/challen_head/New_credit_challen_head_arco.aspx',
  CTS_New_TripClosing_Head_OKARAPRCEL                 : 'NewPages/challen_head/New_TripClosing_Head_OKARAPRCEL.aspx',
  CTS_New_DieselImport_challen_head                   : 'NewPages/challen_head/New_DieselImport_challen_head.aspx',
  CTS_frmLedger_data_prevent                          : 'Reports/frmLedger_data_prevent.aspx',
  CTS_Short_expence                                   : 'Newpages/ShortExcessHeadnew/ShortExcessNew.aspx',
  CTS_Bank_RECONCILIATION                             : 'NewPages/bank_reconciliation/RECONCILIATION.aspx',
  CTS_EwayBill_UpdateVehicle                          : 'NewPages/lhs_head/EAYBILLUPDATEVEHICLE.aspx',
  CTS_EwayBillDateWise_Report                         : 'NewPages/EwayBillExtention/Ewaybill_DateWise_Report.aspx',
  CTS_EwayBillExtension_log                           : 'NewPages/EwaybillExtension/EwaybillExtentionLog.aspx',
  CTS_DashBoard                                       : 'NewPages/Dashboard/DASHBOARDMAIN.aspx',
  CTS_AuditLog                                        : 'AuditLog/AuditLogData.aspx',
  CTS_New_ExemptedPartBLR                             : 'NewPages/lhs_head/New_ExemptedPartBLR.aspx',
  CTS_Lr_Branch_update                                : 'NewPages/lr_head/Lr_Branch_update.aspx',
  CTS_FrmExport                                       : 'EXPORT/FrmExport.aspx',
  CTS_Sticker_Printing                                : 'NewPages/RAFAIUtility/Sticker_Printing.aspx',
  CTS_New_Regular_Report                              : 'New_Report/New_Regular_Report.aspx',
  CTS_frmveh_profit                                   : 'NewPages/VehicleProfitability/frmveh_profit.aspx',
  CTS_LR_WISE_LAR_DETAILS                             : 'New_report/LR_WISE_LAR_DETAILS.aspx',
  CTS_Tally_Sales_Report                              : 'NewPages/TallyReports/Tally_Sales_Report.aspx',
  CTS_GST_REPORT_NEW                                  : 'New_Report/GST_REPORT_NEW.aspx',
  CTS_FrmTallyREPORTS                                 : 'New_report/FrmTallyREPORTS.aspx',
  CTS_ALL_PRINT_EXPORT_REPORTS                        : 'Reports/ALL_PRINT_EXPORT_REPORTS.aspx',
  CTS_DataCorrection                                  : 'NewPages/Defaultpages/Doc_Cancel/DataCorrection.aspx',
  CTS_frmRateEnquiry                                  : 'NewPages/Rate_Enquiry_Form/frmRateEnquiry.aspx',
  CTS_New_Pending_Reports                             : 'New_Report/New_Pending_Reports.aspx',
  CTS_New_HO_Reports                                  : 'New_Report/New_HO_Reports.aspx',
  CTS_NonGSTBookingRestrictedBranch                   : 'NewPages/Nongstbranchmaster/NonGSTBookingRestrictedBranch.aspx',
  CTS_LoadingSheetRpt                                 : 'new_report/LoadingSheetRpt.aspx?Rpt=LoadingSheetRpt_Auto?&Rdetails=MENU$Auto%20Loading%20Sheet$0$rdo$No%20Filter$',
  CTS_BHAVNAMAIL                                      : 'New_report/BHAVNAMAIL_REPORT.aspx',
  CTS_VEHICLE_TONNAGE                                 : '/New_report/VehicleTonnageReport.aspx',
  CTS_TALLYREPORTS                                    : '/NewPages/TallyReports/Tally_Sales_Report.aspx',

  JwfIndentEntry_BD                                   : '/JwfPages/JwfIndentEntry.aspx',
  JwfLrEntry_BD                                       : '/JwfPages/JwfLrEntry.aspx',
  jwfCntrMst_BD                                       : '/JwfPages/jwfCntrMst.aspx',
  New_vmaster_Migration_BD                            : '/JwfPages/New_vmaster_Migration.aspx',
  New_Regular_Report_BD                               : '/JwfPages/New_Regular_Report.aspx',
  New_HO_Reports_BD                                   : '/JwfPages/New_HO_Reports.aspx',
  New_Pending_Reports_BD                              : '/JwfPages/New_Pending_Reports.aspx',
  UploadNCloseEway_BD                                 : '/JwfPages/UploadNCloseEway.aspx',
  Consolidated_BD                                     :'/JwfPages/Consolidated.aspx',

  JwfIndentEntry_FTL                                  : '/FTL/JwfPages/JwfIndentEntry.aspx',
  JwfLrEntry_FTL                                      : '/FTL/JwfPages/JwfLrEntry.aspx',
  jwfCntrMst_FTL                                      : '/FTL/JwfPages/jwfCntrMst.aspx',
  New_vmaster_Migration_FTL                           : '/FTL/JwfPages/New_vmaster_Migration.aspx',
  SHREE_JwfLrEntryCustom1                             : 'JwfPages/JwfLrEntryCustom1.aspx',

  NCC_JwfLrEntry                                      : 'NCCGroup/JwfPages/jwfLrEntry.aspx',
  SME_JwfLrEntry                                      : 'JwfPages/JwfLrEntryCustom1.aspx'
  
};

/*
 * For easier debugging in development mode, you can import the following file
 * to ignore zone related error stack frames such as `zone.run`, `zoneDelegate.invokeTask`.
 *
 * This import should be commented out in production mode because it will have a negative impact
 * on performance if an error is thrown.
 */
// import 'zone.js/plugins/zone-error';  // Included with Angular CLI.
