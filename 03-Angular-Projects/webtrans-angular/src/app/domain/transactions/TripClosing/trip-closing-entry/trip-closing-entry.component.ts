import {
  Component,
  ElementRef,
  Input,
  OnInit,
  QueryList,
  Renderer2,
  ViewChildren,
} from '@angular/core';
import { Router, ActivatedRoute } from '@angular/router';
import { RestApiService } from 'src/app/framework/core/restapi.service';
import { RafaiOrmWrapper } from 'src/app/framework/core/rafaiormwrapper-service';
import { ComboDialogService } from 'src/app/framework/dialogs/combo-dialog.service';
import {
  SearchDataSpec,
  SearchDataMode,
} from 'src/app/framework/dialogs/combo-dialog-model';
import { ManageClientData } from 'src/app/framework/core/manageclientdata.service';
import { LocalStorageService } from 'src/app/framework/core/localstorage.service';
import {
  LogisticSessionData,
  MsgType,
} from 'src/app/framework/core/core-models';
import { ChangeDetectorRef } from '@angular/core';
import { buildLegacyUrl } from '../../../../framework/core/legacy-navigation.utils';
import { RafaiMimetypeHandlar } from 'src/app/framework/core/rafaiMimeTypeHandlar-service';

interface AdvanceVM {
  /* routing */
  Source: 'LHS' | 'FIRSTMILE' | 'DRS';
  SourceIndex: number;
  RowId: number;

  /* money */
  Amount: number;

  /* payment */
  PayMode: any;
  PayDate: any;
  ParentRowId: number;
  PayableAtBranch: any;
  BankName: any;
  ChequeOrTransactionId: string;
  ChequeOrTransactionDate: any;

  /* document */
  DocType: any;
  DocNo: any;
  DataState: any;

  /* misc */
  Remarks: string;
  Exclude: boolean;
  IsExcluded?: boolean;

  /* reference to real ORM entity */
  __ref: any;
}

interface TripDocumentVM {
  RowId: number;
  DocType: 'LHS' | 'DRS';
  DocId: string;
  CreatedDate: any;
  Date: string;
  Description: string;
  TouchingBranches: string;
  Amount: number;
  Exclude: boolean;

  // optional helpers
  _sourceRef?: any; // original object
  _autoExcludedByDate?: boolean;
}

let ManageMsgPanel: any = {};
ManageMsgPanel = {
  showScreenMessage: function (
    sMsgType: string,
    sMsg: string,
    page: string,
  ): void {
    if (page === 'advance') {
      oGbThis.sUxMsgMode_Advance = sMsgType;
      oGbThis.sUxMsgAdvance = sMsg;
    } else if (page === 'emptyrun') {
      oGbThis.sUxMsgMode_EmptyRun = sMsgType;
      oGbThis.sUxMsgEmptyRun = sMsg;
    } else {
      oGbThis.sUxMsgMode_head = sMsgType;
      oGbThis.sUxMsgHead = sMsg;
    }
  },
};

let oGbThis: any = null;
let sGbEntityRowId: string = '';
let sGbLegacySessionId: string = '';
declare var kendo: any;

@Component({
  selector: 'app-trip-closing-entry',
  templateUrl: './trip-closing-entry.component.html',
  styleUrls: ['./trip-closing-entry.component.css'],
})
export class TripClosingentryComponent implements OnInit {
  LhsAdvEditIndex: any;
  FmAdvEditIndex: any;
  DownloadTemplatefile() {
    const sFilePath = 'assets/Templatefile/Trip_Closing_Fastag_Upload_Template.xlsx';
    const sFileName = 'Trip_Closing_Fastag_Upload_Template.xlsx';
    oGbThis.oRafaiMimetypeHandlar.DownloadTemplatefile(sFilePath, sFileName);
  }
  
  sUxMsgMode_Advance: string = '';
  sUxMsgMode_head: string = '';
  sUxMsgMode_EmptyRun: string = '';
  sUxMsgAdvance: string = '';
  sUxMsgHead: string = '';
  sUxMsgEmptyRun: string = '';
   
  onClickBackToTollTaxDetailViewList($event: any) {
    throw new Error('Method not implemented.');
  }

  onExcludeToggle(_t502: any) {
    throw new Error('Method not implemented.');
  }

  private parseExcelReaderResult(oResult: any): any[] {
    if (!oResult) {
      return [];
    }

    if (Array.isArray(oResult)) {
      return oResult;
    }

    if (typeof oResult === 'string') {
      const oParsedResult = JSON.parse(oResult);
      return Array.isArray(oParsedResult) ? oParsedResult : [oParsedResult];
    }

    if (oResult && typeof oResult === 'object' && Array.isArray(oResult.data)) {
      return oResult.data;
    }

    if (oResult && typeof oResult === 'object') {
      return [oResult];
    }

    return [];
  }

  private normalizeExcelHeader(sHeader: string): string {
    return (sHeader || '')
      .toString()
      .trim()
      .replace(/\*/g, '')
      .replace(/\s+/g, '')
      .replace(/[\/_-]/g, '')
      .toLowerCase();
  }

  private cleanExcelValue(oValue: any): any {
    return typeof oValue === 'string' ? oValue.trim() : oValue;
  }

  private isBlankExcelRow(oRow: any): boolean {
    return !Object.values(oRow || {}).some(
      (oValue: any) => oValue !== null && oValue !== undefined && oValue !== '',
    );
  }

  onTollTaxFileSelected(event: any) {
    const file: File = event.target.files[0];

    if (!file) {
      return;
    }

    oGbThis.oRafaiMimetypeHandlar
      .readExcelFile(event)
      .then((sExcelResult: string) => {
        let aParsedRows: any[] = [];

        try {
          aParsedRows = oGbThis.parseExcelReaderResult(sExcelResult);
        } catch (oError) {
          console.error('Failed to parse Fastag Excel JSON:', oError);
          ManageMsgPanel.showScreenMessage(
            MsgType.Error,
            'Invalid Fastag Excel format.',
            'head',
          );
          return;
        }

        const aFastagRows = aParsedRows
          .map((oRow: any) => oGbThis.mapFastagExcelRow(oRow))
          .filter((oRow: any) => !oGbThis.isBlankExcelRow(oRow));

        if (!aFastagRows.length) {
          ManageMsgPanel.showScreenMessage(
            MsgType.Error,
            'Fastag Excel file does not contain any data rows.',
            'head',
          );
          return;
        }

        oGbThis.Jsondata = aFastagRows;
        oGbThis.processFastagExcelRows(aFastagRows);

        const oFileInput = document.getElementById('upload') as HTMLInputElement;
        if (oFileInput) {
          oFileInput.value = '';
        }
      })
      .catch((oError) => {
        console.error('Error reading Fastag Excel file:', oError);
        ManageMsgPanel.showScreenMessage(
          MsgType.Error,
          'Failed to read Fastag Excel file.',
          'head',
        );
      });
  }

  private mapFastagExcelRow(oRow: any): any {
    const oMappedRow: any = {
      TripRowId: oGbThis.oDataEntity?.TripDetail?.RowId ?? sGbEntityRowId,
    };

    Object.keys(oRow || {}).forEach((sHeader: string) => {
      const oValue = oGbThis.cleanExcelValue(oRow[sHeader]);

      switch (oGbThis.normalizeExcelHeader(sHeader)) {
        case 'amount':
        case 'totalamount':
          oMappedRow.Amount = oValue;
          break;
        case 'place':
        case 'tollname':
          oMappedRow.Place = oValue;
          break;
        case 'lhs':
          oMappedRow.Lhs = oValue;
          break;
        case 'vehicle':
        case 'vehicleno':
          oMappedRow.Vehicle = oValue;
          break;
        case 'trip':
        case 'tripid':
          oMappedRow.Trip = oValue;
          break;
        case 'documenttype':
        case 'doctype':
          oMappedRow.DocType = oValue;
          break;
        case 'documentnumber':
        case 'docno':
          oMappedRow.DocNo = oValue;
          break;
        case 'date':
        case 'fastagdate':
          oMappedRow.Date = oValue;
          break;
        case 'referenceno':
        case 'refno':
          oMappedRow.ReferenceNo = oValue;
          break;
        case 'remarks':
        case 'remark':
          oMappedRow.Remarks = oValue;
          break;
        default:
          oMappedRow[sHeader.trim()] = oValue;
          break;
      }
    });

    return oMappedRow;
  }

  private processFastagExcelRows(aFastagRows: any[]): void {
    const sEntityRowId = (
      oGbThis.oDataEntity?.TripDetail?.RowId ?? sGbEntityRowId ?? ''
    ).toString();

    const oDataInPackets = {
      JsonData: JSON.stringify(aFastagRows),
      ImportType: 'FASTAG',
      EntityRowId: sEntityRowId,
    };

    oGbThis.oRestApiService.getPostApiResponse(
      'LGT_TRIP',
      'ExcelImport',
      oDataInPackets,
      true,
      (oApiResponse: any) => {
        if (oApiResponse?.Result < 0) {
          ManageMsgPanel.showScreenMessage(
            MsgType.Error,
            oApiResponse?.ErrorMsg || 'Fastag Excel import failed.',
            'head',
          );
          return;
        }

        let aImportedFastagRows: any[] = [];
        try {
          aImportedFastagRows = JSON.parse(
            oApiResponse?.DataOutPackets?.ResultData || '[]',
          );
        } catch (oError) {
          console.error('Failed to parse Fastag import response:', oError);
        }

        if (!aImportedFastagRows.length) {
          ManageMsgPanel.showScreenMessage(
            MsgType.Info,
            'Fastag Excel file read successfully.',
            'head',
          );
          return;
        }

        const aImportedRowsWithSourceRemarks = aImportedFastagRows.map(
          (oImportedRow: any, nIndex: number) => {
            const oSourceRow = aFastagRows[nIndex] || {};
            const sResponseRemarks = oGbThis.getImportedFastagValue(
              oImportedRow,
              ['remarks', 'remark', 'remarktext', 'remarkdescription'],
            );

            return {
              ...oSourceRow,
              ...oImportedRow,
              Remarks:
                sResponseRemarks ??
                oSourceRow.Remarks ??
                oSourceRow.Remark ??
                '',
            };
          },
        );

        const aFastagEntities = oGbThis.buildImportedFastagEntities(
          aImportedRowsWithSourceRemarks,
        );

        if (!aFastagEntities.length) {
          ManageMsgPanel.showScreenMessage(
            MsgType.Info,
            'Fastag Excel file read successfully.',
            'head',
          );
          return;
        }

        if (
          !confirm(
            `Fastag Excel file contains ${aFastagEntities.length} record(s). Do you want to upload and save them?`,
          )
        ) {
          ManageMsgPanel.showScreenMessage(
            MsgType.Info,
            'Fastag Excel upload cancelled.',
            'head',
          );
          return;
        }

        oGbThis.saveImportedFastagEntities(aFastagEntities);
      },
    );
  }

