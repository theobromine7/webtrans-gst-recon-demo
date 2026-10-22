---------------------------------------------------------
-- CREATE SEQUENCE (if not exists)
---------------------------------------------------------
IF NOT EXISTS (SELECT 1 FROM sys.sequences WHERE name = 'seq_COMPONENT_MASTER')
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName='TBL_COMPONENT_MASTER', 
        @sSeqName='seq_COMPONENT_MASTER';

	GRANT UPDATE ON OBJECT::seq_COMPONENT_MASTER TO PUBLIC;

	ALTER TABLE TBL_COMPONENT_MASTER
	ADD CONSTRAINT DF_TBL_COMPONENT_MASTER_ROWID
	DEFAULT (NEXT VALUE FOR seq_COMPONENT_MASTER) FOR row_id;
		
END
GO



IF EXISTS (SELECT 1 FROM TBL_COMPONENT_MASTER)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM TBL_COMPONENT_MASTER;

    SET @sql = 'ALTER SEQUENCE seq_COMPONENT_MASTER RESTART WITH ' + CAST(@maxId + 1 AS VARCHAR(20));

    PRINT @sql;
    EXEC(@sql);
END
go 
---------------------------------------------------------
-- MASTER UPSERT
---------------------------------------------------------

MERGE TBL_COMPONENT_MASTER AS TARGET
USING (
    SELECT * FROM (VALUES

    ---------------------------------------------------------
    -- MAIN MENUS
    ---------------------------------------------------------
    ('Masters','Masters',NULL,1),
    ('Operational','Operational',NULL,1),
    ('Billing','Billing',NULL,1),
    ('Purchase','Purchase',NULL,1),
    ('Reports','Reports',NULL,1),
    ('Uploads','Uploads',NULL,1),
    ('Dashboard','Dashboard',NULL,1),
    ('Fleet','Fleet',NULL,1),
    ('MapComponent','Map',NULL,1),
	('AssetManagement','AssetManagement',NULL,1),

	
 

	---------------------------------------------------------
	-- MASTERS
	---------------------------------------------------------
	('MathadiContractListComponent','Mathadi Contract',1,1),
	('MathadiContractEntryComponent','Mathadi Contract',1,1),
	('DistanceviewlistComponent','Distance',1,1),
	('CTS_jwfCntrMst','Contract master',1,1),
	('DistanceentryComponent','Distance',1,1),
	('DockettatviewlistComponent','DocketTAT',1,1),
	('DocketTATComponent','DocketTAT',1,1),
	('RouteListComponent','Route',1,1),
	('RouteEntryComponent','Route',1,1),
	('VehiclelistComponent','Vehicle',1,1),
	('VehicleentryComponent','Vehicle',1,1),
	('SalescontractlistComponent','Contract',1,1),
	('SalescontractentryComponent','Contract',1,1),
	('PreContractViewListComponent','PreContract',1,1),
	('PreContractEntryComponent','PreContract',1,1),
	('FuellistComponent','Fuel',1,1),
	('FuelentryComponent','Fuel',1,1),
	--('DriverlistComponent','Driver',1,1),
	--('DriverentryComponent','Driver',1,1),
	('PartylistComponent','Party',1,1),
	('PartyentryComponent','Party',1,1),
	('HsnmasterlistComponent','Hsnmaster',1,1),
	('HsnmasterentryComponent','Hsnmaster',1,1),
	('PurchaseViewListComponent','Part',1,1),
	('PurchaseEntryComponent','Part',1,1),
	('PartViewlistComponent','Product',1,1),
	('PartEntryComponent','Product',1,1),
	('CityviewlistComponent','City Zone',1,1),
	--('CityentryComponent','City Zone',1,1),  -- rename as cityzone
	('PartydivisorviewlistComponent','Partydivisor',1,1),
	('PartydivisorentryComponent','Partydivisor',1,1),
	('UserlistComponent','User',1,1),
	('UserentryComponent','User',1,1),
	('RoleviewlistComponent','Role',1,1),
	('RoleentryComponent','Role',1,1),
	('VechileTatComponent','VechileTat',1,1),
	('VechiletatentryComponent','VechileTat',1,1),
	('ItemCategoryViewListComponent','ItemCategory',1,1),
	('ItemCategoryEntryComponent','ItemCategory',1,1),
	('TdslistComponent','Tds',1,1),
	('TdsEntryComponent','Tds',1,1),
	('RegionViewlistComponent','Region',1,1),
	('RegionEntyComponent','Region',1,1),
	('BranchviewlistComponent','Branch',1,1),
	('BranchentryComponent','Branch',1,1),
	('TDSNatureEntryComponent','TDSNature',1,1),
	('TDSNatureListComponent','TDSNature',1,1),
	('MaingrouplistComponent','Maingroup',1,1),
	('MaingroupentryComponent','Maingroup',1,1),
	('VehicalTypeViewlistComponent','VehicalType',1,1),
	('VehicalTypeEntryComponent','VehicalType',1,1),
	('LedgersListComponent','Ledgers',1,1),
	('LedgersEntryComponent','Ledgers',1,1),
	('CostCenterViewlistComponent','CostCenter',1,1),
	('CostCenterEntryComponent','CostCenter',1,1),
	('CostCategoryrEntryComponent','CostCategory',1,1),
	('CostCategoryViewListComponent','CostCategory',1,1),
	('VendormasterlistComponent','Vendor',1,1),
	('VendormasterentryComponent','Vendor',1,1),
	('PurchasecontractlistComponent','PurchaseContract',1,1),
	('PurchasecontractentryComponent','PurchaseContract',1,1),
	('FranchisecontractlistComponent','FranchiseContract',1,1),
	('FranchisecontractentryComponent','FranchiseContract',1,1),
	('TripCategoryListComponent','TripCategory',1,1),
	('TripCategoryEntryComponent','TripCategory',1,1),
	('CityListComponent','City',1,1),
	('CityEntryComponent','City Zone',1,1),
	('TaskmasterlistComponent','TaskMaster',1,1),
	('TaskmasterentryComponent','TaskMaster',1,1),
	('ChargeviewlistComponent','ChargeHead',1,1),
	('ChargeentryComponent','ChargeHead',1,1),
	('ChargeTemplateViewListComponent','ChargeTemplate',1,1),
	('ChargeTemplateEntryComponent','ChargeTemplate',1,1),
	('emplistComponent','Employee',1,1),
	('empentryComponent','Employee',1,1),
	('FuelRateListComponent','FuelRate',1,1),
	('FuelRateEntryComponent','FuelRate',1,1),
	('New_vmaster_fcl','Voucher Master',1,1),
	('AppvariableviewlistComponent','AppVariable',1,1),
	('AppvariableentryComponent','AppVariable',1,1),
	('ReasonmasterviewlistComponent','Reason Master',1,1),
	('ReasonmasterentryComponent','Reason Master',1,1),
	('StationryMasterListComponent','Stationry Master',1,1),
	('StationryMasterEntryComponent','Stationry Master',1,1),
	('VoucherPopupComponent','Voucher Print',1,1),
	('ReportManagerViewListComponent','Report Manager',1,1),
	('ReportManagerEntryComponent','Report Manager',1,1),
	('AreaListComponent','Area',1,1),
	('AreaEntryComponent','Area',1,1),
	('TranshipmentRouteListComponent','Transhipment Route',1,1),
	('TranshipmentRouteEntryComponent','Transhipment Route',1,1),
	('ComponentMasterListComponent','Component Master',1,1),
	('ComponentMasterEntryComponent','Component Master',1,1),
	

	---------------------------------------------------------
	-- OPERATIONAL
	---------------------------------------------------------
	('IndentlistComponent','Indent',2,1),
	('CTS_tracking_lrNew',' LR Tracking ',2,1),
	('IndentComponent','Indent',2,1),
	('RFQListComponent','RFQ',2,1),
	('RFQEntryComponent','RFQ',2,1),
	('ConsignmentListComponent','Consignment',2,1),
	('ConsignmentEntryComponent','Consignment',2,1),
	('FirstMileListComponent','FirstMile',2,1),
	('FirstMileEntryComponent','FirstMile',2,1),
	('GdmviewlistComponent','Gdm',2,1),
	('GdmentryComponent','Gdm',2,1),
	('LhsviewlistComponent','Lhs',2,1),
	('LhsentryComponent','Lhs',2,1),
	('FtllhsviewlistComponent','FtlLhs',2,1),
	('FtllhsentryComponent','FtlLhs',2,1),
	('LarListComponent','Lar',2,1),
	('LAREntryComponent','LAR',2,1),
	('Larviewlistc1Component','LarC1',2,1),
	('Larentryc1Component','LarC1',2,1),
	
	('ParkDispatchComponent','Park Dispatch',2,1),
	('DRSListComponent','DRS',2,1),
	('DrsEntryComponent','DRS',2,1),
	('SettlementListComponent','DRS Settlement',2,1),
	('SettlementEntryComponent','DRS Settlement',2,1),
	('StocktransferviewlistComponent','Stock Transfer',2,1),
	('StocktransferentryComponent','Stock Transfer',2,1),
	('PodforwardinglistComponent','Pod Forwarding',2,1),
	('PodforwardingentryComponent','Pod Forwarding',2,1),
	('PodreceivinglistComponent','Pod Rceiving',2,1),
	('PodreceivingentryComponent','Pod Receiving',2,1),
	
	('PodsubmissionlistComponent','Pod Submission',2,1),
	('PodsubmissionentryComponent','Pod Submission',2,1),
	('StockreceivelistComponent','Stock Receive',2,1),
	('LarviewlistcaperComponent','LARCaper',2,1),
	('LarentrycaperComponent','LARCaper',2,1),
	('PodListComponent','POD Entry',2,1),
	('PodEntryComponent','POD Entry',2,1),
	('OTCinwardviewlistComponent','OTC Inward',2,1),
	('OTCinwardentryComponent','OTC Inward',2,1),
	('CTS_JwfLrEntry_C','LR Entery',2,1),
	('CTS_JwfLrEntry_NonGST','LR Entery NonGST',2,1),
	('LoadingSheetViewListComponent','Loading Sheet',2,1),
	('LoadingSheetEntryComponent','Loading Sheet',2,1),
	('CashMemoListComponent','CashMemo',2,1),
	('CashMemoEntryComponent','CashMemo',2,1),
	('MathadiEntryListComponent','Mathadi Entry',2,1),
	('MathadiEntryComponent','Mathadi Entry',2,1),
	('CTS_New_TripClosing_Head_OKARAPRCEL','Trip Closing',2,1),
	('CTS_Short_expence', 'Short_expence', 2, 1),
	('CTS_Bank_RECONCILIATION', 'Bank_RECONCILIATION', 2, 1),
	('CTS_EwayBill_UpdateVehicle', 'EwayBill_UpdateVehicle', 2, 1),
	('CTS_EwayBillDateWise_Report', 'EwayBillDateWise_Report', 2, 1),
	('CTS_EwayBillExtension_log', 'EwayBillExtension_log', 2, 1),
	('CTS_DashBoard', 'DashBoard', 2, 1),
	('CTS_AuditLog', 'AuditLog', 2, 1),
	('CTS_New_ExemptedPartBLR', 'New_ExemptedPartBLR', 2, 1),
	('CTS_Lr_Branch_update', 'Lr_Branch_update', 2, 1),
	('CTS_FrmExport', 'FrmExport', 2, 1),
	('CTS_Sticker_Printing', 'Sticker_Printing', 2, 1),
	('CTS_New_Regular_Report', 'New_Regular_Report', 2, 1),
	('CTS_frmveh_profit', 'frmveh_profit', 2, 1),
	('CTS_LR_WISE_LAR_DETAILS', 'LR_WISE_LAR_DETAILS', 2, 1),
	('CTS_Tally_Sales_Report', 'Tally_Sales_Report', 2, 1),
	('CTS_GST_REPORT_NEW', 'GST_REPORT_NEW', 2, 1),
	('CTS_FrmTallyREPORTS', 'FrmTallyREPORTS', 2, 1),
	('CTS_ALL_PRINT_EXPORT_REPORTS', 'ALL_PRINT_EXPORT_REPORTS', 2, 1),
	('CTS_DataCorrection', 'DataCorrection', 2, 1),
	('CTS_partrequisitionentry', 'partrequisitionentry', 2, 1),





	---------------------------------------------------------
	-- BILLING
	---------------------------------------------------------
	('BillforwardinglistComponent','Bill Forwarding',3,1),
	('BillforwardingentryComponent','Bill Forwarding',3,1),
	('CTS_New_credit_challen_head_arco','Bulk Billing',3,1),
	('BillreceivinglistComponent','Bill Receiving',3,1),
	('BillreceivingentryComponent','Bill Receiving',3,1),
	('SubmissionListComponent','Submission',3,1),
	('SubmissionEntryComponent','Submission',3,1),
	('CsapprovalscreenComponent','Csapprovalscreen',3,1),
	('PendingForBillEntryComponent','PendingForBill',3,1),
	('CreditInvoiceListComponent','CreditInvoice',3,1),
	('CreditInvoiceEntryComponent','CreditInvoice',3,1),
	('ReceiptviewlistComponent','Receipt',3,1),
	('ReceiptentryComponent','Receipt',3,1),
	('PaymentreceiptviewlistComponent','Payment',3,1),
	('PaymentreceiptentryComponent','Payment',3,1),
	('CreditrecoverylistComponent','CreditRecovery',3,1),
	('CreditrecoveryentryComponent','CreditRecovery',3,1),
	('CTS_New_vmaster_Migration','Voucher Entry',3,1),
	('AuxiliaryBillListComponent','AuxiliaryBill',3,1),
	('AuxiliaryBillEntryComponent','AuxiliaryBill',3,1),
	('WalletrechargelistComponent','Wallet Recharge',3,1),
	('WalletrechargeComponent','Wallet Recharge',3,1),
	('CTS_New_DieselImport_challen_head','Diesel Import',3,1),
	('CTS_frmLedger_data_prevent','Ledger Prevent',3,1),
	

	---------------------------------------------------------
	-- PURCHASE
	---------------------------------------------------------
	
	('AdditionalChargesListComponent','AdditionalCharges',4,1),
	('AdditionalChargesEntryComponent','AdditionalCharges',4,1),
	('TolltaxdetaillistComponent','Tolltaxdetail',4,1),
	('TolltaxdetailentryComponent','Tolltaxdetail',4,1),
	('TripClosinglistComponent','TripClosing',4,1),
	('TripClosingentryComponent','TripClosing',4,1),
	('ServiceEntryListComponent','Service',4,1),
	('ServiceEntryComponent','Service',4,1),
	('WorkOrderListComponent','WorkOrder',4,1),
	('WorkOrderEntryComponent','WorkOrder',4,1),
	('ExpenseListComponent','Expense',4,1),
	('ExpenseEntryComponent','Expense',4,1),
	('LhsTransferListComponent','LhsTransfer',4,1),
	('LhsTransferEntryComponent','LhsTransfer',4,1),
	('OTCListComponent','OTC Outword',4,1),
	('OTCEntryComponent','OTC Outword',4,1),




	---------------------------------------------------------
	-- REPORTS  
	---------------------------------------------------------
	('BookingregisterComponent','BookingregisterReport',5,1),
	('LedgerbookComponent','Ledgerbook',5,1),
	('PendingtripComponent','Pendingtrip',5,1),
	('GdmsummaryComponent','Gdmsummary',5,1),
	('LhssummaryComponent','Lhssummary',5,1),
	('StocksummaryComponent','Stocksummary',5,1),
	('GeneralLedgerReportComponentComponent','GeneralLedgerReport',5,1),
	('DockateCostingReportComponent','DockateCostingReport',5,1),
	('TrialBalanceComponent','TrialBalance',5,1),
	('BalanceSheetComponent','BalanceSheet',5,1),
	('InventoryReportComponent','inventoryReport',5,1),
	('ProfitandlossreportComponent','ProfitandlossReport',5,1),
	('ReceivableoutstandingReportComponent','Receivablereport',5,1),
	('PayableoutstandingComponent','Payablereport',5,1),
	('TopaypaidpendingComponent','topaypending',5,1),
	('GodownstockComponent','godownstock',5,1),
	('LrdashboardreportComponent','LrDashboardReport',5,1),
	('GeneralLedgerComponent','General ledger',5,1),
	('GdmpendingforlhcComponent','Gdm Pending For Lhs',5,1),
	('GcPendingForlcmComponent','Gc Pending For Lcm',5,1),
	('PendingGcforBillingComponent','Pending Gc For Billing',5,1),
	('PendingdrsforsettlementComponent','Pending Drs For Settlement',5,1),
	('LrtransactionhistoryComponent','Lr transaction history',5,1),
	('DRSRegisterComponent','DRS Register',5,1),
	('ReceivableoutstandingComponent','Receivable outstanding',5,1),
	('CashStatementComponent','Cash Statement',5,1),
	('DCSRegisterComponent','DCS Register',5,1),
	('LCMRegisterComponent','LCM Register',5,1),
	('ProfitLossComponent','Profit Loss',5,1),
	('TrackingComponent','Tracking',5,1),
	('BillsummaryreportComponent', 'Bill Summary',5,1 ),
	('BookingregistercustomComponent', 'Booking Register Custom',5,1 ),
	('GodownstockcustomComponent', 'Godown Stock Custom',5,1),
	('PayableoutstandingcustomComponent', 'Payable OutStanding Custom',5,1),
	('ReceivableoutstandingcustomComponent', 'Receivival Outstanding Custom', 5,1),
	('ServicedashboardComponent', 'Service Dashboard', 5,1),
	('TopaypaidpendingcustomComponent', 'To Pay-Paid-pending Cstom', 5,1),
	('TripreportComponent', 'Trip Report', 5,1),


	---------------------------------------------------------
	-- UPLOAD
	---------------------------------------------------------
	('PoduploadComponent','Podupload',6,1),
	('StockuploadComponent','Stockupload',6,1),
	('VehicleuploadComponent','Vehicleupload',6,1),
	('BranchuploadComponent','Branchupload',6,1),
	('PartyuploadComponent','Partyupload',6,1),

	---------------------------------------------------------
	-- DASHBOARD 
	---------------------------------------------------------
	('CaperdashboardComponent','CaperdashboardComponent',7,1),
	('NewdashboardComponent','Newdashboard-RightWay',7,1),
	('OperationaldashboardComponent','Operational Dashboard',7,1),
	('CustdashboardComponent','Customer Dashboard',7,1),
	('DashboardComponent','Dashboard',7,1),



	-------------------------------------------------------
	-- Fleet 
	--------------------------------------------------------
	('TyreInventoryListComponent','TyreInventory',8,1),
	('TyreInventoryEntryComponent','TyreInventory',8,1),
	('BatteryListComponent','Battery',8,1),
	('BatteryEntryComponent','Battery',8,1),
	('FleetlhsviewlistComponent','FleetLhs',8,1),
	('FleetLhsentryComponent','FleetLhs',8,1),
	('PartRequisitionEntryComponent','Requisition',8,1),
	('PartRequisitionListComponent','Requisition',8,1),
	('JobCardListComponent','JobCard',8,1),
	('JobCardComponent','JobCard',8,1),
	('PurchaseOrderViewListComponent','PurchaseOrder',8,1),
	('PurchaseOrderComponent','PurchaseOrder',8,1),
	('GRNviewlistComponent','GRN',8,1),
	('GRNentryComponent','GRN',8,1),

	---------------------------------------------------------
	--  ASSET MANAGRMENT
	---------------------------------------------------------
	('AssetAllocationViewlistComponent','AssetAllocation',209,1),
	('AssetAllocationEntryComponent','AssetAllocation',209,1),
	('AssetTransferViewlistComponent','AssetTransfer',209,1),
	('AssetTransferEntryComponent','AssetTransfer',209,1),
	('AssetRepairViewListComponent','AssetRepair',209,1),
	('AssetRepairEntryComponent','AssetRepair',209,1),
	('RepairReceiveEntryComponent','RepairReceiveE',209,1),
	('RepairReceiveViewListComponent','RepairReceive',209,1),
	('ManageAssetComponent','Manage Asset',209,1)

    ) AS V(name, description, NavManuHead, IsActive)
) AS SOURCE
ON TARGET.name = SOURCE.name


WHEN MATCHED THEN
    UPDATE SET 
        TARGET.description = SOURCE.description,
        TARGET.NavManuHead = SOURCE.NavManuHead,
        TARGET.IsActive = SOURCE.IsActive

WHEN NOT MATCHED THEN
    INSERT (name, description, NavManuHead, IsActive)
    VALUES (SOURCE.name, SOURCE.description, SOURCE.NavManuHead, SOURCE.IsActive);


GO

