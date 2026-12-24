import {
  APP_INITIALIZER,
  NgModule,
  NO_ERRORS_SCHEMA,
  CUSTOM_ELEMENTS_SCHEMA,
} from '@angular/core';
import { BrowserModule } from '@angular/platform-browser';
import { AppComponent } from './app.component';
import { AppRoutingModule } from './app-routing.module';
import { RouterModule } from '@angular/router';
import { LoginComponent } from './Auth/Login/login.component';
import { FormsModule } from '@angular/forms';
import { DataTablesModule } from 'angular-datatables';
import { HttpClientModule } from '@angular/common/http';
import {
  MatDialogModule,
  MAT_DIALOG_DEFAULT_OPTIONS,
} from '@angular/material/dialog';
import { NonDeletedRecordsFilter } from './framework/core/nondeletedrecords.pipe';
import { ModalDialogComponent } from './framework/dialogs/modal-dialog.component';
import { ErrorComponent } from './Components/error/error.component';
import { BrowserAnimationsModule } from '@angular/platform-browser/animations';
import { PocComponent } from './domain/poc/poc.component';
import { GdmentryComponent } from './domain/transactions/gdm/gdmentry/gdmentry.component';
import { GdmviewlistComponent } from './domain/transactions/gdm/gdmviewlist/gdmviewlist.component';
import { LhsentryComponent } from './domain/transactions/lhs/lhsentry/lhsentry.component';
import { LhsviewlistComponent } from './domain/transactions/lhs/lhsviewlist/lhsviewlist.component';
import { CashMemoEntryComponent } from './domain/transactions/CashMemo/CashMemoEntry/CashMemoEntry.component';
import { CashMemoListComponent } from './domain/transactions/CashMemo/CashMemoList/CashMemoList.component';
import { SettlementEntryComponent } from './domain/transactions/Settlement/SettlementEntry/SettlementEntry.component';
import { SettlementListComponent } from './domain/transactions/Settlement/SettlementList/SettlementList.component';
import { DRSListComponent } from './domain/transactions/Drs/DrsList/DrsList.component';
import { DrsEntryComponent } from './domain/transactions/Drs/DrsEntry/DrsEntry.component';
import { DrsentrycommonComponent } from './domain/transactions/Drs/DrsEntry/drsentrycommon.component';
import { ParkDispatchComponent } from './domain/transactions/park-dispatch/park-dispatch.component';
import { LAREntryComponent } from './domain/transactions/LAR/LarEntry/LarEntry.component';
import { LarListComponent } from './domain/transactions/LAR/lar-list/lar-list.component';
import {
  slideAnimation,
  slideAnimation1,
} from './domain/transactions/LAR/LarEntry/slide.animation';
import { animation } from '@angular/animations';
import { AgGridModule, AgGridAngular } from 'ag-grid-angular';
import { PocoComponent } from './domain/poco/poco.component';
import { DashboardComponent } from './domain/dashboards/dashboard/dashboard.component';
import { MystockComponent } from './domain/dashboards/mystock/mystock.component';
import { FooterbarComponent } from './footerbar/footerbar.component';
import { OutstandingreceivableComponent } from './domain/dashboards/outstandingreceivable/outstandingreceivable.component';
import { LedgerbookComponent } from './domain/reports/ledgerbook/ledgerbook.component';
import { DistanceentryComponent } from './domain/Master/distance/distanceentry/distanceentry.component';
import { DistanceviewlistComponent } from './domain/Master/distance/distanceviewlist/distanceviewlist.component';
import { CreditInvoiceEntryComponent } from './domain/transactions/CreditInvoice/CreditInvoiceEntry/CreditInvoiceEntry.component';
import { CreditInvoiceListComponent } from './domain/transactions/CreditInvoice/CreditInvoiceList/CreditInvoiceList.component';
import { PendingForBillEntryComponent } from './domain/transactions/PendingForBill/PendingForBillEntry/PendingForBillEntry.component';
import { SubmissionListComponent } from './domain/transactions/Submission/SubmissionList/SubmissionList.component';
import { SubmissionEntryComponent } from './domain/transactions/Submission/SubmissionEntry/SubmissionEntry.component';
import { PreContractEntryComponent } from './domain/transactions/contract/pre-contract-entry/pre-contract-entry.component';
import { IndexComponent } from './index/index.component';
import { PreContractViewListComponent } from './domain/transactions/contract/pre-contract-view-list/pre-contract-view-list.component';
import { BookingregisterComponent } from './domain/reports/bookingregister/bookingregister.component';
import { profileComponent } from './Auth/Profile/profile.component';
import { AdditionalChargesListComponent } from './domain/transactions/AdditionalCharges/additional-charges-list/additional-charges-list.component';
import { AdditionalChargesEntryComponent } from './domain/transactions/AdditionalCharges/additional-charges-entry/additional-charges-entry.component';
import { ReceiptviewlistComponent } from './domain/transactions/Receipt/receiptviewlist/receiptviewlist.component';
import { ReceiptentryComponent } from './domain/transactions/Receipt/receiptentry/receiptentry.component';
import { PurchaseOrderViewListComponent } from './domain/transactions/PurchaseOrder/purchase-orderViewList/purchase-orderViewList.component';
import { PurchaseOrderComponent } from './domain/transactions/PurchaseOrder/purchase-orderEntry/purchase-orderEntry.component';
import { GRNviewlistComponent } from './domain/transactions/GRN/GRNViewlist/grnviewlist.component';
import { GRNentryComponent } from './domain/transactions/GRN/GRNEntry/grnentry.component';
import { AssetTransferViewlistComponent } from './domain/transactions/AssetTransfer/asset-transfer-viewlist/asset-transfer-viewlist.component';
import { AssetTransferEntryComponent } from './domain/transactions/AssetTransfer/asset-transfer-entry/asset-transfer-entry.component';
import { AssetAllocationViewlistComponent } from './domain/transactions/AssetAllocation/asset-allocation-viewlist/asset-allocation-viewlist.component';
import { AssetAllocationEntryComponent } from './domain/transactions/AssetAllocation/asset-allocation-entry/asset-allocation-entry.component';
import { HomeComponent } from './domain/home/home.component';
import { DomainComponent } from './domain/domain.component';
import { VechileTatComponent } from './domain/Master/vechileTatViewList/vechile-tat.component';
import { VechiletatentryComponent } from './domain/Master/vechiletatentry/vechiletatentry.component';
import { DockettatviewlistComponent } from './domain/Master/dockettatviewlist/dockettatviewlist.component';
import { DocketTATComponent } from './domain/Master/DocketTatEntry/docket-tat.component';
import { VehiclelistComponent } from './domain/Master/Vehicle/vehiclelist/vehiclelist.component';
import { VehicleentryComponent } from './domain/Master/Vehicle/vehicleentry/vehicleentry.component';
import { authComponent } from './Auth/auth.component';
import { TopbarComponent } from './Menu/topbar/topbar.component';
import { AssetRepairViewListComponent } from './domain/transactions/AssetRepair/asset-repair-view-list/asset-repair-view-list.component';
import { AssetRepairEntryComponent } from './domain/transactions/AssetRepair/asset-repair-entry/asset-repair-entry.component';
import { RouteListComponent } from './domain/Master/route/route-list/route-list.component';
import { RouteEntryComponent } from './domain/Master/route/route-entry/route-entry.component';
import { NewdashboardComponent } from './domain/Dashboardnew/newdashboard/newdashboard.component';
import { PendingforarrivalComponent } from './domain/Dashboardnew/pendingforarrival/pendingforarrival.component';
import { PendingfordeliveryComponent } from './domain/Dashboardnew/pendingfordelivery/pendingfordelivery.component';
import { PendingforlastmileComponent } from './domain/Dashboardnew/pendingforlastmile/pendingforlastmile.component';
import { PendingforlrComponent } from './domain/Dashboardnew/pendingforlr/pendingforlr.component';
import { PendingformanifestComponent } from './domain/Dashboardnew/pendingformanifest/pendingformanifest.component';
import { PendingforpodComponent } from './domain/Dashboardnew/pendingforpod/pendingforpod.component';
import { PendingpickupComponent } from './domain/Dashboardnew/pendingpickup/pendingpickup.component';
import { PendingpickupcompleteComponent } from './domain/Dashboardnew/pendingpickupcomplete/pendingpickupcomplete.component';
import { RepairReceiveEntryComponent } from './domain/transactions/RepairReceive/repair-receive-entry/repair-receive-entry.component';
import { RepairReceiveViewListComponent } from './domain/transactions/RepairReceive/repair-receive-view-list/repair-receive-view-list.component';
import { PoduploadComponent } from './domain/transactions/podupload/podupload.component';
import { MimeViewerComponent } from './Components/mime-viewer/mime-viewer.component';
import { PaymentreceiptentryComponent } from './domain/transactions/PaymentReceipt/paymentreceiptentry/paymentreceiptentry.component';
import { PaymentreceiptviewlistComponent } from './domain/transactions/PaymentReceipt/paymentreceiptviewlist/paymentreceiptviewlist.component';
import { RFQEntryComponent } from './domain/transactions/RFQ/rfq-entry/rfq-entry.component';
import { RFQListComponent } from './domain/transactions/RFQ/rfq-list/rfq-list.component';
import { RFQTransEntryComponent } from './domain/transactions/RFQ/rfq-trans-entry/rfq-trans-entry.component';
import { TripreportComponent } from './domain/reports/Tripreport/tripreport/tripreport.component';
import { PendingtripComponent } from './domain/reports/DocketPendingTrip/pendingtrip/pendingtrip.component';
import { PartyentryComponent } from './domain/Master/Party/partyentry/partyentry.component';
import { PartylistComponent } from './domain/Master/Party/partylist/partylist.component';
import { CaperdashboardComponent } from './domain/Caperdashboard/caperdashboard/caperdashboard.component';
import { TripnotcreatedComponent } from './domain/Caperdashboard/tripnotcreated/tripnotcreated.component';
import { InitiatedComponent } from './domain/Caperdashboard/initiated/initiated.component';
import { Awaitinglevel1Component } from './domain/Caperdashboard/awaitinglevel1/awaitinglevel1.component';
import { Awaitinglevel2Component } from './domain/Caperdashboard/awaitinglevel2/awaitinglevel2.component';
import { Returnl1Component } from './domain/Caperdashboard/returnl1/returnl1.component';
import { Returnl2Component } from './domain/Caperdashboard/returnl2/returnl2.component';
import { Larviewlistc1Component } from './domain/transactions/LAR_C1/larviewlistc1/larviewlistc1.component';
import { Larentryc1Component } from './domain/transactions/LAR_C1/larentryc1/larentryc1.component';
import { PendingforunloadingComponent } from './domain/Caperdashboard/Pendingforunloading/pendingforunloading/pendingforunloading.component';
import { LarentrycaperComponent } from './domain/transactions/LAR_Caper/larentrycaper/larentrycaper.component';
import { LarviewlistcaperComponent } from './domain/transactions/LAR_Caper/larviewlistcaper/larviewlistcaper.component';
import { ServicedashboardComponent } from './domain/reports/ServiceDashboard/servicedashboard/servicedashboard.component';

