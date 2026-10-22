import { Component, OnInit } from '@angular/core';
import { firstValueFrom } from 'rxjs';
import * as XLSX from 'xlsx';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';

const aColumns = ['Vehicle', 'Document Type', 'Doc No', 'Trip', 'Fastag Date', 'Place', 'Reference No', 'Amount',
  'Payment Mode', 'Bank Name', 'Transaction Id/Cheque', 'Transaction Date', 'Remarks'];

@Component({
  selector: 'app-fastagupload',
  templateUrl: './fastagupload.component.html',
  styleUrls: ['./fastagupload.component.css']
})
export class FastaguploadComponent implements OnInit {
  Jsondata = '';
  sUxMsgHead = '';
  sUxMsgMode_head = 'Info';
  isSubmitting = false;
  isReading = false;
  nNoOfEntriesLoaded = 0;
  tableHeaders: string[] = [];
  uploadedRows: any[] = [];
  oData: any[] = [];

  get hasUploadResults(): boolean {
    return this.oData.some(oRow => oRow.Status !== 'Pending');
  }

  constructor(public oRestApiService: RestApiService,
    private oLocalStorageService: LocalStorageService,
    private oRafaiMimetypeHandlar: RafaiMimetypeHandlar) { }

  ngOnInit(): void { this.showMessage('Select an Excel file.'); }

  onDownloadTemplate(): void {
    const oWorkbook = XLSX.utils.book_new();
    const oSheet = XLSX.utils.aoa_to_sheet([['Sr.No', ...aColumns]]);
    oSheet['!cols'] = ['Sr.No', ...aColumns].map(s => ({ wch: Math.max(s.length + 3, 18) }));
    XLSX.utils.book_append_sheet(oWorkbook, oSheet, 'FASTag');
    XLSX.utils.book_append_sheet(oWorkbook, XLSX.utils.aoa_to_sheet([['Required: Vehicle, Amount. Trip ID and Document Type are optional.'], ['Bank Name, Transaction Id/Cheque and Transaction Date are optional bank payment details.']]), 'Instructions');
    XLSX.writeFile(oWorkbook, 'Fastag_Import_Template_Mig.xlsx');
  }

  async onFileSelected(oEvent: Event): Promise<void> {
    if (this.isSubmitting || this.isReading) return;
    const oInput = oEvent.target as HTMLInputElement;
    const oFile = oInput.files?.[0];
    this.oData = []; this.Jsondata = ''; this.nNoOfEntriesLoaded = 0;
    this.tableHeaders = []; this.uploadedRows = [];
    if (!oFile) return;
    this.isReading = true;
    try {
      if (!/\.(xlsx|xls)$/i.test(oFile.name)) throw new Error('Select an .xls or .xlsx file.');
      const aRows: any[] = JSON.parse(await this.readExcelFile(oFile));
      if (!Array.isArray(aRows) || !aRows.length) throw new Error('The first worksheet has no FASTag records.');
      // Preview every returned Excel column, in source order, including extra fields.
      // Keep original values separate from normalized save data and processing status.
      this.tableHeaders = Array.from(new Set(aRows.reduce((aKeys: string[], oRow) =>
        aKeys.concat(Object.keys(oRow)), [])));
      this.uploadedRows = aRows;
      this.nNoOfEntriesLoaded = aRows.length;
      const aKeys = this.tableHeaders;
      const aHeaders = aKeys.map(s => this.normalizeHeader(s));
      const aIndexes = aColumns.map(s => aHeaders.indexOf(this.normalizeHeader(s)));
      const nSerialIndex = aHeaders.indexOf(this.normalizeHeader('Sr.No'));
      const aMissing = ['Vehicle', 'Amount'].filter(s => aIndexes[aColumns.indexOf(s)] < 0);
      if (aMissing.length) throw new Error('Missing columns: ' + aMissing.join(', '));
      if (aHeaders.some((s, n) => s && aHeaders.indexOf(s) !== n)) throw new Error('Duplicate Excel headings are not allowed.');
      aRows.forEach((oSource, n) => {
        const oRow: any = { Record: n + 1, Status: 'Pending', Message: '', 'Saved Row Id': '' };
        oRow['Sr.No'] = nSerialIndex >= 0 ? String(oSource[aKeys[nSerialIndex]] ?? '').trim() : '';
        aColumns.forEach((s, i) => oRow[s] = String(oSource[aKeys[aIndexes[i]]] ?? '').trim());
        // Accept date timestamps without changing the existing date validation.
        for (const sDateField of ['Fastag Date', 'Transaction Date']) {
          if (/^\d{4}-\d{2}-\d{2}[T ]\d{2}:\d{2}:\d{2}$/.test(oRow[sDateField])) {
            oRow[sDateField] = oRow[sDateField].slice(0, 10);
          }
        }
        this.oData.push(oRow);
      });
      if (!this.oData.length) throw new Error('The first worksheet has no FASTag records.');
      this.nNoOfEntriesLoaded = this.oData.length;
      this.Jsondata = JSON.stringify(this.oData);
      this.showMessage(`${this.oData.length} records ready for validation and upload.`);
    } catch (oError) {
      this.oData = [];
      this.showMessage(oError.message || String(oError) || 'Unable to read the Excel file.', true);
    } finally { this.isReading = false; oInput.value = ''; }
  }

