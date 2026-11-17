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
	| 'note';

type VtrTotalMode = 'sum' | 'tripSum' | 'derived' | 'none';

type VtrDerivedKey = 'kmPerDay' | 'freightPerKm' | 'costPerKm' | 'avgKmPerLitre';

export function formatDurationMinutes(nTotalMinutes: number | null): string {
	if (nTotalMinutes === null || isNaN(nTotalMinutes) || !isFinite(nTotalMinutes)) {
		return '';
	}

	const nWholeMinutes: number = Math.floor(Math.abs(nTotalMinutes));
	const nHours: number = Math.floor(nWholeMinutes / 60);
	const nMinutes: number = nWholeMinutes % 60;
	return (nTotalMinutes < 0 ? '-' : '') + String(nHours) + '.' + ('0' + String(nMinutes)).slice(-2);
}

interface VtrColumn {
	key: string;
	tripRowId: number;
	tripNo: string;
	vehicleRowId: number | null;
	vehicleNo: string;
	lhsRowId: number | null;
	lhsNo: string;
	chargeHeadAmounts: Map<number, number>;
	row: any;
}

interface VtrTripChargeHead {
	rowId: number;
	name: string;
	amountsByTrip: Map<number, number>;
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
	trimDecimals?: boolean;
	note?: string;
	formula?: string;
	derivedKey?: VtrDerivedKey;
	chargeHeadRowId?: number;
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

	private oNumberFormatCache: Map<string, Intl.NumberFormat> = new Map<string, Intl.NumberFormat>();

