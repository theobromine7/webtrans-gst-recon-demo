import { HttpClient } from '@angular/common/http';
import { Injectable } from '@angular/core';
import { map, Observable } from 'rxjs';
import { LocalStorageService } from '../../../framework/core/localstorage.service';
import { BranchPerformanceRow } from './branch-performance.models';
import { RestApiService } from '../../../framework/core/restapi.service';

const sGbComponentId = 'LGT_TOOLS';

type StoredProcedureValue = string | number | boolean | null;
type StoredProcedureRow = Record<string, StoredProcedureValue>;
type StoredProcedureResultSets = StoredProcedureRow[][];

interface UiFlowOutputWrap {
  result?: number;
  Result?: number;
  errorMsg?: string;
  ErrorMsg?: string;
  oDataOutPackets?: Record<string, unknown>;
  dataOutPackets?: Record<string, unknown>;
  DataOutPackets?: Record<string, unknown>;
}

@Injectable({ providedIn: 'root' })
export class BranchPerformanceService {
  //private readonly sWebStdApiUrl = '/api/UiFlowDispatcher/Main';

  constructor(
    private readonly http: HttpClient,
    private readonly localStorageService: LocalStorageService,
    private readonly restApiService: RestApiService
  ) {}

  getRows(fromDate: string, toDate: string): Observable<BranchPerformanceRow[]> {
    return this.executeStoredProcedure(
      'dbo.Sp_TabluBranchPerformanceReport',
      { FromDate: fromDate, ToDate: toDate },
      1
    ).pipe(map((resultSets) => this.set(resultSets, 0).map((row) => this.mapRow(row))));
  }

  private executeStoredProcedure(
    spName: string,
    parameters: Record<string, string | number | null>,
    resultSetCount: number
  ): Observable<StoredProcedureResultSets> {
    const oApiInputWrap = {
      ComponentId: sGbComponentId,
      FlowContext: 'executesp',
      DataInPackets: {
        ProcedureName: spName,
        Parms: this.toProcedureParms(parameters),
        SendSessionData: 'False'
      },
      CoreSessionData: {
        LegacySessionId: this.getLegacySessionId(),
        NewSessionId: '',
        SecurityToken: '',
        UniqueDataSubmitId: ''
      },
      LogisticSessionData: this.getSessionData()
    };

    const sWebApiUrl = this.restApiService.getapiurl();
    return this.http.post<UiFlowOutputWrap>(sWebApiUrl, oApiInputWrap).pipe(
      map((response) => {
        const result = response.result ?? response.Result ?? -1;
        const packets = response.oDataOutPackets ?? response.dataOutPackets ?? response.DataOutPackets ?? {};
        if (result < 0) {
          throw new Error(response.errorMsg ?? response.ErrorMsg ?? 'Stored procedure execution failed.');
        }

        return this.readResultSets(packets, resultSetCount);
      })
    );
  }

  private mapRow(row: StoredProcedureRow): BranchPerformanceRow {
    return {
      lrNo: this.text(row, 'LrNo'),
      lrDate: this.text(row, 'creation_dt'),
      fromBranch: this.text(row, 'FromBranch'),
      toBranch: this.text(row, 'ToBranch'),
      fromControlingBranch: this.text(row, 'FromControlingBranch'),
      toControlingBranch: this.text(row, 'ToControlingBranch'),
      consignor: this.text(row, 'Consignor'),
      consignee: this.text(row, 'Consignee'),
      payType: this.text(row, 'PayType'),
      lrType: this.firstText(row, ['Lr_Type', 'LrType']),
      lrStatus: this.firstText(row, ['Lstatus', 'LrStatus']),
      companyName: this.text(row, 'CompanyName'),
      department: this.text(row, 'Department'),
      billingBranch: this.text(row, 'BillingBranch'),
      billingParty: this.text(row, 'BillingParty'),
      totalQuantity: this.number(row, 'TotalQty'),
      totalWeight: this.number(row, 'TotalWeight'),
      totalAmount: this.firstNumber(row, ['grand_total', 'TotalAmount', 'invoice_value']),
      invoiceValue: this.number(row, 'invoice_value')
    };
  }

