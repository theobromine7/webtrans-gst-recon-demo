import { Component, OnInit } from '@angular/core';
import { firstValueFrom } from 'rxjs';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';

const aColumns = ['Vehicle', 'Doc No', 'Trip', 'Charge Head', 'Description', 'Amount',
  'Payment Mode', 'Bank Name', 'Transaction Id/Cheque', 'Transaction Date', 'Remarks'];

@Component({
  selector: 'app-expenseupload',
  templateUrl: './expenseupload.component.html',
  styleUrls: ['./expenseupload.component.css']
})
export class ExpenseuploadComponent implements OnInit {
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
    const oLink = document.createElement('a');
    oLink.href = 'assets/Templatefile/Expense_Import_Template_Mig.xlsx';
    oLink.download = 'Expense_Import_Template_Mig.xlsx';
    oLink.click();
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
      if (!Array.isArray(aRows) || !aRows.length) throw new Error('The first worksheet has no expense records.');
      // Preview every returned Excel column, in source order, including extra fields.
      // Keep original values separate from normalized save data and processing status.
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
        if (/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}$/.test(oRow['Transaction Date'])) {
          oRow['Transaction Date'] = oRow['Transaction Date'].slice(0, 10);
        }
        this.oData.push(oRow);
      });
      if (!this.oData.length) throw new Error('The first worksheet has no expense records.');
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
      if (!oSession?.LoginUser?.Code || !oSession?.LoginBranch?.Code || !oSession?.LoginDept?.Code) {
        throw new Error('Select a valid login session, branch and department before uploading.');
      }
      const oPage = await this.callApi('LGT_Expense', 'getEntryPageData', {
        AppVariableNames: '', AppListRefNames: 'PAYMENT_MODE,BILL_RECEIPT_TYPES', EntityRowId: '-1'
      });
      const oDefault = JSON.parse(oPage.DataOutPackets.DataEntity);
      const aModes = JSON.parse(oPage.DataOutPackets.DropdownList).BILL_RECEIPT_TYPES || [];
      for (const oRow of this.oData.filter(o => o.Status === 'Pending')) {
        let lSaveStarted = false;
        try {
          oRow.Status = 'Validating';
          this.showMessage(`Processing record ${oRow['Record']}...`);
          const oEntity = JSON.parse(JSON.stringify(oDefault));
          const oHead = oEntity.expenseHead;
          if (!oHead?.DataState) throw new Error('The API did not return a new expense entity.');
          for (const s of ['Vehicle','Charge Head']) {
            if (!String(oRow[s]).trim()) throw new Error(s + ' is required.');
          }
          const nAmount = Number(oRow.Amount);
          if (!Number.isFinite(nAmount) || nAmount <= 0) throw new Error('Amount must be a positive number.');
          const aMatches = aModes.filter(o => this.sameText(o.Text, oRow['Payment Mode']));
          if (aMatches.length !== 1) throw new Error('Payment Mode must match one available payment mode.');
          oHead.PaymentMode = this.reference(aMatches[0]);
          oHead.Vehicle = await this.lookup('SelectTripExpenseVehicle', oRow.Vehicle);
          oHead.LhsHead = await this.lookup('SelectLhsForTripExpense', oRow['Doc No'], { rtoNo: oHead.Vehicle.Text });
          const oTripResponse = await this.callApi('LGT_Expense', 'getUploadTrip', {
            TripId: oRow.Trip, VehicleRowId: oHead.Vehicle.Code
          });
          oHead.TripHead = this.reference(JSON.parse(oTripResponse.DataOutPackets.TripHead));
          oHead.ChargeHead = await this.lookup('SelectChargehead', oRow['Charge Head']);
          const lBank = !['CASH', 'CREDIT'].includes(String(oHead.PaymentMode.Text).trim().toUpperCase());
          oHead.BankName = lBank ? await this.lookup('SelectCommonBankName', oRow['Bank Name']) : { Code: '-1', Text: '' };
          oHead.TransactionId = lBank ? oRow['Transaction Id/Cheque'] : '';
          if (lBank && !oHead.TransactionId) throw new Error('Transaction Id/Cheque is required.');
          oHead.TransactionDate = lBank ? this.parseDate(oRow['Transaction Date']) : null;
          oHead.Amount = nAmount;
          oHead.Description = oRow.Description;
          oHead.Remark = oRow.Remarks;
          oHead.CreatedDate = this.localDate(new Date());
          oHead.CreatedIP = this.oLocalStorageService.getData('LocalIp') || '';
          oHead.CreatedBy = oSession.LoginUser;
          oHead.CreateBranch = oSession.LoginBranch;
          oHead.Dept = oSession.LoginDept;
          oHead.OpsStatus = { Code: '999539028', Text: 'Open' };
          oHead.ApprovalStatus = { Code: '999539024', Text: 'Initiated' };
          oHead.DataState.DBAction = 0;
          oRow.Status = 'Saving'; lSaveStarted = true;
          const oResponse = await this.callApi('LGT_Expense', 'saveEntityGraph', { DataEntity: JSON.stringify(oEntity) });
          oRow.Status = 'Saved';
          oRow.Message = oResponse.DataOutPackets?.StatusMsg || 'Expense saved.';
          oRow['Saved Row Id'] = oResponse.DataOutPackets?.DocRowId || '';
        } catch (oError) {
          // Even a failure response may follow a committed save; never retry it automatically.
          oRow.Status = lSaveStarted ? 'Check save result' : 'Invalid';
          oRow.Message = (oError.message || String(oError)) + (lSaveStarted ? ' Verify the expense list before importing this row again.' : '');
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

  private async callApi(sComponent: string, sContext: string, oPackets: any): Promise<any> {
    const oResult = await firstValueFrom(this.oRestApiService.getPostApiResponse2(sComponent, sContext, oPackets, this));
    if (!oResult || oResult.Result !== 1) throw new Error(oResult?.ErrorMsg || 'The API request failed.');
    return oResult;
  }

  private async lookup(sConfig: string, sText: string, oParms: any = {}): Promise<any> {
    if (!sText) throw new Error('A value is required for ' + sConfig + '.');
    const oResult = await this.callApi('SYS_COMBO_DIALOGS', 'Get_SearchDataList', {
      SearchSpec: JSON.stringify({ ConfigId: sConfig, ComboDialogMode: 0, UserSearchText: sText,
        UmbrellaSearchText: '', ExcludeRowIds: '', ProcessExcludeRowIds: true, CustomSearchParms: oParms })
    });
    const oConfig = JSON.parse(oResult.DataOutPackets.Get_SearchDataList);
    const aMatches = (oConfig.SearchDataResult?.resultDataRows || []).filter(o => this.sameText(o.Text, sText));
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
    if (!oValue.Code || Number(oValue.Code) <= 0) throw new Error('The selected record has an invalid database ID.');
    return { Code: String(oValue.Code), Text: oValue.Text };
  }
  private sameText(a: any, b: any): boolean {
    return String(a ?? '').trim().toLowerCase() === String(b ?? '').trim().toLowerCase();
  }
  private localDate(d: Date): string {
    return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
  }
  parseDate(sValue: string): string {
    const aIso = /^(\d{4})-(\d{2})-(\d{2})$/.exec(sValue);
    const aDay = /^(\d{2})[-/](\d{2})[-/](\d{4})$/.exec(sValue);
    if (!aIso && !aDay) throw new Error('Transaction Date must be an Excel date, DD-MM-YYYY or YYYY-MM-DD.');
    const [y, m, day] = aIso ? [+aIso[1], +aIso[2], +aIso[3]] : [+aDay[3], +aDay[2], +aDay[1]];
    const d = new Date(y, m - 1, day);
    if (d.getFullYear() !== y || d.getMonth() !== m - 1 || d.getDate() !== day) throw new Error('Invalid Transaction Date.');
    const today = new Date();
    const fyStart = new Date(today.getMonth() >= 3 ? today.getFullYear() : today.getFullYear() - 1, 3, 1);
    if (d > today || d < fyStart) throw new Error('Transaction Date must be in the current financial year and not in the future.');
    return this.localDate(d);
  }
  private showMessage(sText: string, lError = false): void {
    this.sUxMsgHead = sText; this.sUxMsgMode_head = lError ? 'Error' : 'Info';
  }
}