  private saveImportedFastagEntities(
    aFastagEntities: any[],
    nIndex: number = 0,
  ): void {
    if (nIndex >= aFastagEntities.length) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Info,
        'Fastag Excel data saved successfully.',
        'head',
      );
      oGbThis.getTripClosingPageData();
      return;
    }

    const oDataInPackets = {
      DataEntity: JSON.stringify(aFastagEntities[nIndex]),
    };

    oGbThis.oRestApiService.getPostApiResponse(
      'LGT_TOLL',
      'saveEntityGraph',
      oDataInPackets,
      true,
      (oApiResponse: any) => {
        if (oApiResponse?.Result < 0) {
          ManageMsgPanel.showScreenMessage(
            MsgType.Error,
            oApiResponse?.ErrorMsg ||
              `Fastag Excel save failed at row ${nIndex + 1}.`,
            'head',
          );
          return;
        }

        oGbThis.saveImportedFastagEntities(aFastagEntities, nIndex + 1);
      },
    );
  }

  private buildImportedFastagEntities(aImportedFastagRows: any[]): any[] {
    return (aImportedFastagRows || []).map((oRecord: any) =>
      oGbThis.buildImportedFastagEntity(oRecord),
    );
  }

  private getImportedFastagValue(oRecord: any, aAliases: string[]): any {
    const oMatchedKey = Object.keys(oRecord || {}).find((sKey: string) =>
      aAliases.includes(oGbThis.normalizeExcelHeader(sKey)),
    );
    return oMatchedKey ? oRecord[oMatchedKey] : undefined;
  }

  private buildImportedFastagEntity(oRecord: any): any {
    const sDocTypeText = oRecord.DocType_Text ?? oRecord.DocType ?? '';
    const sDocNoCode = oRecord.DocNo_Code ?? '-1';
    const oNewFastag = JSON.parse(
      JSON.stringify(
        oGbThis.TollTaxDetailEmptyRecord || oGbThis.FastagEmptyRecord || {},
      ),
    );

    const sImportedRemarks =
      oGbThis.getImportedFastagValue(oRecord, [
        'remarks',
        'remark',
        'remarktext',
        'remarkdescription',
      ]) ?? '';

    Object.assign(oNewFastag, {
      RowId: 0,
      ParentRowId: oGbThis.oDataEntity?.TripDetail?.RowId ?? sGbEntityRowId,
      CreateUser:
        oGbThis.oLogisticSessionData?.LoginUser?.Code ??
        oNewFastag.CreateUser,
      CreateDate: new Date(),
      Amount: Number(oRecord.Amount ?? 0),
      FastagDate: oRecord.Date ?? oRecord.FastagDate ?? '',
      ReferenceNo: oRecord.ReferenceNo ?? '',
      // LGT_TOLL persists the singular field. Keep both names because Trip
      // Closing list responses use both legacy shapes.
      Remark: sImportedRemarks,
      Remarks: sImportedRemarks,
      Place: {
        Code: oRecord.Place_Code ?? '-1',
        Text: oRecord.Place_Text ?? oRecord.Place ?? '',
      },
      Vehicle2VehicleMaster: {
        Code:
          oRecord.Vehicle_Code ??
          oGbThis.oDataEntity?.TripDetail?.VehicleNo?.Code ??
          '-1',
        Text:
          oRecord.Vehicle_Text ??
          oRecord.Vehicle ??
          oGbThis.oDataEntity?.TripDetail?.VehicleNo?.Text ??
          '',
      },
      TripId2TripHead: {
        Code:
          oRecord.Trip_Code ??
          oGbThis.oDataEntity?.TripDetail?.RowId ??
          '-1',
        Text:
          oRecord.Trip_Text ??
          oGbThis.oDataEntity?.TripDetail?.TripId ??
          '',
      },
      LhsId2LhsHead: {
        Code:
          oGbThis.normalizeDocTypeKey(sDocTypeText) === 'LHS'
            ? sDocNoCode
            : oRecord.Lhs_Code ?? '-1',
        Text:
          oGbThis.normalizeDocTypeKey(sDocTypeText) === 'LHS'
            ? oRecord.DocNo_Text ?? oRecord.DocNo ?? ''
            : oRecord.Lhs_Text ?? oRecord.Lhs ?? '',
      },
      DocType: {
        Code: oGbThis.getDocumentTypeCodeByText(
          sDocTypeText,
          oRecord.DocType_Code ?? '-1',
        ),
        Text: sDocTypeText,
      },
      DocNo: {
        Code: sDocNoCode,
        Text: oRecord.DocNo_Text ?? oRecord.DocNo ?? '',
      },
    });

    oNewFastag.DataState = oNewFastag.DataState || {};
    oNewFastag.DataState.DBAction = 0;
    return oNewFastag;
  }

  private getDocumentTypeCodeByText(sDocTypeText: any, oFallbackCode: any = '-1'): any {
    const sDocTypeKey = oGbThis.normalizeDocTypeKey(sDocTypeText);
    const oMatchedDocType = (oGbThis.oAppDataLists?.DOCUMENT_TYPE || []).find(
      (oOption: any) =>
        oGbThis.normalizeDocTypeKey(oOption?.Text) === sDocTypeKey,
    );

    return oMatchedDocType?.Code ?? oFallbackCode;
  }

  modalMsg: any;

  addFuelRecord(rec: any) {
    if (!oGbThis.guardTripChildMutation('Fuel')) {
      return;
    }

    if (!oGbThis.oDataEntity.Diesels) {
      oGbThis.oDataEntity.Diesels = [];
    }

    // If rec already has RowId (editing existing record), replace it
    if (rec.RowId && rec.RowId > 0) {
      const index = oGbThis.oDataEntity.Diesels.findIndex(
        (x) => x.RowId === rec.RowId,
      );
      if (index !== -1) {
        oGbThis.oDataEntity.Diesels[index] = rec;
        console.log('Updated existing Toll Tax record.');
      } else {
        oGbThis.oDataEntity.Diesels.push(rec);
        console.log('Added new Toll Tax record.');
      }
    } else {
      // New entry being added (modal usually sends RowId = -1 or undefined)
      // temporary unique ID until main page saves
      oGbThis.oDataEntity.Diesels.push(rec);
      console.log('Added new Toll Tax record.');
    }

    console.log('Updated TollTaxDetails list:', oGbThis.oDataEntity.Diesels);
    oGbThis.refreshTripTabGridRows();
  }
  editingTolltaxDetail: number;
  processLhsEnableDisableDataMatrix(arg0: string): string | boolean {
    return false;
  }
  openExpenseModal() {
    oGbThis.openexpenseModal();
  }
  addExpenseRecord(rec: any) {
    if (!oGbThis.guardTripChildMutation('Expense')) {
      return;
    }

    if (!oGbThis.oDataEntity.ExpenseDetails) {
      oGbThis.oDataEntity.ExpenseDetails = [];
    }

    // If rec already has RowId (editing existing record), replace it
    if (rec.RowId && rec.RowId > 0) {
      const index = oGbThis.oDataEntity.ExpenseDetails.findIndex(
        (x) => x.RowId === rec.RowId,
      );
      if (index !== -1) {
        oGbThis.oDataEntity.ExpenseDetails[index] = rec;
        console.log('Updated existing Toll Tax record.');
      } else {
        oGbThis.oDataEntity.ExpenseDetails.push(rec);
        console.log('Added new Toll Tax record.');
      }
    } else {
      // New entry being added (modal usually sends RowId = -1 or undefined)
      // temporary unique ID until main page saves
      oGbThis.oDataEntity.ExpenseDetails.push(rec);
      //oGbThis.oDataEntity.TripClosingChargeDTODetails.push(rec);
      console.log('Added new Toll Tax record.');
    }

    console.log(
      'Updated TollTaxDetails list:',
      oGbThis.oDataEntity.ExpenseDetails,
    );
    oGbThis.refreshTripTabGridRows();
  }
  editExpense(record: any, rowId: string) {
    // 👉 ADDITIONAL CHARGE → redirect to edit page
    // if (record.RecordType === 'ADDITIONAL') {

    //   // you said you'll give the path, so keeping it generic
    //   let sRoutePath: string = "AdditionalEntry";
    // // let sRoutePath: string = "PreCntrEntry";
    // this.oRouter.navigateByUrl('/poc', { skipLocationChange: true }).then(() => {
    //   this.oRouter.navigate(
    //     [sRoutePath], {
    //     queryParams:
    //       { LegacySessionId: sGbLegacySessionId, EntityRowId: rowId },
    //     queryParamsHandling: null
    //   }

    //   );
    // });

    //   return; // ⛔ stop further execution
    // }

    // 👉 TRIP EXPENSE → open modal (existing behavior)
    oGbThis.tripId = oGbThis.oDataEntity.TripDetail.RowId;
    oGbThis.entityRowId = rowId.toString();
    oGbThis.triptext = oGbThis.oDataEntity.TripDetail.TripId;
    oGbThis.legacySessionId = sGbLegacySessionId;

    oGbThis.showExpenseModal = true;
  }

  deleteExpense(index: number) {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(
      index,
      oGbThis.oDataEntity.ExpenseDetails,
    );
    oGbThis.refreshTripTabGridRows();
    oGbThis.persistTripDetailChanges('Expense');
    //oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(index,oGbThis.oDataEntity.TripClosingChargeDTODetails)
  }
  closeExpenseModal() {
    oGbThis.closeexpenseModal();
  }
  onDocTypeChange(event: any) {
    oGbThis.ensureAdvanceRecordObjects();
    const selectedCode = event.target.value;

    const selected = (oGbThis.oAppDataLists.DOCUMENT_TYPE || []).find(
      (x) => x.Code?.toString() === selectedCode?.toString(),
    );

    if (selected) {
      oGbThis.advanceRecord.DocType.Code = selected.Code;
      oGbThis.advanceRecord.DocType.Text = selected.Text; // store text
    } else {
      oGbThis.advanceRecord.DocType.Code = '-1';
      oGbThis.advanceRecord.DocType.Text = '';
      oGbThis.advanceRecord.DocNo = { Code: '-1', Text: '' };
    }
  }
  deleteFastag(index: number) {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(
      index,
      oGbThis.oDataEntity.TollTaxDetails,
    );
    oGbThis.refreshTripTabGridRows();
    oGbThis.persistTripDetailChanges('Fastag');
  }
  TotalAdvance: any;
  editingEmptyRunIndex: number;
  editingTollTaxIndex: number;
  editingDieselIndex: number;

  collectExcludedRowIds(list: any[]): string[] {
    if (!Array.isArray(list)) return [];

    return list
      .filter((x) => x && (x.Exclude === true || x.IsExcluded === true))
      .map((x) => oGbThis.getRecordRowId(x))
      .filter((sRowId) => !!sRowId);
  }

  private getRecordRowId(oRecord: any): string {
    const oRowId =
      oRecord?.RowId ??
      oRecord?.row_id ??
      oRecord?.RowID ??
      oRecord?.Code ??
      '';
    return oRowId === null || oRowId === undefined ? '' : String(oRowId);
  }

  private applySavedExclusionState(oExclusions: any): void {
    const applyToRows = (aRows: any[], aExcludedIds: any[]): void => {
      const oExcludedIds = new Set((aExcludedIds || []).map(String));
      (aRows || []).forEach((oRow: any) => {
        const lExcluded = oExcludedIds.has(oGbThis.getRecordRowId(oRow));
        oRow.Exclude = lExcluded;
        oRow.IsExcluded = lExcluded;
      });
    };

    applyToRows(oGbThis.oDataEntity?.lhsheadList, oExclusions?.LhsHead);
    applyToRows(oGbThis.oDataEntity?.drsheadList, oExclusions?.DrsHead);
    applyToRows(oGbThis.oDataEntity?.TollTaxDetails, oExclusions?.Toll);
    applyToRows(oGbThis.oDataEntity?.Diesels, oExclusions?.Fuel);
    applyToRows(oGbThis.oDataEntity?.EmptyRuns, oExclusions?.EmptyRun);
    applyToRows(oGbThis.oDataEntity?.ExpenseDetails, oExclusions?.TripExpenses);
    applyToRows(
      [
        ...(oGbThis.oDataEntity?.LhsAdvances || []),
        ...(oGbThis.oDataEntity?.FirstMileCharges || []),
        ...(oGbThis.oDataEntity?.DrsCharges || []),
      ],
      oExclusions?.Advance,
    );
  }

  private isExcludedFromTripTotal(rec: any): boolean {
    return rec?.Exclude === true || rec?.IsExcluded === true || rec?.__ref?.Exclude === true || rec?.__ref?.IsExcluded === true;
  }

  private markRecordAsUpdated(rec: any): void {
    if (rec?.DataState) {
      oGbThis.oRafaiOrmWrapper.markDataRecordAsUpdated(rec);
    }
  }

  isRecordExcluded(rec: any): boolean {
    return this.isExcludedFromTripTotal(rec);
  }

  isDocumentAutoExcluded(rec: any): boolean {
    return rec?._autoExcludedByDate === true || rec?._sourceRef?._autoExcludedByDate === true;
  }

  areAllDocumentsExcluded(): boolean {
    const aDocuments = [
      ...oGbThis.getActiveRows(oGbThis.oDataEntity?.lhsheadList),
      ...oGbThis.getActiveRows(oGbThis.oDataEntity?.drsheadList),
    ];
    return aDocuments.length > 0 && aDocuments.every((oDocument: any) => oGbThis.isRecordExcluded(oDocument));
  }

  setAllDocumentsExcluded(lExclude: boolean): void {
    if (oGbThis.isTripClosedForEntry()) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        'Trip is closed. Existing trip details cannot be modified.',
        'head',
      );
      return;
    }

    const aDocuments = [
      ...oGbThis.getActiveRows(oGbThis.oDataEntity?.lhsheadList),
      ...oGbThis.getActiveRows(oGbThis.oDataEntity?.drsheadList),
    ];
    aDocuments.forEach((oDocument: any) => {
      if (!lExclude && oGbThis.isDocumentAutoExcluded(oDocument)) {
        return;
      }
      oDocument.Exclude = lExclude;
      oDocument.IsExcluded = lExclude;
      oGbThis.markRecordAsUpdated(oDocument);
    });

    oGbThis.buildUnionList();
    oGbThis.oChangeDetectorRef.detectChanges();

    if (aDocuments.length > 0) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Info,
        `All documents ${lExclude ? 'excluded' : 'included'}. Click Save to apply the change.`,
        'head',
      );
    }
  }

  setRecordExcluded(rec: any, lIsExcluded: boolean): void {
    if (!rec) {
      return;
    }

    if (oGbThis.isDocumentAutoExcluded(rec)) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Info,
        'This document is outside the selected date range and must remain excluded.',
        'head',
      );
      return;
    }

    rec.Exclude = lIsExcluded;
    rec.IsExcluded = lIsExcluded;
    oGbThis.markRecordAsUpdated(rec);

    if (rec.__ref) {
      rec.__ref.Exclude = lIsExcluded;
      rec.__ref.IsExcluded = lIsExcluded;
      oGbThis.markRecordAsUpdated(rec.__ref);
    }

    if (rec._sourceRef) {
      rec._sourceRef.Exclude = lIsExcluded;
      rec._sourceRef.IsExcluded = lIsExcluded;
      oGbThis.markRecordAsUpdated(rec._sourceRef);
    }

    if (rec._sourceRef && ['LHS', 'DRS'].includes((rec.DocType || '').toString().toUpperCase())) {
      oGbThis.buildUnionList();
    }

    // Exclusions are deliberately staged on the Trip Closing entity and are
    // persisted only by the page-level Save button. Saving here caused the
    // returned entity to rebuild the grid and reset the checkbox immediately.
    ManageMsgPanel.showScreenMessage(
      MsgType.Info,
      'Exclusion updated. Click Save to apply the change.',
      'head',
    );
  }

  closetrip(event: any) {
    oGbThis.oDataEntity.TripDetail.IsFinalClose = event.target.checked;
    oGbThis.markRecordAsUpdated(oGbThis.oDataEntity.TripDetail);
    if (oGbThis.oDataEntity.TripDetail.IsFinalClose == true) {
      oGbThis.BuildUIParameterList();
    }
  }
  ExcLhsList: string[] = [];
  ExcDrsList: string[] = [];
  AllLhsList: string[] = [];
  AllDrsList: string[] = [];
  ExcTollList: string[] = [];
  ExcFuelList: string[] = [];
  ExcTripAdvanceList: string[] = [];
  ExcEmptyRunList: string[] = [];
  ExcTripExpenses: string[] = [];

  BuildUIParameterList() {
    const e = oGbThis.oDataEntity;
    const aAdvanceRecords = [
      ...(e.LhsAdvances || []),
      ...(e.FirstMileCharges || []),
      ...(e.DrsCharges || []),
    ];

    oGbThis.ExcLhsList = oGbThis.collectExcludedRowIds(e.lhsheadList);
    oGbThis.AllLhsList = (e.lhsheadList || [])
      .map((x: any) => oGbThis.getRecordRowId(x))
      .filter((x: string) => !!x);
    oGbThis.ExcTripAdvanceList = oGbThis.collectExcludedRowIds(aAdvanceRecords);

    oGbThis.ExcTollList = oGbThis.collectExcludedRowIds(e.TollTaxDetails);

    oGbThis.ExcFuelList = oGbThis.collectExcludedRowIds(e.Diesels);

    oGbThis.ExcEmptyRunList = oGbThis.collectExcludedRowIds(e.EmptyRuns);

    oGbThis.ExcDrsList = oGbThis.collectExcludedRowIds(e.drsheadList);
    oGbThis.AllDrsList = (e.drsheadList || [])
      .map((x: any) => oGbThis.getRecordRowId(x))
      .filter((x: string) => !!x);

    oGbThis.ExcTripExpenses = oGbThis.collectExcludedRowIds(e.ExpenseDetails);

    console.log('Excluded LHS:', oGbThis.ExcLhsList);
    console.log('Excluded Advances:', oGbThis.ExcTripAdvanceList);
    console.log('Excluded Toll:', oGbThis.ExcTollList);
    console.log('Excluded Fuel:', oGbThis.ExcFuelList);
    console.log('Excluded EmptyRuns:', oGbThis.ExcEmptyRunList);
    console.log('Excluded DRS:', oGbThis.ExcDrsList);
    console.log('Excluded TripExpenses:', oGbThis.ExcTripExpenses);
  }

  calculateTotalAdvance() {
    if (!oGbThis.oDataEntity?.Advances) return 0;

    return oGbThis.oDataEntity.Advances.reduce((sum, rec) => {
      // Skip if deleted in UI via Rafai ORM Wrapper flag
      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(rec)) return sum;
      if (oGbThis.isExcludedFromTripTotal(rec)) return sum;

      return sum + (Number(rec.Amount) || 0);
    }, 0);
  }
  calculateTotalTripExpenses(): any {
    if (!oGbThis.oDataEntity?.ExpenseDetails) return 0;

    return oGbThis.oDataEntity.ExpenseDetails.reduce((sum, rec) => {
      // Skip if deleted in UI via Rafai ORM Wrapper flag
      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(rec)) return sum;
      if (oGbThis.isExcludedFromTripTotal(rec)) return sum;

      return sum + (Number(rec.Amount) || 0);
    }, 0);
  }

  private getPaymentModeTextFromRecord(rec: any): string {
    const oPaymentMode =
      rec?.PaymentMethod ??
      rec?.PaymentMode ??
      rec?.PayMode ??
      rec?.payment_method2app_elm ??
      rec?.payment_mode2app_elm;

    if (typeof oPaymentMode === 'string' || typeof oPaymentMode === 'number') {
      const sPaymentModeCode = oPaymentMode.toString();
      const oMatchedPaymentMode = (oGbThis.oAppDataLists?.PAYMENT_MODE || []).find(
        (oOption: any) => String(oOption.Code) === sPaymentModeCode,
      );

      return (oMatchedPaymentMode?.Text || sPaymentModeCode || '').toString().trim().toUpperCase();
    }

    const sPaymentModeText = (
      oPaymentMode?.Text ??
      rec?.PaymentMethod_Text ??
      rec?.PaymentMode_Text ??
      rec?.PayMode_Text ??
      ''
    ).toString().trim();

    if (sPaymentModeText) {
      return sPaymentModeText.toUpperCase();
    }

    const sPaymentModeCode = (
      oPaymentMode?.Code ??
      rec?.PaymentMethod_Code ??
      rec?.PaymentMode_Code ??
      rec?.PayMode_Code ??
      ''
    ).toString();

    const oMatchedPaymentMode = (oGbThis.oAppDataLists?.BILL_RECEIPT_TYPES || []).find(
      (oOption: any) => String(oOption.Code) === sPaymentModeCode,
    );

    return (oMatchedPaymentMode?.Text || '').toString().trim().toUpperCase();
  }

  private isCashPaymentRecord(rec: any): boolean {
    return oGbThis.getPaymentModeTextFromRecord(rec) === 'CASH';
  }

  calculateTotalEmptyRun() {
    if (!this.oDataEntity?.EmptyRuns) return 0;
    return this.oDataEntity.EmptyRuns.reduce((sum, rec) => {
      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(rec)) return sum;
      if (oGbThis.isExcludedFromTripTotal(rec)) return sum;
      return sum + (Number(rec.Km) || 0);
    }, 0);
  }
  calculateTotalDieselGiven() {
    if (!this.oDataEntity?.Diesels) return 0;
    return this.oDataEntity.Diesels.reduce((sum, rec) => {
      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(rec)) return sum;
      if (oGbThis.isExcludedFromTripTotal(rec)) return sum;
      return sum + (Number(rec.Liter) || 0);
    }, 0);
  }
  calculateTotalDieselConsumed() {
    if (!oGbThis.oDataEntity?.Diesels) return 0;
    return oGbThis.oDataEntity.Diesels.reduce((sum, rec) => {
      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(rec)) return sum;
      if (oGbThis.isExcludedFromTripTotal(rec)) return sum;
      return sum + (Number(rec.TotalAmount) || 0);
    }, 0);
  }

  calculateTotalCashDieselConsumed() {
    if (!oGbThis.oDataEntity?.Diesels) return 0;
    return oGbThis.oDataEntity.Diesels.reduce((sum, rec) => {
      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(rec)) return sum;
      if (oGbThis.isExcludedFromTripTotal(rec)) return sum;
      if (!oGbThis.isCashPaymentRecord(rec)) return sum;
      return sum + (Number(rec.TotalAmount) || 0);
    }, 0);
  }

  calculateTotalFastag() {
    if (!this.oDataEntity?.TollTaxDetails) return 0;
    return this.oDataEntity.TollTaxDetails.reduce((sum, rec) => {
      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(rec)) return sum;
      if (oGbThis.isExcludedFromTripTotal(rec)) return sum;
      return sum + (Number(rec.Amount) || 0);
    }, 0);
  }

  calculateTotalCashFastag() {
    if (!this.oDataEntity?.TollTaxDetails) return 0;
    return this.oDataEntity.TollTaxDetails.reduce((sum, rec) => {
      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(rec)) return sum;
      if (oGbThis.isExcludedFromTripTotal(rec)) return sum;
      if (!oGbThis.isCashPaymentRecord(rec)) return sum;
      return sum + (Number(rec.Amount) || 0);
    }, 0);
  }

  calculateTotalCashTripExpenses(): any {
    if (!oGbThis.oDataEntity?.ExpenseDetails) return 0;

    return oGbThis.oDataEntity.ExpenseDetails.reduce((sum, rec) => {
      if (oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(rec)) return sum;
      if (oGbThis.isExcludedFromTripTotal(rec)) return sum;
      if (!oGbThis.isCashPaymentRecord(rec)) return sum;

      return sum + (Number(rec.Amount) || 0);
    }, 0);
  }

  calculateTotalCashTripSettlementExpenses() {
    return (
      Number(oGbThis.calculateTotalCashDieselConsumed()) +
      Number(oGbThis.calculateTotalCashFastag()) +
      Number(oGbThis.calculateTotalCashTripExpenses())
    );
  }

  calculateOtherDieselConsumed() {
    return Math.max(
      Number(oGbThis.calculateTotalDieselConsumed()) -
      Number(oGbThis.calculateTotalCashDieselConsumed()),
      0,
    );
  }

  calculateOtherFastag() {
    return Math.max(
      Number(oGbThis.calculateTotalFastag()) -
      Number(oGbThis.calculateTotalCashFastag()),
      0,
    );
  }

  calculateOtherTripExpenses() {
    return Math.max(
      Number(oGbThis.calculateTotalTripExpenses()) -
      Number(oGbThis.calculateTotalCashTripExpenses()),
      0,
    );
  }

  calculateTotalTripAmount() {
    return (
      Number(oGbThis.calculateTotalAdvance()) +
      Number(oGbThis.calculateTotalDieselConsumed()) +
      Number(oGbThis.calculateTotalFastag()) +
      Number(oGbThis.calculateTotalTripExpenses())
    );
  }

  calculateTripSettlementBalance() {
    return (
      Number(oGbThis.calculateTotalAdvance()) -
      Number(oGbThis.calculateTotalCashTripSettlementExpenses())
    );
  }

  calculateTripSettlementDisplayAmount() {
    return Math.abs(Number(oGbThis.calculateTripSettlementBalance()) || 0);
  }

  private normalizeTripDetailHeaderFields(): void {
    if (!oGbThis.oDataEntity) {
      oGbThis.oDataEntity = {};
    }

    if (!oGbThis.oDataEntity.TripDetail) {
      oGbThis.oDataEntity.TripDetail = {};
    }

    oGbThis.ensureTripHeaderComboObjects();

    ['EmptyRunKm', 'GpsKm', 'LoadedKm', 'OperationKm', 'StartKm', 'CloseKm'].forEach(
      (sFieldName: string) => {
        if (
          oGbThis.oDataEntity.TripDetail[sFieldName] === undefined ||
          oGbThis.oDataEntity.TripDetail[sFieldName] === null
        ) {
          oGbThis.oDataEntity.TripDetail[sFieldName] = 0;
        }
      },
    );

    const sCloseDate = oGbThis.oDataEntity.TripDetail.CloseDate;
    if (sCloseDate) {
      oGbThis.oDataEntity.TripDetail.CloseDate = sCloseDate.toString().substring(0, 10);
    }

    const sTransactionDate = oGbThis.oDataEntity.TripDetail.TransactionDate;
    if (sTransactionDate) {
      oGbThis.oDataEntity.TripDetail.TransactionDate = sTransactionDate.toString().substring(0, 10);
    }

    ['DocumentFromDate', 'DocumentToDate'].forEach((sFieldName: string) => {
      const sDateValue = oGbThis.oDataEntity.TripDetail[sFieldName];
      if (sDateValue) {
        oGbThis.oDataEntity.TripDetail[sFieldName] = sDateValue.toString().substring(0, 10);
      }
    });

    if (!oGbThis.oDataEntity.TripDetail.Driver.Text && oGbThis.oDataEntity.TripDetail.DriverName) {
      oGbThis.oDataEntity.TripDetail.Driver.Text = oGbThis.oDataEntity.TripDetail.DriverName;
    }
    if (oGbThis.oDataEntity.TripDetail.Driver.Text) {
      oGbThis.oDataEntity.TripDetail.DriverName = oGbThis.oDataEntity.TripDetail.Driver.Text;
    }
    oGbThis.updateTripPayModeText();
    oGbThis.applyTripPaymentModeState();
  }

  private ensureTripHeaderComboObjects(): void {
    const oTripDetail = oGbThis.oDataEntity.TripDetail;
    oTripDetail.VehicleNo = this.normalizeComboObject(
      oTripDetail.VehicleNo,
      oTripDetail.VehicleNo?.Code ?? oTripDetail.VehicleNo_Code ?? '-1',
      oTripDetail.VehicleNo?.Text ?? oTripDetail.VehicleNo_Text ?? '',
    );
    oTripDetail.Driver = this.normalizeComboObject(
      oTripDetail.Driver,
      oTripDetail.Driver?.Code ??
        oTripDetail.Driver_Code ??
        oTripDetail.DriverId ??
        oTripDetail.Driver2Driver ??
        oTripDetail.driver2driver ??
        '-1',
      oTripDetail.Driver?.Text ?? oTripDetail.Driver_Text ?? oTripDetail.DriverName ?? '',
    );
    oTripDetail.PayMode = this.normalizeComboObject(
      oTripDetail.PayMode,
      oTripDetail.PayMode?.Code ?? oTripDetail.PayMode_Code ?? '-1',
      oTripDetail.PayMode?.Text ?? oTripDetail.PayMode_Text ?? '',
    );
    oTripDetail.BankLedger = this.normalizeComboObject(
      oTripDetail.BankLedger,
      oTripDetail.BankLedger?.Code ?? oTripDetail.BankLedger_Code ?? '-1',
      oTripDetail.BankLedger?.Text ?? oTripDetail.BankLedger_Text ?? '',
    );
  }

  private updateTripPayModeText(): void {
    oGbThis.ensureTripHeaderComboObjects();
    const sPayModeCode = (oGbThis.oDataEntity.TripDetail.PayMode?.Code ?? '').toString();
    const oMatchedPayMode = (oGbThis.oAppDataLists?.BILL_RECEIPT_TYPES || []).find(
      (oOption: any) => (oOption.Code ?? '').toString() === sPayModeCode,
    );
    oGbThis.oDataEntity.TripDetail.PayMode.Text =
      oMatchedPayMode?.Text ?? oGbThis.oDataEntity.TripDetail.PayMode.Text ?? '';
  }

  onTripPayModeChange(): void {
    oGbThis.updateTripPayModeText();
    oGbThis.applyTripPaymentModeState();
  }

  isTripPaymentInstrumentRequired(): boolean {
    const sPayMode = oGbThis.getTripPayModeText();

    return !!sPayMode && sPayMode !== 'CASH' && sPayMode !== 'CREDIT';
  }

  isTripPaymentInstrumentDisabled(): boolean {
    return !oGbThis.isTripPaymentInstrumentRequired();
  }

  private applyTripPaymentModeState(): void {
    oGbThis.ensureTripHeaderComboObjects();
    const lInstrumentRequired = oGbThis.isTripPaymentInstrumentRequired();

    if (!lInstrumentRequired) {
      oGbThis.oDataEntity.TripDetail.BankLedger = { Code: '-1', Text: '' };
      oGbThis.oDataEntity.TripDetail.ChqNo = '';
      oGbThis.oDataEntity.TripDetail.TransactionDate = '';
    }

    setTimeout(() => {
      oGbThis.oComboDialogService?.enableOrDisableComboInputs(
        'TripBankLedger',
        lInstrumentRequired,
      );
    }, 0);
  }

  private getTripPayModeText(): string {
    oGbThis.ensureTripHeaderComboObjects();
    const sPayModeCode = (oGbThis.oDataEntity.TripDetail.PayMode?.Code ?? '').toString();
    const oMatchedPayMode = (oGbThis.oAppDataLists?.BILL_RECEIPT_TYPES || []).find(
      (oOption: any) => (oOption.Code ?? '').toString() === sPayModeCode,
    );

    return (
      oMatchedPayMode?.Text ??
      oGbThis.oDataEntity.TripDetail.PayMode?.Text ??
      ''
    )
      .toString()
      .trim()
      .toUpperCase();
  }

  private isMissingCombo(oCombo: any): boolean {
    const sCode = (oCombo?.Code ?? '').toString().trim();
    const sText = (oCombo?.Text ?? '').toString().trim();
    return !sText || !sCode || sCode === '-1' || sCode === '0';
  }

  private validateNonNegativeTripKilometers(): string {
    const oTripDetail = oGbThis.oDataEntity?.TripDetail;
    for (const [sField, sLabel] of [
      ['StartKm', 'Start KM'],
      ['CloseKm', 'Close KM'],
    ]) {
      const oValue = oTripDetail?.[sField];
      if (oValue !== null && oValue !== undefined && oValue !== '' &&
          Number.isFinite(Number(oValue)) && Number(oValue) < 0) {
        return `${sLabel} cannot be negative.`;
      }
    }
    return '';
  }

  private validateTripHeaderFields(): string {
    oGbThis.normalizeTripDetailHeaderFields();
    const oTripDetail = oGbThis.oDataEntity.TripDetail;
    const aErrors: string[] = [];

    const sKilometerError = oGbThis.validateNonNegativeTripKilometers();
    if (sKilometerError) {
      aErrors.push(sKilometerError);
    }

    if (oGbThis.isMissingCombo(oTripDetail.Driver)) {
      aErrors.push('Please select Driver Name.');
    }

    const nStartKm = Number(oTripDetail.StartKm);
    const nCloseKm = Number(oTripDetail.CloseKm);
    const lIsFinalClose = oTripDetail.IsFinalClose === true || oTripDetail.IsFinalClose === 1;
    // Do not block an open trip whose Close KM has not yet been entered.
    // Once Close KM is provided (or the trip is finalised), it cannot be
    // smaller than Start KM.
    if (Number.isFinite(nStartKm) && Number.isFinite(nCloseKm) &&
        (lIsFinalClose || nCloseKm > 0) && nCloseKm < nStartKm) {
      aErrors.push('Close KM cannot be less than Start KM.');
    }

    if (oGbThis.isTripClosingDateFilterEnabled()) {
      const documentFromDate = oGbThis.parseDocumentDate(oTripDetail.DocumentFromDate);
      const documentToDate = oGbThis.parseDocumentDate(oTripDetail.DocumentToDate);
      if (documentFromDate && documentToDate && documentFromDate.getTime() > documentToDate.getTime()) {
        aErrors.push('Document From Date cannot be later than Document To Date.');
      }
    }
    // if (oGbThis.isMissingCombo(oTripDetail.PayMode)) {
    //   aErrors.push('Please select Pay Mode.');
    // }

    // if (oGbThis.isTripPaymentInstrumentRequired()) {
    //   if (oGbThis.isMissingCombo(oTripDetail.BankLedger)) {
    //     aErrors.push('Please select Bank Ledger.');
    //   }
    //   if (!(oTripDetail.ChqNo ?? '').toString().trim()) {
    //     aErrors.push('Please enter Cheque / Transaction No.');
    //   }
    //   if (!(oTripDetail.TransactionDate ?? '').toString().trim()) {
    //     aErrors.push('Please enter Transaction Date.');
    //   }
    // }

    return aErrors.join(' ');
  }

  isTripClosedForEntry(): boolean {
    const oTripDetail = oGbThis.oDataEntity?.TripDetail || {};
    return oTripDetail.IsFinaltrip === 1 ||
      oTripDetail.IsFinaltrip === true ||
      oTripDetail.IsFinalClose === 1 ||
      oTripDetail.IsFinalClose === true;
  }

  isTripDriverSelected(): boolean {
    const oTripDetail = oGbThis.oDataEntity?.TripDetail || {};
    const sDriverCode = (oTripDetail.Driver?.Code ?? '').toString().trim();
    const sDriverText = (oTripDetail.Driver?.Text ?? oTripDetail.DriverName ?? '').toString().trim();

    return !!sDriverText && !!sDriverCode && sDriverCode !== '-1' && sDriverCode !== '0';
  }

  getTripChildActionDisabledReason(): string {
    if (oGbThis.isTripClosedForEntry()) {
      return 'Trip is closed. Child entries cannot be added or modified.';
    }

    if (!oGbThis.isTripDriverSelected()) {
      return 'Please select Driver Name before adding trip details.';
    }

    return '';
  }

  isTripChildAddDisabled(): boolean {
    return oGbThis.getTripChildActionDisabledReason() !== '';
  }

  guardTripChildAddAction(): boolean {
    const sReason = oGbThis.getTripChildActionDisabledReason();
    if (sReason) {
      ManageMsgPanel.showScreenMessage(MsgType.Error, sReason, 'head');
      return false;
    }

    return true;
  }

  guardTripChildMutation(sDetailName: string = 'Trip detail'): boolean {
    if (oGbThis.isTripClosedForEntry()) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        'Trip is closed. ' + sDetailName + ' cannot be saved.',
        'head',
      );
      return false;
    }

    return true;
  }

  @Input() entityRowId: string = '';
  @Input() legacySessionId: string = '';

  sUxMsg: string = '';
  sUxMsgMode: string = '';
  lPageDataLoaded: Promise<boolean>;
  oLogisticSessionData: LogisticSessionData =
    this.oLocalStorageService.getSessionData();

  oDataEntity: any = {}; // Main trip entity
  oAppVariables: any = {};
  oAppDataLists: any = {};

  // Tabs
  selectedTab: string = 'lasindents';
  tabs = [
    { key: 'lasindents', label: 'DOC' },
    { key: 'emptyrun', label: 'Empty Run' },
    { key: 'advance', label: 'Advance' },
    { key: 'fuel', label: 'Fuel' },
    { key: 'fastag', label: 'Fastag' },
    { key: 'expenses', label: 'Expenses' },
  ];

  tripGridDefaultColDef: any = {
    sortable: false,
    filter: false,
    resizable: true,
    flex: 1,
    minWidth: 90,
  };

  lhsDrsColumnDefs: any[] = [
    this.createActionColumn(false, 'lasindents'),
    { headerName: 'Doc Id', field: 'DocId', minWidth: 145 },
    { headerName: 'Created Date', valueGetter: (params: any) => this.getDateText(params.data?.CreatedDate), minWidth: 145 },
    { headerName: 'Doc Type', field: 'DocType', minWidth: 105 },
    { headerName: 'From', field: 'Date', minWidth: 145 },
    { headerName: 'To', field: 'Description', minWidth: 145 },
    { headerName: 'Touching Branches', field: 'TouchingBranches', minWidth: 220 },
    { headerName: 'Run Distance', field: 'Amount', minWidth: 120 },
    this.createExcludeColumn(),
  ];

  excludedLhsDrsColumnDefs: any[] = [
    this.createActionColumn(false, 'lasindents'),
    this.createExcludeColumn(true),
    { headerName: 'Doc Id', field: 'DocId', minWidth: 145 },
    { headerName: 'Created Date', valueGetter: (params: any) => this.getDateText(params.data?.CreatedDate), minWidth: 145 },
    { headerName: 'Doc Type', field: 'DocType', minWidth: 105 },
    { headerName: 'From', field: 'Date', minWidth: 145 },
    { headerName: 'To', field: 'Description', minWidth: 145 },
    { headerName: 'Touching Branches', field: 'TouchingBranches', minWidth: 220 },
    { headerName: 'Run Distance', field: 'Amount', minWidth: 120 },
  ];

  emptyRunColumnDefs: any[] = [
    this.createActionColumn(true, 'emptyrun'),
    { headerName: 'KM', field: 'Km', minWidth: 120 },
    { headerName: 'Type', valueGetter: (params: any) => this.getDisplayText(params.data?.EmptyRunType), minWidth: 130 },
    { headerName: 'From', valueGetter: (params: any) => this.getDisplayText(params.data?.FromArea), minWidth: 180 },
    { headerName: 'To', valueGetter: (params: any) => this.getDisplayText(params.data?.ToArea), minWidth: 180 },
    { headerName: 'Remarks', field: 'Remarks', minWidth: 220 },
    this.createExcludeColumn(),
  ];

  advanceColumnDefs: any[] = [
    this.createActionColumn(true, 'advance'),
    { headerName: 'Date of Pay', valueGetter: (params: any) => this.getDateText(params.data?.PayDate), minWidth: 145 },
    { headerName: 'Amount', field: 'Amount', minWidth: 130 },
    { headerName: 'Document Type', valueGetter: (params: any) => this.getDisplayText(params.data?.DocType), minWidth: 155 },
    { headerName: 'Doc No', valueGetter: (params: any) => this.getDocNoText(params.data), minWidth: 190 },
    { headerName: 'Pay Mode', valueGetter: (params: any) => this.getDisplayText(params.data?.PayMode), minWidth: 140 },
    { headerName: 'Payable At Branch', valueGetter: (params: any) => this.getDisplayText(params.data?.PayableAtBranch), minWidth: 190 },
    { headerName: 'Bank Name', valueGetter: (params: any) => this.getDisplayText(params.data?.BankName), minWidth: 180 },
    { headerName: 'Cheque / Transaction Date', valueGetter: (params: any) => this.getDateText(params.data?.ChequeOrTransactionDate), minWidth: 210 },
    { headerName: 'Cheque / Transaction No', valueGetter: (params: any) => params.data?.ChequeOrTransactionId || params.data?.ChqNo || '', minWidth: 210 },
    //{ headerName: 'Remarks', field: 'Remarks', minWidth: 240 },
    this.createExcludeColumn(),
  ];

  fuelColumnDefs: any[] = [
    this.createActionColumn(true, 'fuel'),
    { headerName: 'Fuel Date', valueGetter: (params: any) => this.getDateText(params.data?.FuelDate), minWidth: 140 },
    { headerName: 'Vehicle', valueGetter: (params: any) => this.getDisplayText(params.data?.Vehicle), minWidth: 160 },
    { headerName: 'Vendor', valueGetter: (params: any) => this.getDisplayText(params.data?.Vendor), minWidth: 180 },
    { headerName: 'Fuel Type', valueGetter: (params: any) => this.getDisplayText(params.data?.FuelType), minWidth: 140 },
    { headerName: 'Doc No', valueGetter: (params: any) => this.getDocNoText(params.data), minWidth: 190 },
    { headerName: 'Litres Given', field: 'Liter', minWidth: 150 },
    { headerName: 'Rate', field: 'Rate', minWidth: 110 },
    { headerName: 'Total Amount', field: 'TotalAmount', minWidth: 140 },
    { headerName: 'Opening Odometer', field: 'OdoMeterOpening', minWidth: 160 },
    { headerName: 'Closing Odometer', field: 'OdoMeterClosing', minWidth: 160 },
    { headerName: 'Payment Method', valueGetter: (params: any) => this.getDisplayText(params.data?.PaymentMethod), minWidth: 165 },
    { headerName: 'Transaction No', field: 'CashTransactionNo', minWidth: 160 },
    { headerName: 'Transaction Date', valueGetter: (params: any) => this.getDateText(params.data?.TransactionDate), minWidth: 160 },
    { headerName: 'Driver', valueGetter: (params: any) => this.getDisplayText(params.data?.Driver), minWidth: 160 },
    { headerName: 'Remarks', valueGetter: (params: any) => params.data?.Remark || params.data?.Remarks || '', minWidth: 240 },
    this.createExcludeColumn(),
  ];

  fastagColumnDefs: any[] = [
    this.createActionColumn(true, 'fastag'),
    { headerName: 'Date', valueGetter: (params: any) => this.getDateText(params.data?.FastagDate || params.data?.Date), minWidth: 140 },
    { headerName: 'Amount', field: 'Amount', minWidth: 130 },
    { headerName: 'Reference No', field: 'ReferenceNo', minWidth: 165 },
    { headerName: 'Document Type', valueGetter: (params: any) => this.getDisplayText(params.data?.DocType), minWidth: 155 },
    { headerName: 'Doc No', valueGetter: (params: any) => this.getDocNoText(params.data), minWidth: 190 },
    { headerName: 'Vehicle', valueGetter: (params: any) => this.getDisplayText(params.data?.Vehicle2VehicleMaster || params.data?.Vehicle), minWidth: 160 },
    { headerName: 'Toll Name', valueGetter: (params: any) => this.getDisplayText(params.data?.Place), minWidth: 220 },
    { headerName: 'Payment Mode', valueGetter: (params: any) => this.getPaymentModeTextFromRecord(params.data), minWidth: 155 },
     //   { headerName: 'Payment Method', valueGetter: (params: any) => this.getDisplayText(params.data?.PaymentMethod_Text), minWidth: 165 },

   { headerName: 'Remarks', valueGetter: (params: any) => params.data?.Remark || params.data?.Remarks || '', minWidth: 240 },
    this.createExcludeColumn(),
  ];

  expenseColumnDefs: any[] = [
    this.createActionColumn(true, 'expenses'),
    { headerName: 'Date', valueGetter: (params: any) => this.getDateText(params.data?.CreatedDate || params.data?.ExpenseDate), minWidth: 140 },
    { headerName: 'Expense Head', valueGetter: (params: any) => this.getDisplayText(params.data?.ChargeHead), minWidth: 220 },
    { headerName: 'Document Type', valueGetter: (params: any) => this.getDisplayText(params.data?.DocType), minWidth: 150 },
    { headerName: 'Document ID', valueGetter: (params: any) => this.getDocNoText(params.data), minWidth: 175 },
    { headerName: 'Description', field: 'Description', minWidth: 220 },
    { headerName: 'Amount', field: 'Amount', minWidth: 130 },
    { headerName: 'Payment Mode', valueGetter: (params: any) => this.getDisplayText(params.data?.PaymentMode), minWidth: 155 },
    { headerName: 'Transaction ID', field: 'TransactionId', minWidth: 165 },
    { headerName: 'Transaction Date', valueGetter: (params: any) => this.getDateText(params.data?.TransactionDate), minWidth: 165 },
    { headerName: 'Vehicle', valueGetter: (params: any) => this.getDisplayText(params.data?.Vehicle), minWidth: 160 },
    { headerName: 'Remarks', valueGetter: (params: any) => params.data?.Remark || params.data?.Remarks || '', minWidth: 240 },
    this.createExcludeColumn(),
  ];

  // Modal flags
  showFastagModal = false;
  showEmptyRunModal = false;
  showAdvanceModal = false;
  showDieselModal = false;
  showLasIndentModal = false;
  showExpenseModal = false;
  EmptyRunEmptyRecord: any;
  AdvanceEmptyRecord: any;
  DieselEmptyRecord: any;
  TollTaxDetailEmptyRecord: any;
  FastagEmptyRecord: any;
  emptyRunRecord: any;
  advanceRecord: any;
  advancePayDateInput: string = '';
  advanceTransactionDateInput: string = '';
  dieselRecord: any;
  tolltaxdetailRecord: any;

  lasIndentRecord: any;
  showLASModal: boolean;
  isFastagModalOpen: any;
  isEditingAdvance: boolean;
  editingAdvanceIndex: any;
  TollTaxDetailRecord: null;
  tripId: any;
  vehicleNo: any;
  vehicleId: any;
  triptext: string;
  tripid: string;
  exportData: any = null;
  Jsondata: any[] = [];
  uploadedResultData: any[] = [];
  nComboSetupStage: number = 0;
  emptyRunGridRows: any[] = [];
  advanceGridRows: any[] = [];
  fuelGridRows: any[] = [];
  fastagGridRows: any[] = [];
  expenseGridRows: any[] = [];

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
    private oChangeDetectorRef: ChangeDetectorRef,
  ) {}

  private createActionColumn(lShowDelete: boolean, sTabKey: string): any {
    return {
      headerName: 'Actions',
      width: lShowDelete ? 112 : 96,
      minWidth: lShowDelete ? 112 : 96,
      maxWidth: lShowDelete ? 124 : 104,
      pinned: 'left',
      suppressSizeToFit: true,
      cellClass: 'trip-grid-action-cell',
      cellRenderer: (params: any) => {
        const lTripLocked = this.isTripClosedForEntry();
        const oContainer = document.createElement('div');
        oContainer.className = 'trip-grid-action-wrap';

        const oEditButton = document.createElement('button');
        oEditButton.type = 'button';
        oEditButton.className = 'trip-grid-icon-btn';
        oEditButton.setAttribute('data-action', 'edit');
        oEditButton.title = lTripLocked ? 'Trip is closed. Details cannot be modified.' : 'View / Edit';
        oEditButton.disabled = lTripLocked;
        const oEditIcon = document.createElement('i');
        oEditIcon.className = 'mdi mdi-pencil';
        oEditButton.appendChild(oEditIcon);
        oEditButton.addEventListener('click', (oEvent: MouseEvent) => {
          oEvent.preventDefault();
          oEvent.stopPropagation();
          if (this.isTripClosedForEntry()) {
            ManageMsgPanel.showScreenMessage(MsgType.Error, 'Trip is closed. Existing trip details cannot be modified.', 'head');
            return;
          }
          this.openTripGridRow(sTabKey, params.data);
          this.oChangeDetectorRef.detectChanges();
        });
        oContainer.appendChild(oEditButton);

        if (lShowDelete) {
          const oDeleteButton = document.createElement('button');
          oDeleteButton.type = 'button';
          oDeleteButton.className = 'trip-grid-icon-btn trip-grid-delete-btn';
          oDeleteButton.setAttribute('data-action', 'delete');
          oDeleteButton.title = lTripLocked ? 'Trip is closed. Details cannot be deleted.' : 'Delete';
          oDeleteButton.disabled = lTripLocked;
          const oDeleteIcon = document.createElement('i');
          oDeleteIcon.className = 'mdi mdi-delete';
          oDeleteButton.appendChild(oDeleteIcon);
          oDeleteButton.addEventListener('click', (oEvent: MouseEvent) => {
            oEvent.preventDefault();
            oEvent.stopPropagation();
            if (this.isTripClosedForEntry()) {
              ManageMsgPanel.showScreenMessage(MsgType.Error, 'Trip is closed. Existing trip details cannot be modified.', 'head');
              return;
            }
            this.deleteTripGridRow(sTabKey, params.data);
            this.oChangeDetectorRef.detectChanges();
          });
          oContainer.appendChild(oDeleteButton);
        }

        return oContainer;
      },
    };
  }

  private createExcludeColumn(lPinned: boolean = false): any {
    return {
      headerName: 'Exclude',
      width: 92,
      minWidth: 92,
      maxWidth: 100,
      pinned: lPinned ? 'left' : undefined,
      suppressSizeToFit: lPinned,
      cellClass: 'trip-grid-exclude-cell',
      cellRenderer: (params: any) => {
        const lTripLocked = this.isTripClosedForEntry();
        const lDateLocked = this.isDocumentAutoExcluded(params.data);
        const oCheckbox = document.createElement('input');
        oCheckbox.type = 'checkbox';
        oCheckbox.className = 'trip-grid-exclude-check';
        oCheckbox.setAttribute('data-action', 'exclude');
        oCheckbox.checked = this.isRecordExcluded(params.data);
        oCheckbox.disabled = lTripLocked || lDateLocked;
        oCheckbox.title = lTripLocked
          ? 'Trip is closed. Exclusion cannot be changed.'
          : lDateLocked
            ? 'Outside the selected document date range.'
            : '';
        oCheckbox.addEventListener('click', (oEvent: MouseEvent) => {
          oEvent.stopPropagation();
        });
        oCheckbox.addEventListener('change', (oEvent: Event) => {
          oEvent.stopPropagation();
          if (this.isTripClosedForEntry() || this.isDocumentAutoExcluded(params.data)) {
            oCheckbox.checked = this.isRecordExcluded(params.data);
            ManageMsgPanel.showScreenMessage(
              this.isTripClosedForEntry() ? MsgType.Error : MsgType.Info,
              this.isTripClosedForEntry()
                ? 'Trip is closed. Existing trip details cannot be modified.'
                : 'This document is outside the selected date range and must remain excluded.',
              'head',
            );
            return;
          }
          this.setRecordExcluded(params.data, oCheckbox.checked);
          params.api?.refreshCells({ force: true });
          this.oChangeDetectorRef.detectChanges();
        });
        return oCheckbox;
      },
    };
  }

  getActiveRows(aRows: any[]): any[] {
    if (!Array.isArray(aRows)) {
      return [];
    }

    return aRows.filter(
      (oRow) => !oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(oRow),
    );
  }

  refreshTripTabGridRows(): void {
    oGbThis.emptyRunGridRows = oGbThis.getActiveRows(oGbThis.oDataEntity?.EmptyRuns);
    oGbThis.advanceGridRows = oGbThis.getActiveRows(oGbThis.oDataEntity?.Advances);
    oGbThis.fuelGridRows = oGbThis.getActiveRows(oGbThis.oDataEntity?.Diesels);
    oGbThis.fastagGridRows = oGbThis.getActiveRows(oGbThis.oDataEntity?.TollTaxDetails);
    oGbThis.expenseGridRows = oGbThis.getActiveRows(oGbThis.oDataEntity?.ExpenseDetails);
  }

  private getRowIndex(aRows: any[], oRow: any): number {
    return Array.isArray(aRows) ? aRows.indexOf(oRow) : -1;
  }

  getDisplayText(oValue: any): string {
    if (oValue === null || oValue === undefined) {
      return '';
    }

    if (typeof oValue === 'object') {
      return oValue.Text || oValue.text || oValue.Name || oValue.name || '';
    }

    return oValue.toString();
  }

  getDateText(oValue: any): string {
    if (!oValue) {
      return '';
    }

    const sValue =
      typeof oValue === 'object'
        ? oValue.EntryValue || oValue.SqlValue || ''
        : oValue;

    return sValue ? sValue.toString().split('T')[0].split(' ')[0] : '';
  }

  private toDateInputValue(oValue: any): string {
    const sValue = this.getDateText(oValue);
    if (!sValue) {
      return '';
    }

    const aParts = sValue.split('/');
    if (aParts.length === 3) {
      return `${aParts[2]}-${aParts[1].padStart(2, '0')}-${aParts[0].padStart(2, '0')}`;
    }

    return sValue.substring(0, 10);
  }

  private setupAdvanceDateInputs(): void {
    oGbThis.advancePayDateInput = oGbThis.toDateInputValue(
      oGbThis.advanceRecord?.PayDate,
    );
    oGbThis.advanceTransactionDateInput = oGbThis.toDateInputValue(
      oGbThis.advanceRecord?.ChequeOrTransactionDate,
    );
  }

  onAdvanceDateChange(sFieldName: 'PayDate' | 'ChequeOrTransactionDate', sValue: string): void {
    oGbThis.ensureAdvanceRecordObjects();
    const oDate = oGbThis.advanceRecord[sFieldName];
    const aDateParts = (sValue || '').split('-');
    const sRafaiDate =
      aDateParts.length === 3
        ? `${aDateParts[2]}/${aDateParts[1]}/${aDateParts[0]}`
        : sValue;

    oDate.EntryFormat = 'dd/MM/yyyy';
    oDate.EntryValue = sRafaiDate || null;
    // Rafai derives the SQL value from EntryValue using EntryFormat.
    oDate.SqlValue = null;
  }

  getDocNoText(oRow: any): string {
    const sDocNoText =
      this.getDisplayText(oRow?.DocNo) ||
      this.getDisplayText(oRow?.DocNo_Text) ||
      this.getDisplayText(oRow?.DocNoCode) ||
      '';

    return sDocNoText;
  }

  onTripTabGridCellClicked(sTabKey: string, oEvent: any): void {
    const oTarget = oEvent?.event?.target as HTMLElement;
    const sAction = oTarget?.closest('[data-action]')?.getAttribute('data-action');

    if (!sAction || !oEvent?.data) {
      return;
    }

    if (oGbThis.isTripClosedForEntry() && ['exclude', 'edit', 'delete'].includes(sAction)) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        'Trip is closed. Existing trip details cannot be modified.',
        'head',
      );
      oEvent.api?.refreshCells({ force: true });
      return;
    }

    if (sAction === 'exclude') {
      const oCheckbox = oTarget as HTMLInputElement;
      this.setRecordExcluded(oEvent.data, oCheckbox.checked);
      oEvent.api?.refreshCells({ force: true });
      return;
    }

    if (sAction === 'edit') {
      this.openTripGridRow(sTabKey, oEvent.data);
      return;
    }

    if (sAction === 'delete') {
      this.deleteTripGridRow(sTabKey, oEvent.data);
    }
  }

  private openTripGridRow(sTabKey: string, oRow: any): void {
    switch (sTabKey) {
      case 'lasindents':
        this.editLASIndent(oRow.DocType, oRow.RowId?.toString());
        break;
      case 'emptyrun':
        this.editEmptyRun(oRow, this.getRowIndex(this.oDataEntity?.EmptyRuns, oRow));
        break;
      case 'advance':
        this.editAdvance(oRow);
        break;
      case 'fuel':
        this.editDiesel(oRow.RowId);
        break;
      case 'fastag':
        this.editFastag(
          oRow,
          oRow.RowId ?? oRow.row_id,
          this.getRowIndex(this.oDataEntity?.TollTaxDetails, oRow),
        );
        break;
      case 'expenses':
        this.editExpense(oRow, oRow.RowId);
        break;
    }
  }

  private deleteTripGridRow(sTabKey: string, oRow: any): void {
    switch (sTabKey) {
      case 'emptyrun':
        this.deleteEmptyRun(this.getRowIndex(this.oDataEntity?.EmptyRuns, oRow));
        break;
      case 'advance':
        this.deleteAdvance(oRow);
        break;
      case 'fuel':
        this.deleteDiesel(this.getRowIndex(this.oDataEntity?.Diesels, oRow));
        break;
      case 'fastag':
        this.deleteFastag(this.getRowIndex(this.oDataEntity?.TollTaxDetails, oRow));
        break;
      case 'expenses':
        this.deleteExpense(this.getRowIndex(this.oDataEntity?.ExpenseDetails, oRow));
        break;
    }
  }

  @ViewChildren(
    'PlaceTo,PlaceFrom,PayDate,PayableAtBranch,BankName,PayMode,TripDriver,TripBankLedger,Place,DocType,Terminate,VehicleId,DocumentNumber,DocumentNumberAdvance',
    { read: ElementRef },
  )
  aComboDlgControls: QueryList<ElementRef>;
  sDebugInfo: string = '';

  ngOnInit(): void {
    oGbThis = this;
    // this.oDataEntity = {
    //   TripDetail: {
    //     VehicleNo: { Text: '', Code: null }
    //   }
    // };

    // Case 1: Input passed from parent modal
    if (oGbThis.entityRowId && oGbThis.legacySessionId) {
      sGbEntityRowId = oGbThis.entityRowId;
      sGbLegacySessionId = oGbThis.legacySessionId;
      oGbThis.getTripClosingPageData();
      if (
    this.advancePayDateInput === null ||
    this.advancePayDateInput === undefined ||
    this.advancePayDateInput === ''
) {
    this.advancePayDateInput = new Date().toISOString().split('T')[0];
}

if (
    this.advanceTransactionDateInput === null ||
    this.advanceTransactionDateInput === undefined ||
    this.advanceTransactionDateInput === ''
) {
    this.advanceTransactionDateInput = new Date().toISOString().split('T')[0];
}
     
    }
    // Case 2: Normal URL load with query params
    else {
      oGbThis.oActivatedRoute.queryParams.subscribe((params) => {
        console.log(params['EntityRowId']);
        sGbEntityRowId = params['EntityRowId'];
        sGbLegacySessionId = params['LegacySessionId'] || '';
        oGbThis.getTripClosingPageData();
      });
    }
  }
  // Flags to control modals

  // Flags to control modals

  // terminatetrip(event: any): void {
  //   const checked = event.target.checked;

  //   if (checked) {
  //     if (this.tripid != this.oDataEntity.TripDetail.TripId) {
  //       this.oDataEntity.TripDetail.Terminated = this.oDataEntity.TripDetail.TripId;

  //     }
  //     this.oDataEntity.TripDetail.isTerminated = true;

  //     // Show Assign Vehicle modal
  //     this.showAssignVehicleModal = true;
  //   } else {
  //     this.oDataEntity.TripDetail.isTerminated = false;

  //     // Close modal if open
  //     this.showAssignVehicleModal = false;
  //   }
  // }


  TripClosingPrint(): void {
    const nTripRowId = Number(oGbThis.oDataEntity?.TripDetail?.RowId);
    if (!Number.isInteger(nTripRowId) || nTripRowId <= 0) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        'Save the Trip Closing entry before printing.',
        'head',
      );
      return;
    }

    const sUseAngularPrint = String(
      oGbThis.oAppVariables?.LGT_IS_CALL_ANGULAR_PRINT ?? '',
    ).trim();
    if (sUseAngularPrint !== '1') {
      const sTripId = String(
        oGbThis.oDataEntity?.TripDetail?.TripId ?? '',
      ).trim();
      const sConfiguredPrintUrl = String(
        oGbThis.oAppVariables?.LGT_TRIP_CLOSING_PRINT_URL ?? '',
      ).trim();

      if (!sTripId || !sConfiguredPrintUrl) {
        ManageMsgPanel.showScreenMessage(
          MsgType.Error,
          !sTripId
            ? 'Trip Id is missing. Unable to open the trip report.'
            : 'Trip Closing print URL is not configured.',
          'head',
        );
        return;
      }

      let sPrintUrl: string;
      if (sConfiguredPrintUrl.includes('{0}')) {
        sPrintUrl = sConfiguredPrintUrl.replace(
          /\{0\}/g,
          encodeURIComponent(sTripId),
        );
      } else {
        const oPrintUrl = new URL(sConfiguredPrintUrl, window.location.origin);
        const sTripIdParameter =
          Array.from(oPrintUrl.searchParams.keys()).find(
            (sParameter) => sParameter.toLowerCase() === 'tripid',
          ) || 'TripId';
        oPrintUrl.searchParams.set(sTripIdParameter, sTripId);
        sPrintUrl = oPrintUrl.toString();
      }

      window.open(sPrintUrl, '_blank', 'noopener,noreferrer');
      return;
    }

    const sPrintUrl = buildLegacyUrl(
      oGbThis.oRouter,
      ['/App', 'TripPrint'],
      sGbLegacySessionId,
      { EntityRowId: String(nTripRowId) },
    );
    window.open(sPrintUrl, '_blank', 'noopener,noreferrer');
  }

     addDebugInfo(sDebugText: string) {
    oGbThis.sDebugInfo = new Date() + ":" + oGbThis.sDebugInfo + "\n" + sDebugText;
  }
  onClickBackToViewList(oEvent: any) {
    let sRoutePath: string = 'Tripclosinglist';
    // let sRoutePath: string = "PreCntrEntry";
    oGbThis.oRouter
      .navigateByUrl('/poc', { skipLocationChange: true })
      .then(() => {
        oGbThis.oRouter.navigate([sRoutePath], {
          queryParams: { LegacySessionId: sGbLegacySessionId },
          queryParamsHandling: null,
        });
      });
  }
  UnionList: TripDocumentVM[] = [];
  ExcludedUnionList: TripDocumentVM[] = [];
  get documentFromDate(): string {
    return this.oDataEntity?.TripDetail?.DocumentFromDate || '';
  }

  set documentFromDate(value: string) {
    this.oDataEntity = this.oDataEntity || {};
    this.oDataEntity.TripDetail = this.oDataEntity.TripDetail || {};
    this.oDataEntity.TripDetail.DocumentFromDate = value || null;
  }

  get documentToDate(): string {
    return this.oDataEntity?.TripDetail?.DocumentToDate || '';
  }

  set documentToDate(value: string) {
    this.oDataEntity = this.oDataEntity || {};
    this.oDataEntity.TripDetail = this.oDataEntity.TripDetail || {};
    this.oDataEntity.TripDetail.DocumentToDate = value || null;
  }

  isTripClosingDateFilterEnabled(): boolean {
    const value = this.oAppVariables?.LGT_IS_SHOW_TRIP_CLOSING_DATE_FILTER;
    return value === 1 || value === true || String(value ?? '').trim() === '1';
  }
  showExcludedDocumentsModal: boolean = false;
  excludedDocumentIdFilter: string = '';

  get FilteredExcludedUnionList(): TripDocumentVM[] {
    const sFilter = (oGbThis.excludedDocumentIdFilter || '').trim().toLowerCase();
    if (!sFilter) {
      return oGbThis.ExcludedUnionList;
    }

    return oGbThis.ExcludedUnionList.filter((oDocument: TripDocumentVM) =>
      String(oDocument?.DocId || '').toLowerCase().includes(sFilter),
    );
  }

  openExcludedDocumentsModal(): void {
    oGbThis.excludedDocumentIdFilter = '';
    oGbThis.showExcludedDocumentsModal = true;
  }

  closeExcludedDocumentsModal(): void {
    oGbThis.showExcludedDocumentsModal = false;
  }

  // openVehicleMasterModal(): void {
  //   this.showVehicleMasterModal = true;
  // }

  // closeVehicleMasterModal(): void {
  //   this.showVehicleMasterModal = false;
  // }

  // closeAssignVehicleModal(): void {
  //   this.showAssignVehicleModal = false;
  // }

  // confirmVehicleSelection(): void {
  //   // Close the Assign Vehicle modal
  //   this.showAssignVehicleModal = false;

  // Implement logic to create new trip and link open indents
  //   console.log('Selected new vehicle:', this.oDataEntity.TripDetail.VehicleNo);
  // }

  ngAfterViewChecked() {
    oGbThis.setupComboDialogs();
  }

  private setupComboDialogs(lForceSetup: boolean = false): void {
    if (!oGbThis.aComboDlgControls || oGbThis.aComboDlgControls.length === 0) {
      return;
    }

    if (!lForceSetup && oGbThis.nComboSetupStage >= 1) {
      return;
    }

    console.log(
      'comboDialogFilterCallBack() ' + oGbThis.aComboDlgControls.length,
    );
    oGbThis.nComboSetupStage = 1;
    oGbThis.oComboDialogService.subscribeComboDialogs(
      oGbThis.aComboDlgControls,
      oGbThis.comboDialogFilterCallBack,
      oGbThis.comboDialogCloseCallBack,
      oGbThis.oRenderer,
      oGbThis.comboDialogSetupDoneCallBack,
    );
  }

  private isComboWidgetReady(sControlId: string): boolean {
    try {
      return !!kendo.widgetInstance($('#' + sControlId));
    } catch {
      return false;
    }
  }

  private ensureEmptyRunComboObjects(): void {
    if (!oGbThis.emptyRunRecord) {
      oGbThis.emptyRunRecord = {};
    }

    if (!oGbThis.emptyRunRecord.FromArea) {
      oGbThis.emptyRunRecord.FromArea = { Code: '-1', Text: '' };
    }

    if (!oGbThis.emptyRunRecord.ToArea) {
      oGbThis.emptyRunRecord.ToArea = { Code: '-1', Text: '' };
    }
    const oEmptyRunType = oGbThis.emptyRunRecord.EmptyRunType;
    const sCurrentTypeCode = `${oEmptyRunType?.Code ?? '-1'}`;
    if (!oEmptyRunType || !sCurrentTypeCode || sCurrentTypeCode === '-1') {
      oGbThis.emptyRunRecord.EmptyRunType = { Code: '-1', Text: '' };
    } else if (!oEmptyRunType.Text) {
      oEmptyRunType.Text = (oGbThis.oAppDataLists?.EMPTY_RUN_TYPE || [])
        .find((x: any) => `${x.Code}` === sCurrentTypeCode)?.Text || '';
    }
  }

  onEmptyRunTypeChange(sCode: any): void {
    oGbThis.ensureEmptyRunComboObjects();
    if (`${sCode ?? '-1'}` === '-1') {
      oGbThis.emptyRunRecord.EmptyRunType = { Code: '-1', Text: '' };
      return;
    }
    const oType = (oGbThis.oAppDataLists?.EMPTY_RUN_TYPE || [])
      .find((x: any) => `${x.Code}` === `${sCode}`);
    oGbThis.emptyRunRecord.EmptyRunType = {
      Code: oType?.Code ?? '-1',
      Text: oType?.Text || '',
    };
  }

  private ensureAdvanceRecordObjects(): void {
    if (!oGbThis.advanceRecord) {
      oGbThis.advanceRecord = {};
    }

    if (!oGbThis.advanceRecord.PayDate) {
      oGbThis.advanceRecord.PayDate = {
        EntryFormat: 'dd/MM/yyyy',
        EntryValue: null,
        SqlValue: null,
      };
    }

    if (!oGbThis.advanceRecord.ChequeOrTransactionDate) {
      oGbThis.advanceRecord.ChequeOrTransactionDate = {
        EntryFormat: 'dd/MM/yyyy',
        EntryValue: null,
        SqlValue: null,
      };
    }

    ['DocType', 'PayMode', 'PayableAtBranch', 'BankName', 'DocNo'].forEach(
      (sFieldName: string) => {
        if (!oGbThis.advanceRecord[sFieldName]) {
          oGbThis.advanceRecord[sFieldName] = { Code: '-1', Text: '' };
        } else if (typeof oGbThis.advanceRecord[sFieldName] !== 'object') {
          oGbThis.advanceRecord[sFieldName] = {
            Code: '-1',
            Text: oGbThis.advanceRecord[sFieldName],
          };
        }
      },
    );
  }

  private normalizeComboObject(oValue: any, sCode?: any, sText?: any): any {
    if (oValue && typeof oValue === 'object') {
      return {
        Code: (oValue.Code ?? sCode ?? '-1').toString(),
        Text: oValue.Text ?? sText ?? '',
      };
    }

    return {
      Code: (sCode ?? '-1').toString(),
      Text: sText ?? oValue ?? '',
    };
  }

  private normalizeAdvanceDocumentRecord(oRecord: any, sSource?: string): void {
    if (!oRecord) {
      return;
    }

    const sSourceText = (sSource || oRecord.Source || oRecord.DocType?.Text || '').toString();
    const sDocTypeCode =
      oRecord.DocType?.Code ??
      oRecord.DocType_Code ??
      (this.normalizeDocTypeKey(sSourceText) === 'LHS'
        ? '999539052'
        : this.normalizeDocTypeKey(sSourceText) === 'DRS'
          ? '999539092'
          : this.normalizeDocTypeKey(sSourceText) === 'FIRSTMILE'
            ? '999539053'
            : '-1');
    const sDocTypeText =
      oRecord.DocType?.Text ?? oRecord.DocType_Text ?? sSourceText;

    const sDocNoCode =
      oRecord.DocNo?.Code ??
      oRecord.DocNo_Code ??
      oRecord.ParentRowId ??
      oRecord.lhs_advance2lhs_head ??
      oRecord.ts_purchase_chrg2ts_head ??
      oRecord.fm_purchase_chrg2fm_head ??
      '-1';
    const sDocNoText =
      oRecord.DocNo?.Text ??
      oRecord.DocNo_Text ??
      oRecord.LhsNo ??
      oRecord.DRSNo ??
      oRecord.firstmile_no ??
      oRecord.temposheet_no ??
      '';

    oRecord.DocType = this.normalizeComboObject(
      oRecord.DocType,
      sDocTypeCode,
      sDocTypeText,
    );
    oRecord.DocNo = this.normalizeComboObject(
      oRecord.DocNo,
      sDocNoCode,
      sDocNoText,
    );

    if (oRecord.Remarks == null && oRecord.Remark != null) {
      oRecord.Remarks = oRecord.Remark;
    }
  }

  private getAdvancePersistRecord(oRecord: any): any {
    const oPersistRecord = JSON.parse(JSON.stringify(oRecord || {}));
    delete oPersistRecord.__ref;
    delete oPersistRecord.Source;
    delete oPersistRecord.SourceIndex;
    delete oPersistRecord.DocId;

    oPersistRecord.DocNo = this.normalizeComboObject(
      oPersistRecord.DocNo,
      oPersistRecord.DocNo?.Code ?? oPersistRecord.DocNo_Code ?? '-1',
      oPersistRecord.DocNo?.Text ?? oPersistRecord.DocNo_Text ?? '',
    );
    oPersistRecord.DocType = this.normalizeComboObject(
      oPersistRecord.DocType,
      oPersistRecord.DocType?.Code ?? oPersistRecord.DocType_Code ?? '-1',
      oPersistRecord.DocType?.Text ?? oPersistRecord.DocType_Text ?? '',
    );

    oPersistRecord.DocNo_Code = oPersistRecord.DocNo.Code;
    oPersistRecord.DocNo_Text = oPersistRecord.DocNo.Text;
    oPersistRecord.DocType_Code = oPersistRecord.DocType.Code;
    oPersistRecord.DocType_Text = oPersistRecord.DocType.Text;

    const sDocTypeKey = this.normalizeDocTypeKey(oPersistRecord.DocType.Text);
    if (sDocTypeKey === 'LHS') {
      oPersistRecord.ParentRowId = oPersistRecord.DocNo.Code;
      oPersistRecord.lhs_advance2lhs_head = oPersistRecord.DocNo.Code;
    } else if (sDocTypeKey === 'FIRSTMILE') {
      oPersistRecord.ParentRowId = oPersistRecord.DocNo.Code;
      oPersistRecord.fm_purchase_chrg2fm_head = oPersistRecord.DocNo.Code;
      oPersistRecord.ChargeHead = 268435588;
    } else if (sDocTypeKey === 'DRS') {
      oPersistRecord.ParentRowId = oPersistRecord.DocNo.Code;
      oPersistRecord.ts_purchase_chrg2ts_head = oPersistRecord.DocNo.Code;
      oPersistRecord.ChargeHead = 268435588;
    }

    oPersistRecord.TripId =
      oGbThis.oDataEntity?.TripDetail?.RowId ??
      Number(sGbEntityRowId);

    return oPersistRecord;
  }

  isAdvancePaymentInstrumentRequired(): boolean {
    const sPayMode = this.getAdvancePayModeText();
    return !!sPayMode && sPayMode !== 'CASH' && sPayMode !== 'CREDIT';
  }

  onAdvancePayModeChange(): void {
    oGbThis.ensureAdvanceRecordObjects();
    const oSelectedPayMode = (
      oGbThis.oAppDataLists?.BILL_RECEIPT_TYPES || []
    ).find(
      (oOption: any) =>
        String(oOption.Code) === String(oGbThis.advanceRecord.PayMode?.Code),
    );

    oGbThis.advanceRecord.PayMode.Text = oSelectedPayMode?.Text || '';

    if (!oGbThis.isAdvancePaymentInstrumentRequired()) {
      oGbThis.advanceRecord.BankName = { Code: '-1', Text: '' };
      oGbThis.advanceRecord.ChequeOrTransactionId = '';
      oGbThis.advanceRecord.ChequeOrTransactionDate = {
        EntryFormat: 'dd/MM/yyyy',
        EntryValue: null,
        SqlValue: null,
      };
      oGbThis.advanceTransactionDateInput = '';
    }
  }

  private getAdvancePayModeText(): string {
    oGbThis.ensureAdvanceRecordObjects();
    const sPayModeCode = (oGbThis.advanceRecord.PayMode?.Code ?? '').toString();
    const oMatchedPayMode = (oGbThis.oAppDataLists?.BILL_RECEIPT_TYPES || []).find(
      (oOption: any) => (oOption.Code ?? '').toString() === sPayModeCode,
    );

    return (
      oMatchedPayMode?.Text ??
      oGbThis.advanceRecord.PayMode?.Text ??
      ''
    )
      .toString()
      .trim()
      .toUpperCase();
  }

  private isDateValueMissing(oDate: any): boolean {
    return !(
      (oDate?.EntryValue ?? '').toString().trim() ||
      (oDate?.SqlValue ?? '').toString().trim()
    );
  }

  private normalizeTripClosingDocumentFields(): void {
    const oEntity = oGbThis.oDataEntity || {};
    const normalizeExclude = (oRecord: any): void => {
      if (!oRecord) {
        return;
      }

      oRecord.Exclude = oRecord.Exclude === true || oRecord.IsExcluded === true;
      oRecord.IsExcluded = oRecord.Exclude;
    };

    (oEntity.lhsheadList || []).forEach((oLhs: any) => {
      normalizeExclude(oLhs);
      oLhs.LhsNo = oLhs.LhsNo || oLhs.lhs_no || oLhs.DocNo?.Text || '';
    });

    (oEntity.drsheadList || []).forEach((oDrs: any) => {
      normalizeExclude(oDrs);
      oDrs.DRSNo = oDrs.DRSNo || oDrs.temposheet_no || oDrs.DocNo?.Text || '';
    });

    (oEntity.EmptyRuns || []).forEach(normalizeExclude);
    (oEntity.ExpenseDetails || []).forEach(normalizeExclude);
    (oEntity.LhsAdvances || []).forEach((oAdvance: any) => {
      normalizeExclude(oAdvance);
      this.normalizeAdvanceDocumentRecord(oAdvance, 'LHS');
    });
    (oEntity.FirstMileCharges || []).forEach((oAdvance: any) => {
      normalizeExclude(oAdvance);
      this.normalizeAdvanceDocumentRecord(oAdvance, 'FIRSTMILE');
    });
    (oEntity.DrsCharges || []).forEach((oAdvance: any) => {
      normalizeExclude(oAdvance);
      this.normalizeAdvanceDocumentRecord(oAdvance, 'DRS');
    });

    (oEntity.TollTaxDetails || []).forEach((oToll: any) => {
      normalizeExclude(oToll);
      oToll.DocNo = this.normalizeComboObject(
        oToll.DocNo,
        oToll.DocNo_Code ?? oToll.Doc_Id ?? '-1',
        oToll.DocNo_Text ?? oToll.DocNo?.Text ?? '',
      );
      oToll.DocType = this.normalizeComboObject(
        oToll.DocType,
        oToll.DocType_Code ?? oToll.Doc_Type2app_list ?? '-1',
        oToll.DocType_Text ?? oToll.DocType?.Text ?? '',
      );
      oToll.Place = this.normalizeComboObject(
        oToll.Place,
        oToll.Place_Code ?? oToll.place ?? '-1',
        oToll.Place_Text ?? oToll.Place?.Text ?? '',
      );
    });

    (oEntity.Diesels || []).forEach((oFuel: any) => {
      normalizeExclude(oFuel);
      oFuel.DocNo = this.normalizeComboObject(
        oFuel.DocNo,
        oFuel.DocNo_Code ?? oFuel.Doc_Id ?? oFuel.doc_no ?? '-1',
        oFuel.DocNo_Text ?? oFuel.DocNo?.Text ?? '',
      );
      oFuel.DocType = this.normalizeComboObject(
        oFuel.DocType,
        oFuel.DocType_Code ??
          oFuel.Doc_Type2app_list ??
          oFuel.doc_type2app_elm ??
          '-1',
        oFuel.DocType_Text ?? oFuel.DocType?.Text ?? '',
      );
      oFuel.Driver = this.normalizeComboObject(
        oFuel.Driver,
        oFuel.Driver_Code ?? oFuel.driver2driver ?? '-1',
        oFuel.Driver_Text ?? oFuel.Driver?.Text ?? '',
      );
    });
  }

  private normalizeDocTypeKey(sValue: any): string {
    return (sValue || '').toString().replace(/[\s_-]/g, '').toUpperCase();
  }

  private syncAdvanceDocTypeFromList(sFallbackDocType?: string): void {
    oGbThis.ensureAdvanceRecordObjects();

    const aDocTypes: any[] = oGbThis.oAppDataLists?.DOCUMENT_TYPE || [];
    const oDocType: any = oGbThis.advanceRecord.DocType;
    const sCurrentCode: string = oDocType?.Code?.toString() || '';
    const sCurrentText: string = oDocType?.Text?.toString() || '';
    const sFallbackText: string = sFallbackDocType || '';
    const sFallbackKey: string = oGbThis.normalizeDocTypeKey(sFallbackText);
    const sCurrentTextKey: string = oGbThis.normalizeDocTypeKey(sCurrentText);
    const sCurrentCodeKey: string = oGbThis.normalizeDocTypeKey(sCurrentCode);

    const oMatchedDocType = aDocTypes.find((oOption: any) => {
      const sOptionCode: string = oOption.Code?.toString() || '';
      const sOptionTextKey: string = oGbThis.normalizeDocTypeKey(oOption.Text);
      const sOptionCodeKey: string = oGbThis.normalizeDocTypeKey(oOption.Code);

      return (
        (sCurrentCode && sOptionCode === sCurrentCode) ||
        (sCurrentTextKey && sOptionTextKey === sCurrentTextKey) ||
        (sCurrentCodeKey && sOptionTextKey === sCurrentCodeKey) ||
        (sFallbackKey && sOptionTextKey === sFallbackKey) ||
        (sFallbackKey && sOptionCodeKey === sFallbackKey)
      );
    });

    if (oMatchedDocType) {
      oGbThis.advanceRecord.DocType.Code = oMatchedDocType.Code;
      oGbThis.advanceRecord.DocType.Text = oMatchedDocType.Text;
    } else if (sFallbackText && !oGbThis.advanceRecord.DocType.Text) {
      oGbThis.advanceRecord.DocType.Text = sFallbackText;
    }
  }

  private setupEmptyRunModalCombos(lClearValues: boolean): void {
    setTimeout(() => {
      if (
        !oGbThis.isComboWidgetReady('PlaceFrom') ||
        !oGbThis.isComboWidgetReady('PlaceTo')
      ) {
        oGbThis.setupComboDialogs(true);
      }

      setTimeout(() => {
        try {
          if (lClearValues) {
            oGbThis.oComboDialogService.clearComboTexts('PlaceFrom,PlaceTo');
          } else {
            oGbThis.oComboDialogService.autoPopulateComboTexts(
              oGbThis.emptyRunRecord,
              'FromArea,ToArea',
              'PlaceFrom,PlaceTo',
            );
          }
        } catch (oError) {
          console.log('EmptyRun combo setup skipped: ', oError);
        }
      }, 300);
    }, 0);
  }

  private setupAdvanceModalCombos(lClearValues: boolean): void {
    setTimeout(() => {
      if (
        !oGbThis.isComboWidgetReady('PayableAtBranch') ||
        !oGbThis.isComboWidgetReady('BankName') ||
        !oGbThis.isComboWidgetReady('DocumentNumberAdvance')
      ) {
        oGbThis.setupComboDialogs(true);
      }

      setTimeout(() => {
        if (lClearValues) {
          oGbThis.oComboDialogService.clearComboTexts(
            'BankName,DocumentNumberAdvance',
          );
          oGbThis.applyDefaultAdvancePayableBranch();
          oGbThis.oComboDialogService.autoPopulateComboTexts(
            oGbThis.advanceRecord,
            'PayableAtBranch',
            'PayableAtBranch',
          );
        } else {
          oGbThis.oComboDialogService.autoPopulateComboTexts(
            oGbThis.advanceRecord,
            'PayableAtBranch,BankName,DocNo',
            'PayableAtBranch,BankName,DocumentNumberAdvance',
          );
        }
      }, 300);
    }, 0);
  }

  private applyDefaultAdvancePayableBranch(): void {
    oGbThis.ensureAdvanceRecordObjects();
    const oLoginBranch = oGbThis.oLogisticSessionData?.LoginBranch;
    if (!oLoginBranch) {
      return;
    }

    oGbThis.advanceRecord.PayableAtBranch = {
      Code: (oLoginBranch.Code ?? '-1').toString(),
      Text: oLoginBranch.Text ?? '',
    };
  }

  private setupTripHeaderComboTexts(): void {
    setTimeout(() => {
      try {
        if (!oGbThis.isComboWidgetReady('TripDriver')) {
          oGbThis.setupComboDialogs(true);
        }

        setTimeout(() => {
          oGbThis.ensureTripHeaderComboObjects();
          oGbThis.oComboDialogService.autoPopulateComboTexts(
            oGbThis.oDataEntity.TripDetail,
            'Driver,BankLedger',
            'TripDriver,TripBankLedger',
          );
        }, 300);
      } catch (oError) {
        console.log('Trip header combo setup skipped: ', oError);
      }
    }, 0);
  }
  comboDialogSetupDoneCallBack(): void {
    let sLoadMsg: string = '';

    oGbThis.nComboSetupStage = 2;

    $('label#SingleGcNoToAdd_label').css('pointer-events', 'none');
    $('label#SingleGcNoToAdd_label').css('opacity', '0.3');

    if (
      oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(
        oGbThis.oDataEntity.TripDetail,
      )
    ) {
      sLoadMsg = 'Please enter data to create new entry';
    } else {
      sLoadMsg = 'Selected record is open, data can be modified and saved';
    }
    ManageMsgPanel.showScreenMessage(MsgType.Info, sLoadMsg, 'head');
    oGbThis.setupTripHeaderComboTexts();
  }

  comboDialogFilterCallBack(oSearchDataSpec: SearchDataSpec): SearchDataSpec {
    let oSessionData: LogisticSessionData = oGbThis.oLogisticSessionData;

    switch (oSearchDataSpec.ConfigId) {
      case 'SelectTripWithVehicle':
        break;

      case 'SelectDocumentTypeAdvance':
        oGbThis.ensureAdvanceRecordObjects();
        console.log(oGbThis.advanceRecord.DocType.Text, 'check');
        oSearchDataSpec.CustomSearchParms['DocType'] =
          oGbThis.advanceRecord.DocType.Text || '';
        oSearchDataSpec.CustomSearchParms['VehicleId'] =
          oGbThis.oDataEntity.TripDetail.VehicleNo.Code;
        // The advance document picker must use the same document set as the
        // DOC tab.  Vehicle alone can return documents belonging to an older
        // trip for that vehicle.
        // Combo custom parameters are deserialized by the API as strings.
        // Sending a number causes System.Text.Json to reject the request.
        oSearchDataSpec.CustomSearchParms['TripId'] = String(
          oGbThis.oDataEntity?.TripDetail?.RowId ?? '-1',
        );

        break;

      case 'SelectCommonBankName':
        break;
      case 'SelectBankForBill':
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] =
          oSessionData.LoginBranch.Code;
        oSearchDataSpec.CustomSearchParms['LoggedinBusAcc'] =
          oSessionData.LoginAccount.Code;
        oSearchDataSpec.CustomSearchParms['paymode'] =
          oGbThis.oDataEntity.TripDetail.PayMode.Code;
        break;
      case 'selectDriverForFuel':
        break;
      case 'SelectGenericNonLoginBranch':
        console.log(oSessionData.LoginBranch.Code, 'login branch');
        oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] =
          oSessionData.LoginBranch.Code;
        break;
      case 'SelectFromAreaEmptyRun':
      case 'SelectFleetFromArea':
        break;
      case 'SelectToAreaEmptyRun':
      case 'SelectFleetToArea':
        break;

      // case 'SelectToBranchForRoute':
      // ////  oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
      //   break;
      //   case 'SelectVisitingBranchToSite':
      //    // oSearchDataSpec.CustomSearchParms['sLoginBranchRowId'] = oSessionData.LoginBranch.Code;
      //     break;
      default:
    }

    return oSearchDataSpec;
  }

  comboDialogCloseCallBack(
    sSearchDataConfigId: string,
    sButton: string,
    aSelectedRecords: any[],
    oSearchDataMode: SearchDataMode,
  ): void {
    let sShowInDebug: string = '',
      lDataSelected: boolean = aSelectedRecords.length > 0 ? true : false;
    let lHeaderFieldChanged: boolean = true,
      sComboTargetId: string = 'Dummy';

    if (!lDataSelected) {
      sSearchDataConfigId = 'ignore processing';
    }

    switch (sSearchDataConfigId) {
      case 'SelectTripWithVehicle':
        // Map Trip fields
        //oGbThis.oDataEntity.TripDetail.VehicleNo.Text = aSelectedRecords[0].TripId;        // TripId from SP
        oGbThis.oDataEntity.TripDetail.TripId =
          aSelectedRecords[0].TripCodeText; // TripCodeText from SP

        // Map Vehicle fields
        oGbThis.oDataEntity.TripDetail.VehicleNo.Code =
          aSelectedRecords[0].row_id; // SP 'row_id' → VehicleId
        oGbThis.oDataEntity.TripDetail.VehicleNo.Text =
          aSelectedRecords[0].Text;
        oGbThis.populateStartKmFromPreviousTrip();
        sComboTargetId = 'VehicleId'; // SP 'VehicleNo' → VehicleText // SP 'VehicleNo' → VehicleText
        break;
      case 'SelectDocumentTypeAdvance':
        oGbThis.ensureAdvanceRecordObjects();

        oGbThis.advanceRecord.DocNo.Code = aSelectedRecords[0].Code;

        oGbThis.advanceRecord.DocNo.Text =
          aSelectedRecords[0].DocNo ||
          aSelectedRecords[0].Text ||
          aSelectedRecords[0].Name ||
          '';
        oGbThis.oComboDialogService.autoPopulateComboTexts(
          oGbThis.advanceRecord,
          'DocNo',
          'DocumentNumberAdvance',
        );
        console.log(oGbThis.advanceRecord.DocNo.Text, 'check');
        sComboTargetId = 'DocumentNumberAdvance';
        break;

      case 'SelectGenericNonLoginBranch':
        oGbThis.ensureAdvanceRecordObjects();
        oGbThis.advanceRecord.PayableAtBranch.Text = aSelectedRecords[0].Text;
        oGbThis.advanceRecord.PayableAtBranch.Code = aSelectedRecords[0].Code;
        sComboTargetId = 'PayableAtBranch';
        break;
      case 'SelectCommonBankName':
        oGbThis.ensureAdvanceRecordObjects();
        oGbThis.advanceRecord.BankName.Text = aSelectedRecords[0].Text;
        oGbThis.advanceRecord.BankName.Code = aSelectedRecords[0].Code;
        sComboTargetId = 'BankName';
        break;
      case 'SelectBankForBill':
        oGbThis.ensureTripHeaderComboObjects();
        oGbThis.oDataEntity.TripDetail.BankLedger.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.TripDetail.BankLedger.Text = aSelectedRecords[0].Text;
        sComboTargetId = 'TripBankLedger';
        break;
      case 'selectDriverForFuel':
        oGbThis.ensureTripHeaderComboObjects();
        oGbThis.oDataEntity.TripDetail.Driver.Code = aSelectedRecords[0].Code;
        oGbThis.oDataEntity.TripDetail.Driver.Text = aSelectedRecords[0].Text;
        oGbThis.oDataEntity.TripDetail.DriverName = aSelectedRecords[0].Text;
        sComboTargetId = 'TripDriver';
        break;

      case 'SelectFromAreaEmptyRun':
      case 'SelectFleetFromArea':
        oGbThis.ensureEmptyRunComboObjects();
        oGbThis.emptyRunRecord.FromArea.Text = aSelectedRecords[0].Text;
        oGbThis.emptyRunRecord.FromArea.Code = aSelectedRecords[0].Code;
        break;
      case 'SelectToAreaEmptyRun':
      case 'SelectFleetToArea':
        oGbThis.ensureEmptyRunComboObjects();
        oGbThis.emptyRunRecord.ToArea.Text = aSelectedRecords[0].Text;
        oGbThis.emptyRunRecord.ToArea.Code = aSelectedRecords[0].Code;
        break;

      //   case 'SelectToBranchForRoute':
      //     oGbThis.oDataEntity.routeMaster.ToBranch.Code = aSelectedRecords[0].Code;
      //     oGbThis.oDataEntity.routeMaster.ToBranch.Text = aSelectedRecords[0].Text;
      //     sComboTargetId = 'ToBranch';
      //     break;
      //     case 'SelectVisitingBranchToSite':
      //       oGbThis.DetailEmptyRecord.VisitingBranchToSite.Code = aSelectedRecords[0].Code;
      //       oGbThis.DetailEmptyRecord.VisitingBranchToSite.Text = aSelectedRecords[0].Text;
      //       sComboTargetId = 'VisitingBranchToSite';
      //       break;
      default:
    }

    /* Need artificial call to form change for combo fields as Angular events not getting fired for these fields  */
    if (lHeaderFieldChanged && sComboTargetId !== 'Dummy') {
      oGbThis.onFormChangeEvent({ target: { id: sComboTargetId } });
    }
  }
  onFormChangeEvent(event: any) {}
  // ------------------- Tabs -------------------
  toggleTab(tabKey: string) {
    oGbThis.selectedTab = tabKey;

    if (tabKey === 'emptyrun') {
      setTimeout(() => {
        oGbThis.setupComboDialogs(true);
      }, 0);
    } else if (tabKey === 'advance') {
      setTimeout(() => {
        oGbThis.setupComboDialogs(true);
      }, 0);
    }
  }
  editFastag(record: any, rowId: any, index: number) {
    // Existing record: just set the entityRowId for the modal to fetch
    oGbThis.editingIndexTollTax = index;
    const sRowId = (rowId ?? record?.RowId ?? record?.row_id ?? '-1').toString();
    const lIsTemporaryRecord =
      !sRowId.trim() || sRowId === '-1' || sRowId === '0';

    // Always provide the selected grid record as a population fallback. The
    // child API can return legacy/differently-shaped fields for existing rows.
    oGbThis.exportData = JSON.parse(JSON.stringify(record || {}));

    if (lIsTemporaryRecord) {
      oGbThis.tripId = oGbThis.oDataEntity.TripDetail.RowId;

      oGbThis.entityRowId = '-1';
      oGbThis.triptext = oGbThis.oDataEntity.TripDetail.TripId;
      oGbThis.vehicleId = oGbThis.oDataEntity.TripDetail.VehicleNo.Code;
      oGbThis.vehicleNo = oGbThis.oDataEntity.TripDetail.VehicleNo.Text;
      oGbThis.legacySessionId = sGbLegacySessionId;

      oGbThis.showFastagModal = true;
      return;
    }
    oGbThis.tripId = oGbThis.oDataEntity.TripDetail.RowId;

    oGbThis.entityRowId = sRowId;
    oGbThis.triptext = oGbThis.oDataEntity.TripDetail.TripId;
    oGbThis.vehicleId = oGbThis.oDataEntity.TripDetail.VehicleNo.Code;
    oGbThis.vehicleNo = oGbThis.oDataEntity.TripDetail.VehicleNo.Text;
    oGbThis.legacySessionId = sGbLegacySessionId;

    oGbThis.showFastagModal = true;
  }

  // ------------------- Modals -------------------
  openFastagModal() {
    if (!oGbThis.guardTripChildAddAction()) {
      return;
    }

    oGbThis.persistTripDetailChanges('Trip', () => {
      oGbThis.tripId = oGbThis.oDataEntity.TripDetail.RowId;
      oGbThis.exportData = null;
      oGbThis.entityRowId = '-1';
      oGbThis.triptext = oGbThis.oDataEntity.TripDetail.TripId;
      oGbThis.vehicleId = oGbThis.oDataEntity.TripDetail.VehicleNo.Code;
      oGbThis.vehicleNo = oGbThis.oDataEntity.TripDetail.VehicleNo.Text;
      oGbThis.legacySessionId = sGbLegacySessionId;
      oGbThis.showFastagModal = true;
    }, false);
  }
  closeFastagModal(lRefreshData: boolean = false) {
    oGbThis.showFastagModal = false;
    oGbThis.editingIndexTollTax = null;
    oGbThis.exportData = null;
    if (lRefreshData) {
      oGbThis.persistTripDetailChanges('Fastag');
    }
  }
  // window.location.reload();
  openexpenseModal() {
    if (!oGbThis.guardTripChildAddAction()) {
      return;
    }

    oGbThis.sUxMsgHead = '';
    oGbThis.sUxMsgMode_head = '';

    if (oGbThis.isDetailSaving) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Info,
        'Trip details are currently being saved. Please try adding the expense again in a moment.',
        'head',
      );
      return;
    }

    const showExpenseModal = () => {
      oGbThis.tripId = oGbThis.oDataEntity.TripDetail.RowId;
      oGbThis.entityRowId = '-1';
      oGbThis.triptext = oGbThis.oDataEntity.TripDetail.TripId;
      oGbThis.vehicleId = oGbThis.oDataEntity.TripDetail.VehicleNo.Code;
      oGbThis.vehicleNo = oGbThis.oDataEntity.TripDetail.VehicleNo.Text;
      oGbThis.legacySessionId = sGbLegacySessionId;
      oGbThis.showExpenseModal = true;
    };

    // Existing trips already have the row id needed by the expense form. Avoid
    // re-saving the entire trip just to open the modal (that save can fail on
    // unrelated trip-closing validation/posting).
    if (Number(oGbThis.oDataEntity?.TripDetail?.RowId) > 0) {
      showExpenseModal();
      return;
    }

    oGbThis.persistTripDetailChanges('Trip', showExpenseModal, false);
  }
  onExpenseEntriesLoaded(aLoadedExpenseRows: any[]): void {
    oGbThis.mergeExpenseRowsIntoTrip(aLoadedExpenseRows);
  }

  onExpenseEntriesSaved(aSavedExpenseRows: any[]): void {
    oGbThis.mergeExpenseRowsIntoTrip(aSavedExpenseRows);
  }

  private mergeExpenseRowsIntoTrip(aExpenseRows: any[]): void {
    if (!Array.isArray(aExpenseRows) || aExpenseRows.length === 0) {
      return;
    }

    if (!Array.isArray(oGbThis.oDataEntity.ExpenseDetails)) {
      oGbThis.oDataEntity.ExpenseDetails = [];
    }

    aExpenseRows.forEach((oExpenseRow: any) => {
      const nRowId = Number(oExpenseRow?.RowId);
      if (nRowId <= 0) {
        console.error('Persisted expense row did not include a valid RowId.', oExpenseRow);
        return;
      }

      const nExistingIndex = oGbThis.oDataEntity.ExpenseDetails.findIndex(
        (oRow: any) => Number(oRow?.RowId) === nRowId
      );
      if (nExistingIndex >= 0) {
        oGbThis.oDataEntity.ExpenseDetails[nExistingIndex] = oExpenseRow;
      } else {
        oGbThis.oDataEntity.ExpenseDetails.push(oExpenseRow);
      }
    });

    oGbThis.refreshTripTabGridRows();
  }

  closeexpenseModal() {
    oGbThis.showExpenseModal = false;
  }

  openLasIndentModal() {
    if (!oGbThis.guardTripChildAddAction()) {
      return;
    }

    this.entityRowId = '-1';
    this.showLasIndentModal = true;
  }
  closeLasIndentModal() {
    this.showLasIndentModal = false;
  }
  onExcludeChange(rec: TripDocumentVM) {
    if (rec._sourceRef) {
      rec._sourceRef.Exclude = rec.Exclude;
      console.log(rec._sourceRef, 'in it');
    }
  }

  get autoExcludedDocumentCount(): number {
    return [
      ...oGbThis.getActiveRows(oGbThis.oDataEntity?.lhsheadList),
      ...oGbThis.getActiveRows(oGbThis.oDataEntity?.drsheadList),
    ].filter((oDocument: any) => oDocument?._autoExcludedByDate === true).length;
  }

  clearDocumentDateFilter(): void {
    oGbThis.documentFromDate = '';
    oGbThis.documentToDate = '';
    oGbThis.markRecordAsUpdated(oGbThis.oDataEntity?.TripDetail);
    oGbThis.applyDocumentDateFilter();
  }

  onDocumentDateFilterChange(): void {
    oGbThis.markRecordAsUpdated(oGbThis.oDataEntity?.TripDetail);
    oGbThis.applyDocumentDateFilter();
  }

  private parseDocumentDate(value: any): Date | null {
    if (!value) return null;
    if (value instanceof Date && !isNaN(value.getTime())) {
      return new Date(value.getFullYear(), value.getMonth(), value.getDate());
    }

    const raw = value.EntryValue || value.SqlValue || value.Value || value;
    if (!raw) return null;
    const textValue = String(raw).trim();
    let match = textValue.match(/^(\d{1,2})[\/-](\d{1,2})[\/-](\d{4})/);
    let parsed: Date;
    if (match) {
      parsed = new Date(Number(match[3]), Number(match[2]) - 1, Number(match[1]));
    } else {
      match = textValue.match(/^(\d{4})-(\d{1,2})-(\d{1,2})/);
      if (match) {
        parsed = new Date(Number(match[1]), Number(match[2]) - 1, Number(match[3]));
      } else {
        const timestamp = Date.parse(textValue);
        if (isNaN(timestamp)) return null;
        const dateValue = new Date(timestamp);
        parsed = new Date(dateValue.getFullYear(), dateValue.getMonth(), dateValue.getDate());
      }
    }
    return isNaN(parsed.getTime()) ? null : parsed;
  }

  private getTripDocumentCreatedDate(oDocument: any): any {
    return oDocument?.CreatedDate || oDocument?.create_dt || oDocument?.EntryDate ||
      oDocument?.CreateDate || oDocument?.createdatetime || oDocument?.TDate || null;
  }

  applyDocumentDateFilter(): void {
    const fromDate = oGbThis.parseDocumentDate(oGbThis.documentFromDate);
    const toDate = oGbThis.parseDocumentDate(oGbThis.documentToDate);
    if (fromDate && toDate && fromDate.getTime() > toDate.getTime()) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        'Document From Date cannot be later than To Date.',
        'head',
      );
      return;
    }

    const hasDateFilter = !!fromDate || !!toDate;
    const documents = [
      ...oGbThis.getActiveRows(oGbThis.oDataEntity?.lhsheadList),
      ...oGbThis.getActiveRows(oGbThis.oDataEntity?.drsheadList),
    ];

    documents.forEach((oDocument: any) => {
      const documentDate = oGbThis.parseDocumentDate(oGbThis.getTripDocumentCreatedDate(oDocument));
      const isOutsideRange = hasDateFilter && (
        !documentDate ||
        (!!fromDate && documentDate.getTime() < fromDate.getTime()) ||
        (!!toDate && documentDate.getTime() > toDate.getTime())
      );

      if (isOutsideRange) {
        if (oDocument._autoExcludedByDate !== true) {
          oDocument._excludedBeforeDateFilter = oGbThis.isRecordExcluded(oDocument);
        }
        oDocument._autoExcludedByDate = true;
        oDocument.Exclude = true;
        oDocument.IsExcluded = true;
        oGbThis.markRecordAsUpdated(oDocument);
      } else if (oDocument._autoExcludedByDate === true) {
        const previousState = oDocument._excludedBeforeDateFilter === true;
        oDocument._autoExcludedByDate = false;
        oDocument.Exclude = previousState;
        oDocument.IsExcluded = previousState;
        delete oDocument._excludedBeforeDateFilter;
        oGbThis.markRecordAsUpdated(oDocument);
      }
    });

    oGbThis.buildUnionList();
    oGbThis.oChangeDetectorRef.detectChanges();
    ManageMsgPanel.showScreenMessage(
      MsgType.Info,
      hasDateFilter
        ? `${oGbThis.autoExcludedDocumentCount} document(s) outside the selected date range were excluded.`
        : 'Document date filter cleared. All documents are available.',
      'head',
    );
  }

  buildUnionList() {
    const result: TripDocumentVM[] = [];
    const getRefText = (oRef: any): string =>
      oRef && oRef.Text ? oRef.Text : '';
    const formatDate = (oDate: any): string => {
      if (!oDate) return '';
      if (typeof oDate === 'string') return oDate;
      if (oDate.EntryValue) return oDate.EntryValue;
      if (oDate.SqlValue) return oDate.SqlValue;
      return oDate.toString ? oDate.toString() : '';
    };

    // LHS
    if (oGbThis.oDataEntity?.lhsheadList) {
      for (const lhs of oGbThis.oDataEntity.lhsheadList) {
        result.push({
          RowId: oGbThis.getRecordRowId(lhs),
          DocType: 'LHS',
          DocId: lhs.LhsNo || lhs.lhs_no || lhs.DocNo?.Text || '',
          CreatedDate: lhs.CreatedDate || lhs.create_dt || '',
          Date: getRefText(lhs.FromCity) || getRefText(lhs.OriginalBranch),
          Description: getRefText(lhs.DestinationCity) || getRefText(lhs.FinalBranch),
          TouchingBranches: lhs.TouchingBranches || '',
          Amount: lhs.TripDistance || lhs.RemainingDistance || '',
          Exclude: oGbThis.isRecordExcluded(lhs),
          _autoExcludedByDate: lhs._autoExcludedByDate === true,
          _sourceRef: lhs,
        });
      }
    }

    // DRS
    if (oGbThis.oDataEntity?.drsheadList) {
      for (const drs of oGbThis.oDataEntity.drsheadList) {
        console.log(drs.RowId, 'check these');
        result.push({
          RowId: oGbThis.getRecordRowId(drs),
          DocType: 'DRS',
          DocId: drs.DRSNo || drs.temposheet_no || drs.DocNo?.Text || '',
          // TBL_TEMPOSHEET_HEAD.createdatetime is mapped by DRSHead to
          // EntryDate. Keep the fallbacks for older/raw response shapes.
          CreatedDate:
            drs.EntryDate || drs.CreateDate || drs.createdatetime || drs.TDate || '',
          Date:
            getRefText(drs.FromLocation) ||
            getRefText(drs.CreatedByBranch) ||
            formatDate(drs.TDate),
          Description: getRefText(drs.ToLocation),
          TouchingBranches: '',
          Amount: drs.Distance || drs.StartKms || '',
          Exclude: oGbThis.isRecordExcluded(drs),
          _autoExcludedByDate: drs._autoExcludedByDate === true,
          _sourceRef: drs,
        });
      }
    }

    oGbThis.UnionList = result.filter(
      (oDocument: TripDocumentVM) => !oDocument.Exclude,
    );
    oGbThis.ExcludedUnionList = result.filter(
      (oDocument: TripDocumentVM) => oDocument.Exclude,
    );
  }

  // ------------------- API: Get Trip Data -------------------
  getTripClosingPageData(): void {
    const oDataInPackets = {
      AppVariableNames:
        'LGT_ADV_ROW_ID,LGT_INVOICE_PRINT_URL,LGT_TRIP_CLOSING_PRINT_URL,LGT_IS_CALL_ANGULAR_PRINT,LGT_IS_SHOW_TRIP_CLOSING_DATE_FILTER',
      AppListRefNames: 'DOCUMENT_TYPE,BILL_RECEIPT_TYPES,EMPTY_RUN_TYPE',
      EntityRowId: sGbEntityRowId,
    };

    oGbThis.oRestApiService.getPostApiResponse(
      'LGT_TRIP',
      'getEntryPageData',
      oDataInPackets,
      true,
      (oApiResponse: any) => {
        console.log('TripClosing fetch:', oApiResponse);

        oGbThis.oAppVariables = JSON.parse(
          oApiResponse.DataOutPackets['AppVariables'] || '{}',
        );
        oGbThis.oAppDataLists = JSON.parse(
          oApiResponse.DataOutPackets['DropdownList'] || '{}',
        );

        // Main DataEntity (TripDetail + children arrays)
        oGbThis.oDataEntity = JSON.parse(
          oApiResponse.DataOutPackets['DataEntity'] || '{}',
        );
        oGbThis.normalizeTripDetailHeaderFields();
        oGbThis.normalizeTripClosingDocumentFields();
        console.log(oGbThis.oDataEntity, 'test');

        // Empty records templates for each child type
        oGbThis.EmptyRunEmptyRecord = JSON.parse(
          oApiResponse.DataOutPackets['EmptyRunEmptyRecord'] || '{}',
        );
        oGbThis.AdvanceEmptyRecord = JSON.parse(
          oApiResponse.DataOutPackets['AdvanceEmptyRecord'] || '{}',
        );
        oGbThis.DieselEmptyRecord = JSON.parse(
          oApiResponse.DataOutPackets['DieselEmptyRecord'] || '{}',
        );
        oGbThis.FastagEmptyRecord = JSON.parse(
          oApiResponse.DataOutPackets['TollTaxDetailEmptyRecord'] || '{}',
        );
        oGbThis.LASEmptyRecord = JSON.parse(
          oApiResponse.DataOutPackets['LASEmptyRecord'] || '{}',
        );

        oGbThis.lasIndentRecord = JSON.parse(
          JSON.stringify(oGbThis.LASEmptyRecord),
        );
        oGbThis.emptyRunRecord = JSON.parse(
          JSON.stringify(oGbThis.EmptyRunEmptyRecord),
        );
        oGbThis.ensureEmptyRunComboObjects();
        oGbThis.advanceRecord = JSON.parse(
          JSON.stringify(oGbThis.AdvanceEmptyRecord),
        );
        oGbThis.ensureAdvanceRecordObjects();
        oGbThis.dieselRecord = JSON.parse(
          JSON.stringify(oGbThis.DieselEmptyRecord),
        );
        oGbThis.tolltaxdetailRecord = JSON.parse(
          JSON.stringify(oGbThis.FastagEmptyRecord),
        );

        oGbThis.buildUnionList();
        if (oGbThis.isTripClosingDateFilterEnabled() && (oGbThis.documentFromDate || oGbThis.documentToDate)) {
          oGbThis.applyDocumentDateFilter();
        }
        oGbThis.buildAdvanceVMList();
        oGbThis.refreshTripTabGridRows();
        ManageMsgPanel.showScreenMessage(
          MsgType.Info,
          oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsCreate(oGbThis.oDataEntity.TripDetail)
            ? 'Please enter data to create new entry'
            : 'Selected record is open, data can be modified and saved',
          'head',
        );
        oGbThis.lPageDataLoaded = Promise.resolve(true);
        oGbThis.setupTripHeaderComboTexts();

        // Set defaults for new entity
          if( oGbThis.oDataEntity.TripDetail.IsSettleNow ==1){
oGbThis.oDataEntity.TripDetail.IsSettleNow= true;
}
else{
oGbThis.oDataEntity.TripDetail.IsSettleNow= false;
}
if(oGbThis.oDataEntity.TripDetail.IsFinalClose){
   oGbThis.oDataEntity.TripDetail.IsFinaltrip = 1
}
else{
     oGbThis.oDataEntity.TripDetail.IsFinaltrip = 0;

}
        if (sGbEntityRowId === '-1') {
          oGbThis.oDataEntity.CreateUser =
            oGbThis.oLogisticSessionData.LoginUser.Code;
          oGbThis.oDataEntity.CreateDate = new Date();
        } else {
          oGbThis.oDataEntity.ModifyUser =
            oGbThis.oLogisticSessionData.LoginUser.Code;
          oGbThis.oDataEntity.ModifyDate = new Date();
        }
      },
    );
  }

  // ------------------- Save Trip Closing -------------------
  isSubmitting: boolean = false;
  isDetailSaving: boolean = false;

  /**
   * Persist child-grid changes immediately instead of waiting for the
   * page-level Save button.
   */
  private persistTripDetailChanges(
    sDetailName: string,
    fnAfterSave?: () => void,
    lShowSuccessMessage: boolean = true,
  ): void {
    if (!oGbThis.guardTripChildMutation(sDetailName)) {
      return;
    }

    const sKilometerError = oGbThis.validateNonNegativeTripKilometers();
    if (sKilometerError) {
      ManageMsgPanel.showScreenMessage(MsgType.Error, sKilometerError, 'head');
      return;
    }

    if (oGbThis.isDetailSaving || !oGbThis.oDataEntity?.TripDetail) {
      return;
    }

    oGbThis.isDetailSaving = true;
    oGbThis.BuildUIParameterList();
    oGbThis.oDataEntity.Exclusions = {
      LhsHead: oGbThis.ExcLhsList,
      DrsHead: oGbThis.ExcDrsList,
      AllLhsHead: oGbThis.AllLhsList,
      AllDrsHead: oGbThis.AllDrsList,
      Toll: oGbThis.ExcTollList,
      Fuel: oGbThis.ExcFuelList,
      Advance: oGbThis.ExcTripAdvanceList,
      EmptyRun: oGbThis.ExcEmptyRunList,
      TripExpenses: oGbThis.ExcTripExpenses,
    };

    const lSettleNow =
      oGbThis.oDataEntity.TripDetail.IsSettleNow === true ||
      oGbThis.oDataEntity.TripDetail.IsSettleNow === 1;
    oGbThis.oDataEntity.TripDetail.IsSettleNow = lSettleNow ? 1 : 0;

    const oSavedExclusions = JSON.parse(
      JSON.stringify(oGbThis.oDataEntity.Exclusions),
    );

    oGbThis.oRestApiService.getPostApiResponse(
      'LGT_TRIP',
      'saveEntityGraph',
      { DataEntity: JSON.stringify(oGbThis.oDataEntity) },
      true,
      (oApiResponse: any) => {
        oGbThis.isDetailSaving = false;

        if (oApiResponse?.Result < 0) {
          const sErrorMsg =
            oApiResponse?.ErrorMsg || `${sDetailName} save failed.`;
          ManageMsgPanel.showScreenMessage(MsgType.Error, sErrorMsg, 'head');
          return;
        }

        const sDataEntity = oApiResponse?.DataOutPackets?.DataEntity;
        if (sDataEntity) {
          oGbThis.oDataEntity = JSON.parse(sDataEntity);
          oGbThis.normalizeTripDetailHeaderFields();
          oGbThis.normalizeTripClosingDocumentFields();
          oGbThis.oDataEntity.Exclusions = oSavedExclusions;
          oGbThis.applySavedExclusionState(oSavedExclusions);
          oGbThis.buildUnionList();
          if (oGbThis.isTripClosingDateFilterEnabled() && (oGbThis.documentFromDate || oGbThis.documentToDate)) {
            oGbThis.applyDocumentDateFilter();
          }
          oGbThis.buildAdvanceVMList();
          oGbThis.refreshTripTabGridRows();
        }

        if (lShowSuccessMessage) {
          ManageMsgPanel.showScreenMessage(
            MsgType.Info,
            `${sDetailName} saved successfully.`,
            'head',
          );
        }

        if (fnAfterSave) {
          fnAfterSave();
        }
      },
    );
  }

  onSubmitForm(): void {
    const validationMsg = oGbThis.validateTripHeaderFields();
    if (validationMsg !== '') {
      ManageMsgPanel.showScreenMessage(MsgType.Error, validationMsg, 'head');
      return;
    }

    oGbThis.isSubmitting = true;
    oGbThis.BuildUIParameterList();
    oGbThis.oDataEntity.Exclusions = {
      LhsHead: oGbThis.ExcLhsList,
      DrsHead: oGbThis.ExcDrsList,
      AllLhsHead: oGbThis.AllLhsList,
      AllDrsHead: oGbThis.AllDrsList,
      Toll: oGbThis.ExcTollList,
      Fuel: oGbThis.ExcFuelList,
      Advance: oGbThis.ExcTripAdvanceList,
      EmptyRun: oGbThis.ExcEmptyRunList,
      TripExpenses: oGbThis.ExcTripExpenses,
    };
    if( oGbThis.oDataEntity.TripDetail.IsSettleNow){
oGbThis.oDataEntity.TripDetail.IsSettleNow= 1;
}
else{
oGbThis.oDataEntity.TripDetail.IsSettleNow= 0;
}

    const sUserEntryTripClosingEntityGraph = JSON.stringify(
      oGbThis.oDataEntity,
    );
    const oDataInPackets = { DataEntity: sUserEntryTripClosingEntityGraph };
    console.log(sUserEntryTripClosingEntityGraph, 'payload');

    if (confirm('Are you sure you want to save Trip Closing Entry?')) {
      oGbThis.oRestApiService.getPostApiResponse(
        'LGT_TRIP',
        'saveEntityGraph',
        oDataInPackets,
        true,
        (oApiResponse: any) => {
          if (oApiResponse.Result < 0) {
            const sErrorMsg =
              oApiResponse.ErrorMsg || 'Trip Closing Entry save failed.';
            console.error(sErrorMsg);
            ManageMsgPanel.showScreenMessage(MsgType.Error, sErrorMsg, 'head');
            oGbThis.oComboDialogService.openInfoDialog(
              'Save',
              'Save Failed',
              sErrorMsg,
              ['ok'],
            );
          } else {
            console.log('datapass', oApiResponse);
            oGbThis.oDataEntity = JSON.parse(
              oApiResponse.DataOutPackets['DataEntity'],
            );
            oGbThis.normalizeTripDetailHeaderFields();
            oGbThis.normalizeTripClosingDocumentFields();
            oGbThis.buildUnionList();
            if (oGbThis.isTripClosingDateFilterEnabled() && (oGbThis.documentFromDate || oGbThis.documentToDate)) {
              oGbThis.applyDocumentDateFilter();
            }
            oGbThis.buildAdvanceVMList();
            oGbThis.refreshTripTabGridRows();
            const statusMessage = oApiResponse.DataOutPackets.StatusMsg;
            console.log(statusMessage, "let's see");
            const updatedrowid = oApiResponse.DataOutPackets.DocRowId;
            console.log(
              'Data saved successfully:',
              oApiResponse.DataOutPackets,
            );

            oGbThis.oComboDialogService
              .openInfoDialog(
                'Save',
                'Save Status',
                oApiResponse.DataOutPackets['StatusMsg'],
                ['ok'],
              )
              .afterClosed()
              .subscribe(() => {
                if (sGbEntityRowId == '-1') {
                  ManageMsgPanel.showScreenMessage(
                    'info',
                    statusMessage,
                    oGbThis,
                  );

                  oGbThis.onClickGoToNewEntry('-1');
                } else {
                  ManageMsgPanel.showScreenMessage(
                    'info',
                    statusMessage,
                    oGbThis,
                  );

                  oGbThis.onClickGoToNewEntry(updatedrowid);
                }
              });
            console.log(
              'Data saved successfully:',
              oApiResponse.DataOutPackets,
            );
          }
          oGbThis.isSubmitting = false;
        },
      );
    } else {
      oGbThis.isSubmitting = false;
    }
  }

  isStartKmLocked(): boolean {
    const oTrip = oGbThis.oDataEntity?.TripDetail;
    return oGbThis.isTripClosedForEntry() || oTrip?.StartKmLocked === true;
  }

  get runningKm(): number {
    const oTrip = oGbThis.oDataEntity?.TripDetail;
    const nStartKm = Number(oTrip?.StartKm) || 0;
    const nCloseKm = Number(oTrip?.CloseKm) || 0;
    return Math.max(0, nCloseKm - nStartKm);
  }

  private populateStartKmFromPreviousTrip(): void {
    const oTrip = oGbThis.oDataEntity?.TripDetail;
    const sVehicleRowId = oTrip?.VehicleNo?.Code;
    if (!sVehicleRowId || sVehicleRowId === '-1') return;

    oGbThis.oRestApiService.getPostApiResponse(
      'LGT_TRIP',
      'getVehicleKmStatus',
      { VehicleRowId: sVehicleRowId, TripRowId: oTrip?.RowId ?? '-1' },
      true,
      (oApiResponse: any) => {
        const sPreviousCloseKm = oApiResponse?.DataOutPackets?.PreviousCloseKm;
        if (sPreviousCloseKm !== undefined && sPreviousCloseKm !== null && sPreviousCloseKm !== '') {
          oTrip.StartKm = Number(sPreviousCloseKm);
          oTrip.StartKmLocked = true;
        } else {
          // No previous close KM: the operator must be allowed to enter it.
          oTrip.StartKmLocked = false;
        }
      },
    );
  }

  
  onClickGoToNewEntry(sEntityRowId: any) {
    // let sRoutePath: string = "/App/lhs-entry";
    let sRoutePath: string = 'Tripclosingentry';
    // let sRoutePath: string = "PreCntrEntry";
    this.oRouter
      .navigateByUrl('/poc', { skipLocationChange: true })
      .then(() => {
        this.oRouter.navigate([sRoutePath], {
          queryParams: {
            LegacySessionId: sGbLegacySessionId,
            EntityRowId: sEntityRowId,
          },
          queryParamsHandling: null,
        });
      });
  }
  // ---------- Empty record templates ----------

  LASEmptyRecord: any;

  // ---------- Add functions ----------
  openEmptyRunModal() {
    if (!oGbThis.guardTripChildAddAction()) {
      return;
    }

    oGbThis.emptyRunRecord = JSON.parse(
      JSON.stringify(oGbThis.EmptyRunEmptyRecord || {}),
    );
    oGbThis.ensureEmptyRunComboObjects();

    oGbThis.showEmptyRunModal = true;
    oGbThis.setupEmptyRunModalCombos(true);

    setTimeout(() => {
      ManageMsgPanel.showScreenMessage(
        MsgType.Info,
        'Please Add Empty Run Entry',
        'emptyrun',
      );
    }, 50);

    console.log(oGbThis.EmptyRunEmptyRecord, 'cehck');
  }
  closeEmptyRunModal() {
    oGbThis.showEmptyRunModal = false;
  }

  closeAdvanceModal() {
    oGbThis.showAdvanceModal = false;
  }

  openDieselModal() {
    if (!oGbThis.guardTripChildAddAction()) {
      return;
    }

    oGbThis.persistTripDetailChanges('Trip', () => {
      oGbThis.tripId = oGbThis.oDataEntity.TripDetail.RowId;
      oGbThis.entityRowId = '-1';
      oGbThis.triptext = oGbThis.oDataEntity.TripDetail.TripId;
      oGbThis.vehicleId = oGbThis.oDataEntity.TripDetail.VehicleNo.Code;
      oGbThis.vehicleNo = oGbThis.oDataEntity.TripDetail.VehicleNo.Text;
      oGbThis.legacySessionId = sGbLegacySessionId;
      oGbThis.showDieselModal = true;
    }, false);
  }
  closetripevent(event: Event): void {
    const checkbox = event.target as HTMLInputElement;

    if (checkbox.checked) {
        // Checked → set today's date
        const today = new Date();

        this.oDataEntity.TripDetail.CloseDate =
            today.toISOString().split('T')[0];

        this.oDataEntity.TripDetail.IsFinalClose = true;
    } else {
        // Unchecked → clear date
        this.oDataEntity.TripDetail.CloseDate = '';

        this.oDataEntity.TripDetail.IsFinalClose = false;
    }
}
  closeDieselModal(lRefreshData: boolean = false) {
    this.showDieselModal = false;
    if (lRefreshData) {
      oGbThis.persistTripDetailChanges('Fuel');
    }
  }

  openLASModal() {
    if (!oGbThis.guardTripChildAddAction()) {
      return;
    }

    this.lasIndentRecord = { ...this.LASEmptyRecord };
    this.showLASModal = true;
  }
  closeLASModal() {
    this.showLASModal = false;
  }

  // ===== Save Functions =====
  saveEmptyRun() {
    if (!oGbThis.guardTripChildMutation('Empty Run')) {
      return;
    }

    let errors: string[] = [];
    this.ensureEmptyRunComboObjects();

    // 1. Km validation
    if (!this.emptyRunRecord.Km || this.emptyRunRecord.Km <= 0) {
      errors.push('Please enter a valid Km value.');
    }

    // 2. From Area validation
    if (
      !this.emptyRunRecord.FromArea ||
      !this.emptyRunRecord.FromArea.Text?.trim()
    ) {
      errors.push('Please select From Area.');
    }

    // 3. To Area validation
    if (
      !this.emptyRunRecord.ToArea ||
      !this.emptyRunRecord.ToArea.Text?.trim()
    ) {
      errors.push('Please select To Area.');
    }

    // 4. From Area cannot be same as To Area
    if (
      this.emptyRunRecord.FromArea?.Text?.trim() &&
      this.emptyRunRecord.ToArea?.Text?.trim() &&
      this.emptyRunRecord.FromArea.Text.trim().toLowerCase() ===
        this.emptyRunRecord.ToArea.Text.trim().toLowerCase()
    ) {
      errors.push('From Area and To Area cannot be the same.');
    }

    // If any error exists → show combined message
    if (errors.length > 0) {
      const finalMsg = errors.join(' ');
      ManageMsgPanel.showScreenMessage(MsgType.Error, finalMsg, 'emptyrun');
      return;
    }
    if (this.editingEmptyRunIndex != null) {
      // update existing record
      this.oDataEntity.EmptyRuns[this.editingEmptyRunIndex] = {
        ...this.emptyRunRecord,
      };
      oGbThis.markRecordAsUpdated(
        this.oDataEntity.EmptyRuns[this.editingEmptyRunIndex],
      );
    } else {
      // add as new record
      this.oDataEntity.EmptyRuns.push({ ...this.emptyRunRecord });
    }

    oGbThis.refreshTripTabGridRows();
    oGbThis.closeEmptyRunModal();
    this.editingEmptyRunIndex = null; // reset after saving
    const modalCloseButton = document.querySelector(
      '#AddNewItem [data-bs-dismiss="modal"]',
    ) as HTMLButtonElement;
    if (modalCloseButton) {
      modalCloseButton.click(); // Trigger the click event on the close button
    }
    oGbThis.persistTripDetailChanges('Empty Run');
  }
  tollTaxList: any[] = [];
  editingIndexTollTax: number | null = null;
  addTollTaxRecord(rec: any) {
    if (!oGbThis.guardTripChildMutation('Fastag')) {
      return;
    }

    if (oGbThis.editingIndexTollTax == null) {
      oGbThis.oDataEntity.TollTaxDetails.push(rec);
    } else {
      oGbThis.oDataEntity.TollTaxDetails[oGbThis.editingIndexTollTax] = rec;
    }

    // Ensure the list exists

    oGbThis.tolltaxdetailRecord = JSON.parse(
      JSON.stringify(oGbThis.FastagEmptyRecord),
    );
    // ManageMsgPa
    console.log(
      'Updated TollTaxDetails list:',
      oGbThis.oDataEntity.TollTaxDetails,
    );
    oGbThis.refreshTripTabGridRows();
    oGbThis.persistTripDetailChanges('Fastag');
  }

  saveDiesel() {
    if (!oGbThis.guardTripChildMutation('Fuel')) {
      return;
    }

    if (this.editingDieselIndex != null) {
      // update existing record
      this.oDataEntity.Diesels[this.editingDieselIndex] = {
        ...this.dieselRecord,
      };
    } else {
      // add as new record
      this.oDataEntity.Diesels.push({ ...this.dieselRecord });
    }

    oGbThis.refreshTripTabGridRows();
    this.closeDieselModal();
    this.editingDieselIndex = null; // reset after saving
  }

  saveLASIndent() {
    if (!oGbThis.guardTripChildMutation('LAS / Indent')) {
      return;
    }

    if (!this.oDataEntity.LASIndents) this.oDataEntity.LASIndents = [];
    const index = this.oDataEntity.LASIndents.findIndex(
      (r) => r.RowId === this.lasIndentRecord.RowId,
    );
    if (index > -1)
      this.oDataEntity.LASIndents[index] = { ...this.lasIndentRecord };
    else this.oDataEntity.LASIndents.push({ ...this.lasIndentRecord });
    this.closeLASModal();
  }

  // ===== Edit/Delete Functions =====
  editEmptyRun(rec: any, idx: number) {
    setTimeout(() => {
      ManageMsgPanel.showScreenMessage(
        MsgType.Info,
        'Please Edit EmptyRun Entry',
        'emptyrun',
      );
    }, 50);
    oGbThis.editingEmptyRunIndex = idx;
    oGbThis.emptyRunRecord = { ...rec };
    oGbThis.ensureEmptyRunComboObjects();
    // console.log(oGbThis.emptyRunRecord,"concept clarification");
    oGbThis.showEmptyRunModal = true;
    oGbThis.setupEmptyRunModalCombos(false);
  }
  deleteEmptyRun(index: number) {
    // capture it first
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(
      index,
      oGbThis.oDataEntity.EmptyRuns,
    );
    oGbThis.refreshTripTabGridRows();
    oGbThis.persistTripDetailChanges('Empty Run');
    // mark/delete
    // then remove from array
  }

  buildAdvanceVMList() {
    const list: AdvanceVM[] = [];

    const mapCommon = (
      src: any,
      source: 'LHS' | 'FIRSTMILE' | 'DRS',
      idx: number,
    ): AdvanceVM => {
      oGbThis.normalizeAdvanceDocumentRecord(src, source);

      const isPaymentSource =
        source === 'LHS' || source === 'FIRSTMILE' || source === 'DRS';

      return {
        Source: source,
        SourceIndex: idx,

        RowId: src.RowId,
        ParentRowId: src.ParentRowId ?? null,

        Amount: src.Amount ?? 0,

        /* ---------- Payment-related (always safe objects) ---------- */
        PayMode: isPaymentSource ? (src.PayMode ?? emptyCombo()) : emptyCombo(),
        BankName: isPaymentSource
          ? (src.BankName ?? emptyCombo())
          : emptyCombo(),
        PayableAtBranch: isPaymentSource
          ? (src.PayableAtBranch ?? emptyCombo())
          : emptyCombo(),

        PayDate: isPaymentSource ? (src.PayDate ?? emptyDate()) : emptyDate(),
        ChequeOrTransactionDate: isPaymentSource
          ? (src.ChequeOrTransactionDate ?? emptyDate())
          : emptyDate(),

        ChequeOrTransactionId: isPaymentSource
          ? (src.ChequeOrTransactionId ?? '')
          : '',

        /* ---------- Document info ---------- */
        DocType: src.DocType ?? emptyCombo(),
        DocNo: src.DocNo ?? emptyCombo(),

        /* ---------- State ---------- */
        DataState: src.DataState,
        Remarks: src.Remarks ?? src.Remark ?? null,
        Exclude: src.Exclude ?? false,
        IsExcluded: src.IsExcluded ?? false,

        __ref: src,
      };
    };

    const emptyCombo = () => ({
      Code: '-1',
      Text: null,
    });

    const emptyDate = () => ({
      EntryFormat: 'dd/MM/yyyy',
      EntryValue: null,
      SqlValue: null,
    });

    /* ---------------- LHS ---------------- */
    oGbThis.oDataEntity.LhsAdvances.forEach((a, i) => {
      if (!oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(a)) {
        list.push(mapCommon(a, 'LHS', i));
      }
    });

    /* ---------------- FIRST MILE ---------------- */
    oGbThis.oDataEntity.FirstMileCharges.forEach((a, i) => {
      if (!oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(a)) {
        list.push(mapCommon(a, 'FIRSTMILE', i));
      }
    });

    /* ---------------- DRS ---------------- */
    oGbThis.oDataEntity.DrsCharges.forEach((a, i) => {
      if (!oGbThis.oRafaiOrmWrapper.isDataRecordMarkedAsDeleted(a)) {
        list.push(mapCommon(a, 'DRS', i));
      }
    });

    oGbThis.oDataEntity.Advances = list;
    oGbThis.refreshTripTabGridRows();
    console.log(list, 'build');
  }

  editingAdvanceVM: any;
  openAdvanceModal() {
    if (!oGbThis.guardTripChildAddAction()) {
      return;
    }

    oGbThis.persistTripDetailChanges('Trip', () => {
      oGbThis.showNewAdvanceModal();
    }, false);
  }

  private showNewAdvanceModal(): void {
    oGbThis.advanceRecord = JSON.parse(
      JSON.stringify(oGbThis.AdvanceEmptyRecord || {}),
    );
    
    oGbThis.ensureAdvanceRecordObjects();
    oGbThis.applyDefaultAdvancePayableBranch();
    oGbThis.setupAdvanceDateInputs();
    oGbThis.syncAdvanceDocTypeFromList();
    console.log(oGbThis.AdvanceEmptyRecord);
    // show modal first so the HTML edxists
    oGbThis.editingAdvanceVM = null;
    oGbThis.showAdvanceModal = true;
    oGbThis.setupAdvanceModalCombos(true);
    if (
    this.advancePayDateInput === null ||
    this.advancePayDateInput === undefined ||
    this.advancePayDateInput === ''
) {
    this.advancePayDateInput = new Date().toISOString().split('T')[0];
}
    // give angular time to render then show message
    setTimeout(() => {
      ManageMsgPanel.showScreenMessage(
        MsgType.Info,
        'Please Add Advance Entry',
        'advance',
      );
    }, 50);
  }

  editAdvance(vm: AdvanceVM) {
    oGbThis.editingAdvanceVM = vm;

    // clone so modal edits don’t mutate live entity
    oGbThis.advanceRecord = JSON.parse(JSON.stringify(vm));
    oGbThis.ensureAdvanceRecordObjects();
    oGbThis.setupAdvanceDateInputs();
    oGbThis.syncAdvanceDocTypeFromList(vm.Source);
    console.log(oGbThis.advanceRecord, 'pissed');

    oGbThis.showAdvanceModal = true;
    oGbThis.setupAdvanceModalCombos(false);

    setTimeout(() => {
      ManageMsgPanel.showScreenMessage(
        MsgType.Info,
        'Please Edit Advance Entry',
        'advance',
      );
    }, 50);
  }

  deleteAdvance(vm: AdvanceVM) {
    const target =
      vm.Source === 'LHS'
        ? oGbThis.oDataEntity.LhsAdvances
        : vm.Source === 'FIRSTMILE'
          ? oGbThis.oDataEntity.FirstMileCharges
          : oGbThis.oDataEntity.DrsCharges;

    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(vm.SourceIndex, target);

    oGbThis.buildAdvanceVMList();
    oGbThis.persistTripDetailChanges('Advance');
  }

  saveAdvance() {
    if (!oGbThis.guardTripChildMutation('Advance')) {
      return;
    }

    let errors: string[] = [];
    oGbThis.ensureAdvanceRecordObjects();
    oGbThis.onAdvanceDateChange('PayDate', oGbThis.advancePayDateInput);
    oGbThis.onAdvanceDateChange(
      'ChequeOrTransactionDate',
      oGbThis.advanceTransactionDateInput,
    );
    oGbThis.syncAdvanceDocTypeFromList(oGbThis.editingAdvanceVM?.Source);
    const isMissingCombo = (oCombo: any): boolean => {
      const sCode = (oCombo?.Code ?? '').toString().trim();
      return !sCode || sCode === '-1';
    };
    const sDocType = (oGbThis.advanceRecord.DocType?.Text || '')
      .toString()
      .trim()
      .toUpperCase();
    const nAmount = Number(oGbThis.advanceRecord.Amount || 0);
    const oSelectedPayMode = (
      oGbThis.oAppDataLists?.BILL_RECEIPT_TYPES || []
    ).find(
      (oOption: any) =>
        String(oOption.Code) === String(oGbThis.advanceRecord.PayMode?.Code),
    );
    if (oSelectedPayMode) {
      oGbThis.advanceRecord.PayMode.Text = oSelectedPayMode.Text;
    }

    if (!Number.isFinite(nAmount) || nAmount <= 0) {
      errors.push('Please enter an amount.');
    }

    if (isMissingCombo(oGbThis.advanceRecord.PayMode) && oGbThis.advanceRecord.DocType.Text !='DRS') {
      errors.push('Please select a mode of pay.');
    }

    if (oGbThis.isDateValueMissing(oGbThis.advanceRecord.PayDate)  && oGbThis.advanceRecord.DocType.Text !='DRS') {
      errors.push('Please enter date of pay.');
    }

    if (isMissingCombo(oGbThis.advanceRecord.PayableAtBranch)  && oGbThis.advanceRecord.DocType.Text !='DRS') {
      errors.push('Please select payable at branch.');
    }

    if (oGbThis.isAdvancePaymentInstrumentRequired()  && oGbThis.advanceRecord.DocType.Text !='DRS') {
      if (isMissingCombo(oGbThis.advanceRecord.BankName)) {
        errors.push('Please select bank name.');
      }

      if (oGbThis.isDateValueMissing(oGbThis.advanceRecord.ChequeOrTransactionDate)) {
        errors.push('Please enter cheque / transaction date.');
      }
      if (!(oGbThis.advanceRecord.ChequeOrTransactionId ?? '').toString().trim()) {
        errors.push('Please enter cheque / transaction number.');
      }
    }

    if (errors.length > 0) {
      ManageMsgPanel.showScreenMessage(
        MsgType.Error,
        errors.join(' '),
        'advance',
      );
      return;
    }

    const oPersistAdvanceRecord = oGbThis.getAdvancePersistRecord(
      oGbThis.advanceRecord,
    );

    if (oGbThis.editingAdvanceVM) {
      // ✅ FIX: mutate original object
      Object.assign(oGbThis.editingAdvanceVM.__ref, oPersistAdvanceRecord);
      oGbThis.markRecordAsUpdated(oGbThis.editingAdvanceVM.__ref);
    } else {
      // ❌ ALSO A BUG HERE (see below)
      if (sDocType === 'FIRSTMILE') {
        oGbThis.oDataEntity.FirstMileCharges.push(oPersistAdvanceRecord);
      } else if (sDocType === 'DRS') {
        console.log("oGbThis.oDataEntity.DrsCharges",oGbThis.oDataEntity.DrsCharges)
        console.log("Records For Push",oPersistAdvanceRecord)
        
        oGbThis.oDataEntity.DrsCharges.push(oPersistAdvanceRecord);
      } else {
        oGbThis.oDataEntity.LhsAdvances.push(oPersistAdvanceRecord);
      }
    }

    oGbThis.editingAdvanceVM = null;
    oGbThis.buildAdvanceVMList();
    oGbThis.closeAdvanceModal();
    oGbThis.persistTripDetailChanges('Advance');
  }

  editDiesel(rowId: string) {
    // Existing record: just set the entityRowId for the modal to fetch

    this.tripId = this.oDataEntity.TripDetail.RowId;

    this.entityRowId = rowId.toString();
    this.triptext = this.oDataEntity.TripDetail.TripId;
    this.vehicleId = this.oDataEntity.TripDetail.VehicleNo.Code;
    this.vehicleNo = this.oDataEntity.TripDetail.VehicleNo.Text;
    this.legacySessionId = sGbLegacySessionId;

    this.showDieselModal = true;
  }
  deleteDiesel(index: number) {
    oGbThis.oRafaiOrmWrapper.markOrDeleteDataRecord(
      index,
      oGbThis.oDataEntity.Diesels,
    );
    oGbThis.refreshTripTabGridRows();
    oGbThis.persistTripDetailChanges('Fuel');
  }

  // editLASIndent(type: string, recId: string): void {
  //   let url = '';
  //   if (type == 'LHS') {
  //     url = oGbThis.oRouter.serializeUrl(
  //       oGbThis.oRouter.createUrlTree(
  //         ['LhsEntry'],
  //         {
  //           queryParams: {
  //             LegacySessionId: sGbLegacySessionId,
  //             EntityRowId: recId
  //           }
  //         }
  //       )
  //     );
  //       url = buildLegacyUrl(this.oRouter, ['/App', 'GodownStock'], sGbLegacySessionId);
  //   }
  //   else {
  //     console.log(recId, "to drs");
  //     url = oGbThis.oRouter.serializeUrl(
  //       oGbThis.oRouter.createUrlTree(
  //         ['DRSEntry'],
  //         {
  //           queryParams: {
  //             LegacySessionId: sGbLegacySessionId,
  //             EntityRowId: recId
  //           }
  //         }
  //       )
  //     );

  //   }

  //   window.open(url, '_blank');
  // }

  // ------------------- Validation -------------------

  editLASIndent(type: string, recId: string): void {
    let url = '';

    if (type == 'LHS') {
      url = buildLegacyUrl(
        this.oRouter,
        ['/App', 'LhsEntry'],
        sGbLegacySessionId,
        { EntityRowId: recId },
      );
    } else {
      console.log(recId, 'to drs');
      url = buildLegacyUrl(
        this.oRouter,
        ['/App', 'DRSEntry'],
        sGbLegacySessionId,
        { EntityRowId: recId },
      );
    }

    window.open(url, '_blank');
  }

  openTripUpload(sRoute: 'FuelUpload' | 'ExpenseUpload' | 'FastagUpload'): void {
    const url = buildLegacyUrl(
      this.oRouter,
      ['/App', sRoute],
      sGbLegacySessionId,
    );
    window.open(url, '_blank', 'noopener,noreferrer');
  }

  managePresaveValidation(): string {
    let msg = '';

    if (!this.oDataEntity?.TripDetail?.TripId?.trim()) {
      msg += 'Trip Id is missing. ';
    }

    if (!this.oDataEntity?.TripDetail?.VehicleNo?.trim()) {
      msg += 'Please select Vehicle. ';
    }

    if (!this.oDataEntity?.TripDetail?.DriverName?.trim()) {
      msg += 'Please enter Driver Name. ';
    }

    // Validate children if needed (emptyrun/advance/diesel etc.)
    if (!this.oDataEntity?.Fastags || this.oDataEntity.Fastags.length === 0) {
      msg += 'Please add at least one Fastag entry. ';
    }

    return msg.trim();
  }
}
