import { NgModule } from '@angular/core';
import { RouterModule, Routes } from '@angular/router';
import { DomainComponent } from './domain.component';
import { DashboardComponent } from './dashboards/dashboard/dashboard.component';
import { PocComponent } from './poc/poc.component';
import { GdmviewlistComponent } from './transactions/gdm/gdmviewlist/gdmviewlist.component';
import { GdmentryComponent } from './transactions/gdm/gdmentry/gdmentry.component';
import { DomainGuard } from '../framework/guards/Domain/domain.guard';
import { MystockComponent } from './dashboards/mystock/mystock.component';
import { OutstandingreceivableComponent } from './dashboards/outstandingreceivable/outstandingreceivable.component';
import { PocoComponent } from './poco/poco.component';
import { LedgerbookComponent } from './reports/ledgerbook/ledgerbook.component';
import { CashMemoEntryComponent } from './transactions/CashMemo/CashMemoEntry/CashMemoEntry.component';
import { CashMemoListComponent } from './transactions/CashMemo/CashMemoList/CashMemoList.component';
import { DrsEntryComponent } from './transactions/Drs/DrsEntry/DrsEntry.component';
import { DRSListComponent } from './transactions/Drs/DrsList/DrsList.component';
import { LarListComponent } from './transactions/LAR/lar-list/lar-list.component';
import { LAREntryComponent } from './transactions/LAR/LarEntry/LarEntry.component';
import { LhsentryComponent } from './transactions/lhs/lhsentry/lhsentry.component';
import { LhsviewlistComponent } from './transactions/lhs/lhsviewlist/lhsviewlist.component';
import { ParkDispatchComponent } from './transactions/park-dispatch/park-dispatch.component';
import { SettlementEntryComponent } from './transactions/Settlement/SettlementEntry/SettlementEntry.component';
import { SettlementListComponent } from './transactions/Settlement/SettlementList/SettlementList.component';
import { DocketTATComponent } from './Master/DocketTatEntry/docket-tat.component';
import { DockettatviewlistComponent } from './Master/dockettatviewlist/dockettatviewlist.component';
import { VechiletatentryComponent } from './Master/vechiletatentry/vechiletatentry.component';
import { VechileTatComponent } from './Master/vechileTatViewList/vechile-tat.component';
import { VehicleentryComponent } from './Master/Vehicle/vehicleentry/vehicleentry.component';
import { VehiclelistComponent } from './Master/Vehicle/vehiclelist/vehiclelist.component';
import { AdditionalChargesEntryComponent } from './transactions/AdditionalCharges/additional-charges-entry/additional-charges-entry.component';
import { AdditionalChargesListComponent } from './transactions/AdditionalCharges/additional-charges-list/additional-charges-list.component';
import { PreContractEntryComponent } from './transactions/contract/pre-contract-entry/pre-contract-entry.component';
import { PreContractViewListComponent } from './transactions/contract/pre-contract-view-list/pre-contract-view-list.component';
import { CreditInvoiceEntryComponent } from './transactions/CreditInvoice/CreditInvoiceEntry/CreditInvoiceEntry.component';
import { CreditInvoiceListComponent } from './transactions/CreditInvoice/CreditInvoiceList/CreditInvoiceList.component';
import { PendingForBillEntryComponent } from './transactions/PendingForBill/PendingForBillEntry/PendingForBillEntry.component';
import { RouteEntryComponent } from './Master/route/route-entry/route-entry.component';
import { RouteListComponent } from './Master/route/route-list/route-list.component';
import { SubmissionEntryComponent } from './transactions/Submission/SubmissionEntry/SubmissionEntry.component';
import { SubmissionListComponent } from './transactions/Submission/SubmissionList/SubmissionList.component';
import { HomeComponent } from './home/home.component';
import { AssetTransferEntryComponent } from './transactions/AssetTransfer/asset-transfer-entry/asset-transfer-entry.component';
import { AssetTransferViewlistComponent } from './transactions/AssetTransfer/asset-transfer-viewlist/asset-transfer-viewlist.component';
import { GRNviewlistComponent } from './transactions/GRN/GRNViewlist/grnviewlist.component';
import { GRNentryComponent } from './transactions/GRN/GRNEntry/grnentry.component';
import { PurchaseOrderViewListComponent } from './transactions/PurchaseOrder/purchase-orderViewList/purchase-orderViewList.component';
import { PurchaseOrderComponent } from './transactions/PurchaseOrder/purchase-orderEntry/purchase-orderEntry.component';
import { ReceiptviewlistComponent } from './transactions/Receipt/receiptviewlist/receiptviewlist.component';
import { ReceiptentryComponent } from './transactions/Receipt/receiptentry/receiptentry.component';
import { AssetAllocationViewlistComponent } from './transactions/AssetAllocation/asset-allocation-viewlist/asset-allocation-viewlist.component';
import { AssetAllocationEntryComponent } from './transactions/AssetAllocation/asset-allocation-entry/asset-allocation-entry.component';
import { IndexComponent } from '../index/index.component';
import { AssetRepairEntryComponent } from './transactions/AssetRepair/asset-repair-entry/asset-repair-entry.component';
import { AssetRepairViewListComponent } from './transactions/AssetRepair/asset-repair-view-list/asset-repair-view-list.component';
import { DrsentrycommonComponent } from './transactions/Drs/DrsEntry/drsentrycommon.component';
import { TripreportComponent } from './reports/Tripreport/tripreport/tripreport.component';
import { PendingtripComponent } from './reports/DocketPendingTrip/pendingtrip/pendingtrip.component';
import { IndentComponent } from './transactions/Indent/indent-entry/indent.component';
import { IndentlistComponent } from './transactions/Indent/indentlist/indentlist.component';
import { StocktransferentryComponent } from './transactions/StockTransfer/stocktransferentry/stocktransferentry.component';
import { StocktransferviewlistComponent } from './transactions/StockTransfer/stocktransferviewlist/stocktransferviewlist.component';
import { PodreceivinglistComponent } from './transactions/PodReceiving/podreceivinglist/podreceivinglist.component';
import { PodReceivingentryComponent } from './transactions/PodReceiving/pod-receivingentry/pod-receivingentry.component';
import { PodforwardinglistComponent } from './transactions/PodForwading/podforwardinglist/podforwardinglist.component';
import { PodforwardingentryComponent } from './transactions/PodForwading/podforwardingentry/podforwardingentry.component';
import { TolltaxdetaillistComponent } from './transactions/TolltaxDetail/tolltax-detail-list/tolltax-detail-list.component';
import { TolltaxdetailentryComponent } from './transactions/TolltaxDetail/tolltax-detail-entry/tolltax-detail-entry.component';
import { TripClosinglistComponent } from './transactions/TripClosing/trip-closing-list/trip-closing-list.component';
import { TripClosingentryComponent } from './transactions/TripClosing/trip-closing-entry/trip-closing-entry.component';
import { TripPrintComponent } from './transactions/TripClosing/trip-print/trip-print.component';
import { BillforwardinglistComponent } from './transactions/BillForwarding/billforwardinglist/billforwardinglist.component';
import { BillforwardingentryComponent } from './transactions/BillForwarding/billforwardingentry/billforwardingentry.component';
import { BillreceivingentryComponent } from './transactions/BillReceiving/billreceivingentry/billreceivingentry.component';
import { BillreceivinglistComponent } from './transactions/BillReceiving/billreceivinglist/billreceivinglist.component';
import { BillsubmissionlistComponent } from './transactions/BillSubmission/billsubmissionlist/billsubmissionlist.component';
import { BillsubmissionentryComponent } from './transactions/BillSubmission/billsubmissionentry/billsubmissionentry.component';
import { PodsubmissionentryComponent } from './transactions/PODSubmission/podsubmissionentry/podsubmissionentry.component';
import { PodsubmissionlistComponent } from './transactions/PODSubmission/podsubmissionlist/podsubmissionlist.component';
import { BatteryEntryComponent } from './transactions/Battery/battery-entry/battery-entry.component';
import { BatteryListComponent } from './transactions/Battery/battery-list/battery-list.component';
import { TyreInventoryEntryComponent } from './transactions/TyreInventory/tyre-inventory-entry/tyre-inventory-entry.component';
import { TyreInventoryListComponent } from './transactions/TyreInventory/tyre-inventory-list/tyre-inventory-list.component';
import { HsnmasterlistComponent } from './Master/Hsn Master/hsnmasterlist/hsnmasterlist.component';
import { HsnmasterentryComponent } from './Master/Hsn Master/hsnmasterentry/hsnmasterentry.component';
import { PurchaseEntryComponent } from './Master/Purchase/purchase-entry/purchase-entry.component';
import { PurchaseViewListComponent } from './Master/Purchase/purchase-view-list/purchase-view-list.component';
import { PartEntryComponent } from './Master/Part/part-entry/part-entry.component';
import { PartViewlistComponent } from './Master/Part/part-viewlist/part-viewlist.component';
import { CityviewlistComponent } from './Master/cityzone/cityviewlist/cityviewlist.component';
import { CityentryComponent } from './Master/cityzone/cityentry/cityentry.component';
import { RegionEntyComponent } from './Master/Region/region-enty/region-enty.component';
import { RegionViewlistComponent } from './Master/Region/region-viewlist/region-viewlist.component';
import { VehicleuploadComponent } from './Upload/vehicleupload/vehicleupload.component';
import { BranchuploadComponent } from './Upload/branchupload/branchupload.component';
import { PartyuploadComponent } from './Upload/partyupload/partyupload.component';
import { ExpenseEntryComponent } from './transactions/ExpenseEntry/expense-entry/expense-entry.component';
import { ExpenseListComponent } from './transactions/ExpenseEntry/expense-list/expense-list.component';
import { FleetLhsentryComponent } from './transactions/lhs/lhsfleetentry/fleetlhsentry.component';
import { FtllhsentryComponent } from './transactions/FtlLhs/ftllhsentry/ftllhsentry.component';
import { FtllhsviewlistComponent } from './transactions/FtlLhs/ftllhsviewlist/ftllhsviewlist.component';
import { WorkOrderEntryComponent } from './transactions/WorkOrder/work-order-entry/work-order-entry.component';
import { WorkOrderListComponent } from './transactions/WorkOrder/work-order-list/work-order-list.component';
import { JobSubTypeEntryComponent } from './Master/JobSubType/job-sub-type-entry/job-sub-type-entry.component';
import { ServicesubJobEntryComponent } from './Master/ServicesubJobs/servicesub-job-entry/servicesub-job-entry.component';
import { ServiceEntryComponent } from './transactions/ServiceEntry/service-entry/service-entry.component';
import { ServiceEntryListComponent } from './transactions/ServiceEntry/service-entry-list/service-entry-list.component';
import { RepairReceiveEntryComponent } from './transactions/RepairReceive/repair-receive-entry/repair-receive-entry.component';
import { RepairReceiveViewListComponent } from './transactions/RepairReceive/repair-receive-view-list/repair-receive-view-list.component';
import { UserlistComponent } from './Master/UserMaster/userlist/userlist.component';
import { UserentryComponent } from './Master/UserMaster/userentry/userentry.component';
import { RoleviewlistComponent } from './Master/ManageRole/roleviewlist/roleviewlist.component';
import { RoleentryComponent } from './Master/ManageRole/roleentry/roleentry.component';
import { ConsignmentListComponent } from './transactions/CN/consignment-list/consignment-list.component';
import { SalescontractentryComponent } from './transactions/SalesContract/salescontractentry/salescontractentry.component';
import { ConsignmentEntryComponent } from './transactions/CN/consignment-entry/consignment-entry.component';
import { DistanceviewlistComponent } from './Master/distance/distanceviewlist/distanceviewlist.component';
import { DistanceentryComponent } from './Master/distance/distanceentry/distanceentry.component';
import { SalescontractlistComponent } from './transactions/SalesContract/salescontractlist/salescontractlist.component';
import { FuellistComponent } from './Master/Fuel/fuellist/fuellist.component';
import { FuelentryComponent } from './Master/Fuel/fuelentry/fuelentry.component';
import { DriverlistComponent } from './Master/driver/driverlist/driverlist.component';
import { DriverentryComponent } from './Master/driver/driverentry/driverentry.component';
import { PartylistComponent } from './Master/Party/partylist/partylist.component';
import { PartyentryComponent } from './Master/Party/partyentry/partyentry.component';
import { ItemCategoryEntryComponent } from './Master/ItemCategoryMaster/item-category-entry/item-category-entry.component';
import { ItemCategoryViewListComponent } from './Master/ItemCategoryMaster/item-category-view-list/item-category-view-list.component';
import { TdsEntryComponent } from './Master/TDS/tds-entry/tds-entry.component';
import { TdslistComponent } from './Master/TDS/tdslist/tdslist.component';
import { RFQEntryComponent } from './transactions/RFQ/rfq-entry/rfq-entry.component';
import { RFQListComponent } from './transactions/RFQ/rfq-list/rfq-list.component';
import { FirstMileEntryComponent } from './transactions/FirstMile/first-mile-entry/first-mile-entry.component';
import { FirstMileListComponent } from './transactions/FirstMile/first-mile-list/first-mile-list.component';
import { Larentryc1Component } from './transactions/LAR_C1/larentryc1/larentryc1.component';
import { Larviewlistc1Component } from './transactions/LAR_C1/larviewlistc1/larviewlistc1.component';
import { CsapprovalscreenComponent } from './transactions/CSApproval/csapprovalscreen/csapprovalscreen.component';
import { PaymentreceiptentryComponent } from './transactions/PaymentReceipt/paymentreceiptentry/paymentreceiptentry.component';
import { PaymentreceiptviewlistComponent } from './transactions/PaymentReceipt/paymentreceiptviewlist/paymentreceiptviewlist.component';
import { PoduploadComponent } from './transactions/podupload/podupload.component';
import { StockuploadComponent } from './Upload/stockupload/stockupload.component';
import { CaperdashboardComponent } from './Caperdashboard/caperdashboard/caperdashboard.component';
import { NewdashboardComponent } from './Dashboardnew/newdashboard/newdashboard.component';
import { FleetlhsviewlistComponent } from './transactions/lhs/fleetlhsviewlist/fleetlhsviewlist.component';
import { CreditrecoveryentryComponent } from './transactions/CreditRecovery/creditrecoveryentry/creditrecoveryentry.component';
import { CreditrecoverylistComponent } from './transactions/CreditRecovery/creditrecoverylist/creditrecoverylist.component';
import { GeneralLedgerReportComponentComponent } from './reports/general-ledger-report-component/general-ledger-report-component.component';
import { BranchviewlistComponent } from './Master/Branch Master/branchviewlist/branchviewlist.component';
import { BranchentryComponent } from './Master/Branch Master/branchentry/branchentry.component';
import { TDSNatureEntryComponent } from './Master/TDSNature/tdsnature-entry/tdsnature-entry.component';
import { TDSNatureListComponent } from './Master/TDSNature/tdsnature-list/tdsnature-list.component';
import { MaingrouplistComponent } from './Master/Main Group Master/maingrouplist/maingrouplist.component';
import { MaingroupentryComponent } from './Master/Main Group Master/maingroupentry/maingroupentry.component';
import { VehicalTypeEntryComponent } from './Master/VehicalType/vehical-type-entry/vehical-type-entry.component';
import { VehicalTypeViewlistComponent } from './Master/VehicalType/vehical-type-viewlist/vehical-type-viewlist.component';
import { CostCenterEntryComponent } from './Master/CostCenter/cost-center-entry/cost-center-entry.component';
import { CostCenterViewlistComponent } from './Master/CostCenter/cost-center-viewlist/cost-center-viewlist.component';
import { CostCategoryrEntryComponent } from './Master/CostCategory/cost-categoryr-entry/cost-categoryr-entry.component';
import { CostCategoryViewListComponent } from './Master/CostCategory/cost-category-view-list/cost-category-view-list.component';
import { LhsTransferListComponent } from './transactions/LhsTransfer/lhs-transfer-list/lhs-transfer-list.component';
import { LhsTransferEntryComponent } from './transactions/LhsTransfer/lhs-transfer-entry/lhs-transfer-entry.component';
import { DockateCostingReportComponent } from './reports/DockateCostingReport/dockate-costing-report/dockate-costing-report.component';
import { TrialBalanceComponent } from './reports/trial-balance/trial-balance.component';
import { BalanceSheetComponent } from './reports/balance-sheet/balance-sheet.component';