  private getSessionData(): any {
    const sessionData = this.localStorageService.getSessionData();
    if (sessionData) {
      return sessionData;
    }

    return {
      LoginBranch: { Code: '268436206', Text: 'BRA' },
      LoginAccount: { Code: '268435457', Text: 'FCL' },
      LoginDept: { Code: '268435547', Text: 'Operation' },
      LoginUser: { Code: 'U1001', Text: 'U1001' }
    };
  }

  private getLegacySessionId(): string {
    const sessionData: any = this.localStorageService.getSessionData();
    return this.localStorageService.getData('LegacySessionId')
      || sessionData?.LegacySessionId
      || '';
  }

  private toProcedureParms(parameters: Record<string, string | number | null>): string {
    const normalized: Record<string, string> = {};
    Object.keys(parameters).forEach((key) => {
      const value = parameters[key];
      normalized[key] = value === null || value === undefined ? '' : String(value);
    });

    return JSON.stringify(normalized);
  }

  private readResultSets(packets: Record<string, unknown>, resultSetCount: number): StoredProcedureResultSets {
    const resultSetsPacket = packets['ResultSets'] ?? packets['resultSets'];
    if (resultSetsPacket) {
      return Array.isArray(resultSetsPacket)
        ? resultSetsPacket as StoredProcedureResultSets
        : JSON.parse(String(resultSetsPacket)) as StoredProcedureResultSets;
    }

    const resultSets: StoredProcedureResultSets = [];
    for (let index = 1; index <= resultSetCount; index++) {
      resultSets.push(this.readRows(
        packets[`Result${index}`]
        ?? packets[`result${index}`]
        ?? packets[`Table${index - 1}`]
        ?? packets[`Table${index}`]
      ));
    }

    if (resultSets.some((rows) => rows.length > 0)) {
      return resultSets;
    }

    return Object.keys(packets)
      .filter((key) => /^Table\d+$/i.test(key))
      .sort((left, right) => Number(left.replace(/\D/g, '')) - Number(right.replace(/\D/g, '')))
      .map((key) => this.readRows(packets[key]));
  }

  private readRows(packet: unknown): StoredProcedureRow[] {
    if (Array.isArray(packet)) {
      return packet as StoredProcedureRow[];
    }
    if (typeof packet === 'string' && packet.trim().length > 0) {
      return JSON.parse(packet) as StoredProcedureRow[];
    }
    return [];
  }

  private set(resultSets: StoredProcedureResultSets, index: number): StoredProcedureRow[] {
    return resultSets[index] ?? [];
  }

  private text(row: StoredProcedureRow, key: string): string {
    const value = this.value(row, key);
    return value === null || value === undefined ? '' : String(value);
  }

  private firstText(row: StoredProcedureRow, keys: string[]): string {
    for (const key of keys) {
      const value = this.text(row, key);
      if (value.trim().length > 0) {
        return value;
      }
    }

    return '';
  }

  private number(row: StoredProcedureRow, key: string): number {
    const value = this.value(row, key);
    const parsed = typeof value === 'number' ? value : Number(value ?? 0);
    return Number.isFinite(parsed) ? parsed : 0;
  }

  private firstNumber(row: StoredProcedureRow, keys: string[]): number {
    for (const key of keys) {
      const value = this.number(row, key);
      if (value !== 0) {
        return value;
      }
    }

    return 0;
  }

  private value(row: StoredProcedureRow, key: string): StoredProcedureValue | undefined {
    if (key in row) {
      return row[key];
    }

    const matchingKey = Object.keys(row).find((candidate) => candidate.toLowerCase() === key.toLowerCase());
    return matchingKey ? row[matchingKey] : undefined;
  }
}
