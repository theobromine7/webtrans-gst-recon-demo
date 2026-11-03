import {
	AfterViewChecked,
	Component,
	ElementRef,
	OnInit,
	QueryList,
	Renderer2,
	ViewChildren,
} from '@angular/core';

import * as XLSX from 'xlsx';

import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import { SearchDataSpec, SearchDataMode } from 'src/app/framework/dialogs/combo-dialog-model';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import { ObjectReference, LogisticSessionData } from 'src/app/framework/core/core-models';

let oGbThis: any = null;
const sGbComponentId = 'LGT_TOOLS';
const sGbProcedureName = 'lgt_sp_VehicleTripReport';
const sGbComboConfigId = 'SelectVehicleNos';

type VtrRowType =
	| 'fromTo'
	| 'vehicleCapacity'
	| 'text'
	| 'date'
	| 'number'
	| 'money'
	| 'hours'
	| 'derived'
	| 'blank'
	| 'na'
	| 'note';

type VtrTotalMode = 'sum' | 'tripSum' | 'derived' | 'none' | 'na';

type VtrDerivedKey = 'kmPerDay' | 'freightPerKm' | 'costPerKm' | 'avgKmPerLitre';

interface VtrColumn {
	key: string;
	tripRowId: number;
	tripNo: string;
	vehicleRowId: number | null;
	vehicleNo: string;
	lhsRowId: number | null;
	lhsNo: string;
	row: any;
}

interface VtrTripGroup {
	tripRowId: number;
	tripNo: string;
	columns: VtrColumn[];
}

interface VtrVehicleBlock {
	vehicleRowId: number | null;
	vehicleNo: string;
	trips: VtrTripGroup[];
	columns: VtrColumn[];
}

interface VtrMetricRow {
	excelRow: number;
	label: string;
	type: VtrRowType;
	lhsField?: string;
	tripField?: string;
	totalMode: VtrTotalMode;
	decimals?: number;
	nullText?: string;
	note?: string;
	reason?: string;
	formula?: string;
	derivedKey?: VtrDerivedKey;
}

@Component({
	selector: 'app-vehicle-trip-report',
	templateUrl: './vehicle-trip-report.component.html',
	styleUrls: ['./vehicle-trip-report.component.css'],
})
export class VehicleTripReportComponent implements OnInit, AfterViewChecked {
	@ViewChildren('iconVehicles', { read: ElementRef }) aComboDlgControls: QueryList<ElementRef>;

	oLogisticSessionData: LogisticSessionData = this.oLocalStorageService.getSessionData();

	sFromDate: string = '';
	sToDate: string = '';

	aSelectedVehicles: ObjectReference[] = [];
	nComboSetupStage: number = 0;

	vehicleBlocks: VtrVehicleBlock[] = [];

	lIsReportLoading: boolean = false;
	lHasRunReport: boolean = false;
	sErrorMessage: string = '';
	sRunSummary: string = '';

	private oNumberFormatCache: Map<number, Intl.NumberFormat> = new Map<number, Intl.NumberFormat>();