import { GdmsummaryComponent } from './domain/reports/gdmsummary/gdmsummary.component';
import { CreditrecoverylistComponent } from './domain/transactions/CreditRecovery/creditrecoverylist/creditrecoverylist.component';
import { CreditrecoveryentryComponent } from './domain/transactions/CreditRecovery/creditrecoveryentry/creditrecoveryentry.component';
import { LhsprintComponent } from './Components/Lhs-print/lhsprint/lhsprint.component';
import { IndentComponent } from './domain/transactions/Indent/indent-entry/indent.component';
import { IndentlistComponent } from './domain/transactions/Indent/indentlist/indentlist.component';
import { StocksummaryComponent } from './domain/reports/stocksummary/stocksummary/stocksummary.component';
import { FuelentryComponent } from './domain/Master/Fuel/fuelentry/fuelentry.component';
import { FuellistComponent } from './domain/Master/Fuel/fuellist/fuellist.component';
import { StockuploadComponent } from './domain/Upload/stockupload/stockupload.component';
import { PartydivisorviewlistComponent } from './domain/Master/PartyDivisor/partydivisorviewlist/partydivisorviewlist.component';
import { PartydivisorentryComponent } from './domain/Master/PartyDivisor/partydivisorentry/partydivisorentry.component';
import { FirstMileListComponent } from './domain/transactions/FirstMile/first-mile-list/first-mile-list.component';
import { FirstMileEntryComponent } from './domain/transactions/FirstMile/first-mile-entry/first-mile-entry.component';
import { FirstmilecommonComponent } from './domain/transactions/FirstMile/firstmilecommon/firstmilecommon.component';
import { ConsignmentEntryComponent } from './domain/transactions/CN/consignment-entry/consignment-entry.component';
import { ConsignmentListComponent } from './domain/transactions/CN/consignment-list/consignment-list.component';
import { SalescontractentryComponent } from './domain/transactions/SalesContract/salescontractentry/salescontractentry.component';
import { SalescontractlistComponent } from './domain/transactions/SalesContract/salescontractlist/salescontractlist.component';
import { PartyentryshortComponent } from './domain/Master/Party/partyentryshort/partyentryshort.component';
import { CsapprovalscreenComponent } from './domain/transactions/CSApproval/csapprovalscreen/csapprovalscreen.component';
import { DriverlistComponent } from './domain/Master/driver/driverlist/driverlist.component';
import { DriverentryComponent } from './domain/Master/driver/driverentry/driverentry.component';
import { ExpenseEntryComponent } from './domain/transactions/ExpenseEntry/expense-entry/expense-entry.component';
import { ExpenseListComponent } from './domain/transactions/ExpenseEntry/expense-list/expense-list.component';
import { FleetLhsentryComponent } from './domain/transactions/lhs/lhsfleetentry/fleetlhsentry.component';
import { FtllhsentryComponent } from './domain/transactions/FtlLhs/ftllhsentry/ftllhsentry.component';
import { FtllhsviewlistComponent } from './domain/transactions/FtlLhs/ftllhsviewlist/ftllhsviewlist.component';
import { BookingregistercustomComponent } from './domain/reports/bookingregister/bookingregistercustom.component';
import { LrtransactionhistoryComponent } from './domain/reports/lrtransactionhistory/lrtransactionhistory.component';
import { TyreInventoryEntryComponent } from './domain/transactions/TyreInventory/tyre-inventory-entry/tyre-inventory-entry.component';
import { TyreInventoryListComponent } from './domain/transactions/TyreInventory/tyre-inventory-list/tyre-inventory-list.component';
import { WorkOrderEntryComponent } from './domain/transactions/WorkOrder/work-order-entry/work-order-entry.component';
import { WorkOrderListComponent } from './domain/transactions/WorkOrder/work-order-list/work-order-list.component';
import { JobSubTypeEntryComponent } from './domain/Master/JobSubType/job-sub-type-entry/job-sub-type-entry.component';
import { ServicesubJobEntryComponent } from './domain/Master/ServicesubJobs/servicesub-job-entry/servicesub-job-entry.component';
import { ServiceEntryComponent } from './domain/transactions/ServiceEntry/service-entry/service-entry.component';
import { ServiceEntryListComponent } from './domain/transactions/ServiceEntry/service-entry-list/service-entry-list.component';
import { StocktransferentryComponent } from './domain/transactions/StockTransfer/stocktransferentry/stocktransferentry.component';
import { StocktransferviewlistComponent } from './domain/transactions/StockTransfer/stocktransferviewlist/stocktransferviewlist.component';
import { SidebarComponent } from './Menu/sidebar/sidebar.component';
import { HsnmasterentryComponent } from './domain/Master/Hsn Master/hsnmasterentry/hsnmasterentry.component';
import { HsnmasterlistComponent } from './domain/Master/Hsn Master/hsnmasterlist/hsnmasterlist.component';
import { BatteryEntryComponent } from './domain/transactions/Battery/battery-entry/battery-entry.component';
import { BatteryListComponent } from './domain/transactions/Battery/battery-list/battery-list.component';
import { PodReceivingentryComponent } from './domain/transactions/PodReceiving/pod-receivingentry/pod-receivingentry.component';
import { PodreceivinglistComponent } from './domain/transactions/PodReceiving/podreceivinglist/podreceivinglist.component';
import { PodforwardingentryComponent } from './domain/transactions/PodForwading/podforwardingentry/podforwardingentry.component';
import { PodforwardinglistComponent } from './domain/transactions/PodForwading/podforwardinglist/podforwardinglist.component';
import { TolltaxdetailentryComponent } from './domain/transactions/TolltaxDetail/tolltax-detail-entry/tolltax-detail-entry.component';
import { TolltaxdetaillistComponent } from './domain/transactions/TolltaxDetail/tolltax-detail-list/tolltax-detail-list.component';
import { TripClosingentryComponent } from './domain/transactions/TripClosing/trip-closing-entry/trip-closing-entry.component';
import { TripClosinglistComponent } from './domain/transactions/TripClosing/trip-closing-list/trip-closing-list.component';
import { TripPrintComponent } from './domain/transactions/TripClosing/trip-print/trip-print.component';
import { BillforwardingentryComponent } from './domain/transactions/BillForwarding/billforwardingentry/billforwardingentry.component';
import { BillforwardinglistComponent } from './domain/transactions/BillForwarding/billforwardinglist/billforwardinglist.component';
import { BillreceivingentryComponent } from './domain/transactions/BillReceiving/billreceivingentry/billreceivingentry.component';
import { BillreceivinglistComponent } from './domain/transactions/BillReceiving/billreceivinglist/billreceivinglist.component';
import { BillsubmissionentryComponent } from './domain/transactions/BillSubmission/billsubmissionentry/billsubmissionentry.component';
import { BillsubmissionlistComponent } from './domain/transactions/BillSubmission/billsubmissionlist/billsubmissionlist.component';
import { PodsubmissionentryComponent } from './domain/transactions/PODSubmission/podsubmissionentry/podsubmissionentry.component';
import { PodsubmissionlistComponent } from './domain/transactions/PODSubmission/podsubmissionlist/podsubmissionlist.component';
import { PurchaseEntryComponent } from './domain/Master/Purchase/purchase-entry/purchase-entry.component';
import { PurchaseViewListComponent } from './domain/Master/Purchase/purchase-view-list/purchase-view-list.component';
import { PartEntryComponent } from './domain/Master/Part/part-entry/part-entry.component';
import { PartViewlistComponent } from './domain/Master/Part/part-viewlist/part-viewlist.component';
import { CityentryComponent } from './domain/Master/cityzone/cityentry/cityentry.component';
import { CityviewlistComponent } from './domain/Master/cityzone/cityviewlist/cityviewlist.component';
import { RegionEntyComponent } from './domain/Master/Region/region-enty/region-enty.component';
import { RegionViewlistComponent } from './domain/Master/Region/region-viewlist/region-viewlist.component';
import { VehicleuploadComponent } from './domain/Upload/vehicleupload/vehicleupload.component';
import { BranchuploadComponent } from './domain/Upload/branchupload/branchupload.component';
import { PartyuploadComponent } from './domain/Upload/partyupload/partyupload.component';
import { UserlistComponent } from './domain/Master/UserMaster/userlist/userlist.component';
import { UserentryComponent } from './domain/Master/UserMaster/userentry/userentry.component';
import { RoleentryComponent } from './domain/Master/ManageRole/roleentry/roleentry.component';
import { RoleviewlistComponent } from './domain/Master/ManageRole/roleviewlist/roleviewlist.component';
import { LhssummaryComponent } from './domain/reports/lhssummary/lhssummary.component';
import { ItemCategoryEntryComponent } from './domain/Master/ItemCategoryMaster/item-category-entry/item-category-entry.component';
import { ItemCategoryViewListComponent } from './domain/Master/ItemCategoryMaster/item-category-view-list/item-category-view-list.component';
import { TdsEntryComponent } from './domain/Master/TDS/tds-entry/tds-entry.component';
import { TdslistComponent } from './domain/Master/TDS/tdslist/tdslist.component';
import { FleetlhsviewlistComponent } from './domain/transactions/lhs/fleetlhsviewlist/fleetlhsviewlist.component';
import { LocalStorageService } from '../app/framework/core/localstorage.service';
import { RestApiService } from '../app/framework/core/restapi.service';
import { SessionManagementService } from './framework/core/session-management.service';
import { StyledSelectDirective } from './framework/directives/styled-select.directive';
import { ComboLabelIconDirective } from './framework/directives/combo-label-icon.directive';
import { GeneralLedgerReportComponentComponent } from './domain/reports/general-ledger-report-component/general-ledger-report-component.component';
import { BranchviewlistComponent } from './domain/Master/Branch Master/branchviewlist/branchviewlist.component';
import { BranchentryComponent } from './domain/Master/Branch Master/branchentry/branchentry.component';
import { TDSNatureEntryComponent } from './domain/Master/TDSNature/tdsnature-entry/tdsnature-entry.component';
import { TDSNatureListComponent } from './domain/Master/TDSNature/tdsnature-list/tdsnature-list.component';
import { MaingrouplistComponent } from './domain/Master/Main Group Master/maingrouplist/maingrouplist.component';
import { MaingroupentryComponent } from './domain/Master/Main Group Master/maingroupentry/maingroupentry.component';
import { VehicalTypeEntryComponent } from './domain/Master/VehicalType/vehical-type-entry/vehical-type-entry.component';
import { VehicalTypeViewlistComponent } from './domain/Master/VehicalType/vehical-type-viewlist/vehical-type-viewlist.component';
import { LhsTransferListComponent } from './domain/transactions/LhsTransfer/lhs-transfer-list/lhs-transfer-list.component';
import { LhsTransferEntryComponent } from './domain/transactions/LhsTransfer/lhs-transfer-entry/lhs-transfer-entry.component';
import { DockateCostingReportComponent } from './domain/reports/DockateCostingReport/dockate-costing-report/dockate-costing-report.component';
import { TrialBalanceComponent } from './domain/reports/trial-balance/trial-balance.component';
import { BalanceSheetComponent } from './domain/reports/balance-sheet/balance-sheet.component';
import { CostCategoryViewListComponent } from './domain/Master/CostCategory/cost-category-view-list/cost-category-view-list.component';
import { CostCategoryrEntryComponent } from './domain/Master/CostCategory/cost-categoryr-entry/cost-categoryr-entry.component';
import { CostCenterEntryComponent } from './domain/Master/CostCenter/cost-center-entry/cost-center-entry.component';
import { CostCenterViewlistComponent } from './domain/Master/CostCenter/cost-center-viewlist/cost-center-viewlist.component';
import { LedgersListComponent } from './domain/Master/Ledger/ledgers-list/ledgers-list.component';
import { LedgersEntryComponent } from './domain/Master/Ledger/ledgers-entry/ledgers-entry.component';
import { TripCategoryListComponent } from './domain/Master/TripCategory/trip-category-list/trip-category-list.component';
import { TripCategoryEntryComponent } from './domain/Master/TripCategory/trip-category-entry/trip-category-entry.component';
import { FranchisecontractlistComponent } from './domain/transactions/FranchiseContract/franchisecontractlist/franchisecontractlist.component';
import { FranchisecontractentryComponent } from './domain/transactions/FranchiseContract/franchisecontractentry/franchisecontractentry.component';
import { PurchasecontractentryComponent } from './domain/transactions/PurchaseContract/purchasecontractentry/purchasecontractentry.component';
import { PurchasecontractlistComponent } from './domain/transactions/PurchaseContract/purchasecontractlist/purchasecontractlist.component';
import { EmployeelistComponent } from './domain/Master/Employee/employeelist/employeelist.component';
import { EmployeeentryComponent } from './domain/Master/Employee/employeeentry/employeeentry.component';
import { CityListComponent } from './domain/Master/City/city-list/city-list.component';
import { CityEntryComponent } from './domain/Master/City/city-entry/city-entry.component';
import { VendormasterlistComponent } from './domain/Master/Vendor Master/vendormasterlist/vendormasterlist.component';
import { VendormasterentryComponent } from './domain/Master/Vendor Master/vendormasterentry/vendormasterentry.component';
import { LoadingSheetEntryComponent } from './domain/transactions/LoadingSheet/loading-sheet-entry/loading-sheet-entry.component';
import { LoadingSheetViewListComponent } from './domain/transactions/LoadingSheet/loading-sheet-view-list/loading-sheet-view-list.component';
import { TaskmasterlistComponent } from './domain/Master/TaskMaster/taskmasterlist/taskmasterlist.component';
import { TaskmasterentryComponent } from './domain/Master/TaskMaster/taskmasterentry/taskmasterentry.component';
import { ChargeviewlistComponent } from './domain/Master/Charge Head/chargeviewlist/chargeviewlist.component';
import { ChargeentryComponent } from './domain/Master/Charge Head/chargeentry/chargeentry.component';
import { StockreceivelistComponent } from './domain/transactions/StockTransfer/stockreceivelist/stockreceivelist.component';
import { GodownstockComponent } from './domain/reports/godownstock/godownstock.component';
import { GodownstockcustomComponent } from './domain/reports/godownstock/godownstockcustom.component';
import { ReceivableoutstandingReportComponent } from './domain/reports/receivableoutstanding-report/receivableoutstanding-report.component';
import { PayableoutstandingComponent } from './domain/reports/payableoutstanding/payableoutstanding.component';
import { InventoryReportComponent } from './domain/reports/inventory-report/inventory-report.component';
import { emplistComponent } from './domain/Master/Emp/Emplist/emplist.component';
import { empentryComponent } from './domain/Master/Emp/Empentry/empentry.component';
import { JobCardListComponent } from './domain/transactions/JobCard/job-card-list/job-card-list.component';
import { JobCardEntryComponent } from './domain/transactions/JobCard/job-card-entry/job-card-entry.component';
import { TopaypaidpendingComponent } from './domain/reports/topaypaidpending/topaypaidpending.component';
import { TopaypaidpendingcustomComponent } from './domain/reports/topaypaidpending/topaypaidpendingcustom.component';
import { ChargeTemplateViewListComponent } from './domain/Master/ChargeTemplate/charge-template-view-list/charge-template-view-list.component';
import { ChargeTemplateEntryComponent } from './domain/Master/ChargeTemplate/charge-template-entry/charge-template-entry.component';