  async onPartyUpload(): Promise<void> {
    if (this.isSubmitting || this.isReading || !this.Jsondata) return;
    this.isSubmitting = true;
    try {
      const oSession: any = this.oLocalStorageService.getSessionData();
      if (![oSession?.LoginUser, oSession?.LoginBranch, oSession?.LoginDept]
        .every(o => Number.isInteger(Number(o?.Code)) && Number(o?.Code) > 0)) {
        throw new Error('Select a valid login session, branch and department before uploading.');
      }
      const oPage = await this.callApi('LGT_TOLL', 'getEntryPageData', {
        AppVariableNames: '', AppListRefNames: 'DOCUMENT_TYPE,PAYMENT_MODE,BILL_RECEIPT_TYPES', EntityRowId: '-1'
      });
      const oDefault = JSON.parse(oPage.DataOutPackets.DataEntity);
      const oLists = JSON.parse(oPage.DataOutPackets.DropdownList);
      const aModes = oLists.BILL_RECEIPT_TYPES || oLists.PAYMENT_MODE || [];
      const aDocTypes = oLists.DOCUMENT_TYPE || [];
      for (const oRow of this.oData.filter(o => o.Status === 'Pending')) {
        let lSaveStarted = false;
        try {
          oRow.Status = 'Validating';
          this.showMessage(`Processing record ${oRow['Record']}...`);
          const oEntity = JSON.parse(JSON.stringify(oDefault));
          const oHead = oEntity;
          if (!oHead?.DataState) throw new Error('The API did not return a new FASTag entity.');
          for (const s of ['Vehicle', 'Amount']) {
            if (!String(oRow[s]).trim()) throw new Error(s + ' is required.');
          }
          const nAmount = Number(oRow.Amount);
          if (!Number.isFinite(nAmount) || nAmount <= 0) throw new Error('Amount must be a positive number.');
          const aMatches = aModes.filter(o => this.sameText(o.Text, oRow['Payment Mode']));
          if (oRow['Payment Mode'] && aMatches.length !== 1) throw new Error('Payment Mode must match one available payment mode.');
          oHead.PaymentMode = oRow['Payment Mode'] ? this.reference(aMatches[0]) : { Code: '-1', Text: '' };
          oHead.Vehicle2VehicleMaster = await this.lookup('SelectTripExpenseVehicle', oRow.Vehicle);
          const aDocMatches = aDocTypes.filter(o => this.sameText(o.Text, oRow['Document Type']));
          if (oRow['Document Type'] && aDocMatches.length !== 1) throw new Error('Document Type must match one available document type.');
          oHead.DocType = oRow['Document Type'] ? this.reference(aDocMatches[0]) : { Code: '-1', Text: '' };
          oHead.DocNo = oRow['Doc No'] ? await this.lookup('SelectDocumentType', oRow['Doc No'], {
            DocType: oRow['Document Type'] ? oHead.DocType.Text : null, rtoNo: oHead.Vehicle2VehicleMaster.Text
          }, 'DocNo') : { Code: '-1', Text: '' };
          if (oRow['Doc No'] && !oRow['Document Type']) {
            const aTypes = aDocTypes.filter(o => this.sameText(o.Text, oHead.DocNo.DocType));
            if (aTypes.length !== 1) throw new Error('The document number does not resolve to one available document type.');
            oHead.DocType = this.reference(aTypes[0]);
          }
          oHead.DocNo = { Code: oHead.DocNo.Code, Text: oHead.DocNo.Text };
          oHead.LhsId2LhsHead = this.sameText(oHead.DocType.Text, 'LHS')
            ? { ...oHead.DocNo } : { Code: '-1', Text: '' };
          // Reuse the expense upload resolver: it verifies the trip belongs to
          // this vehicle and returns tbl_trip.row_id, also used by toll entries.
          oHead.TripId2TripHead = { Code: '-1', Text: '' };
          oHead.ParentRowId = null;
          if (oRow.Trip) {
          const oTripResponse = await this.callApi('LGT_Expense', 'getUploadTrip', {
            TripId: oRow.Trip, VehicleRowId: oHead.Vehicle2VehicleMaster.Code
          });
          oHead.TripId2TripHead = this.reference(JSON.parse(oTripResponse.DataOutPackets.TripHead));
          oHead.ParentRowId = Number(oHead.TripId2TripHead.Code);
          }
          oHead.Place = oRow.Place ? await this.lookup('SelectPlaceForToll', oRow.Place) : { Code: '-1', Text: '' };
          oHead.FastagDate = oRow['Fastag Date'] ? this.parseDate(oRow['Fastag Date'], 'Fastag Date') : null;
          oHead.ReferenceNo = oRow['Reference No'];
          const lBank = !!oRow['Payment Mode'] && !['CASH', 'CREDIT'].includes(String(oHead.PaymentMode.Text).trim().toUpperCase());
          oHead.BankName = lBank && oRow['Bank Name'] ? await this.lookup('SelectCommonBankName', oRow['Bank Name']) : { Code: '-1', Text: '' };
          oHead.TransactionId = lBank ? oRow['Transaction Id/Cheque'] : '';
          oHead.TransactionDate = lBank && oRow['Transaction Date'] ? this.parseDate(oRow['Transaction Date']) : null;
          oHead.Amount = nAmount;
          oHead.Remark = oRow.Remarks;
          oHead.CreateDate = this.localDate(new Date());
          oHead.CreateUser = Number(oSession.LoginUser.Code);
          oHead.CreateBranch2Branch = Number(oSession.LoginBranch.Code);
          oHead.Dept2Dept = Number(oSession.LoginDept.Code);
          if (oSession.FinancialYearObj?.Code) oHead.FinYear2FinYear = Number(oSession.FinancialYearObj.Code);
          oHead.DataState.DBAction = 0;
          oRow.Status = 'Saving'; lSaveStarted = true;
          const oResponse = await this.callApi('LGT_TOLL', 'saveEntityGraph', { DataEntity: JSON.stringify(oEntity) });
          const nSavedRowId = Number(oResponse.DataOutPackets?.DocRowId);
          if (!Number.isInteger(nSavedRowId) || nSavedRowId <= 0) {
            throw new Error('The API did not confirm a valid saved FASTag row ID.');
          }
          oRow.Status = 'Saved';
          oRow.Message = oResponse.DataOutPackets?.StatusMsg || 'FASTag saved.';
          oRow['Saved Row Id'] = oResponse.DataOutPackets?.DocRowId || '';
        } catch (oError) {
          if (oError.validationCode === 'DUPLICATE_FASTAG') {
            oRow.Status = 'Duplicate';
            oRow.Message = oError.message;
            continue;
          }
          // Even a failure response may follow a committed save; never retry it automatically.
          oRow.Status = lSaveStarted ? 'Check save result' : 'Invalid';
          oRow.Message = (oError.message || String(oError)) + (lSaveStarted ? ' Verify the FASTag list before importing this row again.' : '');
          if (lSaveStarted) break;
        }
      }
      this.showMessage(`${this.oData.filter(o => o.Status === 'Saved').length} saved; ` +
        `${this.oData.filter(o => o.Status === 'Duplicate').length} duplicate; ` +
        `${this.oData.filter(o => o.Status === 'Invalid').length} invalid; ` +
        `${this.oData.filter(o => o.Status === 'Pending').length} pending; ` +
        `${this.oData.filter(o => o.Status === 'Check save result').length} need save verification. Review the row results.`,
        this.oData.some(o => ['Duplicate', 'Invalid', 'Check save result'].includes(o.Status)));
    } catch (oError) { this.showMessage(oError.message || String(oError), true); }
    finally {
      this.isSubmitting = false;
      this.Jsondata = this.oData.some(o => o.Status === 'Pending') ? JSON.stringify(this.oData) : '';
    }
  }

