import { Component, OnInit } from '@angular/core';
import * as XLSX from 'xlsx';
import { firstValueFrom } from 'rxjs';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';

const aColumns = ['Vehicle', 'Fuel Vendor', 'Fuel Date', 'Fuel Type', 'Odometer Opening',
  'Odometer Closing', 'Liter', 'Rate', 'Payment Mode', 'Ledger', 'Transaction Number',
  'Transaction Date', 'Driver', 'Document Type', 'Document Number', 'Trip', 'Ref No'];

@Component({
  selector: 'app-fuelupload',
  templateUrl: './fuelupload.component.html',
  styleUrls: ['./fuelupload.component.css']
})
export class FueluploadComponent implements OnInit {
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
    XLSX.utils.book_append_sheet(oWorkbook, oSheet, 'Fuel');
    const oInstructions = XLSX.utils.aoa_to_sheet([
      ['Fuel import instructions'],
      ['Required values: Vehicle, Fuel Vendor, Fuel Date, Fuel Type, both odometers, Liter, Rate and Payment Mode.'],
      ['Use names exactly as available in Fuel Entry. Keep all column headings.'],
      ['Enter Fuel Type as text only, for example Diesel, Petrol or CNG.'],
      ['Use Excel dates, DD-MM-YYYY or YYYY-MM-DD. Dates cannot be in the future.'],
      ['Closing odometer must exceed opening. Total Amount is calculated as Liter x Rate.'],
      ['Bank payments require Ledger and Transaction Date. Transaction Number is optional.'],
      ['Transaction Date must be on or before Fuel Date. Cash/Credit ignore bank fields.'],
      ['Driver, Trip and Ref No are optional. Supply Document Type and Document Number together.'],
      ['Format Trip, Document Number and Transaction Number as Text to preserve leading zeros.'],
      ['Trip must belong to the vehicle and be open. Review row results before importing again.']
    ]);
    oInstructions['!cols'] = [{ wch: 115 }];
    XLSX.utils.book_append_sheet(oWorkbook, oInstructions, 'Instructions');
    XLSX.writeFile(oWorkbook, 'Fuel_Import_Template_Mig.xlsx');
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
      const aRows: any[] = JSON.parse(await this.oRafaiMimetypeHandlar.readExcelFile(oEvent));
      if (!Array.isArray(aRows) || !aRows.length) throw new Error('The first worksheet has no fuel records.');
      // Display the original Excel columns and values independently of the fuel save schema.
      this.tableHeaders = Array.from(new Set(aRows.reduce((aKeys: string[], oRow) =>
        aKeys.concat(Object.keys(oRow)), [])));
      this.uploadedRows = aRows;
      this.nNoOfEntriesLoaded = aRows.length;
      const normalize = (s: any) => String(s).trim().toLowerCase().replace(/[^a-z0-9]/g, '');
      const aKeys = Object.keys(aRows[0]);
      const aHeaders = aKeys.map(normalize);
      const aIndexes = aColumns.map(s => aHeaders.indexOf(normalize(s)));
      const nSerialIndex = aHeaders.indexOf(normalize('Sr.No'));
      const aMissing = aColumns.filter((s, n) => aIndexes[n] < 0);
      if (aMissing.length) throw new Error('Missing columns: ' + aMissing.join(', '));
      if (aHeaders.some((s, n) => s && aHeaders.indexOf(s) !== n)) throw new Error('Duplicate Excel headings are not allowed.');
      aRows.forEach((oSource, n) => {
        const oRow: any = { Record: n + 1, Status: 'Pending', Message: '', 'Saved Row Id': '' };
        oRow['Sr.No'] = nSerialIndex >= 0 ? String(oSource[aKeys[nSerialIndex]] ?? '').trim() : '';
        aColumns.forEach((s, i) => oRow[s] = String(oSource[aKeys[aIndexes[i]]] ?? '').trim());
        // The shared reader returns Excel dates as ISO timestamps.
        for (const sDate of ['Fuel Date', 'Transaction Date']) {
          if (/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}$/.test(oRow[sDate])) {
            oRow[sDate] = oRow[sDate].slice(0, 10);
          }
        }
        this.oData.push(oRow);
      });
      if (!this.oData.length) throw new Error('The first worksheet has no fuel records.');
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
      if (!oSession?.LoginUser?.Code || !oSession?.LoginBranch?.Code || !oSession?.LoginDept?.Code || !oSession?.LoginAccount?.Code || !oSession?.FinancialYear) {
        throw new Error('Select a valid login session, branch, department, account and financial year before uploading.');
      }
      const oPage = await this.callApi('LGT_FUEL', 'getEntryPageData', {
        AppVariableNames: '', AppListRefNames: 'BILL_RECEIPT_TYPES,VEHICLE_FUEL_TYPE,DOCUMENT_TYPE', EntityRowId: '-1'
      });
      const oDefault = this.readPacket(oPage, 'DataEntity', 'Fuel entry setup');
      const oLists = this.readPacket(oPage, 'DropdownList', 'Fuel dropdown setup');
      for (const oRow of this.oData.filter(o => o.Status === 'Pending')) {
        let lSaveStarted = false;
        try {
          oRow.Status = 'Validating';
          this.showMessage(`Processing record ${oRow['Record']}...`);
          const oEntity = JSON.parse(JSON.stringify(oDefault));
          const oHead = oEntity.fuelDataModel;
          if (!oHead?.DataState) throw new Error('The API did not return a new fuel entity.');
          for (const s of ['Vehicle', 'Vendor', 'Fuel Type']) {
            if (!String(oRow[s]).trim()) throw new Error(s + ' is required.');
          }
          oHead.OdoMeterOpening = this.positiveNumber(oRow, 'Odometer Opening', true);
          oHead.OdoMeterClosing = this.positiveNumber(oRow, 'Odometer Closing', true);
          if (oHead.OdoMeterClosing <= oHead.OdoMeterOpening) {
            throw new Error('Odometer Closing must be greater than Odometer Opening.');
          }
          oHead.Liter = this.positiveNumber(oRow, 'Liter');
          oHead.Rate = this.positiveNumber(oRow, 'Rate');
          oHead.TotalAmount = oHead.Liter * oHead.Rate;
          if (!Number.isFinite(oHead.TotalAmount)) throw new Error('Total Amount is too large.');
          oHead.FuelDate = this.parseDate(oRow['Fuel Date'], 'Fuel Date');
          oHead.FuelType = this.dropdown(oLists.VEHICLE_FUEL_TYPE, oRow['Fuel Type'], 'Fuel Type');
          oHead.PaymentMethod = this.dropdown(oLists.BILL_RECEIPT_TYPES, oRow['Payment Mode'], 'Payment Mode');
          const oVehicle = await this.callApi('LGT_FUEL', 'getUploadVehicle', { Vehicle: oRow.Vehicle });
          oHead.Vehicle = this.reference(this.readPacket(oVehicle, 'Vehicle', 'Fuel vehicle lookup'));
          oHead.Vendor = await this.lookup('SelectCommonVehicleVendor', oRow['Fuel Vendor']);
          oHead.Driver = oRow.Driver ? await this.lookup('selectDriverForFuel', oRow.Driver) : { Code: '-1', Text: '' };
          oHead.DocType = { Code: '-1', Text: '' };
          oHead.DocNo = { Code: '-1', Text: '' };
          if (oRow['Document Type'] || oRow['Document Number']) {
            oHead.DocType = this.dropdown(oLists.DOCUMENT_TYPE, oRow['Document Type'], 'Document Type');
            oHead.DocNo = await this.lookup('SelectDocumentTypeForFuel', oRow['Document Number'], {
              DocType: oHead.DocType.Text, rtoNo: oHead.Vehicle.Text
            });
          }
          oHead.ParentRowId = null;
          if (oRow.Trip) {
            // Reuse the expense import's vehicle-scoped, open-trip resolver (tbl_trip).
            const oTrip = await this.callApi('LGT_Expense', 'getUploadTrip', {
              TripId: oRow.Trip, VehicleRowId: oHead.Vehicle.Code
            });
            oHead.ParentRowId = Number(this.reference(this.readPacket(oTrip, 'TripHead', 'Fuel trip lookup')).Code);
          }
          const lBank = !['CASH', 'CREDIT'].includes(String(oHead.PaymentMethod.Text).trim().toUpperCase());
          oHead.BankLedger = lBank ? await this.lookup('SelectLedgerForFuel', oRow.Ledger) : { Code: '-1', Text: '' };
          oHead.CashTransactionNo = lBank ? oRow['Transaction Number'] : '';
          oHead.TransactionDate = lBank ? this.parseDate(oRow['Transaction Date']) : null;
          if (lBank && oHead.TransactionDate > oHead.FuelDate) {
            throw new Error('Transaction Date must be on or before Fuel Date.');
          }
          oHead.RefNo = oRow['Ref No'];
          oHead.CreateDate = this.localDate(new Date());
          oHead.CreateUser = oSession.LoginUser;
          oHead.CreateBranch2Branch = oSession.LoginBranch;
          oHead.Dept2Dept = oSession.LoginDept;
          oHead.BusAcc2Acc = oSession.LoginAccount;
          oHead.FinYear2FinYear = oSession.FinancialYear;
          oHead.DataState.DBAction = 0;
          oRow.Status = 'Saving'; lSaveStarted = true;
          const oResponse = await this.callApi('LGT_FUEL', 'saveEntityGraph', { DataEntity: JSON.stringify(oEntity) });
          oRow.Status = 'Saved';
          oRow.Message = oResponse.DataOutPackets?.StatusMsg || 'Fuel saved.';
          oRow['Saved Row Id'] = oResponse.DataOutPackets?.DocRowId || '';
        } catch (oError) {
          // Even a failure response may follow a committed save; never retry it automatically.
          oRow.Status = lSaveStarted ? 'Check save result' : 'Invalid';
          oRow.Message = (oError.message || String(oError)) + (lSaveStarted ? ' Verify the fuel list before importing this row again.' : '');
          if (lSaveStarted) break;
        }
      }
      this.showMessage(`${this.oData.filter(o => o.Status === 'Saved').length} saved; ` +
        `${this.oData.filter(o => o.Status === 'Invalid').length} invalid; ` +
        `${this.oData.filter(o => o.Status === 'Pending').length} pending. Review the row results.`,
        this.oData.some(o => o.Status === 'Invalid' || o.Status === 'Check save result'));
    } catch (oError) { this.showMessage(oError.message || String(oError), true); }
    finally {
      this.isSubmitting = false;
      this.Jsondata = this.oData.some(o => o.Status === 'Pending') ? JSON.stringify(this.oData) : '';
    }
  }

  private positiveNumber(oRow: any, sField: string, lInteger = false): number {
    const n = Number(oRow[sField]);
    if (!Number.isFinite(n) || n <= 0 || (lInteger && (!Number.isInteger(n) || n > 2147483647))) {
      throw new Error(sField + (lInteger ? ' must be a positive whole number within the odometer range.' : ' must be a positive number.'));
    }
    return n;
  }
  private dropdown(aValues: any[], sText: string, sField: string): any {
    const aMatches = (aValues || []).filter(o => this.sameText(o.Text, sText));
    // Fuel types are labels, not user-supplied IDs. Legacy lists can repeat a type;
    // choose the lowest valid ID consistently, regardless of API result ordering.
    if (sField === 'Fuel Type' && sText && aMatches.length) {
      const aReferences = aMatches.map(o => this.reference(o));
      aReferences.sort((a, b) => Number(a.Code) - Number(b.Code));
      return aReferences[0];
    }
    if (!sText || aMatches.length !== 1) throw new Error(sField + ' must match one available value.');
    return this.reference(aMatches[0]);
  }

  private async callApi(sComponent: string, sContext: string, oPackets: any): Promise<any> {
    const oResult = await firstValueFrom(this.oRestApiService.getPostApiResponse2(sComponent, sContext, oPackets, this));
    if (!oResult || oResult.Result !== 1) throw new Error(oResult?.ErrorMsg || 'The API request failed.');
    return oResult;
  }

  private readPacket(oResponse: any, sPacket: string, sOperation: string): any {
    const sValue = oResponse?.DataOutPackets?.[sPacket];
    if (typeof sValue !== 'string' || !sValue.trim()) {
      throw new Error(`${sOperation} returned no ${sPacket} data. Restart the API host with the latest build and try again.`);
    }
    try {
      const oValue = JSON.parse(sValue);
      if (!oValue || typeof oValue !== 'object' || Array.isArray(oValue)) throw new Error('Invalid object');
      return oValue;
    } catch {
      throw new Error(`${sOperation} returned invalid ${sPacket} data. Please check the API response.`);
    }
  }

  private async lookup(sConfig: string, sText: string, oParms: any = {}): Promise<any> {
    if (!sText) throw new Error('A value is required for ' + sConfig + '.');
    const oResult = await this.callApi('SYS_COMBO_DIALOGS', 'Get_SearchDataList', {
      SearchSpec: JSON.stringify({ ConfigId: sConfig, ComboDialogMode: 0, UserSearchText: sText,
        UmbrellaSearchText: '', ExcludeRowIds: '', ProcessExcludeRowIds: true, CustomSearchParms: oParms })
    });
    const oConfig = this.readPacket(oResult, 'Get_SearchDataList', sConfig);
    const aMatches = (oConfig.SearchDataResult?.resultDataRows || []).map(o => sConfig === 'SelectDocumentTypeForFuel' ? { ...o, Text: o.DocNo ?? o.Text } : o)
      .filter(o => this.sameText(o.Text, sText));
    // Lookup joins can repeat one entity (for example, one vehicle per trip).
    // Resolve the reference by distinct database ID, not by joined row count.
    const oReferences = new Map<string, any>();
    aMatches.forEach(o => {
      const oReference = this.reference(o);
      oReferences.set(oReference.Code, oReference);
    });
    if (!oReferences.size) throw new Error(`${sConfig}: '${sText}' was not found in the available records.`);
    if (oReferences.size > 1) throw new Error(`${sConfig}: '${sText}' matches multiple database IDs. Please select a unique value.`);
    return oReferences.values().next().value;
  }

  private reference(oValue: any): any {
    if (!oValue?.Code || !Number.isSafeInteger(Number(oValue.Code)) || Number(oValue.Code) <= 0) throw new Error('The selected record has an invalid database ID.');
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
    if (d > today) throw new Error(sField + ' cannot be in the future.');
    return this.localDate(d);
  }
  private showMessage(sText: string, lError = false): void {
    this.sUxMsgHead = sText; this.sUxMsgMode_head = lError ? 'Error' : 'Info';
  }
}