import { MatAutocompleteModule } from '@angular/material/autocomplete';
import { MatInputModule } from '@angular/material/input';
import { MatFormFieldModule } from '@angular/material/form-field';
import { VoucherEntryComponent } from './domain/transactions/Voucher/voucher-entry/voucher-entry.component';
import { VoucherListComponent } from './domain/transactions/Voucher/voucher-list/voucher-list.component';
import { DCSRegisterComponent } from './domain/reports/dcsregister/dcsregister.component';
import { ReceivableoutstandingComponent } from './domain/reports/receivableoutstanding/receivableoutstanding.component';
import { LCMRegisterComponent } from './domain/reports/lcmregister/lcmregister.component';
import { DRSRegisterComponent } from './domain/reports/drsregister/drsregister.component';
import { CashStatementComponent } from './domain/reports/cashstatement/cashstatement.component';
import { IntegratedComponent } from './Components/integrated/integrated.component';
import { MimeViewOtherimgComponent } from './Components/mime-view-otherimg/mime-view-otherimg.component';
import { AppvariableviewlistComponent } from './domain/Master/AppVariable/appvariableviewlist/appvariableviewlist.component';
import { AppvariableentryComponent } from './domain/Master/AppVariable/appvariableentry/appvariableentry.component';
import { OperationaldashboardComponent } from './domain/WebtransDashboard/operationaldashboard/operationaldashboard.component';
import { ReasonmasterviewlistComponent } from './domain/Master/ReasonMaster/reasonmasterviewlist/reasonmasterviewlist.component';
import { ReasonmasterentryComponent } from './domain/Master/ReasonMaster/reasonmasterentry/reasonmasterentry.component';
import { StationryMasterEntryComponent } from './domain/Master/StationryMaster/stationry-master-entry/stationry-master-entry.component';
import { StationryMasterListComponent } from './domain/Master/StationryMaster/stationry-master-list/stationry-master-list.component';
import { PayableoutstandingcustomComponent } from './domain/reports/payableoutstanding/payableoutstandingcustom.component';
import { ReceivableoutstandingcustomComponent } from './domain/reports/receivableoutstanding/receivableoutstandingcustom.component';
import { PartRequisitionEntryComponent } from './domain/transactions/PartsRequisition/part-requisition-entry/part-requisition-entry.component';
import { PartRequisitionListComponent } from './domain/transactions/PartsRequisition/part-requisition-list/part-requisition-list.component';
import { RequisitionPrintComponent } from './Components/Print/requisition-print/requisition-print.component';
import { JobCardPrintComponent } from './Components/Print/job-card-print/job-card-print.component';
import { GeneralLedgerComponent } from './domain/reports/generalledger/generalledger.component';
import { PrintConfigurationComponent } from './Components/Print/print-configuration/print-configuration.component';
// Import the routes array from domain-routing.module
//import { routes as domainRoutes } from './domain/domain-routing.module';
import { GlobalDomainUtilityService } from './domain/global/global-domain-utility.service';
import { MatDialog } from '@angular/material/dialog';
import { ManageAssetComponent } from './domain/AssetManagement/manage-asset/manage-asset.component';
import { LrdashboardreportComponent } from './domain/reports/lrdashboardreport/lrdashboardreport.component';
import { ProfitLossComponent } from './domain/reports/profitandlossreport/profitandlossreport.component';
import { VoucherPopupComponent } from './Components/Print/VoucherPrint/voucher-popup/voucher-popup.component';
import { MapComponent } from './Components/map/map.component';
import { TmsoperationsdashboardComponent } from './domain/dashboards/tmsoperation/tmsoperationsdashboard.component';
import { ShipmentdataComponent } from './Components/dashboardportlets/shipmentdata/shipmentdata.component';
import { ShipmenttrendComponent } from './Components/dashboardportlets/shipmenttrend/shipmenttrend.component';
import { AreaListComponent } from './domain/Master/Area/area-list/area-list.component';
import { AreaEntryComponent } from './domain/Master/Area/area-entry/area-entry.component';
import { PodListComponent } from './domain/transactions/PODEntry/pod-list/pod-list.component';
import { PodEntryComponent } from './domain/transactions/PODEntry/pod-entry/pod-entry.component';
import { GcPendingForlcmComponent } from './domain/reports/gcpendingforlcm/gcpendingforlcm.component';
import { GdmpendingforlhcComponent } from './domain/reports/gdmpendingforlhc/gdmpendingforlhc.component';
import { PendingdrsforsettlementComponent } from './domain/reports/pendingdrsforsettlement/pendingdrsforsettlement.component';
import { PendingGcforBillingComponent } from './domain/reports/pending-gcfor-billing/pending-gcfor-billing.component';
import { CustdashboardComponent } from './domain/WebtransDashboard/custdashboard/custdashboard.component';
import { TrackingComponent } from './domain/reports/tracking/tracking.component';
import { TranshipmentRouteListComponent } from './domain/Master/TranshipmentRoute/transhipment-route-list/transhipment-route-list.component';
import { TranshipmentRouteEntryComponent } from './domain/Master/TranshipmentRoute/transhipment-route-entry/transhipment-route-entry.component';
import { AuxiliaryBillListComponent } from './domain/transactions/AuxiliaryBill/auxiliary-bill-list/auxiliary-bill-list.component';
import { AuxiliaryBillEntryComponent } from './domain/transactions/AuxiliaryBill/auxiliary-bill-entry/auxiliary-bill-entry.component';
import { BillsummaryreportComponent } from './domain/reports/billsummaryreport/billsummaryreport.component';
import { MathadiContractEntryComponent } from './domain/Master/MathadiContract/mathadi-contract-entry/mathadi-contract-entry.component';
import { MathadiContractListComponent } from './domain/Master/MathadiContract/mathadi-contract-list/mathadi-contract-list.component';
import { OTCinwardentryComponent } from './domain/transactions/OTCInward/otcinwardentry/otcinwardentry.component';
import { OTCinwardviewlistComponent } from './domain/transactions/OTCInward/otcinwardviewlist/otcinwardviewlist.component';
import { SngtSettlementEntryComponent } from './domain/transactions/SettlementEntrySngt/sngt-settlement-entry/sngt-settlement-entry.component';
import { SngtSettlementListComponent } from './domain/transactions/SettlementEntrySngt/sngt-settlement-list/sngt-settlement-list.component';
import { ReportManagerViewListComponent } from './domain/Master/ReportManager/report-manager-view-list/report-manager-view-list.component';
import { ReportManagerEntryComponent } from './domain/Master/ReportManager/report-manager-entry/report-manager-entry.component';
import { MathadiEntryListComponent } from './domain/Master/MathadiEntry/mathadi-entry-list/mathadi-entry-list.component';
import { MathadiEntryComponent } from './domain/Master/MathadiEntry/mathadi-entry/mathadi-entry.component';
import { ServiceWorkerModule } from '@angular/service-worker';
import { environment } from '../environments/environment';
import { LhsadvanceListComponent } from './domain/transactions/lhs/lhsadvance-list/lhsadvance-list.component';
import { LhsadvanceentryComponent } from './domain/transactions/lhs/lhsadvanceentry/lhsadvanceentry.component';
import { ComponentMasterEntryComponent } from './domain/Master/ComponentMaster/component-master-entry/component-master-entry.component';
import { ComponentMasterListComponent } from './domain/Master/ComponentMaster/component-master-list/component-master-list.component';
import { DispatchReportComponent } from './domain/reports/dispatch-report/dispatch-report.component';
import { MISReportComponent } from './domain/reports/misreport/misreport.component';
import { DcsregisterprintComponent } from './Components/Print/dcsregisterprint/dcsregisterprint.component';
import { LocalRouteEntryComponent } from './domain/Master/Local Route/local-route-entry/local-route-entry.component';
import { LocalRouteListComponent } from './domain/Master/Local Route/local-route-list/local-route-list.component';
import { TmsSubReports } from './domain/dashboards/tmsoperation/TmsSubReports/TmsSubReports.component';
import { RouteUtilityViewlistComponent } from './domain/Master/RouteUtility/route-utility-viewlist/route-utility-viewlist.component';
import { RouteUtilityEntryComponent } from './domain/Master/RouteUtility/route-utility-entry/route-utility-entry.component';
import { AdvanceReportComponent } from './domain/reports/advance-report/advance-report.component';
import { WorkshopdashComponent } from './domain/WebtransDashboard/workshopdash/workshopdash.component';
import { FinanceDashboardComponent } from './domain/WebtransDashboard/financedashboard/finance-dashboard.component';
import { BranchOperationsDashboardComponent } from './domain/WebtransDashboard/operationbranchdashboard/branch-operations-dashboard.component';
import { KpiCardComponent } from './domain/WebtransDashboard/operationbranchdashboard/components/kpi-card.component';
import { TrendPanelComponent } from './domain/WebtransDashboard/operationbranchdashboard/components/trend-panel.component';
import { ParkedManifestGridComponent } from './domain/WebtransDashboard/operationbranchdashboard/components/parked-manifest-grid.component';
import { DrilldownDrawerComponent } from './domain/WebtransDashboard/operationbranchdashboard/components/drilldown-drawer.component';
import { FinanceDrilldownDrawerComponent } from './domain/WebtransDashboard/financedashboard/components/finance-drilldown-drawer.component';
import { BranchPerformanceDashboardComponent } from './domain/WebtransDashboard/branchperformance/branch-performance-dashboard.component';
import { OperationDashboardComponent } from './domain/WebtransDashboard/operationdashboard/operation-dashboard.component';
import { OperationTrendPanelComponent } from './domain/WebtransDashboard/operationdashboard/components/operation-trend-panel.component';
import { GcpendingforpodComponent } from './domain/reports/gcpendingforpod/gcpendingforpod.component';
import { GcpendingforlhsComponent } from './domain/reports/gcpendingforlhs/gcpendingforlhs.component';
import { EwaybillextentionreportComponent } from './domain/reports/ewaybillextentionreport/ewaybillextentionreport.component';
import { FinanceDashboardService } from './domain/WebtransDashboard/financedashboard/finance-dashboard.service';
import { GstrreportComponent } from './domain/reports/gstrreport/gstrreport.component';
import { HDFCEnetReportComponent } from './domain/reports/hdfc-enet-report/hdfc-enet-report.component';
import { OperationDrilldownDrawerComponent } from './domain/WebtransDashboard/operationdashboard/components/operation-drilldown-drawer.component';
import { DocketcostingNewComponent } from './domain/reports/DockateCostingReport/docketcosting-new/docketcosting-new.component';
import { ExpenseuploadComponent } from './domain/Upload/expenseupload/expenseupload.component';
import { FastaguploadComponent } from './domain/Upload/fastagupload/fastagupload.component';
import { FueluploadComponent } from './domain/Upload/fuelupload/fuelupload.component';
import { RtochallencomponentComponent } from './domain/reports/rtochallencomponent/rtochallencomponent.component';
import { BankReconciliationComponent } from './domain/reports/bank-reconciliation/bank-reconciliation.component';
import { CashstatementprintComponent } from './Components/Print/cashstatementprint/cashstatementprint/cashstatementprint.component';
import { TdsReportComponent } from './domain/reports/tds-report/tds-report.component';
import { GstReconciliationComponent } from './domain/reconciliation/gst-reconciliation/gst-reconciliation.component';
import { TdsReconciliationComponent } from './domain/reconciliation/tds-reconciliation/tds-reconciliation.component';
import { PayableoutstandingBDComponent } from './domain/reports/payableoutstanding-bd/payableoutstanding-bd.component';
import { LhsRateListComponent } from './domain/Master/LhsRate/lhs-rate-list/lhs-rate-list.component';
import { LhsRateEntryComponent } from './domain/Master/LhsRate/lhs-rate-entry/lhs-rate-entry.component';
import { StaticRateConfigurationComponent } from './domain/Master/StaticRateConfiguration/static-rate-configuration.component';
import { VehicleTripReportComponent } from './domain/reports/VehicleTripReport/vehicle-trip-report/vehicle-trip-report.component';
import { VehicleProfitabilityComponent } from './domain/reports/vehicle-profitability/vehicle-profitability.component';
import { RecievableoutstandingBdComponent } from './domain/reports/recievableoutstanding-bd/recievableoutstanding-bd.component';
import { GstrnccreportComponent } from './domain/reports/gstrnccreport/gstrnccreport.component';
import { LrChargesGstreportComponent } from './domain/reports/LrChargesGstreport/lr-charges-gstreport/lr-charges-gstreport.component';
import { GcPendingForftlLhsComponent } from './domain/reports/gc-pending-forftl-lhs/gc-pending-forftl-lhs.component';
import { BillsubmissionreportComponent } from './domain/reports/billsubmissionreport/billsubmissionreport.component';
import { DeductionReportComponent } from './domain/reports/deduction-report/deduction-report.component';
import { DieselReportComponent } from './domain/reports/diesel-report/diesel-report.component';
import { MonthlyviewreportComponent } from './domain/reports/monthlyviewreport/monthlyviewreport.component';
import { GcpendingforpoduploadComponent } from './domain/reports/gcpendingforpodupload/gcpendingforpodupload.component';
import { BillsubmissionregisterreportComponent } from './domain/reports/billsubmissionregisterreport/billsubmissionregisterreport.component';
import { PaymententryoldComponent } from './domain/transactions/Payment_old/paymententryold/paymententryold.component';
import { PaymentlistoldComponent } from './domain/transactions/Payment_old/paymentlistold/paymentlistold.component';
import { ReceiptentryoldComponent } from './domain/transactions/Receiptold/receiptentryold/receiptentryold.component';
import { ReceiptlistoldComponent } from './domain/transactions/Receiptold/receiptlistold/receiptlistold.component';
import { ContaineroffloadingComponent } from './domain/Master/containeroffloading/containeroffloading-entrypage/containeroffloading.component';
import { ContaineroffloadingViewlistComponent } from './domain/Master/containeroffloading/containeroffloading-viewlist/containeroffloading-viewlist.component';
import { CashFlowComponent } from './domain/reports/statement-working/cash-flow.component';
import { FundFlowComponent } from './domain/reports/statement-working/fund-flow.component';
import { UiFieldConfigurationDirective } from './framework/directives/ui-field-configuration.directive';
import { UiFieldConfigurationComponent } from './domain/Master/UiFieldConfiguration/ui-field-configuration.component';