  private normalizeHeader(sValue: any): string {
    const sHeader = String(sValue).trim().toLowerCase().replace(/[^a-z0-9]/g, '');
    const oAliases: any = { tripid: 'trip', doctype: 'documenttype', lhs: 'docno', transactionid: 'transactionidcheque', date: 'fastagdate' };
    return oAliases[sHeader] || sHeader;
  }

  private readExcelFile(oFile: File): Promise<string> {
    return new Promise((resolve, reject) => {
      const oReader = new FileReader();
      oReader.onerror = () => reject(new Error('Unable to read the Excel file.'));
      oReader.onload = () => {
        try {
          const oWorkbook = XLSX.read(new Uint8Array(oReader.result as ArrayBuffer), { type: 'array' });
          const oSheet = oWorkbook.Sheets[oWorkbook.SheetNames[0]];
          if (!oSheet?.['!ref']) throw new Error('The first worksheet has no FASTag records.');
          const oRange = XLSX.utils.decode_range(oSheet['!ref']);
          const aHeaders: string[] = [];
          for (let nColumn = oRange.s.c; nColumn <= oRange.e.c; nColumn++) {
            const oCell = oSheet[XLSX.utils.encode_cell({ r: oRange.s.r, c: nColumn })];
            aHeaders.push(String(oCell?.v ?? '').trim() || 'Column' + nColumn);
          }
          const aNormalized = aHeaders.map(s => this.normalizeHeader(s));
          // Check before creating objects: repeated headings would overwrite a cell.
          if (aNormalized.some((s, n) => aNormalized.indexOf(s) !== n)) {
            throw new Error('Duplicate Excel headings are not allowed.');
          }
          const aRows: any[] = [];
          for (let nRow = oRange.s.r + 1; nRow <= oRange.e.r; nRow++) {
            const oRow: any = {};
            let lHasData = false;
            aHeaders.forEach((sHeader, n) => {
              const oCell = oSheet[XLSX.utils.encode_cell({ r: nRow, c: oRange.s.c + n })];
              let oValue: any = oCell?.v ?? '';
              if (oValue !== '') lHasData = true;
              if (oCell?.t === 'n') {
                if (['fastagdate', 'transactiondate'].includes(aNormalized[n])) {
                  const oDate = XLSX.SSF.parse_date_code(oValue, { date1904: !!oWorkbook.Workbook?.WBProps?.date1904 });
                  if (!oDate) throw new Error(`Invalid ${sHeader} in Excel row ${nRow + 1}.`);
                  oValue = `${oDate.y}-${String(oDate.m).padStart(2, '0')}-${String(oDate.d).padStart(2, '0')}`;
                } else if (['trip', 'docno', 'referenceno', 'transactionidcheque'].includes(aNormalized[n])) {
                  oValue = XLSX.utils.format_cell(oCell);
                }
              }
              oRow[sHeader] = oValue;
            });
            if (lHasData) aRows.push(oRow);
          }
          resolve(JSON.stringify(aRows));
        } catch (oError) { reject(oError); }
      };
      oReader.readAsArrayBuffer(oFile);
    });
  }