import { LarviewlistcaperComponent } from './transactions/LAR_Caper/larviewlistcaper/larviewlistcaper.component';
import { LarentrycaperComponent } from './transactions/LAR_Caper/larentrycaper/larentrycaper.component';
import { ServicedashboardComponent } from './reports/ServiceDashboard/servicedashboard/servicedashboard.component';
import { StocksummaryComponent } from './reports/stocksummary/stocksummary/stocksummary.component';
import { BookingregisterComponent } from './reports/bookingregister/bookingregister.component';
import { BookingregistercustomComponent } from './reports/bookingregister/bookingregistercustom.component';

import { GodownstockComponent } from './reports/godownstock/godownstock.component';
import { GodownstockcustomComponent } from './reports/godownstock/godownstockcustom.component';
import { TopaypaidpendingComponent } from './reports/topaypaidpending/topaypaidpending.component';
import { TopaypaidpendingcustomComponent } from './reports/topaypaidpending/topaypaidpendingcustom.component';

import { GdmsummaryComponent } from './reports/gdmsummary/gdmsummary.component';
import { LhssummaryComponent } from './reports/lhssummary/lhssummary.component';
import { LrtransactionhistoryComponent } from './reports/lrtransactionhistory/lrtransactionhistory.component';
import { FranchisecontractentryComponent } from './transactions/FranchiseContract/franchisecontractentry/franchisecontractentry.component';
import { FranchisecontractlistComponent } from './transactions/FranchiseContract/franchisecontractlist/franchisecontractlist.component';
import { PurchasecontractlistComponent } from './transactions/PurchaseContract/purchasecontractlist/purchasecontractlist.component';
import { PurchasecontractentryComponent } from './transactions/PurchaseContract/purchasecontractentry/purchasecontractentry.component';
import { TripCategoryEntryComponent } from './Master/TripCategory/trip-category-entry/trip-category-entry.component';
import { TripCategoryListComponent } from './Master/TripCategory/trip-category-list/trip-category-list.component';
import { LedgersEntryComponent } from './Master/Ledger/ledgers-entry/ledgers-entry.component';
import { LedgersListComponent } from './Master/Ledger/ledgers-list/ledgers-list.component';
import { EmployeeentryComponent } from './Master/Employee/employeeentry/employeeentry.component';
import { EmployeelistComponent } from './Master/Employee/employeelist/employeelist.component';
import { CityListComponent } from './Master/City/city-list/city-list.component';
import { CityEntryComponent } from './Master/City/city-entry/city-entry.component';
import { VendormasterlistComponent } from './Master/Vendor Master/vendormasterlist/vendormasterlist.component';
import { VendormasterentryComponent } from './Master/Vendor Master/vendormasterentry/vendormasterentry.component';
import { LoadingSheetEntryComponent } from './transactions/LoadingSheet/loading-sheet-entry/loading-sheet-entry.component';
import { LoadingSheetViewListComponent } from './transactions/LoadingSheet/loading-sheet-view-list/loading-sheet-view-list.component';
import { TaskmasterlistComponent } from './Master/TaskMaster/taskmasterlist/taskmasterlist.component';
import { TaskmasterentryComponent } from './Master/TaskMaster/taskmasterentry/taskmasterentry.component';
import { ChargeviewlistComponent } from './Master/Charge Head/chargeviewlist/chargeviewlist.component';
import { ChargeentryComponent } from './Master/Charge Head/chargeentry/chargeentry.component';
import { StockreceivelistComponent } from './transactions/StockTransfer/stockreceivelist/stockreceivelist.component';
import { emplistComponent } from './Master/Emp/Emplist/emplist.component';
import { empentryComponent } from './Master/Emp/Empentry/empentry.component';
import { GeneralLedgerComponent } from './reports/generalledger/generalledger.component';
import { PayableoutstandingComponent } from './reports/payableoutstanding/payableoutstanding.component';
import { ReceivableoutstandingComponent } from './reports/receivableoutstanding/receivableoutstanding.component';
import { InventoryReportComponent } from './reports/inventory-report/inventory-report.component';
import { JobCardEntryComponent } from './transactions/JobCard/job-card-entry/job-card-entry.component';

import { JobCardListComponent } from './transactions/JobCard/job-card-list/job-card-list.component';
import { ChargeTemplateViewListComponent } from './Master/ChargeTemplate/charge-template-view-list/charge-template-view-list.component';
import { ChargeTemplateEntryComponent } from './Master/ChargeTemplate/charge-template-entry/charge-template-entry.component';
import { VoucherEntryComponent } from './transactions/Voucher/voucher-entry/voucher-entry.component';
import { VoucherListComponent } from './transactions/Voucher/voucher-list/voucher-list.component';
import { ReceivableoutstandingReportComponent } from './reports/receivableoutstanding-report/receivableoutstanding-report.component';
import { DRSRegisterComponent } from './reports/drsregister/drsregister.component';
import { CashStatementComponent } from './reports/cashstatement/cashstatement.component';
import { DCSRegisterComponent } from './reports/dcsregister/dcsregister.component';
import { LCMRegisterComponent } from './reports/lcmregister/lcmregister.component';
import { RFQTransEntryComponent } from './transactions/RFQ/rfq-trans-entry/rfq-trans-entry.component';
import { runtimeConfig } from '../runtime-config';
import { IntegratedComponent } from '../Components/integrated/integrated.component';
import { OperationaldashboardComponent } from './WebtransDashboard/operationaldashboard/operationaldashboard.component';
import { PayableoutstandingcustomComponent } from './reports/payableoutstanding/payableoutstandingcustom.component';
import { ReceivableoutstandingcustomComponent } from './reports/receivableoutstanding/receivableoutstandingcustom.component';
import { PartRequisitionEntryComponent } from './transactions/PartsRequisition/part-requisition-entry/part-requisition-entry.component';
import { PartRequisitionListComponent } from './transactions/PartsRequisition/part-requisition-list/part-requisition-list.component';
import { TmsoperationsdashboardComponent } from 'src/app/domain/dashboards/tmsoperation/tmsoperationsdashboard.component';
import { StationryMasterEntryComponent } from './Master/StationryMaster/stationry-master-entry/stationry-master-entry.component';
import { StationryMasterListComponent } from './Master/StationryMaster/stationry-master-list/stationry-master-list.component';
import { ReasonmasterviewlistComponent } from './Master/ReasonMaster/reasonmasterviewlist/reasonmasterviewlist.component';
import { ReasonmasterentryComponent } from './Master/ReasonMaster/reasonmasterentry/reasonmasterentry.component';
import { AppvariableviewlistComponent } from './Master/AppVariable/appvariableviewlist/appvariableviewlist.component';
import { AppvariableentryComponent } from './Master/AppVariable/appvariableentry/appvariableentry.component';
import { ManageAssetComponent } from './AssetManagement/manage-asset/manage-asset.component';
import { ProfitLossComponent } from './reports/profitandlossreport/profitandlossreport.component';
import { LrdashboardreportComponent } from './reports/lrdashboardreport/lrdashboardreport.component';
import { PodListComponent } from './transactions/PODEntry/pod-list/pod-list.component';
import { PodEntryComponent } from './transactions/PODEntry/pod-entry/pod-entry.component';
import { AreaListComponent } from './Master/Area/area-list/area-list.component';
import { AreaEntryComponent } from './Master/Area/area-entry/area-entry.component';
import { GcPendingForlcmComponent } from './reports/gcpendingforlcm/gcpendingforlcm.component';
import { GdmpendingforlhcComponent } from './reports/gdmpendingforlhc/gdmpendingforlhc.component';
import { PendingdrsforsettlementComponent } from './reports/pendingdrsforsettlement/pendingdrsforsettlement.component';
import { PendingGcforBillingComponent } from './reports/pending-gcfor-billing/pending-gcfor-billing.component';
import { VoucherPopupComponent } from '../Components/Print/VoucherPrint/voucher-popup/voucher-popup.component';
import { CustdashboardComponent } from './WebtransDashboard/custdashboard/custdashboard.component';
import { TrackingComponent } from './reports/tracking/tracking.component';
import { TranshipmentRouteEntryComponent } from './Master/TranshipmentRoute/transhipment-route-entry/transhipment-route-entry.component';
import { TranshipmentRouteListComponent } from './Master/TranshipmentRoute/transhipment-route-list/transhipment-route-list.component';
import { AuxiliaryBillListComponent } from './transactions/AuxiliaryBill/auxiliary-bill-list/auxiliary-bill-list.component';
import { AuxiliaryBillEntryComponent } from './transactions/AuxiliaryBill/auxiliary-bill-entry/auxiliary-bill-entry.component';
import { BillsummaryreportComponent } from './reports/billsummaryreport/billsummaryreport.component';
import { MathadiContractListComponent } from './Master/MathadiContract/mathadi-contract-list/mathadi-contract-list.component';
import { MathadiContractEntryComponent } from './Master/MathadiContract/mathadi-contract-entry/mathadi-contract-entry.component';
import { OTCinwardviewlistComponent } from './transactions/OTCInward/otcinwardviewlist/otcinwardviewlist.component';
import { OTCinwardentryComponent } from './transactions/OTCInward/otcinwardentry/otcinwardentry.component';
import { SngtSettlementListComponent } from './transactions/SettlementEntrySngt/sngt-settlement-list/sngt-settlement-list.component';
import { SngtSettlementEntryComponent } from './transactions/SettlementEntrySngt/sngt-settlement-entry/sngt-settlement-entry.component';
import { ReportManagerViewListComponent } from './Master/ReportManager/report-manager-view-list/report-manager-view-list.component';
import { ReportManagerEntryComponent } from './Master/ReportManager/report-manager-entry/report-manager-entry.component';
import { MathadiEntryListComponent } from './Master/MathadiEntry/mathadi-entry-list/mathadi-entry-list.component';
import { MathadiEntryComponent } from './Master/MathadiEntry/mathadi-entry/mathadi-entry.component';
import { LhsadvanceListComponent } from './transactions/lhs/lhsadvance-list/lhsadvance-list.component';
import { LhsadvanceentryComponent } from './transactions/lhs/lhsadvanceentry/lhsadvanceentry.component';
import { ComponentMasterListComponent } from './Master/ComponentMaster/component-master-list/component-master-list.component';
import { ComponentMasterEntryComponent } from './Master/ComponentMaster/component-master-entry/component-master-entry.component';
import { PartydivisorviewlistComponent } from './Master/PartyDivisor/partydivisorviewlist/partydivisorviewlist.component';
import { PartydivisorentryComponent } from './Master/PartyDivisor/partydivisorentry/partydivisorentry.component';
import { DispatchReportComponent } from './reports/dispatch-report/dispatch-report.component';
import { MISReportComponent } from './reports/misreport/misreport.component';
import { LocalRouteListComponent } from './Master/Local Route/local-route-list/local-route-list.component';
import { LocalRouteEntryComponent } from './Master/Local Route/local-route-entry/local-route-entry.component';
import { TmsSubReports } from './dashboards/tmsoperation/TmsSubReports/TmsSubReports.component';
import { RouteUtilityViewlistComponent } from './Master/RouteUtility/route-utility-viewlist/route-utility-viewlist.component';
import { RouteUtilityEntryComponent } from './Master/RouteUtility/route-utility-entry/route-utility-entry.component';
import { AdvanceReportComponent } from './reports/advance-report/advance-report.component';
import { ErrorComponent } from '../Components/error/error.component';
import { WorkshopdashComponent } from './WebtransDashboard/workshopdash/workshopdash.component';
import { BranchOperationsDashboardComponent } from './WebtransDashboard/operationbranchdashboard/branch-operations-dashboard.component';
import { FinanceDashboardComponent } from './WebtransDashboard/financedashboard/finance-dashboard.component';
import { OperationDashboardComponent } from './WebtransDashboard/operationdashboard/operation-dashboard.component';
import { BranchPerformanceDashboardComponent } from './WebtransDashboard/branchperformance/branch-performance-dashboard.component';
import { GcpendingforpodComponent } from './reports/gcpendingforpod/gcpendingforpod.component';
import { GcpendingforlhsComponent } from './reports/gcpendingforlhs/gcpendingforlhs.component';
import { EwaybillextentionreportComponent } from './reports/ewaybillextentionreport/ewaybillextentionreport.component';
import { GstrreportComponent } from './reports/gstrreport/gstrreport.component';
import { HDFCEnetReportComponent } from './reports/hdfc-enet-report/hdfc-enet-report.component';
import { DocketcostingNewComponent } from './reports/DockateCostingReport/docketcosting-new/docketcosting-new.component';
import { ExpenseuploadComponent } from './Upload/expenseupload/expenseupload.component';
import { FastaguploadComponent } from './Upload/fastagupload/fastagupload.component';
import { FueluploadComponent } from './Upload/fuelupload/fuelupload.component';
import { RtochallencomponentComponent } from './reports/rtochallencomponent/rtochallencomponent.component';
import { BankReconciliationComponent } from './reports/bank-reconciliation/bank-reconciliation.component';
import { TdsReportComponent } from './reports/tds-report/tds-report.component';
import { GstReconciliationComponent } from './reconciliation/gst-reconciliation/gst-reconciliation.component';
import { TdsReconciliationComponent } from './reconciliation/tds-reconciliation/tds-reconciliation.component';
import { PayableoutstandingBDComponent } from './reports/payableoutstanding-bd/payableoutstanding-bd.component';
import { LhsRateListComponent } from './Master/LhsRate/lhs-rate-list/lhs-rate-list.component';
import { LhsRateEntryComponent } from './Master/LhsRate/lhs-rate-entry/lhs-rate-entry.component';
import { StaticRateConfigurationComponent } from './Master/StaticRateConfiguration/static-rate-configuration.component';
import { VehicleTripReportComponent } from './reports/VehicleTripReport/vehicle-trip-report/vehicle-trip-report.component';
import { VehicleProfitabilityComponent } from './reports/vehicle-profitability/vehicle-profitability.component';
import { RecievableoutstandingBdComponent } from './reports/recievableoutstanding-bd/recievableoutstanding-bd.component';
import { GstrnccreportComponent } from './reports/gstrnccreport/gstrnccreport.component';
import { LrChargesGstreportComponent } from './reports/LrChargesGstreport/lr-charges-gstreport/lr-charges-gstreport.component';
import { GcPendingForftlLhsComponent } from './reports/gc-pending-forftl-lhs/gc-pending-forftl-lhs.component';
import { BillsubmissionreportComponent } from './reports/billsubmissionreport/billsubmissionreport.component';
import { DeductionReportComponent } from './reports/deduction-report/deduction-report.component';
import { DieselReportComponent } from './reports/diesel-report/diesel-report.component';
import { MonthlyviewreportComponent } from './reports/monthlyviewreport/monthlyviewreport.component';
import { GcpendingforpoduploadComponent } from './reports/gcpendingforpodupload/gcpendingforpodupload.component';
import { BillsubmissionregisterreportComponent } from './reports/billsubmissionregisterreport/billsubmissionregisterreport.component';
import { PaymententryoldComponent } from './transactions/Payment_old/paymententryold/paymententryold.component';
import { PaymentlistoldComponent } from './transactions/Payment_old/paymentlistold/paymentlistold.component';
import { ReceiptlistoldComponent } from './transactions/Receiptold/receiptlistold/receiptlistold.component';
import { ReceiptentryoldComponent } from './transactions/Receiptold/receiptentryold/receiptentryold.component';
import { ContaineroffloadingComponent } from './Master/containeroffloading/containeroffloading-entrypage/containeroffloading.component';
import { ContaineroffloadingViewlistComponent } from './Master/containeroffloading/containeroffloading-viewlist/containeroffloading-viewlist.component';
import { CashFlowComponent } from './reports/statement-working/cash-flow.component';
import { FundFlowComponent } from './reports/statement-working/fund-flow.component';
import { LhsprintComponent } from '../Components/Lhs-print/lhsprint/lhsprint.component';
import { PrintConfigurationComponent } from '../Components/Print/print-configuration/print-configuration.component';
import { UiFieldConfigurationComponent } from './Master/UiFieldConfiguration/ui-field-configuration.component';

