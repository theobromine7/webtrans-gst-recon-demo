import { readReportResponse } from './vehicle-profitability.response';

describe('Vehicle profitability Tools result contract', () => {
  it('uses Result2/3/4 after successful metadata', () => {
    const result = readReportResponse({ Result: 1, oDataOutPackets: {
      Result1: [{ status: 'Ready', asOfUtc: '2026-10-20T00:00:00Z' }],
      Result2: [], Result3: [], Result4: []
    }});
    expect(result.data.vehicles.length).toBe(0);
    expect(result.data.asOfUtc).toBe('2026-10-20T00:00:00Z');
  });
  it('does not convert a Tools error into an empty successful report', () => {
    expect(() => readReportResponse({ Result: -1, ErrorMsg: 'SP unavailable' })).toThrowError('SP unavailable');
  });
  it('shows schema failures separately from financial data', () => {
    const result = readReportResponse({ Result: 1, oDataOutPackets: {
      Result1: [{ status: 'SchemaMissing', message: 'Missing trip source' }],
      Result2: [{ tableName: 'tbl_trip', columnName: 'row_id' }]
    }});
    expect(result.data).toBeNull();
    expect(result.missing.length).toBe(1);
    expect(result.message).toBe('Missing trip source');
  });
  it('rejects incomplete result sets and unexpected SP versions', () => {
    expect(() => readReportResponse({ Result: 1, oDataOutPackets: {} })).toThrow();
    expect(() => readReportResponse({ Result: 1, oDataOutPackets: {
      Result1: [{ status: 'Ready' }], Result2: [], Result3: []
    }})).toThrow();
  });
});