  private async callApi(sComponent: string, sContext: string, oPackets: any): Promise<any> {
    const oResult = await firstValueFrom(this.oRestApiService.getPostApiResponse2(sComponent, sContext, oPackets, this));
    if (!oResult || oResult.Result !== 1) {
      const oError: any = new Error(oResult?.ErrorMsg || 'The API request failed.');
      oError.validationCode = oResult?.DataOutPackets?.ValidationCode;
      throw oError;
    }
    return oResult;
  }

  private async lookup(sConfig: string, sText: string, oParms: any = {}, sTextField = 'Text'): Promise<any> {
    if (!sText) throw new Error('A value is required for ' + sConfig + '.');
    // Place labels include a PIN code, but the database searches name and PIN
    // separately. Search by PIN, then require an exact match on the full label.
    const aPin = sConfig === 'SelectPlaceForToll' ? /\s(\d{6})$/.exec(sText.trim()) : null;
    const sSearchText = aPin ? aPin[1] : sText;
    const oResult = await this.callApi('SYS_COMBO_DIALOGS', 'Get_SearchDataList', {
      SearchSpec: JSON.stringify({ ConfigId: sConfig, ComboDialogMode: 0, UserSearchText: sSearchText,
        UmbrellaSearchText: '', ExcludeRowIds: '', ProcessExcludeRowIds: true, CustomSearchParms: oParms })
    });
    const oConfig = JSON.parse(oResult.DataOutPackets.Get_SearchDataList);
    const normalizePlace = (s: any) => String(s ?? '').trim().replace(/\s+/g, ' ').toLowerCase();
    const aMatches = (oConfig.SearchDataResult?.resultDataRows || []).filter(o => {
      if (sConfig !== 'SelectPlaceForToll') return this.sameText(o[sTextField], sText);
      const sLabel = normalizePlace(o[sTextField]);
      // A bare name is valid only if it resolves to one database ID. Do not
      // confuse JALGAON with DHORJALGAON or JALGAON JAMOD.
      return sLabel === normalizePlace(sText) ||
        (!aPin && sLabel.replace(/\s\d{6}$/, '') === normalizePlace(sText));
    });
    // Lookup joins can repeat one entity (for example, one vehicle per trip).
    // Resolve the reference by distinct database ID, not by joined row count.
    const oReferences = new Map<string, any>();
    aMatches.forEach(o => {
      const oReference = this.reference({ Code: o.Code, Text: o[sTextField] });
      if (sConfig === 'SelectDocumentType') oReference.DocType = o.DocType;
      oReferences.set(oReference.Code + (sConfig === 'SelectDocumentType' ? ':' + o.DocType : ''), oReference);
    });
    if (!oReferences.size) throw new Error(`${sConfig}: '${sText}' was not found in the available records.`);
    if (oReferences.size > 1) {
      if (sConfig === 'SelectPlaceForToll') {
        const aLabels = Array.from(new Set(Array.from(oReferences.values(), o =>
          String(o.Text).trim().replace(/\s+/g, ' '))));
        throw new Error(`Place '${sText}' matches multiple database IDs. Enter the full place and PIN code from the Place selector: ${aLabels.slice(0, 8).join('; ')}${aLabels.length > 8 ? '; ...' : ''}.`);
      }
      throw new Error(`${sConfig}: '${sText}' matches multiple database IDs. Please select a unique value.`);
    }
    return oReferences.values().next().value;
  }