const routes: Routes = [
  {
    path: '',
    component: DomainComponent,
    canActivateChild: [DomainGuard],
    children: [
      {
        path: '',
        redirectTo: 'home',
        pathMatch: 'full',
      },
      {
        path: 'home',
        component: HomeComponent,
        // canActivate: [DomainGuard],
        data: {
          componentName: 'HomeComponent',
          route: 'home',
          SideBar: false,
          bypass: true,
        },
      },
      {
        path: 'error',
        component: ErrorComponent,
        data: {
          componentName: 'ErrorComponent',
          route: 'error',
          SideBar: false,
          bypass: true,
        },
      },
      {
        path: 'dashboard',
        component: DashboardComponent,
        //canActivate: [DomainGuard],
        data: {
          componentName: 'DashboardComponent',
          route: 'dashboard',
          SideBar: true,
        },
      },

      // reusable components does not need route
      //{ path: 'map', component: MapComponent, canActivate: [DomainGuard] },

      //user  this component does not need route
      //{ path: 'profile', component: profileComponent , canActivate: [DomainGuard]},
      {
        path: 'poc',
        component: PocComponent,
        data: {
          componentName: 'PocComponent',
          route: 'poc',
          SideBar: true,
        },
      },
      {
        path: 'ProfitLoss',
        component: ProfitLossComponent,
        data: {
          componentName: 'ProfitLossComponent',
          route: 'ProfitLoss',
          SideBar: true,
        },
      },
      {
        path: 'GdmViewList',
        component: GdmviewlistComponent,
        data: {
          componentName: 'GdmviewlistComponent',
          route: 'GdmViewList',
          SideBar: true,
        },
      },
      {
        path: 'GdmEntry',
        component: GdmentryComponent,
        data: {
          componentName: 'GdmentryComponent',
          route: 'GdmEntry',
          SideBar: false,
        },
      },
      {
        path: 'LhsViewList',
        component: LhsviewlistComponent,
        data: {
          componentName: 'LhsviewlistComponent',
          route: 'LhsViewList',
          SideBar: true,
        },
      },
      {
        path: 'LhsEntry',
        component: LhsentryComponent,
        data: {
          componentName: 'LhsentryComponent',
          route: 'LhsEntry',
          SideBar: false,
        },
      },
      {
        path: 'CashMemoList',
        component: CashMemoListComponent,
        data: {
          componentName: 'CashMemoListComponent',
          route: 'CashMemoList',
          SideBar: true,
        },
      },
      {
        path: 'CashMemoEntry',
        component: CashMemoEntryComponent,
        data: {
          componentName: 'CashMemoEntryComponent',
          route: 'CashMemoEntry',
          SideBar: false,
        },
      },
      {
        path: 'DRSList',
        component: DRSListComponent,
        data: {
          componentName: 'DRSListComponent',
          route: 'DRSList',
          SideBar: true,
        },
      },
      {
        path: 'DRSEntry',
        component: DrsEntryComponent,
        data: {
          componentName: 'DrsEntryComponent',
          route: 'DRSEntry',
          SideBar: false,
        },
      },
      {
        path: 'DrsEntryCommon',
        component: DrsentrycommonComponent,
        data: {
          componentName: 'DrsentrycommonComponent',
          route: 'DrsEntryCommon',
          SideBar: false,
        },
      },
      {
        path: 'SettlementList',
        component: SettlementListComponent,
        data: {
          componentName: 'SettlementListComponent',
          route: 'SettlementList',
          SideBar: true,
        },
      },
      {
        path: 'SettlementEntry',
        component: SettlementEntryComponent,
        data: {
          componentName: 'SettlementEntryComponent',
          route: 'SettlementEntry',
          SideBar: false,
        },
      },
      {
        path: 'SettlementListsngt',
        component: SngtSettlementListComponent,
        data: {
          componentName: 'SngtSettlementListComponent',
          route: 'SettlementListsngt',
          SideBar: true,
        },
      },
      {
        path: 'SettlementEntrysngt',
        component: SngtSettlementEntryComponent,
        data: {
          componentName: 'SngtSettlementEntryComponent',
          route: 'SettlementEntrysngt',
          SideBar: false,
        },
      },
      {
        path: 'ParkDispatch',
        component: ParkDispatchComponent,
        data: {
          componentName: 'ParkDispatchComponent',
          route: 'ParkDispatch',
          SideBar: true,
        },
      },
      {
        path: 'LAREntry',
        component: LAREntryComponent,
        data: {
          componentName: 'LAREntryComponent',
          route: 'LAREntry',
          SideBar: false,
        },
      },
      {
        path: 'LARList',
        component: LarListComponent,
        data: {
          componentName: 'LarListComponent',
          route: 'LARList',
          SideBar: true,
        },
      },
      {
        path: 'poco',
        component: PocoComponent,
        data: {
          componentName: 'PocoComponent',
          route: 'poco',
          SideBar: false,
        },
      },
      {
        path: 'dashboard',
        component: DashboardComponent,
        data: {
          componentName: 'DashboardComponent',
          route: 'dashboard',
          SideBar: true,
        },
      },
      {
        path: 'mystock',
        component: MystockComponent,
        data: {
          componentName: 'MystockComponent',
          route: 'mystock',
          SideBar: true,
        },
      },
      {
        path: 'outstandingreceivable',
        component: OutstandingreceivableComponent,
        data: {
          componentName: 'OutstandingreceivableComponent',
          route: 'outstandingreceivable',
          SideBar: true,
        },
      },
      {
        path: 'LedgerBook',
        component: LedgerbookComponent,
        data: {
          componentName: 'LedgerbookComponent',
          route: 'LedgerBook',
          SideBar: true,
        },
      },
      {
        path: 'AdditionalEntry',
        component: AdditionalChargesEntryComponent,
        data: {
          componentName: 'AdditionalChargesEntryComponent',
          route: 'AdditionalEntry',
          SideBar: false,
        },
      },
      {
        path: 'AdditionalList',
        component: AdditionalChargesListComponent,
        data: {
          componentName: 'AdditionalChargesListComponent',
          route: 'AdditionalList',
          SideBar: true,
        },
      },
      {
        path: 'VehicleEntry',
        component: VehicleentryComponent,
        data: {
          componentName: 'VehicleentryComponent',
          route: 'VehicleEntry',
          SideBar: false,
        },
      },
      {
        path: 'VehicleList',
        component: VehiclelistComponent,
        data: {
          componentName: 'VehiclelistComponent',
          route: 'VehicleList',
          SideBar: true,
        },
      },
      {
        path: 'assettransferentry',
        component: AssetTransferEntryComponent,
        data: {
          componentName: 'AssetTransferEntryComponent',
          route: 'assettransferentry',
          SideBar: false,
        },
      },
      {
        path: 'assettransferviewlist',
        component: AssetTransferViewlistComponent,
        data: {
          componentName: 'AssetTransferViewlistComponent',
          route: 'assettransferviewlist',
          SideBar: true,
        },
      },
      {
        path: 'GRNViewlist',
        component: GRNviewlistComponent,
        data: {
          componentName: 'GRNviewlistComponent',
          route: 'GRNViewlist',
          SideBar: true,
        },
      },
      {
        path: 'GRNEntry',
        component: GRNentryComponent,
        data: {
          componentName: 'GRNentryComponent',
          route: 'GRNEntry',
          SideBar: false,
        },
      },
      {
        path: 'purchase-orderViewList',
        component: PurchaseOrderViewListComponent,
        data: {
          componentName: 'PurchaseOrderViewListComponent',
          route: 'purchase-orderViewList',
          SideBar: true,
        },
      },
      {
        path: 'purchase-orderEntry',
        component: PurchaseOrderComponent,
        data: {
          componentName: 'PurchaseOrderComponent',
          route: 'purchase-orderEntry',
          SideBar: false,
        },
      },
      {
        path: 'ReceiptViewList',
        component: ReceiptviewlistComponent,
        data: {
          componentName: 'ReceiptviewlistComponent',
          route: 'ReceiptViewList',
          SideBar: true,
        },
      },
      {
        path: 'ReceiptEntry',
        component: ReceiptentryComponent,
        data: {
          componentName: 'ReceiptentryComponent',
          route: 'ReceiptEntry',
          SideBar: false,
        },
      },

      //old
      {
        path: 'ReceiptViewList_o',
        component: ReceiptlistoldComponent,
        data: {
          componentName: 'ReceiptlistoldComponent',
          route: 'ReceiptViewList_o',
          SideBar: true,
        },
      },
      {
        path: 'ReceiptEntry_o',
        component: ReceiptentryoldComponent,
        data: {
          componentName: 'ReceiptentryoldComponent',
          route: 'ReceiptEntry_o',
          SideBar: false,
        },
      },

      {
        path: 'DispatchReport',
        component: DispatchReportComponent,
        data: {
          componentName: 'DispatchReportComponent',
          route: 'DispatchReport',
          SideBar: true,
        },
      },
      {
        path: 'MISReport',
        component: MISReportComponent,
        data: {
          componentName: 'MISReportComponent',
          route: 'MISReport',
          SideBar: true,
        },
      },
      {
        path: 'assetAllocationEntry',
        component: AssetAllocationEntryComponent,
        data: {
          componentName: 'AssetAllocationEntryComponent',
          route: 'assetAllocationEntry',
          SideBar: false,
        },
      },
      {
        path: 'assetAllocationViewlist',
        component: AssetAllocationViewlistComponent,
        data: {
          componentName: 'AssetAllocationViewlistComponent',
          route: 'assetAllocationViewlist',
          SideBar: true,
        },
      },
      {
        path: 'RouteList',
        component: RouteListComponent,
        data: {
          componentName: 'RouteListComponent',
          route: 'RouteList',
          SideBar: true,
        },
      },
      {
        path: 'RouteEntry',
        component: RouteEntryComponent,
        data: {
          componentName: 'RouteEntryComponent',
          route: 'RouteEntry',
          SideBar: false,
        },
      },
      {
        path: 'PendingForBillEntry',
        component: PendingForBillEntryComponent,
        data: {
          componentName: 'PendingForBillEntryComponent',
          route: 'PendingForBillEntry',
          SideBar: true,
        },
      },
      {
        path: 'CreditInvoiceList',
        component: CreditInvoiceListComponent,
        data: {
          componentName: 'CreditInvoiceListComponent',
          route: 'CreditInvoiceList',
          SideBar: true,
        },
      },
      {
        path: 'CreditInvoiceEntry',
        component: CreditInvoiceEntryComponent,
        data: {
          componentName: 'CreditInvoiceEntryComponent',
          route: 'CreditInvoiceEntry',
          SideBar: false,
        },
      },
      {
        path: 'SubmissionList',
        component: SubmissionListComponent,
        data: {
          componentName: 'SubmissionListComponent',
          route: 'SubmissionList',
          SideBar: true,
        },
      },
      {
        path: 'SubmissionEntry',
        component: SubmissionEntryComponent,
        data: {
          componentName: 'SubmissionEntryComponent',
          route: 'SubmissionEntry',
          SideBar: false,
        },
      },
      {
        path: 'PreCntrEntry',
        component: PreContractEntryComponent,
        data: {
          componentName: 'PreContractEntryComponent',
          route: 'PreCntrEntry',
          SideBar: false,
        },
      },
      {
        path: 'PreCntrViewList',
        component: PreContractViewListComponent,
        data: {
          componentName: 'PreContractViewListComponent',
          route: 'PreCntrViewList',
          SideBar: true,
        },
      },
      {
        path: 'index',
        component: IndexComponent,
        data: {
          componentName: 'IndexComponent',
          route: 'index',
          SideBar: true,
        },
      },
      {
        path: 'VcEntry',
        component: VechiletatentryComponent,
        data: {
          componentName: 'VechiletatentryComponent',
          route: 'VcEntry',
          SideBar: false,
        },
      },
      {
        path: 'vehicleList',
        component: VechileTatComponent,
        data: {
          componentName: 'VechileTatComponent',
          route: 'vehicleList',
          SideBar: true,
        },
      },
      {
        path: 'tripreport',
        component: TripreportComponent,
        data: {
          componentName: 'TripreportComponent',
          route: 'tripreport',
          SideBar: true,
        },
      },
      {
        path: 'pendingtrip',
        component: PendingtripComponent,
        data: {
          componentName: 'PendingtripComponent',
          route: 'pendingtrip',
          SideBar: true,
        },
      },

      {
        path: 'AssetRepairEntry',
        component: AssetRepairEntryComponent,
        data: {
          componentName: 'AssetRepairEntryComponent',
          route: 'AssetRepairEntry',
          SideBar: false,
        },
      },
      {
        path: 'AssetRepairViewList',
        component: AssetRepairViewListComponent,
        data: {
          componentName: 'AssetRepairViewListComponent',
          route: 'AssetRepairViewList',
          SideBar: true,
        },
      },
      {
        path: 'DockettatList',
        component: DockettatviewlistComponent,
        data: {
          componentName: 'DockettatviewlistComponent',
          route: 'DockettatList',
          SideBar: true,
        },
      },
      {
        path: 'DockettatEntry',
        component: DocketTATComponent,
        data: {
          componentName: 'DocketTATComponent',
          route: 'DockettatEntry',
          SideBar: false,
        },
      },
      {
        path: 'indent',
        component: IndentComponent,
        data: {
          componentName: 'IndentComponent',
          route: 'indent',
          SideBar: false,
        },
      },
      {
        path: 'indentlist',
        component: IndentlistComponent,
        data: {
          componentName: 'IndentlistComponent',
          route: 'indentlist',
          SideBar: true,
        },
      },
      {
        path: 'StockTransferEntry',
        component: StocktransferentryComponent,
        data: {
          componentName: 'StocktransferentryComponent',
          route: 'StockTransferEntry',
          SideBar: false,
        },
      },
      {
        path: 'StockTransferViewlist',
        component: StocktransferviewlistComponent,
        data: {
          componentName: 'StocktransferviewlistComponent',
          route: 'StockTransferViewlist',
          SideBar: true,
        },
      },

      {
        path: 'PodReceivinglist',
        component: PodreceivinglistComponent,
        data: {
          componentName: 'PodreceivinglistComponent',
          route: 'PodReceivinglist',
          SideBar: true,
        },
      },
      {
        path: 'PodReceivingentry',
        component: PodReceivingentryComponent,
        data: {
          componentName: 'PodReceivingentryComponent',
          route: 'PodReceivingentry',
          SideBar: false,
        },
      },
      {
        path: 'PodForwardinglist',
        component: PodforwardinglistComponent,
        data: {
          componentName: 'PodforwardinglistComponent',
          route: 'PodForwardinglist',
          SideBar: true,
        },
      },
      {
        path: 'PodForwardingentry',
        component: PodforwardingentryComponent,
        data: {
          componentName: 'PodforwardingentryComponent',
          route: 'PodForwardingentry',
          SideBar: false,
        },
      },
      {
        path: 'Tolltaxdetaillist',
        component: TolltaxdetaillistComponent,
        data: {
          componentName: 'TolltaxdetaillistComponent',
          route: 'Tolltaxdetaillist',
          SideBar: true,
        },
      },
      {
        path: 'Tolltaxdetailentry',
        component: TolltaxdetailentryComponent,
        data: {
          componentName: 'TolltaxdetailentryComponent',
          route: 'Tolltaxdetailentry',
          SideBar: false,
        },
      },
      {
        path: 'Tripclosinglist',
        component: TripClosinglistComponent,
        data: {
          componentName: 'TripClosinglistComponent',
          route: 'Tripclosinglist',
          SideBar: true,
        },
      },
      {
        path: 'Tripclosingentry',
        component: TripClosingentryComponent,
        data: {
          componentName: 'TripClosingentryComponent',
          route: 'Tripclosingentry',
          SideBar: false,
        },
      },
      {
        path: 'TripPrint',
        component: TripPrintComponent,
        data: {
          componentName: 'TripPrintComponent',
          route: 'TripPrint',
          SideBar: false,
        },
      },
       {
        path: 'DynamicPrint',
        component: LhsprintComponent,
        data: { componentName: 'LhsprintComponent', route: 'DynamicPrint', SideBar: false, bypass: true },
      },
      {
        path: 'PrintConfiguration',
        component: PrintConfigurationComponent,
        data: { componentName: 'PrintConfigurationComponent', route: 'PrintConfiguration', SideBar: true },
      },
      {
        path: 'BillForwardinglist',
        component: BillforwardinglistComponent,
        data: {
          componentName: 'BillforwardinglistComponent',
          route: 'BillForwardinglist',
          SideBar: true,
        },
      },
      {
        path: 'BillForwardingentry',
        component: BillforwardingentryComponent,
        data: {
          componentName: 'BillforwardingentryComponent',
          route: 'BillForwardingentry',
          SideBar: false,
        },
      },
      {
        path: 'BillReceivingentry',
        component: BillreceivingentryComponent,
        data: {
          componentName: 'BillreceivingentryComponent',
          route: 'BillReceivingentry',
          SideBar: false,
        },
      },
      {
        path: 'BillReceivinglist',
        component: BillreceivinglistComponent,
        data: {
          componentName: 'BillreceivinglistComponent',
          route: 'BillReceivinglist',
          SideBar: true,
        },
      },
      {
        path: 'BillSubmissionlist',
        component: BillsubmissionlistComponent,
        data: {
          componentName: 'BillsubmissionlistComponent',
          route: 'BillSubmissionlist',
          SideBar: true,
        },
      },
      {
        path: 'BillSubmissionentry',
        component: BillsubmissionentryComponent,
        data: {
          componentName: 'BillsubmissionentryComponent',
          route: 'BillSubmissionentry',
          SideBar: false,
        },
      },
      {
        path: 'billsummaryreport',
        component: BillsummaryreportComponent,
        data: {
          componentName: 'BillsummaryreportComponent',
          route: 'billsummaryreport',
          SideBar: true,
        },
      },

      {
        path: 'PodSubmissionlist',
        component: PodsubmissionlistComponent,
        data: {
          componentName: 'PodsubmissionlistComponent',
          route: 'PodSubmissionlist',
          SideBar: true,
        },
      },
      {
        path: 'PodSubmissionentry',
        component: PodsubmissionentryComponent,
        data: {
          componentName: 'PodsubmissionentryComponent',
          route: 'PodSubmissionentry',
          SideBar: false,
        },
      },

      {
        path: 'batteryentry',
        component: BatteryEntryComponent,
        data: {
          componentName: 'BatteryEntryComponent',
          route: 'batteryentry',
          SideBar: false,
        },
      },
      {
        path: 'batterylist',
        component: BatteryListComponent,
        data: {
          componentName: 'BatteryListComponent',
          route: 'batterylist',
          SideBar: true,
        },
      },
      {
        path: 'tyreInventoryentry',
        component: TyreInventoryEntryComponent,
        data: {
          componentName: 'TyreInventoryEntryComponent',
          route: 'tyreInventoryentry',
          SideBar: false,
        },
      },
      {
        path: 'tyreInventorylist',
        component: TyreInventoryListComponent,
        data: {
          componentName: 'TyreInventoryListComponent',
          route: 'tyreInventorylist',
          SideBar: true,
        },
      },
      {
        path: 'hsnmasterlist',
        component: HsnmasterlistComponent,
        data: {
          componentName: 'HsnmasterlistComponent',
          route: 'hsnmasterlist',
          SideBar: true,
        },
      },
      {
        path: 'hsnmasterentry',
        component: HsnmasterentryComponent,
        data: {
          componentName: 'HsnmasterentryComponent',
          route: 'hsnmasterentry',
          SideBar: false,
        },
      },

      {
        path: 'PurchaseEntry',
        component: PurchaseEntryComponent,
        data: {
          componentName: 'PurchaseEntryComponent',
          route: 'PurchaseEntry',
          SideBar: false,
        },
      },
      {
        path: 'Purchaseviewlist',
        component: PurchaseViewListComponent,
        data: {
          componentName: 'PurchaseViewListComponent',
          route: 'Purchaseviewlist',
          SideBar: true,
        },
      },
      {
        path: 'PartEntry',
        component: PartEntryComponent,
        data: {
          componentName: 'PartEntryComponent',
          route: 'PartEntry',
          SideBar: false,
        },
      },
      {
        path: 'Partviewlist',
        component: PartViewlistComponent,
        data: {
          componentName: 'PartViewlistComponent',
          route: 'Partviewlist',
          SideBar: true,
        },
      },
      {
        path: 'cityviewlist',
        component: CityviewlistComponent,
        data: {
          componentName: 'CityviewlistComponent',
          route: 'cityviewlist',
          SideBar: true,
        },
      },
      {
        path: 'cityentry',
        component: CityentryComponent,
        data: {
          componentName: 'CityentryComponent',
          route: 'cityentry',
          SideBar: false,
        },
      },
      {
        path: 'RegionEntry',
        component: RegionEntyComponent,
        data: {
          componentName: 'RegionEntyComponent',
          route: 'RegionEntry',
          SideBar: false,
        },
      },
      {
        path: 'RegionViewList',
        component: RegionViewlistComponent,
        data: {
          componentName: 'RegionViewlistComponent',
          route: 'RegionViewList',
          SideBar: true,
        },
      },
      {
        path: 'vehicleupload',
        component: VehicleuploadComponent,
        data: {
          componentName: 'VehicleuploadComponent',
          route: 'vehicleupload',
          SideBar: true,
        },
      },
      {
        path: 'branchupload',
        component: BranchuploadComponent,
        data: {
          componentName: 'BranchuploadComponent',
          route: 'branchupload',
          SideBar: true,
        },
      },
      {
        path: 'partyupload',
        component: PartyuploadComponent,
        data: {
          componentName: 'PartyuploadComponent',
          route: 'partyupload',
          SideBar: true,
        },
      },

      {
        path: 'expenseentry',
        component: ExpenseEntryComponent,
        data: {
          componentName: 'ExpenseEntryComponent',
          route: 'expenseentry',
          SideBar: false,
        },
      },
      {
        path: 'expenselist',
        component: ExpenseListComponent,
        data: {
          componentName: 'ExpenseListComponent',
          route: 'expenselist',
          SideBar: true,
        },
      },
      {
        path: 'ftllhsentry',
        component: FtllhsentryComponent,
        data: {
          componentName: 'FtllhsentryComponent',
          route: 'ftllhsentry',
          SideBar: false,
        },
      },
      {
        path: 'ftllhsviewlist',
        component: FtllhsviewlistComponent,
        data: {
          componentName: 'FtllhsviewlistComponent',
          route: 'ftllhsviewlist',
          SideBar: true,
        },
      },

      {
        path: 'workorderentry',
        component: WorkOrderEntryComponent,
        data: {
          componentName: 'WorkOrderEntryComponent',
          route: 'workorderentry',
          SideBar: false,
        },
      },
      {
        path: 'workorderlist',
        component: WorkOrderListComponent,
        data: {
          componentName: 'WorkOrderListComponent',
          route: 'workorderlist',
          SideBar: true,
        },
      },
      {
        path: 'jobsubtypeentry',
        component: JobSubTypeEntryComponent,
        data: {
          componentName: 'JobSubTypeEntryComponent',
          route: 'jobsubtypeentry',
          SideBar: false,
        },
      },
      {
        path: 'servicesubjobentry',
        component: ServicesubJobEntryComponent,
        data: {
          componentName: 'ServicesubJobEntryComponent',
          route: 'servicesubjobentry',
          SideBar: false,
        },
      },
       {
        path: 'uifieldconfiguration',
        component: UiFieldConfigurationComponent,
        data: {
          componentName: 'UiFieldConfigurationComponent',
          route: 'uifieldconfiguration',
          SideBar: true,
        },
      },
      {
        path: 'serviceentry',
        component: ServiceEntryComponent,
        data: {
          componentName: 'ServiceEntryComponent',
          route: 'serviceentry',
          SideBar: false,
        },
      },
      {
        path: 'servicelist',
        component: ServiceEntryListComponent,
        data: {
          componentName: 'ServiceEntryListComponent',
          route: 'servicelist',
          SideBar: false,
        },
      },

      {
        path: 'repairReceiveEntry',
        component: RepairReceiveEntryComponent,
        data: {
          componentName: 'RepairReceiveEntryComponent',
          route: 'repairReceiveEntry',
          SideBar: false,
        },
      },
      {
        path: 'repairReceiveViewList',
        component: RepairReceiveViewListComponent,
        data: {
          componentName: 'RepairReceiveViewListComponent',
          route: 'repairReceiveViewList',
          SideBar: true,
        },
      },
      {
        path: 'userlist',
        component: UserlistComponent,
        data: {
          componentName: 'UserlistComponent',
          route: 'userlist',
          SideBar: true,
        },
      },

      {
        path: 'Billsubmissionregisterreport',
        component: BillsubmissionregisterreportComponent,
        data: {
          componentName: 'BillsubmissionregisterreportComponent',
          route: 'Billsubmissionregisterreport',
          SideBar: true,
        },
      },
      {
        path: 'userentry',
        component: UserentryComponent,
        data: {
          componentName: 'UserentryComponent',
          route: 'userentry',
          SideBar: false,
        },
      },
      {
        path: 'roleviewlist',
        component: RoleviewlistComponent,
        data: {
          componentName: 'RoleviewlistComponent',
          route: 'roleviewlist',
          SideBar: true,
        },
      },
      {
        path: 'roleentry',
        component: RoleentryComponent,
        data: {
          componentName: 'RoleentryComponent',
          route: 'roleentry',
          SideBar: false,
        },
      },
      {
        path: 'fleetlhsentry',
        component: FleetLhsentryComponent,
        data: {
          componentName: 'FleetLhsentryComponent',
          route: 'fleetlhsentry',
          SideBar: false,
        },
      },
      {
        path: 'fleetlhsviewlist',
        component: FleetlhsviewlistComponent,
        data: {
          componentName: 'FleetlhsviewlistComponent',
          route: 'fleetlhsviewlist',
          SideBar: true,
        },
      },
      {
        path: 'salescontractentry',
        component: SalescontractentryComponent,
        data: {
          componentName: 'SalescontractentryComponent',
          route: 'salescontractentry',
          SideBar: false,
        },
      },
      {
        path: 'salescontractlist',
        component: SalescontractlistComponent,
        data: {
          componentName: 'SalescontractlistComponent',
          route: 'salescontractlist',
          SideBar: true,
        },
      },
      {
        path: 'CategoryEntry',
        component: ItemCategoryEntryComponent,
        data: {
          componentName: 'ItemCategoryEntryComponent',
          route: 'CategoryEntry',
          SideBar: false,
        },
      },
      {
        path: 'CategoryViewList',
        component: ItemCategoryViewListComponent,
        data: {
          componentName: 'ItemCategoryViewListComponent',
          route: 'CategoryViewList',
          SideBar: true,
        },
      },
      {
        path: 'tdsentry',
        component: TdsEntryComponent,
        data: {
          componentName: 'TdsEntryComponent',
          route: 'tdsentry',
          SideBar: false,
        },
      },
      {
        path: 'tdslist',
        component: TdslistComponent,
        data: {
          componentName: 'TdslistComponent',
          route: 'tdslist',
          SideBar: true,
        },
      },
      {
        path: 'consignmentlist',
        component: ConsignmentListComponent,
        data: {
          componentName: 'ConsignmentListComponent',
          route: 'consignmentlist',
          SideBar: true,
        },
      },
      {
        path: 'consignmententry',
        component: ConsignmentEntryComponent,
        data: {
          componentName: 'ConsignmentEntryComponent',
          route: 'consignmententry',
          SideBar: false,
        },
      },
      {
        path: 'distanceviewlist',
        component: DistanceviewlistComponent,
        data: {
          componentName: 'DistanceviewlistComponent',
          route: 'distanceviewlist',
          SideBar: true,
        },
      },
      {
        path: 'distanceentry',
        component: DistanceentryComponent,
        data: {
          componentName: 'DistanceentryComponent',
          route: 'distanceentry',
          SideBar: false,
        },
      },
      {
        path: 'FuelList',
        component: FuellistComponent,
        data: {
          componentName: 'FuellistComponent',
          route: 'FuelList',
          SideBar: true,
        },
      },
      {
        path: 'FuelEntry',
        component: FuelentryComponent,
        data: {
          componentName: 'FuelentryComponent',
          route: 'FuelEntry',
          SideBar: false,
        },
      },
      {
        path: 'driverlist',
        component: DriverlistComponent,
        data: {
          componentName: 'DriverlistComponent',
          route: 'driverlist',
          SideBar: true,
        },
      },
      {
        path: 'driverentry',
        component: DriverentryComponent,
        data: {
          componentName: 'DriverentryComponent',
          route: 'driverentry',
          SideBar: false,
        },
      },
      {
        path: 'partylist',
        component: PartylistComponent,
        data: {
          componentName: 'PartylistComponent',
          route: 'partylist',
          SideBar: true,
        },
      },
      {
        path: 'partyentry',
        component: PartyentryComponent,
        data: {
          componentName: 'PartyentryComponent',
          route: 'partyentry',
          SideBar: false,
        },
      },

      {
        path: 'rfq-entry',
        component: RFQEntryComponent,
        data: {
          componentName: 'RFQEntryComponent',
          route: 'rfq-entry',
          SideBar: false,
        },
      },
      {
        path: 'rfq-list',
        component: RFQListComponent,
        data: {
          componentName: 'RFQListComponent',
          route: 'rfq-list',
          SideBar: true,
        },
      },
      {
        path: 'rfq-transentry',
        component: RFQTransEntryComponent,
        canActivate: [DomainGuard],
        data: {
          componentName: 'RfqTransEntryComponent',
          route: 'rfq-list',
          SideBar: true,
          anonymous: true,
        },
      },
      {
        path: 'first-mile-entry',
        component: FirstMileEntryComponent,
        data: {
          componentName: 'FirstMileEntryComponent',
          route: 'first-mile-entry',
          SideBar: false,
        },
      },
      {
        path: 'first-mile-list',
        component: FirstMileListComponent,
        data: {
          componentName: 'FirstMileListComponent',
          route: 'first-mile-list',
          SideBar: true,
        },
      },
      {
        path: 'LarEntryC1',
        component: Larentryc1Component,
        data: {
          componentName: 'Larentryc1Component',
          route: 'LarEntryC1',
          SideBar: false,
        },
      },
      {
        path: 'LarViewListC1',
        component: Larviewlistc1Component,
        data: {
          componentName: 'Larviewlistc1Component',
          route: 'LarViewListC1',
          SideBar: true,
        },
      },
      {
        path: 'CsApproval',
        component: CsapprovalscreenComponent,
        data: {
          componentName: 'CsapprovalscreenComponent',
          route: 'CsApproval',
          SideBar: true,
        },
      },
      {
        path: 'PaymentEntry',
        component: PaymentreceiptentryComponent,
        data: {
          componentName: 'PaymentreceiptentryComponent',
          route: 'PaymentEntry',
          SideBar: false,
        },
      },
      {
        path: 'PaymentViewList',
        component: PaymentreceiptviewlistComponent,
        data: {
          componentName: 'PaymentreceiptviewlistComponent',
          route: 'PaymentViewList',
          SideBar: true,
        },
      },

      //old

      {
        path: 'PaymentEntry_o',
        component: PaymententryoldComponent,
        data: {
          componentName: 'PaymententryoldComponent',
          route: 'PaymentEntry_o',
          SideBar: false,
        },
      },
      {
        path: 'PaymentViewList_o',
        component: PaymentlistoldComponent,
        data: {
          componentName: 'PaymentlistoldComponent',
          route: 'PaymentViewList_o',
          SideBar: true,
        },
      },
      {
        path: 'podupload',
        component: PoduploadComponent,
        data: {
          componentName: 'PoduploadComponent',
          route: 'podupload',
          SideBar: true,
        },
      },
      {
        path: 'stockupload',
        component: StockuploadComponent,
        data: {
          componentName: 'StockuploadComponent',
          route: 'stockupload',
          SideBar: true,
        },
      },
      {
        path: 'caperdashboard',
        component: CaperdashboardComponent,
        data: {
          componentName: 'CaperdashboardComponent',
          route: 'caperdashboard',
          SideBar: true,
        },
      },
      {
        path: 'newdashboard',
        component: NewdashboardComponent,
        data: {
          componentName: 'NewdashboardComponent',
          route: 'newdashboard',
          SideBar: true,
        },
      },
      {
        path: 'CreditRecoveryEntry',
        component: CreditrecoveryentryComponent,
        data: {
          componentName: 'CreditrecoveryentryComponent',
          route: 'CreditRecoveryEntry',
          SideBar: false,
        },
      },
      {
        path: 'otcinwardviewlist',
        component: OTCinwardviewlistComponent,
        data: {
          componentName: 'OTCinwardviewlistComponent',
          route: 'otcinwardviewlist',
          SideBar: true,
        },
      },
      {
        path: 'otcinwardentry',
        component: OTCinwardentryComponent,
        data: {
          componentName: 'OTCinwardentryComponent',
          route: 'otcinwardentry',
          SideBar: false,
        },
      },
      {
        path: 'CreditRecoveryList',
        component: CreditrecoverylistComponent,
        data: {
          componentName: 'CreditrecoverylistComponent',
          route: 'CreditRecoveryList',
          SideBar: true,
        },
      },
      {
        path: 'GeneralLedger',
        component: GeneralLedgerReportComponentComponent,
        data: {
          componentName: 'GeneralLedgerReportComponentComponent',
          route: 'GeneralLedger',
          SideBar: true,
        },
      },
      {
        path: 'branchmasterlist',
        component: BranchviewlistComponent,
        data: {
          componentName: 'BranchviewlistComponent',
          route: 'branchmasterlist',
          SideBar: true,
        },
      },
      {
        path: 'branchmasterentry',
        component: BranchentryComponent,
        data: {
          componentName: 'BranchentryComponent',
          route: 'branchmasterentry',
          SideBar: false,
        },
      },
      {
        path: 'tdsNatureEntry',
        component: TDSNatureEntryComponent,
        data: {
          componentName: 'TDSNatureEntryComponent',
          route: 'tdsNatureEntry',
          SideBar: false,
        },
      },
      {
        path: 'tdsNatureList',
        component: TDSNatureListComponent,
        data: {
          componentName: 'TDSNatureListComponent',
          route: 'tdsNatureList',
          SideBar: true,
        },
      },
      {
        path: 'maingroupmasterlist',
        component: MaingrouplistComponent,
        data: {
          componentName: 'MaingrouplistComponent',
          route: 'maingroupmasterlist',
          SideBar: true,
        },
      },
      {
        path: 'maingroupmasterentry',
        component: MaingroupentryComponent,
        data: {
          componentName: 'MaingroupentryComponent',
          route: 'maingroupmasterentry',
          SideBar: false,
        },
      },
      {
        path: 'VehicalTypeList',
        component: VehicalTypeViewlistComponent,
        data: {
          componentName: 'VehicalTypeViewlistComponent',
          route: 'VehicalTypeList',
          SideBar: true,
        },
      },
      {
        path: 'VehicalTyppeEntry',
        component: VehicalTypeEntryComponent,
        data: {
          componentName: 'VehicalTypeEntryComponent',
          route: 'VehicalTyppeEntry',
          SideBar: false,
        },
      },
      {
        path: 'CostCenterEntry',
        component: CostCenterEntryComponent,
        data: {
          componentName: 'CostCenterEntryComponent',
          route: 'CostCenterEntry',
          SideBar: false,
        },
      },
      {
        path: 'CostCenterViewList',
        component: CostCenterViewlistComponent,
        data: {
          componentName: 'CostCenterViewlistComponent',
          route: 'CostCenterViewList',
          SideBar: true,
        },
      },
      {
        path: 'CostCategoryViewList',
        component: CostCategoryViewListComponent,
        data: {
          componentName: 'CostCategoryViewListComponent',
          route: 'CostCategoryViewList',
          SideBar: true,
        },
      },
      {
        path: 'CostCategoryEntry',
        component: CostCategoryrEntryComponent,
        data: {
          componentName: 'CostCategoryrEntryComponent',
          route: 'CostCategoryEntry',
          SideBar: false,
        },
      },
      {
        path: 'Lhstransferlist',
        component: LhsTransferListComponent,
        data: {
          componentName: 'LhsTransferListComponent',
          route: 'Lhstransferlist',
          SideBar: true,
        },
      },
      {
        path: 'Lhstransferentry',
        component: LhsTransferEntryComponent,
        data: {
          componentName: 'LhsTransferEntryComponent',
          route: 'Lhstransferentry',
          SideBar: false,
        },
      },
      {
        path: 'LrCostingReport',
        component: DockateCostingReportComponent,
        data: {
          componentName: 'DockateCostingReportComponent',
          route: 'LrCostingReport',
          SideBar: true,
        },
      },
      {
        path: 'VendorCostingReport',
        component: DocketcostingNewComponent,
        data: {
          componentName: 'DocketcostingNewComponent',
          route: 'VendorCostingReport',
          SideBar: true,
        },
      },
      {
        path: 'TrialBalance',
        component: TrialBalanceComponent,
        data: {
          componentName: 'TrialBalanceComponent',
          route: 'TrialBalance',
          SideBar: true,
        },
      },
      {
        path: 'BalanceSheet',
        component: BalanceSheetComponent,
        data: {
          componentName: 'BalanceSheetComponent',
          route: 'BalanceSheet',
          SideBar: true,
        },
      },
      {
        path: 'CashFlow',
        component: CashFlowComponent,
        data: {
          componentName: 'CashFlowComponent',
          route: 'CashFlow',
          SideBar: true,
        },
      },
      {
        path: 'FundFlow',
        component: FundFlowComponent,
        data: {
          componentName: 'FundFlowComponent',
          route: 'FundFlow',
          SideBar: true,
        },
      },
      {
        path: 'LARListCaper',
        component: LarviewlistcaperComponent,
        data: {
          componentName: 'LarviewlistcaperComponent',
          route: 'LARListCaper',
          SideBar: true,
        },
      },
      {
        path: 'LAREntryCaper',
        component: LarentrycaperComponent,
        data: {
          componentName: 'LarentrycaperComponent',
          route: 'LAREntryCaper',
          SideBar: false,
        },
      },
      {
        path: 'servicedashboard',
        component: ServicedashboardComponent,
        data: {
          componentName: 'ServicedashboardComponent',
          route: 'servicedashboard',
          SideBar: true,
        },
      },
      {
        path: 'stocksummary',
        component: StocksummaryComponent,
        data: {
          componentName: 'StocksummaryComponent',
          route: 'stocksummary',
          SideBar: true,
        },
      },
      {
        path: 'stockupload',
        component: StockuploadComponent,
        data: {
          componentName: 'stockupload',
          route: 'stockupload',
          SideBar: true,
        },
      },
      {
        path: 'BookingRegister',
        component: BookingregisterComponent,
        data: {
          componentName: 'BookingregisterComponent',
          route: 'BookingRegister',
          SideBar: true,
        },
      },
      {
        path: 'BookingRegisterCustom',
        component: BookingregistercustomComponent,
        data: {
          componentName: 'BookingregistercustomComponent',
          route: 'BookingRegisterCustom',
          SideBar: true,
        },
      },

      {
        path: 'GodownStock',
        component: GodownstockComponent,
        data: {
          componentName: 'GodownstockComponent',
          route: 'GodownStock',
          SideBar: true,
        },
      },
      {
        path: 'GodownStockCustom',
        component: GodownstockcustomComponent,
        data: {
          componentName: 'GodownstockcustomComponent',
          route: 'GodownStockCustom',
          SideBar: true,
        },
      },
      {
        path: 'TopayPaidPending',
        component: TopaypaidpendingComponent,
        data: {
          componentName: 'TopaypaidpendingComponent',
          route: 'TopayPaidPending',
          SideBar: true,
        },
      },
      {
        path: 'TopayPaidPendingCustom',
        component: TopaypaidpendingcustomComponent,
        data: {
          componentName: 'TopaypaidpendingcustomComponent',
          route: 'TopayPaidPendingCustom',
          SideBar: true,
        },
      },

      {
        path: 'GdmSummary',
        component: GdmsummaryComponent,
        data: {
          componentName: 'GdmsummaryComponent',
          route: 'GdmSummary',
          SideBar: true,
        },
      },
      {
        path: 'LhsRegister',
        component: LhssummaryComponent,
        data: {
          componentName: 'LhssummaryComponent',
          route: 'LhsRegister',
          SideBar: true,
        },
      },
      {
        path: 'LrTransactionHistory',
        component: LrtransactionhistoryComponent,
        data: {
          componentName: 'LrtransactionhistoryComponent',
          route: 'LrTransactionHistory',
          SideBar: true,
        },
      },
      {
        path: 'FranchiseContractEntry',
        component: FranchisecontractentryComponent,
        data: {
          componentName: 'FranchisecontractentryComponent',
          route: 'FranchiseContractEntry',
          SideBar: false,
        },
      },
      {
        path: 'FranchiseContractList',
        component: FranchisecontractlistComponent,
        data: {
          componentName: 'FranchisecontractlistComponent',
          route: 'FranchiseContractList',
          SideBar: true,
        },
      },
      {
        path: 'PurchaseContractList',
        component: PurchasecontractlistComponent,
        data: {
          componentName: 'PurchasecontractlistComponent',
          route: 'PurchaseContractList',
          SideBar: true,
        },
      },
      {
        path: 'PurchaseContractEntry',
        component: PurchasecontractentryComponent,
        data: {
          componentName: 'PurchasecontractentryComponent',
          route: 'PurchaseContractEntry',
          SideBar: false,
        },
      },
      {
        path: 'LedgersList',
        component: LedgersListComponent,
        data: {
          componentName: 'LedgersListComponent',
          route: 'LedgersList',
          SideBar: true,
        },
      },
      {
        path: 'LedgersEntry',
        component: LedgersEntryComponent,
        data: {
          componentName: 'LedgersEntryComponent',
          route: 'LedgersEntry',
          SideBar: false,
        },
      },
      {
        path: 'tripCategorylist',
        component: TripCategoryListComponent,
        data: {
          componentName: 'TripCategoryListComponent',
          route: 'tripCategorylist',
          SideBar: true,
        },
      },
      {
        path: 'tripCategoryentry',
        component: TripCategoryEntryComponent,
        data: {
          componentName: 'TripCategoryEntryComponent',
          route: 'tripCategoryentry',
          SideBar: false,
        },
      },
      {
        path: 'employeentry',
        component: EmployeeentryComponent,
        data: {
          componentName: 'EmployeeentryComponent',
          route: 'employeentry',
          SideBar: false,
        },
      },
      {
        path: 'employeelist',
        component: EmployeelistComponent,
        data: {
          componentName: 'EmployeelistComponent',
          route: 'employeelist',
          SideBar: true,
        },
      },
      {
        path: 'driverlist',
        component: DriverlistComponent,
        data: {
          componentName: 'DriverlistComponent',
          route: 'driverlist',
          SideBar: true,
        },
      },
      {
        path: 'driverentry',
        component: DriverentryComponent,
        data: {
          componentName: 'DriverentryComponent',
          route: 'driverentry',
          SideBar: false,
        },
      },
      {
        path: 'city-list',
        component: CityListComponent,
        data: {
          componentName: 'CityListComponent',
          route: 'city-list',
          SideBar: true,
        },
      },
      {
        path: 'city-entry',
        component: CityEntryComponent,
        data: {
          componentName: 'CityEntryComponent',
          route: 'city-entry',
          SideBar: false,
        },
      },
      {
        path: 'VendorList',
        component: VendormasterlistComponent,
        data: {
          componentName: 'VendormasterlistComponent',
          route: 'VendorList',
          SideBar: true,
        },
      },
      {
        path: 'VendorEntry',
        component: VendormasterentryComponent,
        data: {
          componentName: 'VendormasterentryComponent',
          route: 'VendorEntry',
          SideBar: false,
        },
      },
      //Loading Sheet
      {
        path: 'LoadingSheetEntry',
        component: LoadingSheetEntryComponent,
        data: {
          componentName: 'LoadingSheetEntryComponent',
          route: 'LoadingSheetEntry',
          SideBar: false,
        },
      },
      {
        path: 'LoadingSheetList',
        component: LoadingSheetViewListComponent,
        data: {
          componentName: 'LoadingSheetViewListComponent',
          route: 'LoadingSheetList',
          SideBar: true,
        },
      },
      {
        path: 'area-list',
        component: AreaListComponent,
        data: {
          componentName: 'AreaListComponent',
          route: 'area-list',
          SideBar: true,
        },
      },
      {
        path: 'area-entry',
        component: AreaEntryComponent,
        data: {
          componentName: 'AreaEntryComponent',
          route: 'area-entry',
          SideBar: false,
        },
      },
      {
        path: 'taskMasterList',
        component: TaskmasterlistComponent,
        data: {
          componentName: 'TaskmasterlistComponent',
          route: 'taskMasterList',
          SideBar: true,
        },
      },
      {
        path: 'taskMasterEntry',
        component: TaskmasterentryComponent,
        data: {
          componentName: 'TaskmasterentryComponent',
          route: 'taskMasterEntry',
          SideBar: false,
        },
      },
      {
        path: 'ChargeList',
        component: ChargeviewlistComponent,
        data: {
          componentName: 'ChargeviewlistComponent',
          route: 'ChargeList',
          SideBar: true,
        },
      },
      {
        path: 'ChargeEntry',
        component: ChargeentryComponent,
        data: {
          componentName: 'ChargeentryComponent',
          route: 'ChargeEntry',
          SideBar: false,
        },
      },
      {
        path: 'StockReceivelist',
        component: StockreceivelistComponent,
        data: {
          componentName: 'StockreceivelistComponent',
          route: 'StockReceivelist',
          SideBar: true,
        },
      },
      {
        path: 'emplist',
        component: emplistComponent,
        data: {
          componentName: 'emplistComponent',
          route: 'emplist',
          SideBar: true,
        },
      },
      {
        path: 'empentry',
        component: empentryComponent,
        data: {
          componentName: 'empentryComponent',
          route: 'empentry',
          SideBar: false,
        },
      },
      {
        path: 'InventoryReport',
        component: InventoryReportComponent,
        data: {
          componentName: 'InventoryReportComponent',
          route: 'InventoryReport',
          SideBar: true,
        },
      },
      {
        path: 'billsubmissionReport',
        component: BillsubmissionreportComponent,
        data: {
          componentName: 'BillsubmissionreportComponent',
          route: 'billsubmissionReport',
          SideBar: true,
        },
      },

      {
        path: 'GeneralLedgerAll',
        component: GeneralLedgerComponent,
        data: {
          componentName: 'GeneralLedgerComponent',
          route: 'GeneralLedgerAll',
          SideBar: true,
        },
      },
      {
        path: 'PayabaleOutstanding',
        component: PayableoutstandingComponent,
        data: {
          componentName: 'PayableoutstandingComponent',
          route: 'PayabaleOutstanding',
          SideBar: true,
        },
      },

      {
        path: 'ReceivableOutstanding',
        component: ReceivableoutstandingComponent,
        data: {
          componentName: 'ReceivableoutstandingComponent',
          route: 'ReceivableOutstanding',
          SideBar: true,
        },
      },
      {
        path: 'jobcardentry',
        component: JobCardEntryComponent,
        data: {
          componentName: 'JobCardEntryComponent',
          route: 'jobcardentry',
          SideBar: false,
        },
      },
      {
        path: 'jobcardlist',
        component: JobCardListComponent,
        data: {
          componentName: 'JobCardListComponent',
          route: 'jobcardlist',
          SideBar: true,
        },
      },
      {
        path: 'ChargeTemplateList',
        component: ChargeTemplateViewListComponent,
        data: {
          componentName: 'ChargeTemplateViewListComponent',
          route: 'ChargeTemplateList',
          SideBar: true,
        },
      },
      {
        path: 'ChargeTemplateEntry',
        component: ChargeTemplateEntryComponent,
        data: {
          componentName: 'ChargeTemplateEntryComponent',
          route: 'ChargeTemplateEntry',
          SideBar: false,
        },
      },
      {
        path: 'LARListCaper',
        component: LarviewlistcaperComponent,
        data: {
          componentName: 'LARListCaper',
          route: 'LARListCaper',
          SideBar: true,
        },
      },
      {
        path: 'LAREntryCaper',
        component: LarentrycaperComponent,
        data: {
          componentName: 'LAREntryCaper',
          route: 'LAREntryCaper',
          SideBar: false,
        },
      },
      {
        path: 'operationaldashboard',
        component: OperationaldashboardComponent,
        data: {
          componentName: 'OperationaldashboardComponent',
          route: 'operationaldashboard',
          SideBar: true,
        },
      },

      {
        path: 'VoucherEntry',
        component: VoucherEntryComponent,
        data: {
          componentName: 'VoucherEntry',
          route: 'VoucherEntry',
          SideBar: false,
        },
      },
      {
        path: 'VoucherList',
        component: VoucherListComponent,
        data: {
          componentName: 'VoucherList',
          route: 'VoucherList',
          SideBar: true,
        },
      },
      {
        path: 'ReceivableoutstandingReport',
        component: ReceivableoutstandingReportComponent,
        data: {
          componentName: 'ReceivableoutstandingReportComponent',
          route: 'ReceivableoutstandingReport',
          SideBar: true,
        },
      },
      {
        path: 'AdvanceReport',
        component: AdvanceReportComponent,
        data: {
          componentName: 'AdvanceReportComponent',
          route: 'AdvanceReport',
          SideBar: true,
        },
      },

      {
        path: 'Payableoutstandingcustom',
        component: PayableoutstandingcustomComponent,
        data: {
          componentName: 'PayableoutstandingcustomComponent',
          route: 'Payableoutstandingcustom',
          SideBar: true,
        },
      },

      {
        path: 'Receivableoutstandingcustom',
        component: ReceivableoutstandingcustomComponent,
        data: {
          componentName: 'ReceivableoutstandingcustomComponent',
          route: 'Receivableoutstandingcustom',
          SideBar: true,
        },
      },
      {
        path: 'DCSRegister',
        component: DCSRegisterComponent,
        data: {
          componentName: 'DCSRegisterComponent',
          route: 'DCSRegister',
          SideBar: true,
        },
      },
      {
        path: 'CashStatement',
        component: CashStatementComponent,
        data: {
          componentName: 'CashStatementComponent',
          route: 'CashStatement',
          SideBar: true,
        },
      },
      {
        path: 'DRSRegister',
        component: DRSRegisterComponent,
        data: {
          componentName: 'DRSRegisterComponent',
          route: 'DRSRegister',
          SideBar: true,
        },
      },
      {
        path: 'LCMRegister',
        component: LCMRegisterComponent,
        data: {
          componentName: 'LCMRegisterComponent',
          route: 'LCMRegister',
          SideBar: true,
        },
      },
      {
        path: 'BankReconciliation',
        component: BankReconciliationComponent,
        data: {
          componentName: 'BankReconciliationComponent',
          route: 'BankReconciliation',
          SideBar: true,
        },
      },
      {
        path: 'operationaldashboard',
        component: OperationaldashboardComponent,
        data: {
          componentName: 'OperationaldashboardComponent',
          route: 'operationaldashboard',
          SideBar: true,
        },
      },
      {
        path: 'JwfLrEntry_C',
        component: IntegratedComponent,
        data: {
          componentName: 'CTS_JwfLrEntry_C',
          route: 'JwfLrEntry_C',
          SRC: runtimeConfig.CTS_JwfLrEntry_C,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'JwfLrEntryCustom1',
        component: IntegratedComponent,
        data: {
          componentName: 'SHREE_JwfLrEntryCustom1',
          route: 'JwfLrEntryCustom1',
          SRC: runtimeConfig.SHREE_JwfLrEntryCustom1,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'JwfLrEntry_NonGST',
        component: IntegratedComponent,
        data: {
          componentName: 'CTS_JwfLrEntry_NonGST',
          route: 'JwfLrEntry_NonGST',
          SRC: runtimeConfig.CTS_JwfLrEntry_NonGST,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'ConsolidatedReport',
        component: IntegratedComponent,
        data: {
          componentName: 'Consolidated_Report',
          route: 'ConsolidatedReport',
          SRC: runtimeConfig.Consolidated_BD,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'New_vmaster_Migration',
        component: IntegratedComponent,
        data: {
          componentName: 'CTS_New_vmaster_Migration',
          route: 'New_vmaster_Migration',
          SRC: runtimeConfig.CTS_New_vmaster_Migration,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'tracking_lrNew',
        component: IntegratedComponent,
        data: {
          componentName: 'CTS_tracking_lrNew',
          route: 'tracking_lrNew',
          SRC: runtimeConfig.CTS_tracking_lrNew,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'jwfCntrMst',
        component: IntegratedComponent,
        data: {
          componentName: 'CTS_jwfCntrMst',
          route: 'jwfCntrMst',
          SRC: runtimeConfig.CTS_jwfCntrMst,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'New_credit_challen_head_arco',
        component: IntegratedComponent,
        data: {
          componentName: 'CTS_New_credit_challen_head_arco',
          route: 'New_credit_challen_head_arco',
          SRC: runtimeConfig.CTS_New_credit_challen_head_arco,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'frmLedger_data_prevent',
        component: IntegratedComponent,
        data: {
          componentName: 'CTS_frmLedger_data_prevent',
          route: 'frmLedger_data_prevent',
          SRC: runtimeConfig.CTS_frmLedger_data_prevent,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'New_DieselImport_challen_head',
        component: IntegratedComponent,
        data: {
          componentName: 'CTS_New_DieselImport_challen_head',
          route: 'New_DieselImport_challen_head',
          SRC: runtimeConfig.CTS_New_DieselImport_challen_head,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'New_TripClosing_Head_OKARAPRCEL',
        component: IntegratedComponent,
        data: {
          componentName: 'CTS_New_TripClosing_Head_OKARAPRCEL',
          route: 'New_TripClosing_Head_OKARAPRCEL',
          SRC: runtimeConfig.CTS_New_TripClosing_Head_OKARAPRCEL,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'JwfIndentEntry_BD',
        component: IntegratedComponent,
        data: {
          componentName: 'JwfIndentEntry_BD',
          route: 'JwfIndentEntry_BD',
          SRC: runtimeConfig.JwfIndentEntry_BD,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'LoadingSheetRpt',
        component: IntegratedComponent,
        data: {
          componentName: 'CTS_LoadingSheetRpt',
          route: 'LoadingSheetRpt',
          SRC: runtimeConfig.CTS_LoadingSheetRpt,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'BHAVNAMAIL',
        component: IntegratedComponent,
        data: {
          componentName: 'CTS_BHAVNAMAIL',
          route: 'BHAVNAMAIL',
          SRC: runtimeConfig.CTS_BHAVNAMAIL,
          SideBar: true,
          integrated: true,
        },
      },

      {
        path: 'BHAVNAMAIL',
        component: IntegratedComponent,
        data: {
          componentName: 'CTS_BHAVNAMAIL',
          route: 'BHAVNAMAIL',
          SRC: runtimeConfig.CTS_BHAVNAMAIL,
          SideBar: true,
          integrated: true,
        },
      },

      {
        path: 'VEHICLE_TONNAGE',
        component: IntegratedComponent,
        data: {
          componentName: 'CTS_VEHICLE_TONNAGE',
          route: 'VEHICLE_TONNAGE',
          SRC: runtimeConfig.CTS_VEHICLE_TONNAGE,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'TALLYREPORTS',
        component: IntegratedComponent,
        data: {
          componentName: 'CTS_TALLYREPORTS',
          route: 'TALLYREPORTS',
          SRC: runtimeConfig.CTS_TALLYREPORTS,
          SideBar: true,
          integrated: true,
        },
      },
      //
      {
        path: 'JwfLrEntry_BD',
        component: IntegratedComponent,
        data: {
          componentName: 'JwfLrEntry_BD',
          route: 'JwfLrEntry_BD',
          SRC: runtimeConfig.JwfLrEntry_BD,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'SME_JwfLrEntry',
        component: IntegratedComponent,
        data: {
          componentName: 'SME_JwfLrEntry',
          route: 'SME_JwfLrEntry',
          SRC: runtimeConfig.SME_JwfLrEntry,
          SideBar: true,
          integrated: true,
        },
      },

      {
        path: 'jwfCntrMst_BD',
        component: IntegratedComponent,
        data: {
          componentName: 'jwfCntrMst_BD',
          route: 'jwfCntrMst_BD',
          SRC: runtimeConfig.jwfCntrMst_BD,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'New_vmaster_Migration_BD',
        component: IntegratedComponent,
        data: {
          componentName: 'New_vmaster_Migration_BD',
          route: 'New_vmaster_Migration_BD',
          SRC: runtimeConfig.New_vmaster_Migration_BD,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'Short_expence',
        component: IntegratedComponent,
        data: {
          componentName: 'CTS_Short_expence',
          route: 'Short_expence',
          SRC: runtimeConfig.CTS_Short_expence,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'Bank_RECONCILIATION',
        component: IntegratedComponent,
        data: {
          componentName: 'CTS_Bank_RECONCILIATION',
          route: 'Bank_RECONCILIATION',
          SRC: runtimeConfig.CTS_Bank_RECONCILIATION,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'EwayBill_UpdateVehicle',
        component: IntegratedComponent,
        data: {
          componentName: 'CTS_EwayBill_UpdateVehicle',
          route: 'EwayBill_UpdateVehicle',
          SRC: runtimeConfig.CTS_EwayBill_UpdateVehicle,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'EwayBillDateWise_Report',
        component: IntegratedComponent,
        data: {
          componentName: 'CTS_EwayBillDateWise_Report',
          route: 'EwayBillDateWise_Report',
          SRC: runtimeConfig.CTS_EwayBillDateWise_Report,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'EwayBillExtension_log',
        component: IntegratedComponent,
        data: {
          componentName: 'CTS_EwayBillExtension_log',
          route: 'EwayBillExtension_log',
          SRC: runtimeConfig.CTS_EwayBillExtension_log,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'DashBoard',
        component: IntegratedComponent,
        data: {
          componentName: 'CTS_DashBoard',
          route: 'DashBoard',
          SRC: runtimeConfig.CTS_DashBoard,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'AuditLog',
        component: IntegratedComponent,
        data: {
          componentName: 'CTS_AuditLog',
          route: 'AuditLog',
          SRC: runtimeConfig.CTS_AuditLog,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'New_ExemptedPartBLR',
        component: IntegratedComponent,
        data: {
          componentName: 'CTS_New_ExemptedPartBLR',
          route: 'New_ExemptedPartBLR',
          SRC: runtimeConfig.CTS_New_ExemptedPartBLR,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'Lr_Branch_update',
        component: IntegratedComponent,
        data: {
          componentName: 'CTS_Lr_Branch_update',
          route: 'Lr_Branch_update',
          SRC: runtimeConfig.CTS_Lr_Branch_update,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'FrmExport',
        component: IntegratedComponent,
        data: {
          componentName: 'CTS_FrmExport',
          route: 'FrmExport',
          SRC: runtimeConfig.CTS_FrmExport,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'Sticker_Printing',
        component: IntegratedComponent,
        data: {
          componentName: 'CTS_Sticker_Printing',
          route: 'Sticker_Printing',
          SRC: runtimeConfig.CTS_Sticker_Printing,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'New_Regular_Report',
        component: IntegratedComponent,
        data: {
          componentName: 'CTS_New_Regular_Report',
          route: 'New_Regular_Report',
          SRC: runtimeConfig.CTS_New_Regular_Report,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'frmveh_profit',
        component: IntegratedComponent,
        data: {
          componentName: 'CTS_frmveh_profit',
          route: 'frmveh_profit',
          SRC: runtimeConfig.CTS_frmveh_profit,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'LR_WISE_LAR_DETAILS',
        component: IntegratedComponent,
        data: {
          componentName: 'CTS_LR_WISE_LAR_DETAILS',
          route: 'LR_WISE_LAR_DETAILS',
          SRC: runtimeConfig.CTS_LR_WISE_LAR_DETAILS,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'Tally_Sales_Report',
        component: IntegratedComponent,
        data: {
          componentName: 'CTS_Tally_Sales_Report',
          route: 'Tally_Sales_Report',
          SRC: runtimeConfig.CTS_Tally_Sales_Report,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'GST_REPORT_NEW',
        component: IntegratedComponent,
        data: {
          componentName: 'CTS_GST_REPORT_NEW',
          route: 'GST_REPORT_NEW',
          SRC: runtimeConfig.CTS_GST_REPORT_NEW,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'FrmTallyREPORTS',
        component: IntegratedComponent,
        data: {
          componentName: 'CTS_FrmTallyREPORTS',
          route: 'FrmTallyREPORTS',
          SRC: runtimeConfig.CTS_FrmTallyREPORTS,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'ALL_PRINT_EXPORT_REPORTS',
        component: IntegratedComponent,
        data: {
          componentName: 'CTS_ALL_PRINT_EXPORT_REPORTS',
          route: 'ALL_PRINT_EXPORT_REPORTS',
          SRC: runtimeConfig.CTS_ALL_PRINT_EXPORT_REPORTS,
          SideBar: true,
          integrated: true,
        },
      },

      {
        path: 'DataCorrection',
        component: IntegratedComponent,
        data: {
          componentName: 'CTS_DataCorrection',
          route: 'DataCorrection',
          SRC: runtimeConfig.CTS_DataCorrection,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'frmRateEnquiry',
        component: IntegratedComponent,
        data: {
          componentName: 'CTS_frmRateEnquiry',
          route: 'frmRateEnquiry',
          SRC: runtimeConfig.CTS_frmRateEnquiry,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'New_Pending_Reports',
        component: IntegratedComponent,
        data: {
          componentName: 'CTS_New_Pending_Reports',
          route: 'New_Pending_Reports',
          SRC: runtimeConfig.CTS_New_Pending_Reports,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'New_HO_Reports',
        component: IntegratedComponent,
        data: {
          componentName: 'CTS_New_HO_Reports',
          route: 'New_HO_Reports',
          SRC: runtimeConfig.CTS_New_HO_Reports,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'NonGSTBookingRestrictedBranch',
        component: IntegratedComponent,
        data: {
          componentName: 'CTS_NonGSTBookingRestrictedBranch',
          route: 'NonGSTBookingRestrictedBranch',
          SRC: runtimeConfig.CTS_NonGSTBookingRestrictedBranch,
          SideBar: true,
          integrated: true,
        },
      },

      //end
      {
        path: 'partrequisitionentry',
        component: PartRequisitionEntryComponent,
        data: {
          componentName: 'PartRequisitionEntryComponent',
          route: 'partrequisitionentry',
          SideBar: false,
        },
      },
      {
        path: 'partrequisitionlist',
        component: PartRequisitionListComponent,
        data: {
          componentName: 'PartRequisitionListComponent',
          route: 'partrequisitionlist',
          SideBar: true,
        },
      },
      {
        path: 'stationry_master_entry',
        component: StationryMasterEntryComponent,
        data: {
          componentName: 'StationryMasterEntryComponent',
          route: 'stationry_master_entry',
          SideBar: false,
        },
      },
      {
        path: 'stationry_master_list',
        component: StationryMasterListComponent,
        data: {
          componentName: 'StationryMasterListComponent',
          route: 'stationry_master_list',
          SideBar: true,
        },
      },

      {
        path: 'reason_master_list',
        component: ReasonmasterviewlistComponent,
        data: {
          componentName: 'ReasonmasterviewlistComponent',
          route: 'reason_master_list',
          SideBar: true,
        },
      },
      {
        path: 'reason_master_entry',
        component: ReasonmasterentryComponent,
        data: {
          componentName: 'ReasonmasterentryComponent',
          route: 'reason_master_entry',
          SideBar: false,
        },
      },

      {
        path: 'app_variable_list',
        component: AppvariableviewlistComponent,
        data: {
          componentName: 'AppvariableviewlistComponent',
          route: 'app_variable_list',
          SideBar: true,
        },
      },
      {
        path: 'app_variable_entry',
        component: AppvariableentryComponent,
        data: {
          componentName: 'AppvariableentryComponent',
          route: 'app_variable_entry',
          SideBar: false,
        },
      },
      {
        path: 'manageassetlist',
        component: ManageAssetComponent,
        data: {
          componentName: 'ManageAssetComponent',
          route: 'manageassetlist',
          SideBar: true,
        },
      },
      {
        path: 'TmsOperationsDashboard',
        component: TmsoperationsdashboardComponent,
        data: {
          componentName: 'TmsoperationsdashboardComponent',
          route: 'TmsOperationsDashboard',
          SideBar: true,
        },
      },
      {
        path: 'HDFCEnetReport',
        component: HDFCEnetReportComponent,
        data: {
          componentName: 'HDFCEnetReportComponent',
          route: 'HDFCEnetReport',
          SideBar: true,
        },
      },
      {
        path: 'TmsSubReports',
        component: TmsSubReports,
        data: {
          componentName: 'TmsSubReports',
          route: 'TmsSubReports',
          SideBar: true,
        },
      },
      {
        path: 'lrdashboardreport',
        component: LrdashboardreportComponent,
        data: {
          componentName: 'LrdashboardreportComponent',
          route: 'lrdashboardreport',
          SideBar: true,
        },
      },
      {
        path: 'podList',
        component: PodListComponent,
        data: {
          componentName: 'PodListComponent',
          route: 'podList',
          SideBar: true,
        },
      },
      {
        path: 'Tracking',
        component: TrackingComponent,
        data: {
          componentName: 'TrackingComponent',
          route: 'Tracking',
          SideBar: false,
        },
      },
      {
        path: 'VoucherPrintPopUp',
        component: VoucherPopupComponent,
        data: {
          componentName: 'VoucherPopupComponent',
          route: 'VoucherPrintPopUp',
          SideBar: false,
        },
      },
      {
        path: 'LhsAdvance',
        component: LhsadvanceentryComponent,
        data: {
          componentName: 'LhsadvanceentryComponent',
          route: 'LhsAdvance',
          SideBar: false,
        },
      },
      {
        path: 'LhsAdvanceList',
        component: LhsadvanceListComponent,
        data: {
          componentName: 'LhsadvanceListComponent',
          route: 'LhsAdvanceList',
          SideBar: true,
        },
      },

      {
        path: 'podEntry',
        component: PodEntryComponent,
        data: {
          componentName: 'PodEntryComponent',
          route: 'podEntry',
          SideBar: false,
        },
      },
      {
        path: 'GcPendingForLCM',
        component: GcPendingForlcmComponent,
        data: {
          componentName: 'GcPendingForlcmComponent',
          route: 'GcPendingForLCM',
          SideBar: true,
        },
      },
      {
        path: 'gdmPendingForLhc',
        component: GdmpendingforlhcComponent,
        data: {
          componentName: 'GdmpendingforlhcComponent',
          route: 'gdmPendingForLhc',
          SideBar: true,
        },
      },
      {
        path: 'pendingdrsforsettlement',
        component: PendingdrsforsettlementComponent,
        data: {
          componentName: 'PendingdrsforsettlementComponent',
          route: 'pendingdrsforsettlement',
          SideBar: true,
        },
      },
      {
        path: 'payableoutstandingbd',
        component: PayableoutstandingBDComponent,
        data: {
          componentName: 'PayableoutstandingBDComponent',
          route: 'payableoutstandingbd',
          SideBar: true,
        },
      },
      {
        path: 'recieveoutstandingbd',
        component: RecievableoutstandingBdComponent,
        data: {
          componentName: 'RecievableoutstandingBdComponent',
          route: 'recieveoutstandingbd',
          SideBar: true,
        },
      },
      {
        path: 'PendingGcforBilling',
        component: PendingGcforBillingComponent,
        data: {
          componentName: 'PendingGcforBillingComponent',
          route: 'PendingGcforBilling',
          SideBar: true,
        },
      },
      {
        path: 'custdashboard',
        component: CustdashboardComponent,
        data: {
          componentName: 'CustdashboardComponent',
          route: 'custdashboard',
          SideBar: true,
        },
      },
      {
        path: 'transhipmentRouteEntry',
        component: TranshipmentRouteEntryComponent,
        data: {
          componentName: 'TranshipmentRouteEntryComponent',
          route: 'transhipmentRouteEntry',
          SideBar: false,
        },
      },
      {
        path: 'transhipmentRouteList',
        component: TranshipmentRouteListComponent,
        data: {
          componentName: 'TranshipmentRouteListComponent',
          route: 'transhipmentRouteList',
          SideBar: true,
        },
      },
      {
        path: 'AuxiliaryBillList',
        component: AuxiliaryBillListComponent,
        data: {
          componentName: 'AuxiliaryBillListComponent',
          route: 'AuxiliaryBillList',
          SideBar: true,
        },
      },
      {
        path: 'Auxiliarybillentry',
        component: AuxiliaryBillEntryComponent,
        data: {
          componentName: 'AuxiliaryBillEntryComponent',
          route: 'Auxiliarybillentry',
          SideBar: false,
        },
      },

      {
        path: 'mathadicontractlist',
        component: MathadiContractListComponent,
        data: {
          componentName: 'MathadiContractListComponent',
          route: 'mathadicontractlist',
          SideBar: true,
        },
      },
      {
        path: 'mathadicontractentry',
        component: MathadiContractEntryComponent,
        data: {
          componentName: 'MathadiContractEntryComponent',
          route: 'mathadicontractentry',
          SideBar: false,
        },
      },
      {
        path: 'otcinwardviewlist',
        component: OTCinwardviewlistComponent,
        data: {
          componentName: 'OTCinwardviewlistComponent',
          route: 'otcinwardviewlist',
          SideBar: true,
        },
      },
      {
        path: 'otcinwardentry',
        component: OTCinwardentryComponent,
        data: {
          componentName: 'OTCinwardentryComponent',
          route: 'otcinwardentry',
          SideBar: false,
        },
      },
      {
        path: 'reportmanagerlist',
        component: ReportManagerViewListComponent,
        data: {
          componentName: 'ReportManagerViewListComponent',
          route: 'reportmanagerlist',
          SideBar: true,
        },
      },
      {
        path: 'Rtochallencomponent',
        component: RtochallencomponentComponent,
        data: {
          componentName: 'RtochallencomponentComponent',
          route: 'Rtochallencomponent',
          SideBar: true,
        },
      },
      {
        path: 'reportmanagerentry',
        component: ReportManagerEntryComponent,
        data: {
          componentName: 'ReportManagerEntryComponent',
          route: 'reportmanagerentry',
          SideBar: false,
        },
      },
      {
        path: 'BillForwardinglist',
        component: BillforwardinglistComponent,
        data: {
          componentName: 'BillforwardinglistComponent',
          route: 'BillForwardinglist',
          SideBar: true,
        },
      },
      {
        path: 'BillForwardingentry',
        component: BillforwardingentryComponent,
        data: {
          componentName: 'BillforwardingentryComponent',
          route: 'BillForwardingentry',
          SideBar: false,
        },
      },

      {
        path: 'mathadientrylist',
        component: MathadiEntryListComponent,
        data: {
          componentName: 'MathadiEntryListComponent',
          route: 'mathadientrylist',
          SideBar: true,
        },
      },
      {
        path: 'mathadientry',
        component: MathadiEntryComponent,
        data: {
          componentName: 'MathadiEntryComponent',
          route: 'mathadientry',
          SideBar: false,
        },
      },

      {
        path: 'componentmasterlist',
        component: ComponentMasterListComponent,
        data: {
          componentName: 'ComponentMasterListComponent',
          route: 'componentmasterlist',
          SideBar: true,
        },
      },
      {
        path: 'componentmasterentry',
        component: ComponentMasterEntryComponent,
        data: {
          componentName: 'ComponentMasterEntryComponent',
          route: 'componentmasterentry',
          SideBar: false,
        },
      },

      {
        path: 'partydivisorlist',
        component: PartydivisorviewlistComponent,
        data: {
          componentName: 'PartydivisorviewlistComponent',
          route: 'partydivisorlist',
          SideBar: true,
        },
      },
      {
        path: 'partydivisorentry',
        component: PartydivisorentryComponent,
        data: {
          componentName: 'PartydivisorentryComponent',
          route: 'partydivisorentry',
          SideBar: false,
        },
      },
      {
        path: 'localroutelist',
        component: LocalRouteListComponent,
        data: {
          componentName: 'LocalRouteListComponent',
          route: 'localroutelist',
          SideBar: true,
        },
      },
      {
        path: 'localrouteentry',
        component: LocalRouteEntryComponent,
        data: {
          componentName: 'LocalRouteEntryComponent',
          route: 'localrouteentry',
          SideBar: false,
        },
      },

      {
        path: 'routeutilitylist',
        component: RouteUtilityViewlistComponent,
        data: {
          componentName: 'RouteUtilityViewlistComponent',
          route: 'routeutilitylist',
          SideBar: true,
        },
      },
      {
        path: 'routeutilityentry',
        component: RouteUtilityEntryComponent,
        data: {
          componentName: 'RouteUtilityEntryComponent',
          route: 'routeutilityentry',
          SideBar: false,
        },
      },
      {
        path: 'workshopdash',
        component: WorkshopdashComponent,
        data: {
          componentName: 'WorkshopdashComponent',
          route: 'workshopdash',
          SideBar: true,
        },
      },
      {
        path: 'FinanceDashboard',
        component: FinanceDashboardComponent,
        data: {
          componentName: 'FinanceDashboardComponent',
          route: 'FinanceDashboard',
          SideBar: true,
        },
      },
      {
        path: 'BranchOprDashboard',
        component: BranchOperationsDashboardComponent,
        data: {
          componentName: 'BranchOperationsDashboardComponent',
          route: 'BranchOprDashboard',
          SideBar: true,
        },
      },
      {
        path: 'jwfCntrMst_FTL',
        component: IntegratedComponent,
        data: {
          componentName: 'jwfCntrMst_FTL',
          route: 'jwfCntrMst_FTL',
          SRC: runtimeConfig.jwfCntrMst_FTL,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'JwfIndentEntry_FTL',
        component: IntegratedComponent,
        data: {
          componentName: 'JwfIndentEntry_FTL',
          route: 'JwfIndentEntry_FTL',
          SRC: runtimeConfig.JwfIndentEntry_FTL,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'NCC_JwfLrEntry',
        component: IntegratedComponent,
        data: {
          componentName: 'NCC_JwfLrEntry',
          route: 'NCC_JwfLrEntry',
          SRC: runtimeConfig.NCC_JwfLrEntry,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'JwfLrEntry_FTL',
        component: IntegratedComponent,
        data: {
          componentName: 'JwfLrEntry_FTL',
          route: 'JwfLrEntry_FTL',
          SRC: runtimeConfig.JwfLrEntry_FTL,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'New_vmaster_Migration_FTL',
        component: IntegratedComponent,
        data: {
          componentName: 'New_vmaster_Migration_FTL',
          route: 'New_vmaster_Migration_FTL',
          SRC: runtimeConfig.New_vmaster_Migration_FTL,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'OperationDashboardComponent',
        component: OperationDashboardComponent,
        data: {
          componentName: 'OperationDashboardComponent',
          route: 'OperationDashboardComponent',
          SideBar: true,
        },
      },
      {
        path: 'BranchPerformanceDashboardComponent',
        component: BranchPerformanceDashboardComponent,
        data: {
          componentName: 'BranchPerformanceDashboardComponent',
          route: 'BranchPerformanceDashboardComponent',
          SideBar: true,
        },
      },
      {
        path: 'monthlygridreport',
        component: MonthlyviewreportComponent,
        data: {
          componentName: 'MonthlyviewreportComponent',
          route: 'monthlygridreport',
          SideBar: true,
        },
      },
      {
        path: 'Gcpendingforpodupload',
        component: GcpendingforpoduploadComponent,
        data: {
          componentName: 'GcpendingforpoduploadComponent',
          route: 'Gcpendingforpodupload',
          SideBar: true,
        },
      },
      {
        path: 'GcpendingforpodComponent',
        component: GcpendingforpodComponent,
        data: {
          componentName: 'GcpendingforpodComponent',
          route: 'GcpendingforpodComponent',
          SideBar: true,
        },
      },
      //GcPendingForftlLhsComponent

      {
        path: 'Gcpendingforftllhs',
        component: GcPendingForftlLhsComponent,
        data: {
          componentName: 'GcPendingForftlLhsComponent',
          route: 'Gcpendingforftllhs',
          SideBar: true,
        },
      },
      {
        path: 'Gcpendingforlhs',
        component: GcpendingforlhsComponent,
        data: {
          componentName: 'GcpendingforlhsComponent',
          route: 'Gcpendingforlhs',
          SideBar: true,
        },
      },
      {
        path: 'Ewaybillextentionreport',
        component: EwaybillextentionreportComponent,
        data: {
          componentName: 'EwaybillextentionreportComponent',
          route: 'Ewaybillextentionreport',
          SideBar: true,
        },
      },
      {
        path: 'NewRegularReport',
        component: IntegratedComponent,
        data: {
          componentName: 'New_Regular_Report_BD',
          route: 'NewRegularReport',
          SRC: runtimeConfig.New_Regular_Report_BD,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'NewHOReports',
        component: IntegratedComponent,
        data: {
          componentName: 'New_HO_Reports_BD',
          route: 'NewHOReports',
          SRC: runtimeConfig.New_HO_Reports_BD,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'NewPendingReports',
        component: IntegratedComponent,
        data: {
          componentName: 'New_Pending_Reports_BD',
          route: 'NewPendingReports',
          SRC: runtimeConfig.New_Pending_Reports_BD,
          SideBar: true,
          integrated: true,
        },
      },
      {
        path: 'UploadNCloseEway',
        component: IntegratedComponent,
        data: {
          componentName: 'UploadNCloseEway_BD',
          route: 'UploadNCloseEway',
          SRC: runtimeConfig.UploadNCloseEway_BD,
          SideBar: true,
          integrated: true,
        },
      },

      //
      {
        path: 'containeroffloading',
        component: ContaineroffloadingComponent,
        data: {
          componentName: 'ContaineroffloadingComponent',
          route: 'containeroffloading',
          SideBar: false,
        },
      },
      {
        path: 'containeroffloadingviewlist',
        component: ContaineroffloadingViewlistComponent,
        data: {
          componentName: 'ContaineroffloadingViewlistComponent',
          route: 'containeroffloadingviewlist',
          SideBar: true,
        },
      },
      {
        path: 'LrGstrReport',
        component: LrChargesGstreportComponent,
        data: {
          componentName: 'LrChargesGstreportComponent',
          route: 'LrGstrReport',
          SideBar: true,
        },
      },
      {
        path: 'GstrReport',
        component: GstrreportComponent,
        data: {
          componentName: 'GstrreportComponent',
          route: 'GstrReport',
          SideBar: true,
        },
      },
      {
        path: 'GstrReportNcc',
        component: GstrnccreportComponent,
        data: {
          componentName: 'GstrnccreportComponent',
          route: 'GstrReport',
          SideBar: true,
        },
      },
      {
        path: 'ExpenseUpload',
        component: ExpenseuploadComponent,
        data: {
          componentName: 'ExpenseuploadComponent',
          route: 'ExpenseUpload',
          SideBar: true,
        },
      },
      {
        path: 'FastagUpload',
        component: FastaguploadComponent,
        data: {
          componentName: 'FastaguploadComponent',
          route: 'FastagUpload',
          SideBar: true,
        },
      },
      {
        path: 'FuelUpload',
        component: FueluploadComponent,
        data: {
          componentName: 'FueluploadComponent',
          route: 'FuelUpload',
          SideBar: true,
        },
      },
      {
        path: 'tdsreport',
        component: TdsReportComponent,
        data: {
          componentName: 'TdsReportComponent',
          route: 'tdsreport',
          SideBar: true,
        },
      },
      {
        path: 'GstReconciliation',
        component: GstReconciliationComponent,
        data: {
          componentName: 'GstReconciliationComponent',
          route: 'GstReconciliation',
          SideBar: true,
        },
      },
      {
        path: 'GstReconciliation/:section',
        component: GstReconciliationComponent,
        data: {
          componentName: 'GstReconciliationComponent',
          route: 'GstReconciliation',
          SideBar: true,
        },
      },
      {
        path: 'TdsReconciliation',
        component: TdsReconciliationComponent,
        data: {
          componentName: 'TdsReconciliationComponent',
          route: 'TdsReconciliation',
          SideBar: true,
        },
      },
      {
        path: 'TdsReconciliation/:section',
        component: TdsReconciliationComponent,
        data: {
          componentName: 'TdsReconciliationComponent',
          route: 'TdsReconciliation',
          SideBar: true,
        },
      },
      {
        path: 'LhsRateList',
        component: LhsRateListComponent,
        data: {
          componentName: 'LhsRateListComponent',
          route: 'LhsRateList',
          SideBar: true,
        },
      },
      {
        path: 'LhsRateEntry',
        component: LhsRateEntryComponent,
        data: {
          componentName: 'LhsRateEntryComponent',
          route: 'LhsRateEntry',
          SideBar: false,
        },
      },
      {
        path: 'StaticRateConfiguration',
        component: StaticRateConfigurationComponent,
        data: {
          componentName: 'StaticRateConfigurationComponent',
          route: 'StaticRateConfiguration',
          SideBar: true,
        },
      },
      {
        path: 'StaticRateConfiguration',
        component: StaticRateConfigurationComponent,
        data: {
          componentName: 'StaticRateConfigurationComponent',
          route: 'StaticRateConfiguration',
          SideBar: true,
        },
      },
      {
        path: 'VehicleProfitabilityReport',
        component: VehicleProfitabilityComponent,
        data: {
          componentName: 'VehicleProfitabilityComponent',
          route: 'VehicleProfitabilityReport',
          SideBar: true,
        },
      },
      {
        path: 'vehicle-trip-report',
        component: VehicleTripReportComponent,
        data: {
          componentName: 'VehicleTripReportComponent',
          route: 'vehicle-trip-report',
          SideBar: true,
        },
      },

      {
        path: 'DeductionReport',
        component: DeductionReportComponent,
        data: {
          componentName: 'DeductionReportComponent',
          route: 'DeductionReport',
          SideBar: true,
        },
      },

      {
        path: 'diesel-report',
        component: DieselReportComponent,
        data: {
          componentName: 'DieselReportComponent',
          route: 'diesel-report',
          SideBar: true,
        },
      },
    ],
  },
];

@NgModule({
  imports: [RouterModule.forChild(routes)],
  exports: [RouterModule],
})
export class DomainRoutingModule { }
