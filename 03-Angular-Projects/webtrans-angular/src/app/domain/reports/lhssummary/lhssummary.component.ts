import { Component, OnInit, Renderer2, AfterViewInit, ElementRef, ViewChild, ViewChildren, QueryList } from '@angular/core';
import { Router } from '@angular/router';
import { ActivatedRoute, ParamMap } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { GridReportParameters, GridReportApiContext } from 'src/app/framework/core/core-models';
import { ObjectReference, LogisticSessionData, AppDropdownListElement } from 'src/app/framework/core/core-models';
import { UtilityService } from 'src/app/framework/core/utility.service';
import { AgGridAngular } from 'ag-grid-angular';
import { ColDef } from 'ag-grid-community';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';
import { WaitDialogService } from 'src/app/framework/dialogs/wait-dialog.service';
import { BaseBranch, SiteBranch } from 'src/app/domain/global/global-domain-models';
import { GlobalDomainUtilityService } from 'src/app/domain/global/global-domain-utility.service';

let oGbThis: any = null;
let sGbComponentId = 'LGT_REPORTS_ALL';
let sGbReportName = 'lhs_register';
let sGbLegacySessionId: string = '';

let ManageStandard: any = {};
let ManageCustom: any = {};

@Component({
	selector: 'app-lhssummary',
	templateUrl: './lhssummary.component.html',
	styleUrls: ['./lhssummary.component.css']
})

export class LhssummaryComponent implements OnInit {

	constructor(
		private oActivatedRoute: ActivatedRoute,
		private oRouter: Router,
		public oRestApiService: RestApiService,
		public oRafaiOrmWrapper: RafaiOrmWrapper,
		private oComboDialogService: ComboDialogService,
		private oRenderer: Renderer2,
		private oManageClientData: ManageClientData,
		private oLocalStorageService: LocalStorageService,
		public oRafaiMimetypeHandlar: RafaiMimetypeHandlar,
		private oWaitDialogService: WaitDialogService
	) { }

