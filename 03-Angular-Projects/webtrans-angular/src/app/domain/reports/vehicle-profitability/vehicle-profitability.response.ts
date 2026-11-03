import { ReportData } from './vehicle-profitability.models';

export interface ReportResponse {
  data: ReportData | null;
  message: string;
  missing: { tableName: string; columnName: string }[];
}

/** Tools API result-set contract; never turn a failed/malformed response into zero financials. */
export function readReportResponse(response: any): ReportResponse {
  if (!response || Number(response.Result) !== 1) {
    throw new Error(response?.ErrorMsg || 'The Tools API could not execute the vehicle profitability procedure.');
  }
  const packets = response.oDataOutPackets;
  const metadata = packets?.Result1?.[0];
  if (!metadata || typeof metadata.status !== 'string') {
    throw new Error('Unexpected report response. Deploy the matching vehicle profitability stored procedure.');
  }
  if (metadata.status !== 'Ready') {
    return {
      data: null,
      message: metadata.message || 'The report source is not ready.',
      missing: metadata.status === 'SchemaMissing' && Array.isArray(packets.Result2) ? packets.Result2 : []
    };
  }
  if (![packets.Result2, packets.Result3, packets.Result4].every(Array.isArray)) {
    throw new Error('Incomplete report response: vehicles, trips and source entries are required.');
  }
  return {
    data: {
      vehicles: packets.Result2,
      trips: packets.Result3,
      entries: packets.Result4,
      asOfUtc: metadata.asOfUtc,
      warnings: [
        'Scope: company vehicles across the requested date range; branch is informational and does not restrict the query.',
        'Recorded trip contribution only. Maintenance, fixed costs, depreciation and interest are not integrated.',
        'Revenue uses one selected basis: Freight @FRT charges or allocated LR values; the two bases are never added together.',
        'Live distance metrics remain unavailable until the migrated distance fields are verified.',
        'Pending/unmapped expense statuses remain included and flagged for review.'
      ]
    },
    message: '',
    missing: []
  };
}
