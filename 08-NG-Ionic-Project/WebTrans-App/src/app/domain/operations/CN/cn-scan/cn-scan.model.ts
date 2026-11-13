/**
 * The shape the backend's `extractCnFromImage` returns in DataOutPackets["CnScan"]
 * (see LogisticsCoreApi/ExternalDataServices/CnScanExtractionService.cs). The AI
 * Scan-to-Create CN flow consumes this to pre-fill a NEW CN the operator reviews
 * and saves - it is never saved automatically.
 */

/** One extracted head/item field, with the confidence the reader assigned it. */
export interface CnScanField {
  /** Display value (for a ref field, the resolved Text). */
  value: string;
  /** Resolved master code (ref fields only: Consignor / Consignee / areas). */
  code?: string;
  /** Resolved master text (ref fields only). */
  text?: string;
  /** 0..1; EWB-sourced and master-matched fields are 1. */
  confidence: number;
  /** True when confidence is below the backend's threshold - highlight it. */
  lowConfidence: boolean;
  /** 'ewb' (E-Way Bill API), 'match' (party resolver) or 'ai' (vision). */
  source: string;
}

/** A consignor/consignee the backend matched (or flagged for creation). */
export interface CnScanParty {
  /** Master code when matched; '' / '-1' when it needs creating. */
  code: string;
  text: string;
  gstNo: string;
  /** true valid, false invalid checksum/format, null unregistered (URP/blank). */
  gstinValid: boolean | null;
  matched: boolean;
  needsCreation: boolean;
  /** EWB path only: the party was newly created in the master by the EWB resolver. */
  isNew: boolean;
}

/**
 * Stages shown on the AI processing screen. Each one advances on a REAL event in the
 * pipeline (capture returned, backend responded, fields mapped, dependent lookups done) -
 * never on a timer or a fake percentage. "extracting" covers the AI's own
 * enhance/detect/read work, which happens server-side and is not separately observable,
 * so it is one step with a descriptive sub-label.
 */
export type CnScanStage = 'captured' | 'extracting' | 'mapping' | 'dependents' | 'completing';

export interface CnScanStageDef {
  key: CnScanStage;
  label: string;
  sub?: string;
}

export const CN_SCAN_STAGES: readonly CnScanStageDef[] = [
  { key: 'captured',   label: 'Document captured',             sub: 'Document captured and enhanced' },
  { key: 'extracting', label: 'Reading with AI',              sub: 'Detecting & extracting with neural precision' },
  { key: 'mapping',    label: 'Filling your CN',              sub: 'Placing values into your CN form' },
  { key: 'dependents', label: 'Linking party & branch details', sub: 'Matching parties, areas and branches' },
  { key: 'completing', label: 'Almost done',                  sub: 'Finalising your consignment note' },
];

export interface CnScanResult {
  /** True when the E-Way Bill API was the source of truth (AI only gap-filled). */
  ewbUsed: boolean;
  /** Head fields keyed by CN field name (Consignor, Consignee, CollectionArea,
   *  DeliveryArea, EwayBillNumber, VehicleNo, LrDate). */
  head: Record<string, CnScanField>;
  /** One object per goods line, keyed by item field name. */
  items: Record<string, CnScanField>[];
  parties: { consignor?: CnScanParty; consignee?: CnScanParty };
  /** Operator-facing notes (unmatched parties, invalid GSTIN, EWB fetch failed). */
  warnings: string[];
}