	/* Keep the workbook's report rows and annotations visible across screen, export, and print. */
	metrics: VtrMetricRow[] = [
		{ excelRow: 7, label: 'Trip Details ( LHS From To )', type: 'fromTo', totalMode: 'none' },
		{ excelRow: 8, label: 'Vehicle Capacity', type: 'vehicleCapacity', totalMode: 'none' },
		{ excelRow: 9, label: 'Total Carrying Weight', type: 'number', lhsField: 'LhsWeight', totalMode: 'sum' },
		{ excelRow: 10, label: 'Driver Name', type: 'text', lhsField: 'DriverName', totalMode: 'none' },
		{ excelRow: 11, label: 'Driver Deposit', type: 'money', tripField: 'DriverDeposit', totalMode: 'none', formula: 'tbl_employee_master.deposit_amount for the trip driver.' },
		{ excelRow: 12, label: 'Start date', type: 'date', lhsField: 'LhsStartDateTime', totalMode: 'none' },
		{ excelRow: 13, label: 'End date', type: 'date', lhsField: 'LhsEndDateTime', totalMode: 'none' },
		{ excelRow: 14, label: 'Time Taken', type: 'hours', lhsField: 'LhsTimeTakenHours', totalMode: 'sum', nullText: 'N/A', formula: 'End date - Start date, in hours.' },
		{ excelRow: 15, label: 'Standard Time', type: 'hours', lhsField: 'LhsStandardTimeHours', totalMode: 'sum', nullText: 'N/A', formula: 'Matched tbl_route_master.tatdays * 24.' },
		{ excelRow: 16, label: 'Excess Time if Any', type: 'hours', lhsField: 'LhsExcessTimeHours', totalMode: 'sum', nullText: 'N/A', formula: 'Time Taken - Standard Time when greater than 0.' },
		{ excelRow: 18, label: 'Start Km', type: 'number', lhsField: 'LhsStartKm', totalMode: 'none' },
		{ excelRow: 19, label: 'End Km', type: 'number', lhsField: 'LhsEndKm', totalMode: 'none' },
		{ excelRow: 20, label: 'Total Km', type: 'number', lhsField: 'LhsTotalKm', totalMode: 'sum' },
		{ excelRow: 21, label: 'Standard KM', type: 'number', lhsField: 'LhsStandardKm', totalMode: 'sum', nullText: 'N/A', formula: 'Matched tbl_route_master.distance.' },
		{ excelRow: 22, label: 'Excess KM if any', type: 'number', lhsField: 'LhsExcessKm', totalMode: 'sum', nullText: 'N/A', formula: 'Total Km - Standard KM when greater than 0.' },
		{ excelRow: 24, label: 'Diesel In Litres', type: 'number', lhsField: 'LhsDieselLitres', tripField: 'TripDieselLitres', totalMode: 'tripSum', formula: 'tbl_fuel_details.liter, IsExcluded = 0.' },
		{ excelRow: 25, label: 'Trip Charges', type: 'note', totalMode: 'none' },
		{ excelRow: 26, label: 'Ex-Diesel Exp', type: 'money', tripField: 'TripExDieselExp', totalMode: 'tripSum', formula: 'Total Trip Cost - Diesel charge head amount.' },
		{ excelRow: 27, label: 'Ex- Fleet Charges', type: 'money', tripField: 'TripExFleetExp', totalMode: 'tripSum', formula: 'Total Trip Cost - Diesel - Fleet charge head amounts.' },
		{ excelRow: 28, label: 'Green Tax', type: 'money', lhsField: 'LhsGreenTax', tripField: 'TripGreenTax', totalMode: 'tripSum' },
		{ excelRow: 29, label: 'Toll Charge', type: 'money', lhsField: 'LhsToll', tripField: 'TripToll', totalMode: 'tripSum' },
		{ excelRow: 30, label: 'hamali', type: 'money', lhsField: 'LhsHamali', tripField: 'TripHamali', totalMode: 'tripSum' },
		{ excelRow: 31, label: 'Lunch Charges', type: 'money', lhsField: 'LhsLunch', tripField: 'TripLunch', totalMode: 'tripSum' },
		{ excelRow: 32, label: 'Road Expenses', type: 'money', lhsField: 'LhsRoad', tripField: 'TripRoad', totalMode: 'tripSum' },
		{ excelRow: 33, label: 'Weigh Bridge Charges', type: 'money', lhsField: 'LhsWeighBridge', tripField: 'TripWeighBridge', totalMode: 'tripSum' },
		{ excelRow: 34, label: 'Driver Salary', type: 'money', lhsField: 'LhsDriverSalary', tripField: 'TripDriverSalary', totalMode: 'tripSum' },
		{ excelRow: 35, label: 'driver Reimbursement', type: 'money', lhsField: 'LhsDriverReimbursement', tripField: 'TripDriverReimbursement', totalMode: 'tripSum' },
		{ excelRow: 36, label: 'Tyre Puncture Expenses', type: 'money', lhsField: 'LhsTyrePuncture', tripField: 'TripTyrePuncture', totalMode: 'tripSum' },
		{ excelRow: 37, label: 'Incentives', type: 'money', lhsField: 'LhsIncentives', tripField: 'TripIncentives', totalMode: 'tripSum' },
		{ excelRow: 38, label: 'Tyre Purchase', type: 'money', lhsField: 'LhsTyrePurchase', tripField: 'TripTyrePurchase', totalMode: 'tripSum' },
		{ excelRow: 39, label: 'maintainance Expenses', type: 'money', lhsField: 'LhsMaintenance', tripField: 'TripMaintenance', totalMode: 'tripSum' },
		{ excelRow: 40, label: 'Driver Final Salary', type: 'money', lhsField: 'LhsDriverFinalSalary', tripField: 'TripDriverFinalSalary', totalMode: 'tripSum' },
		{ excelRow: 41, label: 'Traffic Challan', type: 'money', lhsField: 'LhsTrafficChallan', tripField: 'TripTrafficChallan', totalMode: 'tripSum' },
		{ excelRow: 42, label: 'Rto Charges', type: 'money', lhsField: 'LhsRTO', tripField: 'TripRTO', totalMode: 'tripSum' },
		{ excelRow: 43, label: 'Advance to Driver for Road Expenses', type: 'money', lhsField: 'LhsAdvance', totalMode: 'sum', formula: 'tbl_lhs_advance.amount (IsExcluded = 0).' },
		{ excelRow: 44, label: 'Salary Advance', type: 'money', lhsField: 'LhsSalaryAdvance', tripField: 'TripSalaryAdvance', totalMode: 'tripSum' },
		{ excelRow: 45, label: 'Penalty On Being Late', type: 'money', lhsField: 'LhsLatePenalty', totalMode: 'sum', formula: 'Matched route late penalty, applied only when Excess Time is positive.' },
		{ excelRow: 46, label: 'Charges for Extra KM', type: 'money', lhsField: 'LhsExtraKmCharge', totalMode: 'sum', formula: 'Excess KM multiplied by the matched route driver penalty per KM.' },
		{ excelRow: 47, label: 'Deposit Returned', type: 'na', totalMode: 'na', reason: 'No confirmed transaction source for returned deposits is available.' },
		{ excelRow: 48, label: 'Final Payable to Driver', type: 'money', tripField: 'TripFinalPayable', totalMode: 'tripSum', formula: 'Driver Final Salary less traffic challan, RTO charges, road-expense advance, salary advance, late penalty, and extra-KM charge. Deposit Returned is excluded because no source is available.' },
		{ excelRow: 50, label: 'Total Trip Cost', type: 'money', tripField: 'TripAllCharges', totalMode: 'tripSum', formula: 'Sum of all trip charge heads (including Diesel and Fleet).' },
		{ excelRow: 51, label: 'Total Drivers Cost', type: 'na', totalMode: 'na', reason: 'No confirmed source or calculation for total drivers cost is available.' },
		{ excelRow: 52, label: 'Total maintainance Cost', type: 'money', tripField: 'TripMaintenanceCost', totalMode: 'tripSum', formula: 'Maintenance charge head only (TBL_CHRG_HEAD.title like %MAINT%).' },
		{ excelRow: 54, label: 'Km Travelled per Day', type: 'derived', derivedKey: 'kmPerDay', totalMode: 'derived', nullText: 'N/A', formula: 'Trip Total Km / trip operating days (first LHS start to last LHS end, minimum 1 day).' },
		{ excelRow: 55, label: 'Freight Per Km', type: 'derived', derivedKey: 'freightPerKm', totalMode: 'derived', nullText: 'N/A', formula: 'Sum of LHS standard freight / Trip Total Km.' },
		{ excelRow: 56, label: 'Cost Per Km', type: 'derived', derivedKey: 'costPerKm', totalMode: 'derived', nullText: 'N/A', formula: 'Total Trip Cost / Trip Total Km.' },
		{ excelRow: 57, label: 'Average Km Per Litre', type: 'derived', derivedKey: 'avgKmPerLitre', totalMode: 'derived', nullText: 'N/A', formula: 'Trip Total Km / Trip Diesel Litres.' },
		{ excelRow: 59, label: 'Trip Details and Touching Branches', type: 'text', lhsField: 'TouchingBranches', totalMode: 'none' },
	];
	private readonly aBaseMetrics: VtrMetricRow[] = [...this.metrics];