  private reference(oValue: any): any {
    if (!Number.isInteger(Number(oValue?.Code)) || Number(oValue?.Code) <= 0) throw new Error('The selected record has an invalid database ID.');
    return { Code: String(oValue.Code), Text: oValue.Text };
  }
  private sameText(a: any, b: any): boolean {
    return String(a ?? '').trim().toLowerCase() === String(b ?? '').trim().toLowerCase();
  }
  private localDate(d: Date): string {
    return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
  }
  parseDate(sValue: string, sField = 'Transaction Date'): string {
    const aIso = /^(\d{4})-(\d{2})-(\d{2})$/.exec(sValue);
    const aDay = /^(\d{2})[-/](\d{2})[-/](\d{4})$/.exec(sValue);
    if (!aIso && !aDay) throw new Error(sField + ' must be an Excel date, DD-MM-YYYY or YYYY-MM-DD.');
    const [y, m, day] = aIso ? [+aIso[1], +aIso[2], +aIso[3]] : [+aDay[3], +aDay[2], +aDay[1]];
    const d = new Date(y, m - 1, day);
    if (d.getFullYear() !== y || d.getMonth() !== m - 1 || d.getDate() !== day) throw new Error('Invalid ' + sField + '.');
    const today = new Date();
    const fyStart = new Date(today.getMonth() >= 3 ? today.getFullYear() : today.getFullYear() - 1, 3, 1);
    if (d > today || d < fyStart) throw new Error(sField + ' must be in the current financial year and not in the future.');
    return this.localDate(d);
  }
  private showMessage(sText: string, lError = false): void {
    this.sUxMsgHead = sText; this.sUxMsgMode_head = lError ? 'Error' : 'Info';
  }
}