// Create a list of components you want to be available as dialogs
const DIALOG_COMPONENTS = [
  VoucherEntryComponent,
  VoucherPopupComponent,
  // You can add all comp
  // onents here or just the ones used in grids
];

export function initializeSessionManagement(
  oSessionManagementService: SessionManagementService,
  oRestApiService: RestApiService,
  oLocalStorageService: LocalStorageService,
): () => Promise<void> {
  return async () => {
    await oSessionManagementService.initialize();
    // Session id passed in the url must be loaded before any component reads the session.
    await AppComponent.loadWebtransSessionFromUrl(
      oRestApiService,
      oLocalStorageService,
    );
  };
}

@NgModule({
  declarations: [
    AppComponent,
    StyledSelectDirective,
    ComboLabelIconDirective,
    NonDeletedRecordsFilter,
    ModalDialogComponent,
    ErrorComponent,
    PocComponent,
    GdmentryComponent,
    GdmviewlistComponent,
    
    LhsentryComponent,
    LhsviewlistComponent,
    CashMemoEntryComponent,
    
    CashMemoListComponent,
    SettlementListComponent,
    SettlementEntryComponent,
    DRSListComponent,
    DrsEntryComponent,
    DrsentrycommonComponent,
    DashboardComponent,
    ParkDispatchComponent,
    LAREntryComponent,
    LarListComponent,
    slideAnimation,
    PocoComponent,

    MystockComponent,
    FooterbarComponent,
    OutstandingreceivableComponent,
    LedgerbookComponent,
    LoginComponent,
    DistanceentryComponent,
    DistanceviewlistComponent,
    SubmissionListComponent,
    SubmissionEntryComponent,
    PendingForBillEntryComponent,
    CreditInvoiceEntryComponent,
    CreditInvoiceListComponent,
    profileComponent,
    IndexComponent,
    PreContractEntryComponent,
    PreContractViewListComponent,
    BookingregisterComponent,
    GdmsummaryComponent,
    AdditionalChargesListComponent,
    AdditionalChargesEntryComponent,
    ReceiptviewlistComponent,
    ReceiptentryComponent,
    PurchaseOrderViewListComponent,
    PurchaseOrderComponent,
    GRNviewlistComponent,
    GRNentryComponent,
    AssetTransferViewlistComponent,
    AssetTransferEntryComponent,
    AssetAllocationViewlistComponent,
    AssetAllocationEntryComponent,
    HomeComponent,
    DomainComponent,
    VechileTatComponent,
    VechiletatentryComponent,
    DockettatviewlistComponent,
    DocketTATComponent,
    VehiclelistComponent,
    VehicleentryComponent,
    authComponent,
    TopbarComponent,
    AssetRepairViewListComponent,
    AssetRepairEntryComponent,

    RouteListComponent,
    RouteEntryComponent,
    NewdashboardComponent,
    PendingpickupComponent,
    PendingpickupcompleteComponent,
    PendingforlrComponent,
    PendingformanifestComponent,

    PendingforarrivalComponent,
    PendingforlastmileComponent,
    PendingfordeliveryComponent,
    PendingforpodComponent,
    RepairReceiveEntryComponent,
    RepairReceiveViewListComponent,
    PoduploadComponent,
    MimeViewerComponent,
    PaymentreceiptentryComponent,
    PaymentreceiptviewlistComponent,
    RFQEntryComponent,
    RFQListComponent,
    RFQTransEntryComponent,
    TripreportComponent,
    PendingtripComponent,
    PartyentryComponent,
    PartylistComponent,
    CaperdashboardComponent,
    TripnotcreatedComponent,
    InitiatedComponent,
    Awaitinglevel1Component,
    Awaitinglevel2Component,
    Returnl1Component,
    Returnl2Component,
    Larviewlistc1Component,
    Larentryc1Component,
    PendingforunloadingComponent,
    LarentrycaperComponent,
    LarviewlistcaperComponent,
    ServicedashboardComponent,
    CreditrecoverylistComponent,
    CreditrecoveryentryComponent,
    LhsprintComponent,
    PrintConfigurationComponent,
    IndentlistComponent,
    IndentComponent,
    StocksummaryComponent,
    FuelentryComponent,
    FuellistComponent,
    StockuploadComponent,
    PartydivisorviewlistComponent,
    PartydivisorentryComponent,
    FirstMileListComponent,
    FirstMileEntryComponent,
    FirstmilecommonComponent,
    ConsignmentEntryComponent,
    ConsignmentListComponent,
    SalescontractentryComponent,
    SalescontractlistComponent,
    PartyentryshortComponent,
    CsapprovalscreenComponent,
    DriverlistComponent,
    DriverentryComponent,
    ExpenseEntryComponent,
    ExpenseListComponent,
    FleetLhsentryComponent,
    FtllhsentryComponent,
    FtllhsviewlistComponent,
    BookingregistercustomComponent,
    LhssummaryComponent,
    LrtransactionhistoryComponent,
    TyreInventoryEntryComponent,
    TyreInventoryListComponent,
    WorkOrderEntryComponent,
    WorkOrderListComponent,
    JobSubTypeEntryComponent,
    ServicesubJobEntryComponent,
    ServiceEntryComponent,
    ServiceEntryListComponent,
    StocktransferentryComponent,
    StocktransferviewlistComponent,
    SidebarComponent,
    HsnmasterentryComponent,
    HsnmasterlistComponent,
    BatteryEntryComponent,
    BatteryListComponent,
    PodReceivingentryComponent,
    PodreceivinglistComponent,
    PodforwardingentryComponent,
    PodforwardinglistComponent,
    TolltaxdetailentryComponent,
    TolltaxdetaillistComponent,
    TripClosingentryComponent,
    TripClosinglistComponent,
    TripPrintComponent,
    BillforwardingentryComponent,
    BillforwardinglistComponent,
    BillreceivingentryComponent,
    BillreceivinglistComponent,
    BillsubmissionentryComponent,
    BillsubmissionlistComponent,
    PodsubmissionentryComponent,
    PodsubmissionlistComponent,
    ManageAssetComponent,
    DocketcostingNewComponent,
    PurchaseEntryComponent,
    PurchaseViewListComponent,
    PartEntryComponent,
    PartViewlistComponent,
    CityentryComponent,
    CityviewlistComponent,
    RegionEntyComponent,
    RegionViewlistComponent,
    VehicleuploadComponent,
    BranchuploadComponent,
    PartyuploadComponent,
    UserlistComponent,
    UserentryComponent,
    RoleentryComponent,
    RoleviewlistComponent,
    ItemCategoryEntryComponent,
    ItemCategoryViewListComponent,
    TdsEntryComponent,
    TdslistComponent,
    FleetlhsviewlistComponent,
    GeneralLedgerReportComponentComponent,
    BranchviewlistComponent,
    BranchentryComponent,
    TDSNatureEntryComponent,
    TDSNatureListComponent,
    MaingrouplistComponent,
    MaingroupentryComponent,
    VehicalTypeEntryComponent,
    VehicalTypeViewlistComponent,
    LhsTransferListComponent,
    LhsTransferEntryComponent,
    DockateCostingReportComponent,
    TrialBalanceComponent,
    BalanceSheetComponent,
    CostCategoryViewListComponent,
    CostCategoryrEntryComponent,
    CostCenterEntryComponent,
    CostCenterViewlistComponent,
    SalescontractlistComponent,
    LedgersListComponent,
    GcpendingforpoduploadComponent,
    LedgersEntryComponent,
    TripCategoryListComponent,
    MonthlyviewreportComponent,
    AdvanceReportComponent,
    TripCategoryEntryComponent,
    FranchisecontractlistComponent,
    FranchisecontractentryComponent,
    PurchasecontractentryComponent,
    PurchasecontractlistComponent,
    EmployeelistComponent,
    EmployeeentryComponent,
    DriverlistComponent,
    DriverentryComponent,
    CityListComponent,
    CityEntryComponent,
    DocketcostingNewComponent,
    VendormasterlistComponent,
    VendormasterentryComponent,
    LoadingSheetEntryComponent,
    LoadingSheetViewListComponent,
    TaskmasterlistComponent,
    TaskmasterentryComponent,
    ChargeviewlistComponent,
    ChargeentryComponent,
    StockreceivelistComponent,
    GodownstockComponent,
    GodownstockcustomComponent,
    InventoryReportComponent,
    PayableoutstandingComponent,
    ReceivableoutstandingReportComponent,
    ReceivableoutstandingComponent,
    emplistComponent,
    empentryComponent,
    JobCardListComponent,
    JobCardEntryComponent,
    PartRequisitionListComponent,
    PartRequisitionEntryComponent,
    TopaypaidpendingComponent,
    TopaypaidpendingcustomComponent,
    ChargeTemplateViewListComponent,
    ChargeTemplateEntryComponent,
    VoucherEntryComponent,
    VoucherListComponent,
    DCSRegisterComponent,
    LCMRegisterComponent,
    IntegratedComponent,
    DRSRegisterComponent,
    CashStatementComponent,
    MimeViewOtherimgComponent,
    AppvariableviewlistComponent,
    AppvariableentryComponent,
    OperationaldashboardComponent,
    ReasonmasterviewlistComponent,
    ReasonmasterentryComponent,
    StationryMasterEntryComponent,
    StationryMasterListComponent,
    PayableoutstandingcustomComponent,
    ReceivableoutstandingcustomComponent,
    RequisitionPrintComponent,
    JobCardPrintComponent,
    ManageAssetComponent,
    GeneralLedgerComponent,
    LrdashboardreportComponent,
    ProfitLossComponent,
    MapComponent,
    TmsoperationsdashboardComponent,
    ShipmentdataComponent,
    ShipmenttrendComponent,
    AreaListComponent,
    AreaEntryComponent,
    PodListComponent,
    PodEntryComponent,
    GcPendingForlcmComponent,
    GdmpendingforlhcComponent,
    PendingdrsforsettlementComponent,
    PendingGcforBillingComponent,
    TrackingComponent,
    CustdashboardComponent,
    WorkshopdashComponent,
    TranshipmentRouteListComponent,
    TranshipmentRouteEntryComponent,
    AuxiliaryBillListComponent,
    AuxiliaryBillEntryComponent,
    BillsummaryreportComponent,
    MathadiContractEntryComponent,
    MathadiContractListComponent,
    OTCinwardentryComponent,
    OTCinwardviewlistComponent,
    SngtSettlementEntryComponent,
    SngtSettlementListComponent,
    ReportManagerViewListComponent,
    ReportManagerEntryComponent,
    MathadiEntryListComponent,
    MathadiEntryComponent,
    LhsadvanceListComponent,
    LhsadvanceentryComponent,
    DcsregisterprintComponent,
    DispatchReportComponent,
    MISReportComponent,
    ComponentMasterEntryComponent,
    ComponentMasterListComponent,
    LocalRouteListComponent,
    LocalRouteEntryComponent,
    TmsSubReports,
    RouteUtilityViewlistComponent,
    RouteUtilityEntryComponent,
    LrChargesGstreportComponent,
    FinanceDashboardComponent,
    BranchOperationsDashboardComponent,
    KpiCardComponent,
    TrendPanelComponent,
    ParkedManifestGridComponent,
    DrilldownDrawerComponent,
    FinanceDrilldownDrawerComponent,
    BranchPerformanceDashboardComponent,
    OperationDashboardComponent,
    OperationTrendPanelComponent,
    GcpendingforpodComponent,
    GcpendingforlhsComponent,
    EwaybillextentionreportComponent,
    GstrreportComponent,
    HDFCEnetReportComponent,
    OperationDrilldownDrawerComponent,
    ExpenseuploadComponent,
    FastaguploadComponent,
    FueluploadComponent,
    RtochallencomponentComponent,
    BankReconciliationComponent,
    TdsReportComponent,
    GstReconciliationComponent,
    TdsReconciliationComponent,
    PayableoutstandingBDComponent,
    LhsRateListComponent,
    LhsRateEntryComponent,
    StaticRateConfigurationComponent,
    VehicleTripReportComponent,
    VehicleProfitabilityComponent,
    BillsubmissionreportComponent,
    PaymententryoldComponent,
    PaymentlistoldComponent,
    ReceiptentryoldComponent,
    UiFieldConfigurationComponent,
    UiFieldConfigurationDirective,
    ReceiptlistoldComponent,
    BillsubmissionregisterreportComponent,
    CashstatementprintComponent,
    PayableoutstandingBDComponent,
    RecievableoutstandingBdComponent,
    GstrnccreportComponent,
    GcPendingForftlLhsComponent,
    DeductionReportComponent,
    DieselReportComponent,
   // StatementWorkingComponent,
    CashFlowComponent,
    FundFlowComponent,
    ContaineroffloadingComponent,
    ContaineroffloadingViewlistComponent,


    //* dont remove this declare DIALOG_COMPONENTS,
    // it is used to auto add new components to the module which will be used as dialog in the grid,
    // if you want to add a new dialog component then just add it to the DIALOG_COMPONENTS array and
    // it will be automatically added to the module and registered in the GlobalDomainUtilityService
    //  and remaining components will be added above as normal declarations
    ...DIALOG_COMPONENTS,
  ],
  imports: [
    BrowserModule,
    DataTablesModule,
    HttpClientModule,
    FormsModule,
    AppRoutingModule,
    RouterModule.forRoot([
      { path: '*/:WebtransSessionId', component: AppComponent },
    ]),
    MatDialogModule,
    BrowserAnimationsModule,
    // ✅ ADD THESE 3
    MatAutocompleteModule,
    MatInputModule,
    MatFormFieldModule,
    AgGridModule.withComponents([]),
    ServiceWorkerModule.register('ngsw-worker.js', {
      enabled: environment.production,
      // Register the ServiceWorker as soon as the application is stable
      // or after 30 seconds (whichever comes first).
      registrationStrategy: 'registerWhenStable:30000',
    }),
  ],
  providers: [
    {
      provide: MAT_DIALOG_DEFAULT_OPTIONS,
      useValue: { hasBackdrop: true, disableClose: true },
    },
    {
      provide: APP_INITIALIZER,
      useFactory: initializeSessionManagement,
      deps: [SessionManagementService, RestApiService, LocalStorageService],
      multi: true,
    },
  ],
  bootstrap: [AppComponent],
  schemas: [CUSTOM_ELEMENTS_SCHEMA, NO_ERRORS_SCHEMA],
})
export class AppModule {
  constructor(private dialog: MatDialog) {
    // 2. Set the dialog instance
    GlobalDomainUtilityService.setDialog(this.dialog);

    // 3. Dynamically register all components in the array
    // This maps the string "VoucherPopupComponent" to the class VoucherPopupComponent
    GlobalDomainUtilityService.registerAllComponents(DIALOG_COMPONENTS);
  }
}