	constructor(
		public oRestApiService: RestApiService,
		public oRafaiOrmWrapper: RafaiOrmWrapper,
		private oComboDialogService: ComboDialogService,
		private oRenderer: Renderer2,
		private oLocalStorageService: LocalStorageService
	) {}

	ngOnInit(): void {
		oGbThis = this;

		const oToday: Date = new Date();
		const oFirstOfMonth: Date = new Date(oToday.getFullYear(), oToday.getMonth(), 1);

		this.sFromDate = this.toInputDate(oFirstOfMonth);
		this.sToDate = this.toInputDate(oToday);

		this.runReport();
	}

	ngAfterViewChecked(): void {
		if (this.nComboSetupStage < 1 && this.aComboDlgControls && this.aComboDlgControls.length > 0) {
			this.nComboSetupStage = 1;
			this.oComboDialogService.subscribeComboDialogs(
				this.aComboDlgControls,
				(oSearchDataSpec: SearchDataSpec) => this.comboDialogFilterCallBack(oSearchDataSpec),
				(sConfigId: string, sButton: string, aSelectedRecords: any[], oSearchDataMode: SearchDataMode) =>
					this.comboDialogCloseCallBack(sConfigId, sButton, aSelectedRecords, oSearchDataMode),
				this.oRenderer,
				() => this.comboDialogSetupDoneCallBack(),
				null
			);
		}
	}

	comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
		return oSearchDataSpec;
	}

	comboDialogSetupDoneCallBack(): void {
		this.nComboSetupStage = 2;
	}

	comboDialogCloseCallBack(
		sSearchDataConfigId: string,
		sButton: string,
		aSelectedRecords: any[],
		oSearchDataMode: SearchDataMode
	): void {
		if (sSearchDataConfigId !== sGbComboConfigId) {
			return;
		}
		if (!aSelectedRecords || aSelectedRecords.length < 1) {
			/* The combo dialog reports "no event" this way; keep the current chips. */
			return;
		}

		const oMerged: Map<string, ObjectReference> = new Map<string, ObjectReference>();
		aSelectedRecords.forEach((oRecord: any) => {
			const sCode: string = this.cleanText(oRecord && oRecord.Code);
			if (sCode === '') {
				return;
			}
			oMerged.set(sCode, { Code: sCode, Text: this.cleanText(oRecord.Text) || sCode });
		});
		this.aSelectedVehicles = Array.from(oMerged.values());
	}

	removeVehicle(sVehicleCode: string): void {
		this.aSelectedVehicles = (this.aSelectedVehicles || []).filter(
			(oVehicle: ObjectReference) => String(oVehicle.Code) !== String(sVehicleCode)
		);
	}

	clearVehicles(): void {
		this.aSelectedVehicles = [];
	}

	onClickRunReport(): void {
		this.runReport();
	}

	onClickExport(): void {
		if (!this.vehicleBlocks.length) {
			return;
		}

		const aRows: any[][] = [];
		const aMerges: XLSX.Range[] = [];
		let nMaxColumns: number = 4;

		aRows.push(['Vehicle Trip Report']);
		aRows.push(['From', this.sFromDate, 'To', this.sToDate]);
		aRows.push([]);

		this.vehicleBlocks.forEach((oBlock: VtrVehicleBlock, nBlockIndex: number) => {
			if (nBlockIndex > 0) {
				aRows.push([]);
			}

			const nDataColumns: number = oBlock.columns.length;
			const nTotalColumn: number = nDataColumns + 1;

			const aVehicleRow: any[] = ['Vehicle Number'];
			oBlock.columns.forEach((oColumn: VtrColumn) => {
				aVehicleRow.push(oColumn.vehicleNo);
			});
			aVehicleRow[nTotalColumn] = 'Total';
			aRows.push(aVehicleRow);

			const nTripRowIndex: number = aRows.length;
			const aTripRow: any[] = ['Trip No:'];
			oBlock.trips.forEach((oTrip: VtrTripGroup) => {
				const nStartColumn: number = aTripRow.length;
				oTrip.columns.forEach(() => {
					aTripRow.push(oTrip.tripNo);
				});
				if (oTrip.columns.length > 1) {
					aMerges.push({
						s: { r: nTripRowIndex, c: nStartColumn },
						e: { r: nTripRowIndex, c: nStartColumn + oTrip.columns.length - 1 },
					});
				}
			});
			aRows.push(aTripRow);

			const aLhsRow: any[] = ['TCS NO/lhs'];
			oBlock.columns.forEach((oColumn: VtrColumn) => {
				aLhsRow.push(oColumn.lhsNo);
			});
			aLhsRow.push('Total');
			aRows.push(aLhsRow);

			this.metrics.forEach((oMetric: VtrMetricRow) => {
				if (oMetric.type === 'note') {
					const nNoteRowIndex: number = aRows.length;
					aRows.push([oMetric.label, oMetric.note || '']);
					aMerges.push({
						s: { r: nNoteRowIndex, c: 1 },
						e: { r: nNoteRowIndex, c: nTotalColumn },
					});
					return;
				}

				const aLine: any[] = [oMetric.label];
				oBlock.columns.forEach((oColumn: VtrColumn) => {
					aLine.push(this.getExportCellValue(oMetric, oColumn));
				});
				aLine.push(this.getExportTotalValue(oMetric, oBlock));
				aRows.push(aLine);
			});

			nMaxColumns = Math.max(nMaxColumns, nTotalColumn + 1);
		});

		aMerges.unshift({ s: { r: 0, c: 0 }, e: { r: 0, c: nMaxColumns - 1 } });

		const oWorksheet: XLSX.WorkSheet = XLSX.utils.aoa_to_sheet(aRows);
		oWorksheet['!merges'] = aMerges;

		const oRange: XLSX.Range = XLSX.utils.decode_range(String(oWorksheet['!ref']));
		for (let nRow: number = oRange.s.r; nRow <= oRange.e.r; nRow++) {
			for (let nColumn: number = oRange.s.c; nColumn <= oRange.e.c; nColumn++) {
				const sAddress: string = XLSX.utils.encode_cell({ r: nRow, c: nColumn });
				const oCell: XLSX.CellObject = oWorksheet[sAddress];
				if (oCell && oCell.t === 'n') {
					oCell.z = '#,##0.00';
				}
			}
		}

		const aWidths: XLSX.ColInfo[] = [{ wch: 38 }];
		for (let nColumn: number = 1; nColumn < nMaxColumns; nColumn++) {
			aWidths.push({ wch: nColumn === nMaxColumns - 1 ? 14 : 16 });
		}
		oWorksheet['!cols'] = aWidths;

		const oWorkbook: XLSX.WorkBook = XLSX.utils.book_new();
		XLSX.utils.book_append_sheet(oWorkbook, oWorksheet, 'Vehicle Trip Report');
		XLSX.writeFile(
			oWorkbook,
			'VehicleTripReport_' + this.sFromDate + '_' + this.sToDate + '.xlsx'
		);
	}

	/* Print builds a complete, self-contained printable copy of the report from the report data
	   (all vehicles, all trips, all LHS columns, all rows) and prints that from a hidden frame.
	   It does not print the screen, so it does not depend on what is currently scrolled into view. */
	onClickPrint(): void {
		if (!this.vehicleBlocks.length) {
			return;
		}

		const sFrameId: string = 'vtrPrintFrame';
		const oOldFrame: HTMLElement | null = document.getElementById(sFrameId);
		if (oOldFrame) {
			oOldFrame.remove();
		}

		const oFrame: HTMLIFrameElement = document.createElement('iframe');
		oFrame.id = sFrameId;
		oFrame.setAttribute('aria-hidden', 'true');
		oFrame.style.cssText = 'position:absolute;left:-9999px;top:0;width:0;height:0;border:0;';
		document.body.appendChild(oFrame);

		const oFrameWindow: Window | null = oFrame.contentWindow;
		if (!oFrameWindow) {
			oFrame.remove();
			return;
		}

		const oFrameDocument: Document = oFrameWindow.document;
		oFrameDocument.open();
		oFrameDocument.write(this.buildPrintHtml());
		oFrameDocument.close();

		oFrameWindow.onafterprint = () => {
			oFrame.remove();
		};
		setTimeout(() => {
			oFrameWindow.focus();
			oFrameWindow.print();
		}, 300);
	}

	private escapeHtml(oValue: any): string {
		return String(oValue === null || oValue === undefined ? '' : oValue)
			.replace(/&/g, '&amp;')
			.replace(/</g, '&lt;')
			.replace(/>/g, '&gt;')
			.replace(/"/g, '&quot;')
			.replace(/'/g, '&#39;');
	}

	private buildPrintHtml(): string {
		const nColumnsPerPage: number = 8;
		const aSections: string[] = [];

		this.vehicleBlocks.forEach((oBlock: VtrVehicleBlock) => {
			const nBands: number = Math.max(1, Math.ceil(oBlock.columns.length / nColumnsPerPage));
			for (let nBand: number = 0; nBand < nBands; nBand++) {
				const aColumns: VtrColumn[] = oBlock.columns.slice(
					nBand * nColumnsPerPage,
					(nBand + 1) * nColumnsPerPage
				);
				aSections.push(
					this.buildPrintTable(oBlock, aColumns, nBand === nBands - 1, aSections.length > 0, nBand, nBands, nColumnsPerPage)
				);
			}
		});

		const sSelectedVehicles: string = this.aSelectedVehicles.length
			? this.aSelectedVehicles.length + ' selected vehicle(s)'
			: 'All vehicles';
		const aMeta: string[] = [
			'Period: ' + (this.sFromDate || 'N/A') + ' to ' + (this.sToDate || 'N/A'),
			'Basis: Single',
			sSelectedVehicles,
		];
		if (this.sRunSummary) {
			aMeta.push(this.sRunSummary);
		}

		const sCss: string =
			'@page{size:A4 landscape;margin:8mm}' +
			'*{box-sizing:border-box;-webkit-print-color-adjust:exact;print-color-adjust:exact}' +
			'body{margin:0;font-family:Arial,Helvetica,sans-serif;font-size:9px;color:#22303c}' +
			'.ttl{font-size:15px;font-weight:700;margin:0 0 2px}' +
			'.meta{font-size:9px;color:#56636f;margin:0 0 8px}' +
			'.cap{font-size:9px;color:#56636f;margin:0 0 3px}' +
			'.sec{margin:0}.brk{page-break-before:always;break-before:page}' +
			'table{border-collapse:collapse;table-layout:fixed}' +
			'thead{display:table-header-group}' +
			'tr{page-break-inside:avoid;break-inside:avoid}' +
			'th,td{border:1px solid #c3ccd5;padding:2px 4px;vertical-align:middle;white-space:normal;word-wrap:break-word;overflow-wrap:anywhere}' +
			'th.lbl{text-align:left;background:#f7f9fb;font-weight:700}' +
			'td{text-align:left}td.num{text-align:right}' +
			'.hv th,.hv td{background:#e8f0f9;font-weight:700;text-align:center}' +
			'.hl th,.hl td{background:#f1f4f7;font-weight:700;text-align:center}' +
			'th.lbl.c{text-align:center}' +
			'th.tot{background:#2c3e50;color:#fff;text-align:center;font-weight:700}' +
			'td.tot{background:#f2f6f0;text-align:right;font-weight:700}' +
			'.vtr-na-row th,.vtr-na-row td{background:#fcf8f4;color:#8b8177}' +
			'.vtr-na-row td{font-style:italic}' +
			'.vtr-note-row th{background:#fffbe8;font-style:italic;color:#6d5d21}' +
			'.vtr-note-row td{background:#fffdf2;color:#5f6b76;font-size:8.5px}' +
			'.vtr-emphasis-row th,.vtr-emphasis-row td{font-weight:700;border-top:2px solid #8da3b5}' +
			'.na{display:inline-block;margin-left:4px;padding:0 3px;border:1px solid #dcc3ae;border-radius:2px;background:#f6e7d9;color:#9a6a42;font-size:7px;font-weight:700}';

		return (
			'<!DOCTYPE html><html><head><meta charset="utf-8"><title>Vehicle Trip Report</title><style>' +
			sCss +
			'</style></head><body>' +
			'<div class="ttl">Vehicle Trip Report</div>' +
			'<div class="meta">' + this.escapeHtml(aMeta.join('  |  ')) + '</div>' +
			aSections.join('') +
			'</body></html>'
		);
	}

	private buildPrintTable(
		oBlock: VtrVehicleBlock,
		aColumns: VtrColumn[],
		lShowTotal: boolean,
		lPageBreak: boolean,
		nBand: number,
		nBands: number,
		nColumnsPerPage: number
	): string {
		/* consecutive columns of the same trip form one trip group (trip level keys repeat per trip) */
		const aGroups: { tripNo: string; vehicleNo: string; count: number; tripRowId: number }[] = [];
		aColumns.forEach((oColumn: VtrColumn) => {
			const oLast = aGroups[aGroups.length - 1];
			if (oLast && oLast.tripRowId === oColumn.tripRowId) {
				oLast.count++;
			} else {
				aGroups.push({ tripNo: oColumn.tripNo, vehicleNo: oColumn.vehicleNo, count: 1, tripRowId: oColumn.tripRowId });
			}
		});

		const nLabelPct: number = 18;
		const nTotalPct: number = 9;
		const nColPct: number = (100 - nLabelPct - nTotalPct) / nColumnsPerPage;
		const nTablePct: number = nLabelPct + aColumns.length * nColPct + (lShowTotal ? nTotalPct : 0);
		const nSpan: number = aColumns.length + (lShowTotal ? 1 : 0);

		let sHtml: string = '<div class="sec' + (lPageBreak ? ' brk' : '') + '">';
		if (nBands > 1) {
			sHtml +=
				'<div class="cap">' + this.escapeHtml(oBlock.vehicleNo) + ' - columns ' +
				(nBand * nColumnsPerPage + 1) + ' to ' + (nBand * nColumnsPerPage + aColumns.length) +
				' of ' + oBlock.columns.length + '</div>';
		}
		sHtml += '<table style="width:' + nTablePct.toFixed(3) + '%"><colgroup><col style="width:' + (nLabelPct / nTablePct * 100).toFixed(3) + '%">';
		aColumns.forEach(() => {
			sHtml += '<col style="width:' + (nColPct / nTablePct * 100).toFixed(3) + '%">';
		});
		if (lShowTotal) {
			sHtml += '<col style="width:' + (nTotalPct / nTablePct * 100).toFixed(3) + '%">';
		}
		sHtml += '</colgroup><thead>';

		sHtml += '<tr class="hv"><th class="lbl c">Vehicle Number</th>';
		aGroups.forEach((oGroup) => {
			sHtml += '<td colspan="' + oGroup.count + '">' + this.escapeHtml(oGroup.vehicleNo) + '</td>';
		});
		if (lShowTotal) {
			sHtml += '<th class="tot" rowspan="3">Total</th>';
		}
		sHtml += '</tr><tr class="hv"><th class="lbl c">Trip No:</th>';
		aGroups.forEach((oGroup) => {
			sHtml += '<td colspan="' + oGroup.count + '">' + this.escapeHtml(oGroup.tripNo) + '</td>';
		});
		sHtml += '</tr><tr class="hl"><th class="lbl c">TCS NO/lhs</th>';
		aColumns.forEach((oColumn: VtrColumn) => {
			sHtml += '<td>' + this.escapeHtml(oColumn.lhsNo) + '</td>';
		});
		sHtml += '</tr></thead><tbody>';

		this.metrics.forEach((oMetric: VtrMetricRow) => {
			const oClasses: any = this.getMetricRowClass(oMetric);
			const sRowClass: string = Object.keys(oClasses).filter((sKey: string) => oClasses[sKey]).join(' ');
			const lNa: boolean = this.isNaRow(oMetric);
			sHtml +=
				'<tr class="' + sRowClass + '"><th class="lbl">' + this.escapeHtml(oMetric.label) +
				(lNa ? '<span class="na">N/A</span>' : '') + '</th>';

			if (oMetric.type === 'note') {
				sHtml += '<td colspan="' + nSpan + '">' + this.escapeHtml(oMetric.note) + '</td></tr>';
				return;
			}

			const sNumClass: string = this.isNumericRow(oMetric) ? ' class="num"' : '';
			aColumns.forEach((oColumn: VtrColumn) => {
				sHtml += '<td' + sNumClass + '>' + this.escapeHtml(this.getCellValue(oMetric, oColumn)) + '</td>';
			});
			if (lShowTotal) {
				sHtml += '<td class="tot">' + this.escapeHtml(this.getTotalValue(oMetric, oBlock)) + '</td>';
			}
			sHtml += '</tr>';
		});

		sHtml += '</tbody></table></div>';
		return sHtml;
	}

	private runReport(): void {
		this.vehicleBlocks = [];
		this.sRunSummary = '';
		this.metrics = [...this.aBaseMetrics];

		if (!this.sFromDate || !this.sToDate) {
			this.sErrorMessage = 'Select both the From Date and the To Date.';
			return;
		}
		if (this.sFromDate > this.sToDate) {
			this.sErrorMessage = 'The From Date cannot be later than the To Date.';
			return;
		}

		this.lIsReportLoading = true;
		this.lHasRunReport = true;
		this.sErrorMessage = '';

		const sVehicleRowIds: string = (this.aSelectedVehicles || [])
			.map((oVehicle: ObjectReference) => String(oVehicle.Code))
			.join(',');

		const oInputParms: any = {
			sFromDate: this.sFromDate,
			sToDate: this.sToDate,
			sVehicleRowIds: sVehicleRowIds,
		};

		const oDataInPackets: any = {
			ProcedureName: sGbProcedureName,
			Parms: JSON.stringify(oInputParms),
			SendSessionData: 'False',
		};

		oGbThis = this;

		this.oRestApiService.getPostApiResponse(
			sGbComponentId,
			'executesp',
			oDataInPackets,
			true,
			function (oApiResponse: any) {
				const oThis: any = oGbThis;
				oThis.lIsReportLoading = false;

				if (!oApiResponse) {
					oThis.sErrorMessage = 'No response was received from the report service.';
					oThis.vehicleBlocks = [];
					return;
				}

				const nResult: number =
					oApiResponse.Result !== undefined ? oApiResponse.Result : oApiResponse.result;

				if (nResult !== undefined && nResult !== null && nResult !== 1) {
					oThis.sErrorMessage =
						oApiResponse.ErrorMsg ||
						oApiResponse.errorMsg ||
						'The report service could not generate the report.';
					oThis.vehicleBlocks = [];
					return;
				}

				const oOutPackets: any = oApiResponse.oDataOutPackets || oApiResponse.DataOutPackets || {};
				const aResult: any[] = oOutPackets.Result1 || oOutPackets.result1 || [];
				if (!Array.isArray(aResult)) {
					oThis.sErrorMessage = 'The report service returned an unexpected data shape.';
					oThis.vehicleBlocks = [];
					return;
				}

				oThis.buildReport(aResult);
			}
		);
	}

	private buildReport(aRows: any[]): void {
		const oVehicleMap: Map<string, VtrVehicleBlock> = new Map<string, VtrVehicleBlock>();
		const aBlocks: VtrVehicleBlock[] = [];

		aRows.forEach((oRow: any) => {
			const nTripRowId: number | null = this.toNumber(oRow.TripRowId);

			const sVehicleNo: string = this.cleanText(oRow.VehicleNo) || 'Unknown Vehicle';
			const nVehicleRowId: number | null = this.toNumber(oRow.VehicleRowId);
			const sVehicleKey: string = String(nVehicleRowId === null ? 'x' : nVehicleRowId) + '|' + sVehicleNo;

			let oBlock: VtrVehicleBlock = oVehicleMap.get(sVehicleKey);
			if (!oBlock) {
				oBlock = {
					vehicleRowId: nVehicleRowId,
					vehicleNo: sVehicleNo,
					trips: [],
					columns: [],
				};
				oVehicleMap.set(sVehicleKey, oBlock);
				aBlocks.push(oBlock);
			}

			if (nTripRowId === null) {
				return;
			}

			let oTrip: VtrTripGroup | undefined = oBlock.trips.find(
				(oExistingTrip: VtrTripGroup) => oExistingTrip.tripRowId === nTripRowId
			);
			if (!oTrip) {
				oTrip = {
					tripRowId: nTripRowId,
					tripNo: this.cleanText(oRow.TripNo) || String(nTripRowId),
					columns: [],
				};
				oBlock.trips.push(oTrip);
			}

			const nLhsRowId: number | null = this.toNumber(oRow.LhsRowId);
			const sLhsNo: string =
				nLhsRowId === null ? 'N/A' : this.cleanText(oRow.LhsNo) || String(nLhsRowId);

			const oColumn: VtrColumn = {
				key: String(nTripRowId) + '_' + String(nLhsRowId === null ? 'x' : nLhsRowId) + '_' + oBlock.columns.length,
				tripRowId: nTripRowId,
				tripNo: oTrip.tripNo,
				vehicleRowId: nVehicleRowId,
				vehicleNo: sVehicleNo,
				lhsRowId: nLhsRowId,
				lhsNo: sLhsNo,
				row: oRow,
			};

			oTrip.columns.push(oColumn);
			oBlock.columns.push(oColumn);
		});

		this.vehicleBlocks = aBlocks;

		const nTrips: number = aBlocks.reduce(
			(nCount: number, oBlock: VtrVehicleBlock) => nCount + oBlock.trips.length,
			0
		);
		const nColumns: number = aBlocks.reduce(
			(nCount: number, oBlock: VtrVehicleBlock) => nCount + oBlock.columns.length,
			0
		);

		this.sRunSummary = aBlocks.length
			? String(aBlocks.length) +
			  ' vehicle(s), ' +
			  String(nTrips) +
			  ' trip(s), ' +
			  String(nColumns) +
			  ' LHS column(s)'
			: '';
	}

	getCellValue(oMetric: VtrMetricRow, oColumn: VtrColumn): string {
		if (oMetric.type === 'na') {
			return 'N/A';
		}
		if (oMetric.type === 'note') {
			return oMetric.note || '';
		}

		const oRow: any = oColumn.row || {};

		switch (oMetric.type) {
			case 'blank':
				return '';
			case 'fromTo': {
				const sFrom: string = this.cleanText(oRow.LhsFromCity);
				const sTo: string = this.cleanText(oRow.LhsToCity);
				if (!sFrom && !sTo) {
					return 'N/A';
				}
				return (sFrom || 'N/A') + ' to ' + (sTo || 'N/A');
			}
			case 'vehicleCapacity': {
				const sType: string = this.cleanText(oRow.VehicleType);
				const nCapacity: number | null = this.toNumber(oRow.VehicleCapacity);
				const sCapacity: string = nCapacity === null ? '' : this.formatNumber(nCapacity, 2);
				if (!sType && !sCapacity) {
					return 'N/A';
				}
				return sCapacity ? (sType || 'Vehicle') + ' (' + sCapacity + ')' : sType;
			}
			case 'text':
				return this.cleanText(oMetric.lhsField ? oRow[oMetric.lhsField] : '') || 'N/A';
			case 'date': {
				const sFormatted: string = this.oRafaiOrmWrapper.formatDisplayDate(
					oMetric.lhsField ? oRow[oMetric.lhsField] : null
				);
				return sFormatted || 'N/A';
			}
			case 'number':
			case 'hours': {
				const nValue: number | null = this.getNumericCellValue(oMetric, oColumn);
				if (nValue === null) {
					return oMetric.nullText || '';
				}
				return this.formatNumber(nValue, oMetric.decimals === undefined ? 2 : oMetric.decimals);
			}
			case 'money': {
				const nValue: number | null = this.getNumericCellValue(oMetric, oColumn);
				return this.formatNumber(nValue === null ? 0 : nValue, oMetric.decimals === undefined ? 2 : oMetric.decimals);
			}
			case 'derived': {
				const nValue: number | null = this.getDerivedValue(oMetric, oColumn);
				if (nValue === null) {
					return 'N/A';
				}
				return this.formatNumber(nValue, oMetric.decimals === undefined ? 2 : oMetric.decimals);
			}
			default:
				return '';
		}
	}

	getTotalValue(oMetric: VtrMetricRow, oBlock: VtrVehicleBlock): string {
		if (oMetric.type === 'note') {
			return '';
		}
		if (oMetric.type === 'na' || oMetric.totalMode === 'na') {
			return 'N/A';
		}
		if (oMetric.totalMode === 'none') {
			return '';
		}

		const nDecimals: number = oMetric.decimals === undefined ? 2 : oMetric.decimals;
		const nValue: number | null = this.getNumericTotal(oMetric, oBlock);

		if (nValue === null) {
			return oMetric.totalMode === 'derived' ? 'N/A' : oMetric.nullText || '';
		}
		return this.formatNumber(nValue, nDecimals);
	}

	private getExportCellValue(oMetric: VtrMetricRow, oColumn: VtrColumn): any {
		if (oMetric.type === 'na') {
			return 'N/A';
		}
		if (oMetric.type === 'note') {
			return oMetric.note || '';
		}
		if (this.isNumericRow(oMetric)) {
			const nValue: number | null = this.getNumericCellValue(oMetric, oColumn);
			if (nValue === null) {
				return oMetric.type === 'money' ? 0 : oMetric.nullText || '';
			}
			return nValue;
		}
		return this.getCellValue(oMetric, oColumn);
	}

	private getExportTotalValue(oMetric: VtrMetricRow, oBlock: VtrVehicleBlock): any {
		if (oMetric.type === 'note') {
			return '';
		}
		if (oMetric.type === 'na' || oMetric.totalMode === 'na') {
			return 'N/A';
		}
		if (oMetric.totalMode === 'none') {
			return '';
		}
		if (this.isNumericRow(oMetric)) {
			const nValue: number | null = this.getNumericTotal(oMetric, oBlock);
			if (nValue === null) {
				return oMetric.totalMode === 'derived' ? 'N/A' : oMetric.nullText || '';
			}
			return nValue;
		}
		return this.getTotalValue(oMetric, oBlock);
	}

	private getNumericTotal(oMetric: VtrMetricRow, oBlock: VtrVehicleBlock): number | null {
		switch (oMetric.totalMode) {
			case 'sum': {
				let nTotal: number = 0;
				let lFound: boolean = false;
				oBlock.columns.forEach((oColumn: VtrColumn) => {
					const nValue: number | null = this.getNumericCellValue(oMetric, oColumn);
					if (nValue !== null) {
						nTotal += nValue;
						lFound = true;
					}
				});
				return lFound ? nTotal : null;
			}
			case 'tripSum': {
				let nTotal: number = 0;
				let lFound: boolean = false;
				const oSeenTrips: Set<number> = new Set<number>();
				oBlock.columns.forEach((oColumn: VtrColumn) => {
					if (oSeenTrips.has(oColumn.tripRowId)) {
						return;
					}
					oSeenTrips.add(oColumn.tripRowId);
					const nValue: number | null = oMetric.tripField
						? this.toNumber(oColumn.row?.[oMetric.tripField])
						: this.getNumericCellValue(oMetric, oColumn);
					if (nValue !== null) {
						nTotal += nValue;
						lFound = true;
					}
				});
				return lFound ? nTotal : null;
			}
			case 'derived':
				return this.getDerivedTotal(oMetric, oBlock);
			default:
				return null;
		}
	}

	isNumericRow(oMetric: VtrMetricRow): boolean {
		return (
			oMetric.type === 'number' ||
			oMetric.type === 'money' ||
			oMetric.type === 'hours' ||
			oMetric.type === 'derived'
		);
	}

	getMetricRowClass(oMetric: VtrMetricRow): any {
		return {
			'vtr-na-row': this.isNaRow(oMetric),
			'vtr-note-row': oMetric.type === 'note',
			'vtr-emphasis-row': oMetric.excelRow === 50 || oMetric.excelRow === 51 || oMetric.excelRow === 52,
		};
	}

	/* The middle pane drives the vertical scroll of the fixed Row Key and Total panes so rows stay aligned. */
	onVtrBodyScroll(oMiddle: HTMLElement, oLeft: HTMLElement, oRight: HTMLElement): void {
		if (oLeft) {
			oLeft.scrollTop = oMiddle.scrollTop;
		}
		if (oRight) {
			oRight.scrollTop = oMiddle.scrollTop;
		}
	}

	/* Mouse wheel over the fixed panes scrolls the data pane (the fixed panes have no scrollbar of their own). */
	onVtrSideWheel(oEvent: WheelEvent, oMiddle: HTMLElement): void {
		if (!oMiddle) {
			return;
		}
		oMiddle.scrollTop += oEvent.deltaY;
		oMiddle.scrollLeft += oEvent.deltaX;
		oEvent.preventDefault();
	}

	isNaRow(oMetric: VtrMetricRow): boolean {
		return oMetric.type === 'na';
	}

	get naMetrics(): VtrMetricRow[] {
		return this.metrics.filter((oMetric: VtrMetricRow) => oMetric.type === 'na');
	}

	private getNumericCellValue(oMetric: VtrMetricRow, oColumn: VtrColumn): number | null {
		if (oMetric.type === 'derived') {
			return this.getDerivedValue(oMetric, oColumn);
		}
		if (oMetric.type === 'blank') {
			return null;
		}
		const oRow: any = oColumn.row || {};
		const nLhsValue: number | null = oMetric.lhsField ? this.toNumber(oRow[oMetric.lhsField]) : null;
		if (nLhsValue !== null) {
			return nLhsValue;
		}
		return oMetric.tripField ? this.toNumber(oRow[oMetric.tripField]) : null;
	}

	private getDerivedValue(oMetric: VtrMetricRow, oColumn: VtrColumn): number | null {
		const oRow: any = oColumn.row || {};
		const nTotalKm: number | null = this.toNumber(oRow.TripTotalKm);
		const nTripDays: number | null = this.toNumber(oRow.TripDays);
		const nTripFreight: number | null = this.toNumber(oRow.TripFreight);
		const nTripCharges: number | null = this.toNumber(oRow.TripAllCharges);
		const nTripLitres: number | null = this.toNumber(oRow.TripDieselLitres);

		switch (oMetric.derivedKey) {
			case 'kmPerDay':
				return this.divide(nTotalKm, nTripDays);
			case 'freightPerKm':
				return this.divide(nTripFreight, nTotalKm);
			case 'costPerKm':
				return this.divide(nTripCharges, nTotalKm);
			case 'avgKmPerLitre':
				return this.divide(nTotalKm, nTripLitres);
			default:
				return null;
		}
	}

	private getDerivedTotal(oMetric: VtrMetricRow, oBlock: VtrVehicleBlock): number | null {
		const oSeenTrips: Set<number> = new Set<number>();
		let nTotalKm: number = 0;
		let nTripDays: number = 0;
		let nTripFreight: number = 0;
		let nTripCharges: number = 0;
		let nTripLitres: number = 0;
		let lFound: boolean = false;

		oBlock.columns.forEach((oColumn: VtrColumn) => {
			if (oSeenTrips.has(oColumn.tripRowId)) {
				return;
			}
			oSeenTrips.add(oColumn.tripRowId);
			lFound = true;

			const oRow: any = oColumn.row || {};
			nTotalKm += this.toNumber(oRow.TripTotalKm) || 0;
			nTripDays += this.toNumber(oRow.TripDays) || 0;
			nTripFreight += this.toNumber(oRow.TripFreight) || 0;
			nTripCharges += this.toNumber(oRow.TripAllCharges) || 0;
			nTripLitres += this.toNumber(oRow.TripDieselLitres) || 0;
		});

		if (!lFound) {
			return null;
		}

		switch (oMetric.derivedKey) {
			case 'kmPerDay':
				return this.divide(nTotalKm, nTripDays);
			case 'freightPerKm':
				return this.divide(nTripFreight, nTotalKm);
			case 'costPerKm':
				return this.divide(nTripCharges, nTotalKm);
			case 'avgKmPerLitre':
				return this.divide(nTotalKm, nTripLitres);
			default:
				return null;
		}
	}

	private divide(nNumerator: number | null, nDenominator: number | null): number | null {
		if (nNumerator === null || nDenominator === null) {
			return null;
		}
		if (!isFinite(nNumerator) || !isFinite(nDenominator) || nDenominator === 0) {
			return null;
		}
		const nResult: number = nNumerator / nDenominator;
		return isFinite(nResult) ? nResult : null;
	}

	private formatNumber(nValue: number, nDecimals: number): string {
		if (nValue === null || nValue === undefined || isNaN(nValue) || !isFinite(nValue)) {
			return '';
		}
		let oFormatter: Intl.NumberFormat | undefined = this.oNumberFormatCache.get(nDecimals);
		if (!oFormatter) {
			oFormatter = new Intl.NumberFormat('en-IN', {
				minimumFractionDigits: nDecimals,
				maximumFractionDigits: nDecimals,
			});
			this.oNumberFormatCache.set(nDecimals, oFormatter);
		}
		return oFormatter.format(nValue);
	}

	private cleanText(oValue: any): string {
		if (oValue === null || oValue === undefined) {
			return '';
		}
		if (Array.isArray(oValue)) {
			return oValue
				.map((oItem: any) => this.cleanText(oItem))
				.filter((sItem: string) => sItem !== '')
				.join(', ');
		}
		if (oValue instanceof Date) {
			return String(oValue);
		}
		if (typeof oValue === 'object') {
			/* ObjectReference style value { Code, Text }: show the readable Text, never the object itself. */
			const aTextKeys: string[] = ['Text', 'text', 'Name', 'name'];
			for (const sKey of aTextKeys) {
				if (sKey in oValue) {
					const sText: string = this.cleanText(oValue[sKey]);
					if (sText !== '') {
						return sText;
					}
				}
			}
			return '';
		}
		const sValue: string = String(oValue).trim();
		if (sValue === '' || sValue.toLowerCase() === 'null' || sValue.toLowerCase() === 'undefined') {
			return '';
		}
		return sValue;
	}

	private toNumber(oValue: any): number | null {
		if (oValue === null || oValue === undefined || oValue === '') {
			return null;
		}
		const nValue: number = Number(oValue);
		return isNaN(nValue) || !isFinite(nValue) ? null : nValue;
	}

	private toInputDate(oDate: Date): string {
		const sYear: string = String(oDate.getFullYear());
		const sMonth: string = ('0' + String(oDate.getMonth() + 1)).slice(-2);
		const sDay: string = ('0' + String(oDate.getDate())).slice(-2);
		return sYear + '-' + sMonth + '-' + sDay;
	}
}