	@ViewChildren('iconFromCntrBranches,iconToCntrBranches,iconFromSiteBranches,iconToSiteBranches,iconVendors,iconVehicles,iconVehiclesTypes', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;
	@ViewChild('agGrid') agGrid!: AgGridAngular;

	lPageDataLoaded: Promise<boolean>;
	nComboSetupStage: number = 0;
	sDebugInfo: string = "";
	nTestCounter: number = 1;
	aSelectAllList: ObjectReference[] = [{ "Code": "-1", "Text": "Not Filtered" }];

	oAppVariables: any = {};
	oAppDataLists: any = {};
	oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();

	sFromDate: String = '';
	sToDate: String = '';

	aGbAllControllingBranches: BaseBranch[] = [];
	aGbAllSiteBranches: SiteBranch[] = [];

	aSelectedFromControllingBranches: BaseBranch[] = [];
	aSelectedFromSiteBranches: SiteBranch[] = [];

	aSelectedToControllingBranches: BaseBranch[] = [];
	aSelectedToSiteBranches: SiteBranch[] = [];

	aSelectedVehicleVendors: ObjectReference[] = [];
	lSelectAllVendors: boolean = false;

	aSelectedVehicles: ObjectReference[] = [];
	lSelectAllVehicles: boolean = false;

	aSelectedVehiclesTypes: ObjectReference[] = [];
	lSelectAllVehiclesTypes: boolean = false;

	lIsSelectAllFromCntrBranches: boolean = false;
	lIsSelectAllFromSiteBranches: boolean = false;

	lIsSelectAllToCntrBranches: boolean = false;
	lIsSelectAllToSiteBranches: boolean = false;

	lUseAllData: boolean = false;
	lUseAllDataDisabled: boolean = true;

	// agGrid related model data
	oDefaultColDef: ColDef = {};
	aColumnDefs: ColDef[] = [];
	aReportDataResult: any[] = [];
	// agGrid related model data

	/* Report configuration as retrived from database */
	oReportConfigMetaData: any = {};

	ngOnInit(): void {
		oGbThis = this;
		oGbThis.oActivatedRoute.queryParams.subscribe(params => {
			oGbThis.sGbLegacySessionId = params['LegacySessionId'];
		});
		let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
		const today = new Date();
		const fromDate = new Date();
		fromDate.setDate(today.getDate() - 7);
		oGbThis.sToDate = today.toISOString().split('T')[0];
		oGbThis.sFromDate = fromDate.toISOString().split('T')[0];
		oGbThis.getLhsRegisterPageData();
	}

	ngAfterViewChecked() {
		if ((oGbThis.nComboSetupStage < 1) && (oGbThis.aComboDlgControls.length > 0)) {
			console.log("setup done for '#{0}' no of combo controls".replace('{0}', oGbThis.aComboDlgControls.length.toString()));
			oGbThis.nComboSetupStage = 1;
			oGbThis.oComboDialogService.subscribeComboDialogs(oGbThis.aComboDlgControls,
				oGbThis.comboDialogFilterCallBack, oGbThis.comboDialogCloseCallBack, oGbThis.oRenderer,
				oGbThis.comboDialogSetupDoneCallBack);
		}
	}

	comboDialogSetupDoneCallBack(): void {
		let lNewEntry: boolean = false, lReadOnly: boolean = false, sLoadMsg: string = '';
		oGbThis.nComboSetupStage = 2;
	}

	getLhsRegisterPageData(): void {
		let sContext = 'getGridReportPageData',
			oDataInPackets: any = {
				"ReportName": sGbReportName,
				"AppVariableNames": "LGT_USE_ALL_DATA_PRIV_CLASSES"
			};

		oGbThis.sApiCallContext = sContext;

		oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
			let oRefinedSessionData: LogisticSessionData = oGbThis.oLocalStorageService.getSessionData();
			oGbThis.oLogisticSessionData = oRefinedSessionData;

			oGbThis.lPageDataLoaded = Promise.resolve(true);

			oGbThis.oAppVariables = JSON.parse(oApiResponse.DataOutPackets["AppVariables"]);

			oGbThis.lUseAllDataDisabled =
				UtilityService.isUserInAccessClasses(oGbThis.oLogisticSessionData,
					oGbThis.oAppVariables['LGT_USE_ALL_DATA_PRIV_CLASSES']) ? false : true;
			oGbThis.aGbAllControllingBranches = JSON.parse(oApiResponse.DataOutPackets["AllControllingBranches"]);
			oGbThis.aGbAllSiteBranches = JSON.parse(oApiResponse.DataOutPackets["AllSiteBranches"]);
			oGbThis.oReportConfigMetaData = JSON.parse(oApiResponse.DataOutPackets["ReportConfigMetaData"]);

			console.log('getLhsRegisterPageData() 01 Page load data keys = [' + Object.keys(oApiResponse.DataOutPackets) +
				'] Controlling / site branches = [' + oGbThis.aGbAllControllingBranches.length + ' / ' + oGbThis.aGbAllSiteBranches.length + ']' +
				' Logical Sql Id for report SP = [' + oGbThis.oReportConfigMetaData.LogicalSqlId + ']');

			ManageStandard.setup();
			oGbThis.onClickRunReport(1);
		});
	}

	comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
		let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData, sWhichBranchType: string = '';

		switch (oSearchDataSpec.ConfigId) {
			case 'SelectSiteBranchesForControllingBranches': case 'SelectSiteBranchesForControllingBranches1':
				sWhichBranchType = (oSearchDataSpec.ConfigId.indexOf('1') < 0) ? 'FROM' : 'TO';
				oSearchDataSpec.CustomSearchParms['sReturnAllSiteBranches'] = '0';
				oSearchDataSpec.CustomSearchParms['sLoginUserRowId'] = oSessionData.LoginUser.Code;
				oSearchDataSpec.CustomSearchParms['sControllingBranchRowIds'] = ManageStandard.getSelectedControllingBranches(sWhichBranchType);
				oSearchDataSpec.CustomSearchParms['sFilterUserAssignedBranches'] = (sWhichBranchType === 'FROM') ? '1' : '0';
				oSearchDataSpec.CustomSearchParms['sUserAssignedBranchesModelStatus'] = '0';
				break;

			case 'SelectVehicleVendors':
				oSearchDataSpec.CustomSearchParms['sSelectOnlyActive'] = '0';
				break;

			default:
		}
		//console.log('comboDialogFilterCallBack() ' + oSearchDataSpec.ConfigId + ',' + oSearchDataSpec.CustomSearchParms['sControllingBranchRowIds']);	 
		return oSearchDataSpec;
	}

	comboDialogCloseCallBack(sSearchDataConfigId: string, sButton: string, aSelectedRecords: any[],
		oSearchDataMode: SearchDataMode, sCoreElementId: string): void {
		let lIgnoreEvent: boolean = false;

		if ((aSelectedRecords.length < 1)) {
			sSearchDataConfigId = (aSelectedRecords.length < 1) ? 'IgnoreEvent' : sSearchDataConfigId;
			lIgnoreEvent = true;
		}

		switch (sSearchDataConfigId) {
			case 'IgnoreEvent':
				break;

			case 'SelectControllingBranches': case 'SelectControllingBranches1':
				if (sSearchDataConfigId.indexOf('1') < 0) {
					oGbThis.aSelectedFromControllingBranches = aSelectedRecords;
					oGbThis.lIsSelectAllFromCntrBranches = false;
					ManageStandard.resetSiteBranchDataState('FROM');
				} else {
					oGbThis.aSelectedToControllingBranches = aSelectedRecords;
					oGbThis.lIsSelectAllToCntrBranches = false;
					ManageStandard.resetSiteBranchDataState('TO');
				}
				break;

			case 'SelectSiteBranchesForControllingBranches': case 'SelectSiteBranchesForControllingBranches1':
				if (sSearchDataConfigId.indexOf('1') < 0) {
					oGbThis.aSelectedFromSiteBranches = aSelectedRecords;
					oGbThis.lIsSelectAllFromSiteBranches = false;
				} else {
					oGbThis.aSelectedToSiteBranches = aSelectedRecords;
					oGbThis.lIsSelectAllToSiteBranches = false;
				}
				break;

			case 'SelectVehicleVendors':
				oGbThis.aSelectedVehicleVendors = UtilityService.extractObjectRefernceList(aSelectedRecords);
				oGbThis.lSelectAllVendors = false;
				break;

			case 'SelectVehicleNos':
				oGbThis.aSelectedVehicles = UtilityService.extractObjectRefernceList(aSelectedRecords);
				oGbThis.lSelectAllVehicles = false;
				break;
			case 'SelectVehicleTypesForReports':
				oGbThis.aSelectedVehiclesTypes = UtilityService.extractObjectRefernceList(aSelectedRecords);
				oGbThis.lSelectAllVehiclesTypes = false;
				break;

		}
		//console.log('comboDialogCloseCallBack() ' + sSearchDataConfigId + ',' + aSelectedRecords.length + ',' + oGbThis.aSelectedToSiteBranches);
	}

	onChangeSelectAllCheckBox(oEvent: any): void {
		let sTargetId: string = oEvent.target.id;

		if (sTargetId === 'SelectAllFromCntrBranches') {
			if (oGbThis.lIsSelectAllFromCntrBranches) {
				oGbThis.aSelectedFromControllingBranches = JSON.parse(JSON.stringify(oGbThis.aGbAllControllingBranches));
			} else {
				oGbThis.aSelectedFromControllingBranches = [];
			}
			ManageStandard.resetSiteBranchDataState('FROM');
		} else if (sTargetId === 'SelectAllFromSiteBranches') {
			if (oGbThis.lIsSelectAllFromSiteBranches) {
				oGbThis.aSelectedFromSiteBranches = GlobalDomainUtilityService.getSiteBranchesForSelectedControllingBranches(oGbThis.aSelectedFromControllingBranches, oGbThis.aGbAllSiteBranches, true);
			} else {
				oGbThis.aSelectedFromSiteBranches = [];
			}
		} else if (sTargetId === 'SelectAllToCntrBranches') {
			if (oGbThis.lIsSelectAllToCntrBranches) {
				oGbThis.aSelectedToControllingBranches = JSON.parse(JSON.stringify(oGbThis.aGbAllControllingBranches));
			} else {
				oGbThis.aSelectedToControllingBranches = [];
			}
			ManageStandard.resetSiteBranchDataState('TO');
		} else if (sTargetId === 'SelectAllToSiteBranches') {
			if (oGbThis.lIsSelectAllToSiteBranches) {
				oGbThis.aSelectedToSiteBranches = GlobalDomainUtilityService.getSiteBranchesForSelectedControllingBranches(oGbThis.aSelectedToControllingBranches, oGbThis.aGbAllSiteBranches, false);
			} else {
				oGbThis.aSelectedToSiteBranches = [];
			}
		} else if (sTargetId === 'SelectVehicleVendors') {
			if (oGbThis.lSelectAllVendors) {
				oGbThis.aSelectedVehicleVendors = oGbThis.aSelectAllList;
			} else {
				oGbThis.aSelectedVehicleVendors = [];
			}
		} else if (sTargetId === 'SelectVehicleNos') {
			if (oGbThis.lSelectAllVehicles) {
				oGbThis.aSelectedVehicles = oGbThis.aSelectAllList;
			} else {
				oGbThis.aSelectedVehicles = [];
			}
		}
		else if (sTargetId === 'SelectVehicleTypesForReports') {
			if (oGbThis.lSelectAllVehiclesTypes) {
				oGbThis.aSelectedVehiclesTypes = oGbThis.aSelectAllList;
			} else {
				oGbThis.aSelectedVehiclesTypes = [];
			}
		}

		console.log('onChangeSelectAllCheckBox() ' + sTargetId + ',' + oGbThis.lSelectAllVehicles);
	}

	removeClickedBranch(sBranchRowId: string, sWhichBranchList: string): void {
		ManageStandard.removeClickedBranch(sBranchRowId, sWhichBranchList);
	}

	removeClickedVendor(sVendorRowId: string): void {
		let nWhichIndexToRemove: number = -1;

		oGbThis.aSelectedVehicleVendors.forEach(function (oVendorData: any, nIndex: number) {
			if (oVendorData.Code === sVendorRowId) { nWhichIndexToRemove = nIndex; }
		});
		oGbThis.aSelectedVehicleVendors.splice(nWhichIndexToRemove, 1);

		console.log('removeClickedBranch() 01 ' + sVendorRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedVehicleVendors.length)
	}

	onClickRunReport(nRunContext: number): void {
		let sCallType: string = (nRunContext === GridReportApiContext.RunReportOnly) ? 'true' : 'false';
		//alert("Is type converts to number is same " + sCallType +  ' ' + GridReportApiContext.RunReportOnly);

		if (nRunContext === 1) {
			ManageStandard.getReportResultDataList();
		} else {
			ManageStandard.handleCsvExport();
		}
	}
}