	/* Keep the workbook's report rows and annotations visible across screen, export, and print. */
	metrics: VtrMetricRow[] = [
		{ excelRow: 7, label: 'Trip Details (LHS From to To)', type: 'fromTo', totalMode: 'none' },
		{ excelRow: 8, label: 'Vehicle Capacity', type: 'vehicleCapacity', totalMode: 'none' },
		{ excelRow: 9, label: 'Total Carrying Weight', type: 'number', lhsField: 'LhsWeight', totalMode: 'sum', decimals: 0 },
		{ excelRow: 10, label: 'Driver Name', type: 'text', lhsField: 'DriverName', totalMode: 'none' },
		{ excelRow: 11, label: 'Driver Deposit', type: 'money', tripField: 'DriverDeposit', totalMode: 'none', formula: 'tbl_employee_master.deposit_amount for the trip driver.' },
		{ excelRow: 12, label: 'Start Date', type: 'date', lhsField: 'LhsStartDateTime', totalMode: 'none' },
		{ excelRow: 13, label: 'End Date', type: 'date', lhsField: 'LhsEndDateTime', totalMode: 'none' },
		{ excelRow: 14, label: 'Time Taken', type: 'hours', lhsField: 'LhsTimeTakenMinutes', totalMode: 'sum', formula: 'Elapsed time in minutes, displayed as hours.minutes.' },
		{ excelRow: 15, label: 'Standard Time', type: 'hours', lhsField: 'LhsStandardTimeMinutes', totalMode: 'sum', formula: 'Matched tbl_route_master.tatdays * 24 hours, displayed as hours.minutes.' },
		{ excelRow: 16, label: 'Excess Time if Any', type: 'hours', lhsField: 'LhsExcessTimeMinutes', totalMode: 'sum', formula: 'Maximum of zero and Time Taken minutes minus Standard Time minutes.' },
		{ excelRow: 17, label: 'Penalty On Being Late', type: 'money', lhsField: 'LhsLatePenalty', totalMode: 'sum', formula: 'Matched route late penalty, applied only when Excess Time is positive.' },
		{ excelRow: 18, label: 'Start Km', type: 'number', tripField: 'TripStartKm', totalMode: 'none', decimals: 2, trimDecimals: true, formula: 'tbl_trip.start_km (Trip Closing Start KM).' },
		{ excelRow: 19, label: 'End Km', type: 'number', tripField: 'TripCloseKm', totalMode: 'none', decimals: 2, trimDecimals: true, formula: 'tbl_trip.close_km (Trip Closing Close KM).' },
		{ excelRow: 20, label: 'Total Km', type: 'number', tripField: 'TripKmTravelled', totalMode: 'tripSum', decimals: 2, trimDecimals: true, formula: 'End Km - Start Km (tbl_trip.close_km - tbl_trip.start_km), shown per trip.' },
		{ excelRow: 21, label: 'Standard KM', type: 'number', lhsField: 'LhsStandardKm', totalMode: 'sum', decimals: 2, trimDecimals: true, formula: 'Matched tbl_route_master.distance.' },
		{ excelRow: 22, label: 'Excess KM if any', type: 'number', tripField: 'TripExcessKm', totalMode: 'tripSum', decimals: 2, trimDecimals: true, formula: 'Maximum of zero and trip Total Km minus the sum of its LHS Standard KM values.' },
		{ excelRow: 23, label: 'Charges for Extra KM', type: 'money', tripField: 'TripExtraKmCharge', totalMode: 'tripSum', decimals: 2, trimDecimals: true, formula: 'Trip Excess KM multiplied by the matched route driver penalty per KM.' },
		{ excelRow: 24, label: 'Diesel In Litres', type: 'number', lhsField: 'LhsDieselLitres', tripField: 'TripDieselLitres', totalMode: 'tripSum', formula: 'tbl_fuel_details.liter, IsExcluded = 0.' },
		{ excelRow: 25, label: 'Trip Charges', type: 'note', totalMode: 'none' },
		{ excelRow: 26, label: 'Diesel Exp', type: 'money', tripField: 'TripExDieselExp', totalMode: 'tripSum', formula: 'Total Trip Cost - Diesel charge head amount.' },
		{ excelRow: 27, label: 'Fleet Charges', type: 'money', tripField: 'TripExFleetExp', totalMode: 'tripSum', formula: 'Total Trip Cost - Diesel - Fleet charge head amounts.' },
		{ excelRow: 28, label: 'Green Tax', type: 'money', lhsField: 'LhsGreenTax', tripField: 'TripGreenTax', totalMode: 'tripSum' },
		{ excelRow: 29, label: 'Toll Charge', type: 'money', lhsField: 'LhsToll', tripField: 'TripToll', totalMode: 'tripSum' },
		{ excelRow: 30, label: 'Hamali Charges', type: 'money', lhsField: 'LhsHamali', tripField: 'TripHamali', totalMode: 'tripSum' },
		{ excelRow: 31, label: 'Lunch Charges', type: 'money', lhsField: 'LhsLunch', tripField: 'TripLunch', totalMode: 'tripSum' },
		{ excelRow: 32, label: 'Road Expenses', type: 'money', lhsField: 'LhsRoad', tripField: 'TripRoad', totalMode: 'tripSum' },
		{ excelRow: 33, label: 'Weigh Bridge Charges', type: 'money', lhsField: 'LhsWeighBridge', tripField: 'TripWeighBridge', totalMode: 'tripSum' },
		{ excelRow: 34, label: 'Driver Salary', type: 'money', lhsField: 'LhsDriverSalary', tripField: 'TripDriverSalary', totalMode: 'tripSum' },
		{ excelRow: 35, label: 'Driver Reimbursement', type: 'money', lhsField: 'LhsDriverReimbursement', tripField: 'TripDriverReimbursement', totalMode: 'tripSum' },
		{ excelRow: 36, label: 'Tyre Puncture Expenses', type: 'money', lhsField: 'LhsTyrePuncture', tripField: 'TripTyrePuncture', totalMode: 'tripSum' },
		{ excelRow: 37, label: 'Incentives', type: 'money', lhsField: 'LhsIncentives', tripField: 'TripIncentives', totalMode: 'tripSum' },
		{ excelRow: 38, label: 'Tyre Purchase', type: 'money', lhsField: 'LhsTyrePurchase', tripField: 'TripTyrePurchase', totalMode: 'tripSum' },
		{ excelRow: 39, label: 'Maintenance Expenses', type: 'money', lhsField: 'LhsMaintenance', tripField: 'TripMaintenance', totalMode: 'tripSum' },
		{ excelRow: 40, label: 'Driver Final Salary', type: 'money', lhsField: 'LhsDriverFinalSalary', tripField: 'TripDriverFinalSalary', totalMode: 'tripSum' },
		{ excelRow: 41, label: 'Traffic Challan', type: 'money', lhsField: 'LhsTrafficChallan', tripField: 'TripTrafficChallan', totalMode: 'tripSum' },
		{ excelRow: 42, label: 'RTO Charges', type: 'money', lhsField: 'LhsRTO', tripField: 'TripRTO', totalMode: 'tripSum' },
		{ excelRow: 43, label: 'Advance to Driver for Road Expenses', type: 'money', lhsField: 'LhsAdvance', totalMode: 'sum', formula: 'tbl_lhs_advance.amount (IsExcluded = 0).' },
		{ excelRow: 44, label: 'Salary Advance', type: 'money', lhsField: 'LhsSalaryAdvance', tripField: 'TripSalaryAdvance', totalMode: 'tripSum' },
		{ excelRow: 45, label: 'Penalty On Being Late', type: 'money', lhsField: 'LhsLatePenalty', totalMode: 'sum', formula: 'Matched route late penalty, applied only when Excess Time is positive.' },
		{ excelRow: 46, label: 'Charges for Extra KM', type: 'money', tripField: 'TripExtraKmCharge', totalMode: 'tripSum', decimals: 2, trimDecimals: true, formula: 'Trip Excess KM multiplied by the matched route driver penalty per KM.' },
		{ excelRow: 47, label: 'Deposit Returned', type: 'blank', totalMode: 'none' },
		{ excelRow: 48, label: 'Final Payable to Driver', type: 'money', tripField: 'TripFinalPayable', totalMode: 'tripSum', formula: 'Driver Final Salary less traffic challan, RTO charges, road-expense advance, salary advance, late penalty, and extra-KM charge. Deposit Returned is excluded because no source is available.' },
		{ excelRow: 50, label: 'Total Trip Cost', type: 'money', tripField: 'TripAllCharges', totalMode: 'tripSum', formula: 'Sum of all trip charge heads (including Diesel and Fleet).' },
		{ excelRow: 51, label: 'Total Drivers Cost', type: 'blank', totalMode: 'none' },
		{ excelRow: 52, label: 'Total Maintenance Cost', type: 'money', tripField: 'TripMaintenanceCost', totalMode: 'tripSum', formula: 'Maintenance charge head only (TBL_CHRG_HEAD.title like %MAINT%).' },
		{ excelRow: 54, label: 'Km Travelled per Day', type: 'derived', derivedKey: 'kmPerDay', totalMode: 'derived', formula: 'Trip Total Km / trip operating days (first LHS start to last LHS end, minimum 1 day).' },
		{ excelRow: 55, label: 'Freight Per Km', type: 'derived', derivedKey: 'freightPerKm', totalMode: 'derived', formula: 'Sum of LHS standard freight / Trip Total Km.' },
		{ excelRow: 56, label: 'Cost Per Km', type: 'derived', derivedKey: 'costPerKm', totalMode: 'derived', formula: 'Total Trip Cost / Trip Total Km.' },
		{ excelRow: 57, label: 'Average Km Per Litre', type: 'derived', derivedKey: 'avgKmPerLitre', totalMode: 'derived', formula: 'Trip Total Km / Trip Diesel Litres.' },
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
		const oExportNumberFormats: Map<number, string> = new Map<number, string>();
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

			const aTripRow: any[] = ['Trip No:'];
			oBlock.columns.forEach((oColumn: VtrColumn) => {
				aTripRow.push(oColumn.tripNo);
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

				if (this.isNumericRow(oMetric) && oMetric.type !== 'hours') {
					oExportNumberFormats.set(aRows.length, this.getExcelNumberFormat(oMetric));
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
					oCell.z = oExportNumberFormats.get(nRow) || '#,##0.00';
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
			'Period: ' + (this.sFromDate || '') + ' to ' + (this.sToDate || ''),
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
			'.vtr-note-row th{background:#fffbe8;font-style:italic;color:#6d5d21}' +
			'.vtr-note-row td{background:#fffdf2;color:#5f6b76;font-size:8.5px}' +
			'.vtr-emphasis-row th,.vtr-emphasis-row td{font-weight:700;border-top:2px solid #8da3b5}';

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
		aColumns.forEach((oColumn: VtrColumn) => {
			sHtml += '<td>' + this.escapeHtml(oColumn.vehicleNo) + '</td>';
		});
		if (lShowTotal) {
			sHtml += '<th class="tot" rowspan="3">Total</th>';
		}
		sHtml += '</tr><tr class="hv"><th class="lbl c">Trip No:</th>';
		aColumns.forEach((oColumn: VtrColumn) => {
			sHtml += '<td>' + this.escapeHtml(oColumn.tripNo) + '</td>';
		});
		sHtml += '</tr><tr class="hl"><th class="lbl c">TCS NO/lhs</th>';
		aColumns.forEach((oColumn: VtrColumn) => {
			sHtml += '<td>' + this.escapeHtml(oColumn.lhsNo) + '</td>';
		});
		sHtml += '</tr></thead><tbody>';

		this.metrics.forEach((oMetric: VtrMetricRow) => {
			const oClasses: any = this.getMetricRowClass(oMetric);
			const sRowClass: string = Object.keys(oClasses).filter((sKey: string) => oClasses[sKey]).join(' ');
			sHtml += '<tr class="' + sRowClass + '"><th class="lbl">' + this.escapeHtml(oMetric.label) + '</th>';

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
				const aChargeHeadRows: any[] = oOutPackets.Result2 || oOutPackets.result2;
				if (!Array.isArray(aResult) || !Array.isArray(aChargeHeadRows)) {
					oThis.sErrorMessage = 'The report service returned an unexpected data shape.';
					oThis.vehicleBlocks = [];
					return;
				}

				oThis.buildReport(aResult, aChargeHeadRows);
			}
		);
	}

	private buildReport(aRows: any[], aChargeHeadRows: any[]): void {
		const oVehicleMap: Map<string, VtrVehicleBlock> = new Map<string, VtrVehicleBlock>();
		const oTripMap: Map<string, VtrTripGroup> = new Map<string, VtrTripGroup>();
		const oChargeHeads: Map<number, VtrTripChargeHead> = new Map<number, VtrTripChargeHead>();
		const oTripChargeHeadAmounts: Map<number, Map<number, number>> = new Map<number, Map<number, number>>();
		const aBlocks: VtrVehicleBlock[] = [];

		aChargeHeadRows.forEach((oChargeRow: any) => {
			const nTripRowId: number | null = this.toNumber(oChargeRow.TripRowId);
			const nChargeHeadRowId: number | null = this.toNumber(oChargeRow.ChargeHeadRowId);
			const sChargeHeadName: string = this.cleanText(oChargeRow.ChargeHeadName);
			const nAmount: number | null = this.toNumber(oChargeRow.ChargeHeadAmount);
			if (nTripRowId === null || nChargeHeadRowId === null || sChargeHeadName === '' || nAmount === null) {
				return;
			}

			let oChargeHead: VtrTripChargeHead = oChargeHeads.get(nChargeHeadRowId);
			if (!oChargeHead) {
				oChargeHead = {
					rowId: nChargeHeadRowId,
					name: sChargeHeadName,
					amountsByTrip: new Map<number, number>(),
				};
				oChargeHeads.set(nChargeHeadRowId, oChargeHead);
			}
			oChargeHead.amountsByTrip.set(
				nTripRowId,
				(oChargeHead.amountsByTrip.get(nTripRowId) || 0) + nAmount
			);
		});

		oChargeHeads.forEach((oChargeHead: VtrTripChargeHead) => {
			oChargeHead.amountsByTrip.forEach((nAmount: number, nTripRowId: number) => {
				let oTripAmounts: Map<number, number> = oTripChargeHeadAmounts.get(nTripRowId);
				if (!oTripAmounts) {
					oTripAmounts = new Map<number, number>();
					oTripChargeHeadAmounts.set(nTripRowId, oTripAmounts);
				}
				oTripAmounts.set(oChargeHead.rowId, nAmount);
			});
		});

		const aDynamicChargeMetrics: VtrMetricRow[] = [];
		const aSortedChargeHeads: VtrTripChargeHead[] = Array.from(oChargeHeads.values()).sort(
			(oLeft: VtrTripChargeHead, oRight: VtrTripChargeHead) => oLeft.name.localeCompare(oRight.name)
		);
		if (aSortedChargeHeads.length > 0) {
			aDynamicChargeMetrics.push({
				excelRow: 46,
				label: 'All Trip Charge Heads',
				type: 'note',
				totalMode: 'none',
				note: 'Expense amounts grouped by charge head and trip.',
			});
			aSortedChargeHeads.forEach((oChargeHead: VtrTripChargeHead) => {
				aDynamicChargeMetrics.push({
					excelRow: 46,
					label: oChargeHead.name,
					type: 'money',
					totalMode: 'tripSum',
					decimals: 2,
					chargeHeadRowId: oChargeHead.rowId,
				});
			});
		}
		const nChargeMetricInsertIndex: number = this.aBaseMetrics.findIndex(
			(oMetric: VtrMetricRow) => oMetric.excelRow === 47
		);
		this.metrics =
			nChargeMetricInsertIndex < 0
				? this.aBaseMetrics.concat(aDynamicChargeMetrics)
				: this.aBaseMetrics
						.slice(0, nChargeMetricInsertIndex)
						.concat(aDynamicChargeMetrics, this.aBaseMetrics.slice(nChargeMetricInsertIndex));

		aRows.forEach((oRow: any) => {
			const nTripRowId: number | null = this.toNumber(oRow.TripRowId);
			const nLhsRowId: number | null = this.toNumber(oRow.LhsRowId);
			const sLhsNo: string = this.cleanText(oRow.LhsNo);
			if (nTripRowId === null || (nLhsRowId === null && sLhsNo === '')) {
				return;
			}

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

			const sTripKey: string = sVehicleKey + '|' + String(nTripRowId);
			let oTrip: VtrTripGroup | undefined = oTripMap.get(sTripKey);
			if (!oTrip) {
				oTrip = {
					tripRowId: nTripRowId,
					tripNo: this.cleanText(oRow.TripNo) || String(nTripRowId),
					columns: [],
				};
				oBlock.trips.push(oTrip);
				oTripMap.set(sTripKey, oTrip);
			}

			const oColumn: VtrColumn = {
				key: String(nTripRowId) + '_' + String(nLhsRowId === null ? 'x' : nLhsRowId) + '_' + oTrip.columns.length,
				tripRowId: nTripRowId,
				tripNo: oTrip.tripNo,
				vehicleRowId: nVehicleRowId,
				vehicleNo: sVehicleNo,
				lhsRowId: nLhsRowId,
				lhsNo: sLhsNo,
				chargeHeadAmounts: oTripChargeHeadAmounts.get(nTripRowId) || new Map<number, number>(),
				row: oRow,
			};

			oTrip.columns.push(oColumn);
		});

		aBlocks.forEach((oBlock: VtrVehicleBlock) => {
			oBlock.columns = oBlock.trips.reduce(
				(aColumns: VtrColumn[], oTrip: VtrTripGroup) => aColumns.concat(oTrip.columns),
				[]
			);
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
		if (oMetric.type === 'note') {
			return oMetric.note || '';
		}

		const oRow: any = oColumn.row || {};

		switch (oMetric.type) {
			case 'blank':
				return '';
			case 'fromTo': {
				const sFrom: string = this.cleanText(oRow.LhsFromBranch);
				const sTo: string = this.cleanText(oRow.LhsToBranch);
				if (!sFrom && !sTo) {
					return '';
				}
				return sFrom && sTo ? sFrom + ' to ' + sTo : sFrom || sTo;
			}
			case 'vehicleCapacity': {
				// Show only the capacity value, not the vehicle type text.
				const nCapacity: number | null = this.toNumber(oRow.VehicleCapacity);
				return nCapacity === null ? '' : this.formatNumber(nCapacity, 0);
			}
			case 'text':
				return this.cleanText(oMetric.lhsField ? oRow[oMetric.lhsField] : '');
			case 'date': {
				const sFormatted: string = this.oRafaiOrmWrapper.formatDisplayDate(
					oMetric.lhsField ? oRow[oMetric.lhsField] : null
				);
				return sFormatted || '';
			}
			case 'number': {
				const nValue: number | null = this.getNumericCellValue(oMetric, oColumn);
				if (nValue === null) {
					return '';
				}
				return this.formatNumber(
					nValue,
					oMetric.decimals === undefined ? 2 : oMetric.decimals,
					oMetric.trimDecimals === true
				);
			}
			case 'hours': {
				const nValue: number | null = this.getNumericCellValue(oMetric, oColumn);
				return nValue === null ? '' : formatDurationMinutes(nValue);
			}
			case 'money': {
				const nValue: number | null = this.getNumericCellValue(oMetric, oColumn);
				return nValue === null
					? ''
					: this.formatNumber(
							nValue,
							oMetric.decimals === undefined ? 2 : oMetric.decimals,
							oMetric.trimDecimals === true
					  );
			}
			case 'derived': {
				const nValue: number | null = this.getDerivedValue(oMetric, oColumn);
				if (nValue === null) {
					return '';
				}
				return this.formatNumber(
					nValue,
					oMetric.decimals === undefined ? 2 : oMetric.decimals,
					oMetric.trimDecimals === true
				);
			}
			default:
				return '';
		}
	}

	getTotalValue(oMetric: VtrMetricRow, oBlock: VtrVehicleBlock): string {
		if (oMetric.type === 'note') {
			return '';
		}
		if (oMetric.totalMode === 'none') {
			return '';
		}

		const nDecimals: number = oMetric.decimals === undefined ? 2 : oMetric.decimals;
		const nValue: number | null = this.getNumericTotal(oMetric, oBlock);

		if (nValue === null) {
			return '';
		}
		if (oMetric.type === 'hours') {
			return formatDurationMinutes(nValue);
		}
		return this.formatNumber(nValue, nDecimals, oMetric.trimDecimals === true);
	}

	private getExportCellValue(oMetric: VtrMetricRow, oColumn: VtrColumn): any {
		if (oMetric.type === 'note') {
			return oMetric.note || '';
		}
		if (oMetric.type === 'hours') {
			return this.getCellValue(oMetric, oColumn);
		}
		if (this.isNumericRow(oMetric)) {
			const nValue: number | null = this.getNumericCellValue(oMetric, oColumn);
			if (nValue === null) {
				return '';
			}
			return nValue;
		}
		return this.getCellValue(oMetric, oColumn);
	}

	private getExportTotalValue(oMetric: VtrMetricRow, oBlock: VtrVehicleBlock): any {
		if (oMetric.type === 'note') {
			return '';
		}
		if (oMetric.totalMode === 'none') {
			return '';
		}
		if (oMetric.type === 'hours') {
			return this.getTotalValue(oMetric, oBlock);
		}
		if (this.isNumericRow(oMetric)) {
			const nValue: number | null = this.getNumericTotal(oMetric, oBlock);
			if (nValue === null) {
				return '';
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

	private getNumericCellValue(oMetric: VtrMetricRow, oColumn: VtrColumn): number | null {
		if (oMetric.chargeHeadRowId !== undefined) {
			const nChargeAmount: number | undefined = oColumn.chargeHeadAmounts.get(oMetric.chargeHeadRowId);
			return nChargeAmount === undefined ? null : nChargeAmount;
		}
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

	private formatNumber(nValue: number, nDecimals: number, lTrimDecimals: boolean = false): string {
		if (nValue === null || nValue === undefined || isNaN(nValue) || !isFinite(nValue)) {
			return '';
		}
		const sFormatterKey: string = String(nDecimals) + (lTrimDecimals ? ':trim' : ':fixed');
		let oFormatter: Intl.NumberFormat | undefined = this.oNumberFormatCache.get(sFormatterKey);
		if (!oFormatter) {
			oFormatter = new Intl.NumberFormat('en-IN', {
				minimumFractionDigits: lTrimDecimals ? 0 : nDecimals,
				maximumFractionDigits: nDecimals,
			});
			this.oNumberFormatCache.set(sFormatterKey, oFormatter);
		}
		return oFormatter.format(nValue);
	}

	private getExcelNumberFormat(oMetric: VtrMetricRow): string {
		const nDecimals: number = oMetric.decimals === undefined ? 2 : oMetric.decimals;
		return nDecimals === 0
			? '#,##0'
			: '#,##0.' + new Array(nDecimals + 1).join(oMetric.trimDecimals ? '#' : '0');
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

		if (typeof oValue === 'string') {
			const sClean: string = oValue.trim().replace(/[\u00A0\s]/g, '').replace(/,/g, '');
			if (sClean === '') {
				return null;
			}

			const sNumeric: string = sClean.replace(/[^\d.\-+eE]/g, '');
			if (sNumeric === '' || sNumeric === '.' || sNumeric === '-' || sNumeric === '+' || sNumeric === '-.' || sNumeric === '+.') {
				return null;
			}

			const nValue: number = Number(sNumeric);
			return isNaN(nValue) || !isFinite(nValue) ? null : nValue;
		}

		if (typeof oValue === 'number') {
			return isNaN(oValue) || !isFinite(oValue) ? null : oValue;
		}

		if (typeof oValue === 'object') {
			for (const sKey of ['value', 'amount', 'number', 'total', 'Value', 'Amount', 'Number', 'Total']) {
				if (sKey in oValue && oValue[sKey] !== null && oValue[sKey] !== undefined) {
					return this.toNumber(oValue[sKey]);
				}
			}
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