ManageStandard = {
	setup: function (): void {
		oGbThis.oDefaultColDef = {
			filter: true,
			floatingFilter: true,
			resizable: true,
			sortable: true,
			minWidth: 150,
			flex: 1
		};

		//console.log('setup() 01 ' + JSON.stringify(oGbThis.oReportConfigMetaData))
		sGbLegacySessionId = oGbThis.oLogisticSessionData.LegacySessionId;
		GlobalDomainUtilityService.processAgGridColumnDefinations(
			oGbThis.oReportConfigMetaData.reportDashboardColumnsConfig.ColumnDefinations,
			sGbLegacySessionId, oGbThis.oRouter
		);

		oGbThis.aColumnDefs = oGbThis.oReportConfigMetaData.reportDashboardColumnsConfig.ColumnDefinations;
	},
	resetSiteBranchDataState(sWhichControllingDataChanged: string) {
		if (sWhichControllingDataChanged === 'FROM') {
			oGbThis.aSelectedFromSiteBranches = [];
			oGbThis.lIsSelectAllFromSiteBranches = false;
		} else {
			oGbThis.aSelectedToSiteBranches = [];
			oGbThis.lIsSelectAllToSiteBranches = false;
		}
	},
	removeClickedBranch: function (sBranchRowId: string, sWhichBranchList: string): void {
		let nWhichIndexToRemove: number = -1;

		if (sWhichBranchList === 'FromCntr') {
			console.log('removeClickedBranch() 01 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedFromControllingBranches.length)

			nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedFromControllingBranches);
			oGbThis.aSelectedFromControllingBranches.splice(nWhichIndexToRemove, 1);
			ManageStandard.resetSiteBranchDataState('FROM');

			console.log('removeClickedBranch() 02 ' + sBranchRowId + ',' + nWhichIndexToRemove + ',' + oGbThis.aSelectedFromControllingBranches.length)

		} else if (sWhichBranchList === 'ToCntr') {
			nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedToControllingBranches);
			oGbThis.aSelectedToControllingBranches.splice(nWhichIndexToRemove, 1);
			ManageStandard.resetSiteBranchDataState('TO');

		} else if (sWhichBranchList === 'FromSite') {
			nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedFromSiteBranches);
			oGbThis.aSelectedFromSiteBranches.splice(nWhichIndexToRemove, 1);

		} else if (sWhichBranchList === 'ToSite') {

			nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedFromSiteBranches);
			oGbThis.aSelectedFromSiteBranches.splice(nWhichIndexToRemove, 1);
		}
		else if (sWhichBranchList === 'VehiclesTypes') {

			nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedVehiclesTypes);
			oGbThis.aSelectedVehiclesTypes.splice(nWhichIndexToRemove, 1);
		}
		else if (sWhichBranchList === 'Vehicles') {

			nWhichIndexToRemove = ManageStandard.getIndexOfBranchRowId(sBranchRowId, oGbThis.aSelectedVehicles);
			oGbThis.aSelectedVehicles.splice(nWhichIndexToRemove, 1);
		}
	},
	getIndexOfBranchRowId: function (sBranchRowId: string, aBranchList: any[]): number {
		let nWhichIndexToRemove: number = -1;
		aBranchList.forEach(function (oBranchData: any, nIndex: number) {
			if (oBranchData.Code === sBranchRowId) { nWhichIndexToRemove = nIndex; }
		});
		return nWhichIndexToRemove;
	},
	getReportResultDataList(): void {
		let nStatusCode: number = 0,
			sStatusMsg: string = '', aLocalResult: any[] = [], nResultSize: number = 0;
		let sContext: string = 'getGridReportWrapperResult',
			oDataInPackets: GridReportParameters = {
				ReportName: sGbReportName,
				ReportSqlParameters: JSON.stringify(ManageStandard.getReportSqlParameters()),
				ReportApiContext: GridReportApiContext.RunReportOnly.toString(),
				ReportLogicalSqlId: oGbThis.oReportConfigMetaData.LogicalSqlId,
				ReportDisplayColumns: JSON.stringify(oGbThis.aColumnDefs),
				ReportUniqueField: oGbThis.oReportConfigMetaData.reportDashboardColumnsConfig.ReportUniqueColumn,  //"lhs_no",
				ReportResultData: "",
				ReportUseAllData: (oGbThis.lUseAllData) ? "1" : "0"
			};

		console.log(new Date() + ' Debug 01 Dispatching Wrapper API call with  ' + oDataInPackets.ReportApiContext);

		oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
			nStatusCode = oApiResponse.Result;

			if (nStatusCode < 0) {
				console.log(new Date() +
					"Debug 02 Report data fetch API got exception API Status = '{0}' Exception '{1}'"
						.replace('{0}', nStatusCode.toString()).replace('{1}', sStatusMsg));

				sStatusMsg = "Error occured during run report {0} ".replace('{0}', oApiResponse.ErrorMsg);
				oGbThis.oComboDialogService.openConfirmDialog('Error', 'Report Run Status', sStatusMsg, ['ok']);
			} else {
				aLocalResult = oApiResponse.oDataOutPackets.Result1 || [];
				console.log(new Date() + "Debug 03 Got report #data records '{0}' assigning to AG Grid data list".replace('{0}', aLocalResult.length.toString()));
				oGbThis.aReportDataResult = aLocalResult;
				nResultSize = aLocalResult.length;

				const allCols = oGbThis.agGrid.columnApi.getAllColumns()?.map(col => col.getColId()) || [];
				oGbThis.agGrid.columnApi.autoSizeColumns(allCols, false);

				console.log(new Date() + "Debug 04 data is assigned to AG grid control");
			}
		});
	},
	handleCsvExport(): void {
		let sContext: string = 'getGridReportWrapperResult', nColumnLen: number = oGbThis.aColumnDefs.length,
			oDataInPackets: GridReportParameters = {
				ReportName: sGbReportName,
				ReportSqlParameters: JSON.stringify(ManageStandard.getReportSqlParameters()),
				ReportApiContext: GridReportApiContext.RunReportAndExportCsv.toString(),
				ReportLogicalSqlId: oGbThis.oReportConfigMetaData.LogicalSqlId,
				ReportDisplayColumns: JSON.stringify(UtilityService.cleanKeysFromDictionaryArray(oGbThis.aColumnDefs, 'columnDrilldownSpec')),
				ReportUniqueField: oGbThis.oReportConfigMetaData.reportDashboardColumnsConfig.ReportUniqueColumn,  //"lhs_no",
				ReportResultData: "",
				ReportUseAllData: (oGbThis.lUseAllData) ? "1" : "0"
			};

		oGbThis.oRestApiService.getPostApiResponse(sGbComponentId, sContext, oDataInPackets, true, function (oApiResponse: any) {
			let nResult: number = oApiResponse.Result, sDownloadUrl: string = '', sErrMsg: string = "";

			if (nResult > 0) {
				sDownloadUrl = oApiResponse.DataOutPackets["RetValue"].split(',')[1];
				console.log(sDownloadUrl);
				window.location.assign(sDownloadUrl);
			} else {
				sErrMsg = "Error occured during export CSV {0} ".replace('{0}', oApiResponse.ErrorMsg);
				oGbThis.oComboDialogService.openConfirmDialog('dummy', 'CSV Export Status', sErrMsg, ['ok']);
			}
		});
	},
	getSelectedControllingBranches: function (sWhichBranchType: string): string {
		let sRetValue: string = '', aSelectedBranches: string[] = [];

		if (sWhichBranchType === 'FROM') {
			oGbThis.aSelectedFromControllingBranches.forEach(function (oBranchData: any, nIndex: number) {
				aSelectedBranches.push(oBranchData.Code);
			});
		} else {
			oGbThis.aSelectedToControllingBranches.forEach(function (oBranchData: any, nIndex: number) {
				aSelectedBranches.push(oBranchData.Code);
			});
		}
		sRetValue = aSelectedBranches.join();
		return sRetValue;
	},
	getReportSqlParameters: function (): any {
		let aSelectedFromBranches: string[] = [], aSelectedToBranches: string[] = [], aSelectedVendors: string[] = [], aSelectedVehicles: string[] = [],aSelectedVehiclesTypes: string[] = [],
			oInputParms: any = {
				sFromDate: oGbThis.sFromDate,
				sToDate: oGbThis.sToDate,
				sUseAllData: (oGbThis.lUseAllData) ? "1" : "0",
				sFromBranchRowIds: '',
				sToBranchRowIds: '',
				sVendorRowIds: '',
				sVehicleRowIds: '-1',
				sVehicleTypeRowIds: ''
			};

		oGbThis.aSelectedFromSiteBranches.forEach(function (oBranchData: any, nIndex: number) {
			aSelectedFromBranches.push(oBranchData.Code);
		});

		oGbThis.aSelectedToSiteBranches.forEach(function (oBranchData: any, nIndex: number) {
			aSelectedToBranches.push(oBranchData.Code);
		});

		oGbThis.aSelectedVehicleVendors.forEach(function (oVendorData: any, nIndex: number) {
			aSelectedVendors.push(oVendorData.Code);
		});

		oGbThis.aSelectedVehicles.forEach(function (oVehicleData: any, nIndex: number) {
			aSelectedVehicles.push(oVehicleData.Code);
		});

		oGbThis.aSelectedVehiclesTypes.forEach(function (oVehicleTypeData: any, nIndex: number) {
			aSelectedVehiclesTypes.push(oVehicleTypeData.Code);
		});

		oInputParms.sFromBranchRowIds = aSelectedFromBranches.join();
		oInputParms.sToBranchRowIds = aSelectedToBranches.join();
		oInputParms.sVendorRowIds = (aSelectedVendors.length < 1) ? '-1' : aSelectedVendors.join();
		oInputParms.sVehicleRowIds = (aSelectedVehicles.length < 1) ? '-1' : aSelectedVehicles.join();
		oInputParms.sVehicleTypeRowIds = (aSelectedVehiclesTypes.length < 1) ? '-1' : aSelectedVehiclesTypes.join();

		return oInputParms;
	}
}
