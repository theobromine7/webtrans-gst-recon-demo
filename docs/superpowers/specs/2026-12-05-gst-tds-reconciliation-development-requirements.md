# GST & TDS Reconciliation — Final Development Requirements
### Written against the Webtrans codebase conventions

**Date:** 05-Dec-2026 (rev. 06-Dec-2026 after `WEBTRANS_FTCUAT` study)
**Status:** Final — build specification
**Audience:** Webtrans backend, frontend and SQL developers
**Companion documents:**
- `2026-12-05-gst-tds-reconciliation-requirements.md` (business requirements)
- `2026-12-05-project-structure-and-practices.md` (architecture & conventions)
- `2026-12-06-ftcuat-db-study-and-refined-analysis.md` (target-DB study and addendum)
- `2026-12-06-gstr1-2b-3b-reconciliation-plan.md` (return-native GST plan)

---

## 0. Decision in one paragraph

The feature **must be delivered as an additive, in-repo module** — not a separate application.
It uses the existing `UiFlowDispatcher` request contract (`ComponentId` + `FlowContext` +
`ApiInputWrap`/`ApiOutputWrap`), the existing `BaseUiDataServicesHandler` / `DataAccess`
layering, the existing Angular 13 NgModule + `RestApiService` frontend, the existing SQL
Server schema and report framework, and the existing SQL deployment process.

It **must not** change invoice/payment posting logic, add status columns to transactional
tables, introduce a second authentication scheme, or require changes to `Program.cs`,
`LogisticsUI.csproj` references, or the Angular bootstrap. Integration consists of **adding
files plus four registration points** (component registry, session menu list, route, SQL
report config).

This is why the module will be understandable to the existing team: every construct in it
already exists elsewhere in the product (`TDSDataService`, `ReportsDataAccess`,
`gstrreport.component.ts`, `lgt_sp_gstr1_report_grid`, `s_report_config`).

### 0.1 Target-DB addendum — `WEBTRANS_FTCUAT` (06-Dec-2026)

The feature must run against **two schema variants**, not one:

| Variant | Example DB | Sales invoice tables | GST representation |
|---|---|---|---|
| `MIGRATED` | `WEBTRANS_NCCGROUPTEST` | `TBL_CHALLEN_HEAD_SALES` / `TBL_CHALLEN_DETAILS_SALES` | header tax columns |
| `LEGACY` | `WEBTRANS_FTCUAT` | `TBL_CHALLEN_HEAD` / `TBL_CHALLEN_DETAILS` | CGST/SGST/IGST **charge lines** via `TBL_CHRG_HEAD` |

`WEBTRANS_FTCUAT` is a legacy, pre-migration database. It **lacks** the framework objects
the Angular product depends on: `rwf_sp_getLoginSessionData`, `rwf_sp_getLegacySessionData`,
`lgt_sp_getUserCred`, `s_report_config`, `s_logical_sql_config`, `TBL_COMPONENT_MASTER`,
`TBL_STATEWISEUSERDATA`, `TBL_TDS_DETAIL`, `TBL_PARTY_TDSCAT`, and all sequences.

Therefore:

1. **Gate G0 is mandatory.** Do not start Angular integration until login, session, report
   config and menu seeding work against the target DB. Prove it with an existing screen.
2. If the client remains on the legacy UI, deliver the screens on the ASPX /
   `TBL_REPORT_HEAD` stack instead of Angular. This is a project decision, not a coding one.
3. All book-side extraction must go through **schema-variant adapters** into the normalized
   `TBL_RECON_BOOK_DOC` table (see §7.2 and §7.5). Matching logic must never read `*_SALES` or
   `TBL_CHALLEN_*` tables directly.
4. In `FTCUAT`, GST must be detected from **tax charge lines**; `chkIsgst` is 0/NULL on every
   invoice and `gst_per`/`gst_type`/HSN are effectively empty.
5. Place of supply comes from the customer billing address state
   (`TBL_BUS_CUST.bc_billing2address → TBL_ADDRESS.address2state → TBL_STATE.state_code`),
   not from the invoice header.
6. Phase 1 GST is **return-native**: GSTR-1 is the filed sales truth, GSTR-2B is the
   purchase/ITC truth, and GSTR-3B is the final summary control. GSTR-1 must carry B2B
   detail and B2C aggregate; B2C is not invoice-matched against 2B/2A. Scope the first
   release to the GSTIN-bearing/e-invoiced subset (≈65–69k invoices, FY2022-23 onward).
7. TDS receivable is the strongest Phase 1 data set (237k receipt-TDS lines, ₹2.05 crore),
   but only ~1,500 customers have PAN/TAN; those without are flagged
   `DEDUCTOR_MASTER_INCOMPLETE`.
8. TDS payable in `FTCUAT` is **ledger-based** (`TDS Payable` in `TBL_VOUCHER_DETAIL` +
   `TBL_LEDGERS`), not column-based.
9. There are **no sequences** in `FTCUAT`; create `seq_RECON_*` explicitly.

Full evidence and figures: `2026-12-06-ftcuat-db-study-and-refined-analysis.md`.

---

## 1. Scope that must be built

### Phase 1 (this delivery)

| # | Direction | Webtrans side | Portal side |
|---|---|---|---|
| A | GST returns | Books + GSTR-1 (filed sales), GSTR-2B (purchase/ITC), GSTR-3B (final summary). `MIGRATED` book source: `*_SALES`. `LEGACY` book source: `TBL_CHALLEN_*` + `TBL_CHRG_HEAD` tax lines; purchases via `TBL_VMASTER` / `TBL_VOUCHER_DETAIL` / `TBL_LEDGERS` | GSTR-1, GSTR-2B, GSTR-3B |
| C | TDS receivable | `MIGRATED`: `TBL_RECEIPT_DET.tds` + `TBL_BILL_RECEIPTS`. `LEGACY`: `TBL_BILL_CHALLANS_DET.tds` + `TBL_BILL_RECEIPTS` + `TBL_CHALLEN_HEAD` | 26AS / AIS / Form 16A |

### Phase 2 (next delivery, same architecture)

| # | Direction | Webtrans side | Portal side |
|---|---|---|---|
| B | GST advanced | ITC eligibility rules (`17(5)`, 42/43), amendments, HSN, 3B adjustment workflow | 2B amendments, 3B amendments |
| D | TDS payable | `MIGRATED`: `TBL_PAYMENT_DET.tds`, LHS / PO / GRN / repair TDS. `LEGACY`: `TDS Payable` ledger postings in `TBL_VOUCHER_DETAIL` + `TBL_LEDGERS` | 26Q, challans, vendor 26AS |

### Explicitly out of scope

- Filing returns on GST/Income-Tax portals.
- Storing portal credentials or GSP API integration.
- Automatic accounting journal vouchers / ledger posting.
- Changing `TBL_CHALLEN_*`, `TBL_RECEIPT_*`, `TBL_PAYMENT_*` schemas.
- Replacing the existing GSTR report (`gstr_report`) or TDS report (`tds_report`).

---

## 2. Hard integration constraints (non-negotiable)

| ID | Requirement |
|---|---|
| IC-01 | All API traffic goes through `POST api/UiFlowDispatcher/Main`. Do not add a new controller for UI screens. |
| IC-02 | Backend entry class extends `RafaiWFCore.BaseDataServicesHandler` and implements `invokeDataService(ApiInputWrap, HttpContext)`. |
| IC-03 | Backend is registered only through a new `Component` entry in `LogisticsCoreApi/AppGlobalConfigData.cs`. |
| IC-04 | Frontend calls only `RestApiService.getPostApiResponse(...)` / `getPostApiMediaResponse(...)`. |
| IC-05 | All money is stored as `decimal(18,2)` and rates as `decimal(18,4)` in new tables; legacy `float` values are converted on read. |
| IC-06 | New table names use `TBL_RECON_*`, new procedures `lgt_sp_recon_*`, new sequences `seq_RECON_*`. |
| IC-07 | Scripts are idempotent (`IF NOT EXISTS` / drop-and-create proc) and are added to the ongoing deployment list. |
| IC-08 | Company / branch / department scope is taken from `CoreSessionData` / `LogisticSessionData`, never from client input. |
| IC-09 | No secrets, connection strings, or portal credentials are added to source or to the database. |
| IC-10 | Target frameworks: `LogisticsCoreApi` / `LogisticsUI` remain **net6.0**; frontend remains **Angular 13.2**. |

---

## 3. Deliverable file map

### 3.1 SQL (`05-SqlScripts`)

```
03-Migration/Reconciliation/
  TBL_RECON_IMPORT.sql
  TBL_RECON_BOOK_DOC.sql             -- normalized book side, fed by adapters
  TBL_RECON_GST_DOC.sql
  TBL_RECON_GST_DOC_LINE.sql
  TBL_RECON_GSTR3B_SUMMARY.sql
  TBL_RECON_GST_MATCH.sql
  TBL_RECON_TDS_ENTRY.sql
  TBL_RECON_TDS_MATCH.sql
  TBL_RECON_SETTING.sql
  TBL_RECON_PERIOD_LOCK.sql
  TBL_RECON_AUDIT.sql
  seq_RECON_*.sql
  TBL_RECON_REASON_seed.sql          -- via TBL_APP_LIST / TBL_APP_LIST_ELM
05-Reports/GridReports/
  lgt_sp_recon_gst_book_extract.sql  -- reuse logic from lgt_sp_gstr1_report_grid
  lgt_sp_recon_gst_workbench.sql
  lgt_sp_recon_gst_match_run.sql
  lgt_sp_recon_gst_dashboard.sql
  lgt_sp_recon_tds_book_extract.sql
  lgt_sp_recon_tds_workbench.sql
  lgt_sp_recon_tds_match_run.sql
  lgt_sp_recon_tds_dashboard.sql
02-Common/ReportConfigData/
  recon_gst_report_config.sql
  recon_tds_report_config.sql
```

### 3.2 Backend (`04-DevProjects/LogisticsCoreApi`)

```
DataServices/Reconciliation/
  GstReconciliationDataService.cs
  TdsReconciliationDataService.cs
  GstReconciliationDataAccess.cs
  TdsReconciliationDataAccess.cs
  ReconAdapters/IGstBookAdapter.cs
  ReconAdapters/MigratedGstBookAdapter.cs
  ReconAdapters/LegacyGstBookAdapter.cs
  ReconAdapters/ITdsReceivableAdapter.cs
  ReconAdapters/MigratedTdsReceivableAdapter.cs
  ReconAdapters/LegacyTdsReceivableAdapter.cs
  ReconParsers/Gstr1Parser.cs
  ReconParsers/Gstr2Parser.cs
  ReconParsers/Tds26AsParser.cs
  ReconParsers/TdsAisParser.cs
  ReconParsers/ReconParserFactory.cs
DataModel/RafaiWFOrm/Reconciliation/
  ReconImportDataModel.cs
  ReconBookDocDataModel.cs
  ReconGstDocDataModel.cs
  ReconGstMatchDataModel.cs
  ReconTdsEntryDataModel.cs
  ReconTdsMatchDataModel.cs
  ReconSettingDataModel.cs
  ReconAuditDataModel.cs
```

### 3.3 Frontend (`03-Angular-Projects/webtrans-angular`)

```
src/app/domain/reconciliation/
  gst-reconciliation/gst-reconciliation.component.ts|html|css
  tds-reconciliation/tds-reconciliation.component.ts|html|css
  shared/reconciliation.service.ts        -- optional; may stay in component (codebase norm)
  shared/reconciliation-upload.component.ts
```

### 3.4 Registration edits (the only edits to existing files)

| File | Change |
|---|---|
| `AppGlobalConfigData.cs` | Add two `Component` entries |
| `app.module.ts` | Import + declare two components |
| `domain-routing.module.ts` | Add two routes with `componentName` and `SideBar: true` |
| Login/menu seed source | Add two component names to `CustomData.ComponentList` |

---

## 4. API contract

### 4.1 Component IDs

| ComponentId | Data service class |
|---|---|
| `LGT_RECON_GST` | `LogisticsCoreApi.DataServices.Reconciliation.GstReconciliationDataService` |
| `LGT_RECON_TDS` | `LogisticsCoreApi.DataServices.Reconciliation.TdsReconciliationDataService` |

Registration in `AppGlobalConfigData.cs`:

```csharp
new Component() {
    ComponentId = "LGT_RECON_GST",
    ApiDataServiceClass = "LogisticsCoreApi.DataServices.Reconciliation.GstReconciliationDataService",
    Active = true
},
new Component() {
    ComponentId = "LGT_RECON_TDS",
    ApiDataServiceClass = "LogisticsCoreApi.DataServices.Reconciliation.TdsReconciliationDataService",
    Active = true
},
```

### 4.2 Flow contexts (exact names)

The naming follows the existing `get...PageData`, `get...EntityGraph`, `save...` pattern.

**GST (`LGT_RECON_GST`)**

| FlowContext | Purpose |
|---|---|
| `getGstReconPageData` | Page-load: dropdowns, app variables, settings, period list, session data |
| `refreshGstReconBook` | Run the schema adapter for a period to rebuild `TBL_RECON_BOOK_DOC` |
| `importGstReconFile` | Register and parse a GSTR-1 / GSTR-2B / GSTR-3B file |
| `getGstReconImportList` | Import history |
| `getGstReconWorkbench` | Paged GSTR-1 / GSTR-2B book↔return rows with filters |
| `getGstReconGstr3BSummary` | Paged GSTR-3B summary control rows |
| `runGstReconMatch` | Run auto-match for a period and `match_scope` |
| `saveGstReconDecision` | Accept / force-match / unmatch / ignore / assign / note |
| `getGstReconDashboard` | Period summary and ageing |
| `getGstReconReport` | Grid report rows (via report framework) |
| `exportGstRecon` | CSV export |

**TDS (`LGT_RECON_TDS`)**

| FlowContext | Purpose |
|---|---|
| `getTdsReconPageData` | Page-load data |
| `refreshTdsReconBook` | Run the TDS receivable adapter for a period to rebuild `TBL_RECON_BOOK_DOC` |
| `importTdsReconFile` | Register and parse 26AS / AIS / 16A |
| `getTdsReconImportList` | Import history |
| `getTdsReconWorkbench` | Paged deductor/entry/match rows |
| `runTdsReconMatch` | Run auto-match |
| `saveTdsReconDecision` | Match / short / excess / write-off decisions |
| `getTdsReconDashboard` | Period summary |
| `getTdsReconReport` | Grid report rows |
| `exportTdsRecon` | CSV export |

### 4.3 Request envelope (unchanged from the product)

```json
{
  "ComponentId": "LGT_RECON_GST",
  "FlowContext": "getGstReconWorkbench",
  "DataInPackets": {
    "CompanyRowId": "…",
    "Gstin": "…",
    "FromDate": "2026-04-01",
    "ToDate": "2026-04-30",
    "Status": "UNRESOLVED",
    "PageNo": "1",
    "PageSize": "100"
  },
  "CoreSessionData": { "LegacySessionId": "…", "SecurityToken": "…", "NewSessionId": "…", "UniqueDataSubmitId": "…" },
  "LogisticSessionData": { "…": "…" }
}
```

Rules:

- `DataInPackets` keys are **PascalCase**.
- Dates are `yyyy-MM-dd` strings (matches existing report procs).
- Pagination uses `PageNo` / `PageSize`; the server returns `TotalCount`.
- Company/branch/user are re-derived from the session, never trusted from packets.

### 4.4 Response envelope (unchanged from the product)

```csharp
new ApiOutputWrap {
    Result = 1,
    ErrorMsg = "",
    DataOutPackets = new Dictionary<string, string>(),   // JSON payloads
    oDataOutPackets = new Dictionary<string, object>()
}
```

Required packet keys:

- Page load: `DropdownList`, `AppVariables`, `ReconSettings`, `LogisticSessionData`.
- Workbench: `BookRows`, `PortalRows`, `MatchRows`, `TotalCount`.
- Import: `ImportRowId`, `TotalRows`, `SuccessRows`, `ErrorRows`, `ErrorReport`.
- Dashboard: `Summary`, `ByCounterparty`, `Ageing`.
- Every response must carry `Result` and a human-readable `ErrorMsg` on failure.

### 4.5 File upload contract

Portal files are uploaded **before** `importGstReconFile` / `importTdsReconFile`:

1. Frontend uploads via the existing media/attachment path
   (`RestApiService.getPostApiMediaResponse` or the existing `Upload` screen pattern).
2. The upload returns a stored file reference.
3. The import flow receives `FileRef`, `FileName`, `FileHash`, `SourceType`, `Fy`, `PeriodFrom`,
   `PeriodTo`, `Gstin` (GST only).
4. The server re-computes SHA-256, stores `file_path`, `file_hash`, and rejects duplicates
   (same hash + company + period + source) unless `ReplaceBatch = "1"`.
5. The raw file is retained for audit; parsed data is stored separately.

No portal credentials, cookies, or tokens may be stored.

---

## 5. Backend requirements

### 5.1 Data service shape (must match existing services)

```csharp
namespace LogisticsCoreApi.DataServices.Reconciliation
{
    public class GstReconciliationDataService : BaseUiDataServicesHandler
    {
        public override ApiOutputWrap invokeDataService(ApiInputWrap oPostData, HttpContext oHttpContext)
        {
            ApiOutputWrap oOut = new ApiOutputWrap();
            try
            {
                switch (oPostData.FlowContext)
                {
                    case "getGstReconPageData":
                        oOut.DataOutPackets = GstReconciliationDataAccess.getPageData(
                            oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "getGstReconWorkbench":
                        oOut = GstReconciliationDataAccess.getWorkbench(
                            oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "runGstReconMatch":
                        oOut = GstReconciliationDataAccess.runMatch(
                            oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    case "saveGstReconDecision":
                        oOut = GstReconciliationDataAccess.saveDecision(
                            oPostData.DataInPackets!, oPostData.CoreSessionData!);
                        break;
                    // … all contexts in 4.2 …
                }
            }
            catch (Exception oException)
            {
                oOut = ApiResult.Failed(oException, "Error in Gst Reconciliation Service", new Dictionary<string, string>());
                oOut.DataOutPackets[oPostData.FlowContext!] = oOut.ErrorMsg;
            }
            return oOut;
        }
    }
}
```

### 5.2 Data access rules

- `DataAccess` is a **static class** with static methods, exactly like `TDSDataAccess`.
- Reads use `Microsoft.Data.SqlClient` + `SqlDataReader` or the existing ORM wrapper.
- Writes use either parameterized SQL in the DataAccess or `RafaiWFOrmImplementation` with
  `DataState.DBAction`; do not mix both patterns inside one method.
- All SQL is parameterized. No string concatenation of user values.
- A single public method = one flow context. No hidden cross-context side effects.
- Every write wraps its own transaction and writes an audit row in the same transaction.
- Long-running match runs must be set-based in SQL, not row-by-row in C#.
- Return `ApiResult.Failed(exception, context, packets)` on error; never leak stack traces
  to the client.

### 5.3 Parsers

- One parser per portal source, selected by `ReconParserFactory`.
- Parsers implement a common interface (suggested: `IReconParser.Parse(Stream, ParseContext)`).
- Parsers are **pure**: they do not write to the database; they return normalized rows.
- Parser output is validated before insert; row-level errors are collected, not thrown.
- Parser version is stored on the import batch (`parser_version`), so a later fix can
  re-process the same raw file without re-upload.
- GSTR-1, GSTR-2A/2B, 26AS, AIS, 16A each get an explicit parser. Unsupported formats
  fail with a clear message naming the expected format.
- Excel/CSV fallback uses the existing vendored `CsvHelper` for CSV and a documented
  column template for Excel; no new parser dependency without approval.

### 5.4 Matching engine

- Auto-match is a **SQL set-based procedure** per period/company/GSTIN:
  `lgt_sp_recon_gst_match_run`, `lgt_sp_recon_tds_match_run`.
- Matching reads only `TBL_RECON_BOOK_DOC` and the normalized portal tables
  (`TBL_RECON_GST_DOC` / `TBL_RECON_TDS_ENTRY`). It must not read `TBL_CHALLEN_*`,
  `*_SALES`, `TBL_RECEIPT_*`, `TBL_PAYMENT_*` or ledger tables directly.
- Tiers must be applied in order and recorded in `match_type`:
  1. `AUTO_EXACT`
  2. `AUTO_NORMALIZED` (invoice number trimmed/upper-cased/leading zeros removed)
  3. `AUTO_FUZZY` (date window ± configured days, amount within tolerance)
  4. `MANUAL`
- Matching must never silently overwrite an existing `MANUAL` decision.
- Re-running match must be idempotent: delete/replace only auto matches, preserve manual
  matches and their audit history.
- One-to-many and many-to-one matches must be supported at document and aggregate level
  (TDS 26AS often has no invoice reference).
- Tolerances come from `TBL_RECON_SETTING`, never hardcoded:
  `date_tolerance_days`, `amount_tolerance_abs`, `amount_tolerance_percent`,
  `rounding_writeoff_limit`, `allow_fuzzy_invoice_no`, `allow_aggregate_match`.

### 5.5 Security and authorization

- Every flow context must verify the logged-in user has the relevant right before acting.
- Company/branch/dept filters are applied server-side from `LogisticSessionData`.
- Import, match, approve, and unlock are separate rights.
- Force match, write-off above threshold, and period unlock require manager approval.
- Never trust `UserRowId`, `CompanyRowId`, or role values supplied by the browser.

---

## 6. Frontend requirements

### 6.1 Component shape

Each screen is a standard Angular 13 component following the report pattern:

```ts
let oGbThis: any = null;
const sComponentId = 'LGT_RECON_GST';

@Component({
  selector: 'app-gst-reconciliation',
  templateUrl: './gst-reconciliation.component.html',
  styleUrls: ['./gst-reconciliation.component.css']
})
export class GstReconciliationComponent implements OnInit, AfterViewChecked {
  lPageDataLoaded: Promise<boolean> = Promise.resolve(true);
  @ViewChild('agGrid') agGrid!: AgGridAngular;
  // filters, columnDefs, rows …

  ngOnInit(): void {
    oGbThis = this;
    this.oActivatedRoute.queryParams.subscribe(p => this.sGbLegacySessionId = p['LegacySessionId']);
    this.loadPageData();
  }

  loadPageData(): void {
    this.oRestApiService.getPostApiResponse(
      sComponentId, 'getGstReconPageData', {}, true,
      (oResponse: any) => { /* parse DataOutPackets, build dropdowns/columns */ }
    );
  }
}
```

Required UI behaviour:

- AG Grid for the workbench (existing AG Grid 27 + alpine theme).
- Combo dialogs for GSTIN/branch/party filters via `ComboDialogService`.
- `oGbThis` callbacks, `lPageDataLoaded` page gate, `LegacySessionId` query param.
- Split view: book rows left, portal rows right, differences highlighted.
- Status/reason filters; "next unresolved" navigation.
- Bulk actions with confirmation; every action sends one `saveGstReconDecision` call.
- Import panel: file picker, source type, period, GSTIN, preview counts, row-level errors.
- Export button calls the report export path (`GridReportApiContext.RunReportAndExportCsv`).
- Read-only mode when the period is locked.

### 6.2 Route registration

Add to `domain-routing.module.ts`:

```ts
{
  path: 'GstReconciliation',
  component: GstReconciliationComponent,
  data: { componentName: 'GstReconciliationComponent', route: 'GstReconciliation', SideBar: true }
},
{
  path: 'TdsReconciliation',
  component: TdsReconciliationComponent,
  data: { componentName: 'TdsReconciliationComponent', route: 'TdsReconciliation', SideBar: true }
}
```

### 6.3 Menu registration

The sidebar is built from `LogisticSessionData.CustomData.ComponentList` (JSON) and matches
`ParentComponentName` against `SIDEBAR_STRUCTURE` ids, then maps `ComponentNames` to route
`data.componentName`. Requirement:

- Add `GstReconciliationComponent` and `TdsReconciliationComponent` to the component/rights
  seed that populates `CustomData.ComponentList`.
- Parent must be an existing `SIDEBAR_STRUCTURE` id — use `Finance` for reconciliation
  (or `Reports` if the business wants it under reports).
- Provide a `position` value so ordering is deterministic.
- Do not hardcode the menu in `sidebar.config.ts`; that file defines headers only.

### 6.4 Frontend rules

- No new state library, no NgRx, no HTTP interceptor.
- Do not call the API with `HttpClient` directly; always use `RestApiService`.
- Do not add jQuery-based widgets for new grids; use AG Grid.
- Keep the two screens independent; share code through `shared/reconciliation.service.ts`
  only if it reduces duplication without adding a new architectural layer.
- All labels/status names come from the server or `TBL_APP_LIST` seeds, not hardcoded strings.

---

## 7. SQL requirements

### 7.1 Table standards (apply to every new table)

```sql
[row_id]            int NOT NULL,              -- from seq_RECON_*, PK
[company2bus_acc]   int NOT NULL,
[dept_row_id]       int NULL,
[gstin]             varchar(20) NULL,
[fy]                varchar(7) NOT NULL,       -- e.g. '2026-27'
[period_from]       date NULL,
[period_to]         date NULL,
[amount]            decimal(18,2) NULL,
[rate]              decimal(18,4) NULL,
[create_date]       datetime2 NOT NULL CONSTRAINT DF_... DEFAULT (sysutcdatetime()),
[modify_date]       datetime2 NULL,
[create_user]       int NULL,
[modify_user]       int NULL,
[createdIP]         varchar(50) NULL,
[updatedIP]         varchar(50) NULL,
[createdby_branch]  int NULL
```

Rules:

- Use **one** audit-column convention: `create_date`, `modify_date`, `create_user`,
  `modify_user`, `createdIP`, `updatedIP`, `createdby_branch`.
- Use `row_id` as the primary key everywhere.
- Reference columns follow the codebase style: `import2recon_import`, `gst_doc2recon_import`,
  `match2recon_gst_doc`, etc.
- No soft-delete columns on reconciliation tables; use explicit `is_active`/`status` where
  the business needs it, and keep audit rows append-only.
- Add indexes for the workbench filters: `(company2bus_acc, fy, gstin, status)`,
  `(doc_no, doc_date)`, `(deductor_tan, section_code, fy, quarter)`.
- Add indexes on `TBL_RECON_BOOK_DOC` for `(company2bus_acc, fy, doc_no, doc_date)`,
  `(counterparty_gstin)`, `(counterparty_tan)`, `(book_source, source_row_id)`, and a
  unique key on `(schema_variant, book_source, source_table, source_row_id)` so adapter
  reloads are idempotent.

### 7.2 Required tables

| Table | Purpose | Key columns |
|---|---|---|
| `TBL_RECON_IMPORT` | one row per uploaded file | `recon_type`, `source_type`, `fy`, `period_from/to`, `file_name`, `file_hash`, `file_path`, `parser_version`, `status`, `total_rows`, `success_rows`, `error_rows`, `imported_by/on` |
| `TBL_RECON_BOOK_DOC` | normalized book side, one row per book document/line, fed only by schema adapters | `company2bus_acc`, `dept_row_id`, `gstin`, `schema_variant`, `book_source`, `source_table`, `source_row_id`, `doc_type`, `doc_no`, `doc_date`, `fy`, `period`, counterparty name/GSTIN/PAN/TAN, `taxable_value`, `igst`, `cgst`, `sgst`, `cess`, `invoice_value`, `tds_amount`, `tds_rate`, `section_code`, `place_of_supply`, `reverse_charge`, `irn`, `raw_ref` |
| `TBL_RECON_GST_DOC` | normalized portal document (GSTR-1 / GSTR-2B) | `import2recon_import`, `return_type`, `section`, `doc_type`, `our_gstin`, `return_period`, `counterparty_gstin`, `doc_no`, `doc_no_raw`, `doc_date`, `original_doc_no/date`, `taxable_value`, `igst`, `cgst`, `sgst`, `cess`, `invoice_value`, `place_of_supply`, `reverse_charge`, `gst_rate`, `hsn_sac`, `itc_available`, `itc_eligibility`, `itc_period`, `irn`, `raw_json` |
| `TBL_RECON_GST_DOC_LINE` | rate/HSN line inside a GSTR-1/2B document | `doc2recon_gst_doc`, `line_no`, `hsn_sac`, `gst_rate`, `taxable_value`, `igst`, `cgst`, `sgst`, `cess`, `itc_available`, `itc_eligibility`, `raw_json` |
| `TBL_RECON_GSTR3B_SUMMARY` | filed GSTR-3B summary, one row per table/row | `import2recon_import`, `our_gstin`, `return_period`, `table_no`, `description`, `taxable_value`, `igst`, `cgst`, `sgst`, `cess`, `itc_available`, `itc_reversed`, `itc_net`, `paid_cash`, `paid_credit`, `raw_json` |
| `TBL_RECON_GST_MATCH` | book ↔ portal / return ↔ return match | `match_scope`, `return_period`, `book_source`, `book_row_id`, `gst_doc2recon_gst_doc`, book/return amounts and taxes, `difference_amount`, `difference_tax`, `section`, `match_status`, `match_type`, `match_score`, `reason_code`, `action_status`, `assigned_to`, `resolved_by/on`, `remarks` |
| `TBL_RECON_TDS_ENTRY` | normalized portal TDS | `import2recon_import`, `source`, `deductor_name`, `deductor_tan`, `deductor_pan`, `section_code`, `fy`, `quarter`, `certificate_no`, `certificate_date`, `amount_paid`, `tds_deducted`, `tds_deposited`, `status`, `raw_json` |
| `TBL_RECON_TDS_MATCH` | book ↔ portal TDS match | `book_source`, `book_row_id`, `tds_entry2recon_tds_entry`, statuses, amounts, `difference_amount`, `reason_code`, `action_status`, `assigned_to`, `resolved_by/on`, `remarks` |
| `TBL_RECON_SETTING` | per-company rules | `recon_type`, tolerances, `allow_fuzzy_invoice_no`, `allow_aggregate_match`, `active` |
| `TBL_RECON_PERIOD_LOCK` | sign-off / lock | `recon_type`, `fy`, `period_from/to`, `locked_by/on`, `unlock_reason`, `unlocked_by/on` |
| `TBL_RECON_AUDIT` | append-only trail | `entity_type`, `entity_row_id`, `action`, `old_value`, `new_value`, `reason`, `action_by`, `action_on`, `ip` |

### 7.3 Reason codes and statuses

Do **not** hardcode reason codes in C# or Angular. Seed them as app lists:

- `TBL_APP_LIST` + `TBL_APP_LIST_ELM` entries `RECON_GST_STATUS`, `RECON_GST_REASON`,
  `RECON_TDS_STATUS`, `RECON_TDS_REASON`.
- Dropdowns load them through the existing page-load/dropdown mechanism
  (`rwf_sp_getPageDropdownLists`, `AppDropdownListElement`).

Required statuses (minimum):

**GST:** `MATCHED`, `MATCHED_WITH_DIFFERENCE`, `MISSING_IN_PORTAL`, `MISSING_IN_BOOKS`,
`GSTIN_MISMATCH`, `INVOICE_NO_MISMATCH`, `DATE_MISMATCH`, `TAX_TYPE_MISMATCH`,
`AMOUNT_MISMATCH`, `CANCELLED`, `DUPLICATE`, `B2C_NOT_APPLICABLE`, `MANUALLY_ACCEPTED`,
`IGNORED`, `RESOLVED`.

**TDS:** `MATCHED`, `SHORT_DEDUCTION`, `EXCESS_DEDUCTION`, `NOT_IN_26AS`, `NOT_IN_BOOKS`,
`PAN_MISMATCH`, `SECTION_MISMATCH`, `QUARTER_MISMATCH`, `DUPLICATE`,
`DEDUCTOR_MASTER_INCOMPLETE`, `CERTIFICATE_PENDING`, `WRITTEN_OFF`, `RESOLVED`.

### 7.4 Report framework registration

Add rows to:

- `s_report_config` — report id, title, `report_type = 0`, `logical_sql_id`,
  `pageload_method_name`.
- `s_logical_sql_config` — logical id → `lgt_sp_recon_*`.
- `s_report_column_config` — `column_definations` JSON for the grid columns, follow the
  existing GSTR/TDS report config format.

Important: `ReportsDataService.initializeReportClassCache()` builds the page-load method
cache at application start. **Restart the API after adding report config rows**, and ensure
`pageload_method_name` matches a real public static method on `ReportsDataAccess`.

**Legacy target note:** `WEBTRANS_FTCUAT` has no `s_report_config` family. If Gate G0 has not
deployed it, the page-load context must return column metadata directly and the grid must
render from that metadata; the legacy `TBL_REPORT_HEAD` registry is the alternative only on
Path B (ASPX delivery).

### 7.5 Book-side extraction rules

Extraction is **adapter-driven**. Each adapter reads its native schema and writes the
normalized `TBL_RECON_BOOK_DOC` row; the matcher only ever reads `TBL_RECON_BOOK_DOC`.
Every row must carry `schema_variant` (`MIGRATED` / `LEGACY`), `source_table` and
`source_row_id` so results are traceable back to the original row.

**GST return-native model**

The book side is the *comparison* side. The return side is authoritative:

- GSTR-1 (filed sales) → `TBL_RECON_GST_DOC` (`return_type = 'GSTR1'`).
- GSTR-2B (purchase/ITC) → `TBL_RECON_GST_DOC` (`return_type = 'GSTR2B'`).
- GSTR-3B (final summary) → `TBL_RECON_GSTR3B_SUMMARY`.

Do **not** derive GSTR-1/2B from book tables. For FTCUAT, `SP_GSTR1_MAN`,
`RVPT_GETGSTDATA_REPORT` and `SP_GSTR2_MAN` are **book-side** extracts; `SP_GSTR2_MAN` is a
purchase register summary, not the portal GSTR-2B. See
`2026-12-06-gstr1-2b-3b-reconciliation-plan.md` for the full section mapping and matching rules.

**GST outward — `MIGRATED` variant**

- Source: `TBL_CHALLEN_HEAD_SALES` + `TBL_CHALLEN_DETAILS_SALES`.
- One portal-style line per invoice/GST-rate, reusing the aggregation logic of
  `lgt_sp_gstr1_report_grid`.
- Derive `taxable_value = grand_Total − (CGST + SGST + IGST + UGST)` per line/rate.
- Recipient GSTIN from `partygstno`; place of supply from `chal_for2billingState` /
  `part2state`.
- Document type mapping: invoice, credit note, debit note, cancelled. `chal_sale_sub_type`
  alone is insufficient — define and document the mapping in the proc.

**GST outward — `LEGACY` variant (`WEBTRANS_FTCUAT`)**

- Source: `TBL_CHALLEN_HEAD` + `TBL_CHALLEN_DETAILS` + `TBL_CHRG_HEAD`.
- GST is stored as **charge lines**, not header columns. Identify tax lines by
  `TBL_CHRG_HEAD.title IN ('CGST','SGST','IGST','UGST')`; taxable value is the sum of the
  remaining charge lines. Verified: `total_amount` = all lines = taxable + tax.
- Do **not** use `chkIsgst`, `gst_per`, `gst_type`, `hsnsac_no` or `inv_state2app_elm`:
  in FTCUAT these are empty or zero on every row.
- Recipient GSTIN: `TBL_BUS_CUST.billing_party_gst_no` (15-char shape only). Place of supply:
  `TBL_BUS_CUST.bc_billing2address → TBL_ADDRESS.address2state → TBL_STATE.state_code`.
- Invoice number `challen_id`; invoice date `create_dt`; invoice value `total_amount`;
  doc type from `chal_sale_sub_type` plus cancellation status.
- E-invoice `Irn` / `AckNo` is a secondary exact match key.
- Scope to the B2B/e-invoiced subset; invoices with no GSTIN are classified
  `B2C / NOT_APPLICABLE`, not silently unmatched.

**TDS receivable — `MIGRATED` variant**

- Source: `TBL_RECEIPT_DET.tds` joined to `TBL_BILL_RECEIPTS` and the sales invoice.

**TDS receivable — `LEGACY` variant (`WEBTRANS_FTCUAT`)**

- Source: `TBL_BILL_CHALLANS_DET.tds` joined to `TBL_BILL_RECEIPTS` (`bill_chal_det2bill_receipt`)
  and `TBL_CHALLEN_HEAD` (`bill_chal2challan`).
- Also extract ledger `TDS Receivable%` postings (`TBL_VOUCHER_DETAIL` + `TBL_LEDGERS`) and
  record them as a separate `book_source` so the two book representations can be compared.
- Do **not** expect a TDS column on the invoice header; FTCUAT records it on the receipt
  allocation line.

**Both variants — common rules**

- Deductor identity from `TBL_BUS_CUST` (`pan`, `tan`) and address master.
- Book TDS amount, receipt date, invoice reference, and financial year/quarter derived
  from the receipt date (Indian FY, April–March).
- In FTCUAT only ~1,500 customers have PAN/TAN. Flag missing identity as
  `DEDUCTOR_MASTER_INCOMPLETE`; never drop the row or guess a deductor.
- If the section/rate is not recorded in the transaction table, join to the configured
  TDS master; if it cannot be resolved, surface `SECTION_MISMATCH` rather than guessing.
- In FTCUAT the section code exists only inside `TBL_TDS_MASTER` titles
  (`TDS 194C 1 PERC`, …). Map titles to an explicit `section_code` once, at configuration
  time, and never parse titles at runtime. Do not use `totalpercentage` (3× `tds` legacy
  formula) as a rate.

---

## 8. Non-functional requirements

| Area | Requirement |
|---|---|
| Volume | Up to 350k invoices and 2M invoice lines per company (FTCUAT today: 306,320 headers / 1,770,990 lines), plus 250k receipt-TDS lines; workbench paging mandatory |
| Performance | One FY/quarter match run within 5 minutes; workbench paging with server-side filters; no full-table loads to the browser |
| Idempotency | File hash + period + source uniqueness; re-import and re-match safe |
| Audit | Every import, match, manual decision, write-off, lock/unlock is audited |
| Transactions | Import is all-or-nothing per batch, or explicitly marked partial with row errors |
| Security | Server-side authorization; company scope from session; no portal credentials |
| Compliance | Indian FY (Apr–Mar), GSTIN/PAN/TAN validation, 6-year retention |
| Localisation | INR, `dd/MM/yyyy` display, `yyyy-MM-dd` transport |
| Recoverability | Batch replace/rollback without orphaned matches |
| Operability | Errors written through `ApiLogService`; no stack traces to the client |
| Compatibility | SQL Server 2019, net6.0, Angular 13.2; no new runtime dependency without approval |

---

## 9. Master-data prerequisites (must be completed before UAT sign-off)

These are blocking. In `WEBTRANS_FTCUAT` the current state is not fit for reconciliation:

1. **Authoritative GSTIN map:** company → state → GSTIN → branch. In FTCUAT the candidates
   conflict: `TBL_BUS_ACC.GST_NO` = `27AACCF8185G2ZC` and
   `TBL_STATEWISEUSERDATA_EINVOICE.GSTIN` = `27AACCF8185G2ZC`, but
   `TBL_BUS_ACC_GST_DETAILS.gststate_no` = `27AADCD2200M1ZX`. The two values have different
   PANs (`AACCF` vs `AADCD`), so one is wrong. Choose one source of truth and backfill it;
   also correct `gst_no2state`, which currently points at the company row, not a state.
2. **Company TAN:** `TBL_BUS_ACC.tan` = `123452222222`, which is not a valid TAN format.
   Correct it before any 26AS/26Q/TDS filing comparison.
3. **Customer GSTIN/PAN/TAN quality:** in FTCUAT only 3,072 of 12,927 customers (23.8%) have
   a 15-character GSTIN; 9,820 have none. 1,503 have PAN and 1,502 have TAN. Define the
   fallback order from `billing_party_gst_no` / address data, validate formats/checksums,
   and scope 2B/26AS matching to the identifiable subset with explicit flags for the rest.
4. **Document type and cancellation:** define how invoice, credit note, debit note, cash memo,
   cancelled and amended documents are identified for GSTR-1 mapping. `chal_sale_sub_type`
   (`PR`, `CR`, `CS`, blank) is not sufficient on its own.
5. **TDS masters:** legacy FTCUAT has no `TBL_TDS_DETAIL` / `TBL_PARTY_TDSCAT`. Section codes
   exist only in `TBL_TDS_MASTER` titles and `totalpercentage` is a legacy 3× formula. Add an
   explicit section-code mapping and party-level mapping, then populate them; rationalize
   `TBL_TDS_MASTER` rates and add rate-selection rules (party-specific, threshold, no-PAN,
   lower-deduction certificate).
6. **TDS transaction metadata:** ensure deductor TAN, section, FY/quarter, certificate number
   and 26AS reference are available to the reconciliation extract (via joins or new nullable
   columns added only if unavoidable).
7. **Place of supply:** in FTCUAT `inv_state2app_elm` is NULL for every invoice. Derive place
   of supply from the customer billing address state and confirm it matches the legal
   GSTR-1 place of supply used by the business.
8. **HSN:** `hsnsac_no` is NULL on 306,316 of 306,320 FTCUAT invoices. HSN-level
   reconciliation is out of Phase 1 until the field is populated.
9. **Framework baseline:** FTCUAT lacks `rwf_sp_getLoginSessionData`,
   `rwf_sp_getLegacySessionData`, `lgt_sp_getUserCred`, `s_report_config`,
   `s_logical_sql_config`, `TBL_COMPONENT_MASTER` and all sequences. Complete Gate G0
   (§0.1) before building the UI.
10. **Opening balances / history:** decide the first FY (recommended FY 2023-24; FTCUAT GST
    data is meaningful from FY 2022-23) and whether prior periods are backfilled.

---

## 10. Integration sequence (execution order)

0. **Gate G0 — framework baseline.** Verify/deploy login, session, report config and menu
   seeding against the target DB. Prove one existing Angular screen works. Do not proceed
   until this passes.
1. **SQL tables + sequences** — deploy to dev; verify idempotent re-run.
2. **Book adapters** — implement the `MIGRATED` and `LEGACY` adapters, populate
   `TBL_RECON_BOOK_DOC`, and prove the two variants produce identical shapes.
3. **Book-extract and workbench procs** — validate counts/amounts against the existing
   GSTR and TDS reports for the same period (`SP_GSTR1_MAN`, `RVPT_GETGSTDATA_REPORT`,
   `usp_get_tds_receipt`, `Usp_Tds_Payable_Report` where available).
4. **Report config rows** — add and restart the API.
5. **Backend models + parsers** — unit-test parsing with sample files.
6. **DataService + DataAccess** — wire all flow contexts; test each with a raw POST to
   `api/UiFlowDispatcher/Main`.
7. **Component registry** — add the two `Component` entries; restart; verify no startup error.
8. **Angular components** — build workbench, import, dashboard; register in module and routes.
9. **Menu/rights seed** — add component names; verify the sidebar link appears after login.
10. **End-to-end** — import → match → review → decision → export → audit.
11. **Deployment** — add scripts to the ongoing `.lst`; deploy with `SqlChanges.bat`;
    build/publish API and Angular to `migratedapp` / `wwwroot`.

---

## 11. Definition of done

The feature is accepted only when all of the following are true:

- [ ] `dotnet build LogisticsUI.sln` succeeds with 0 errors.
- [ ] `ng build --configuration development` (or production) succeeds.
- [ ] A GSTR-1 JSON file imports into `TBL_RECON_GST_DOC` + line table with a row-level validation report.
- [ ] A GSTR-2B JSON file imports with ITC availability/eligibility and amendments.
- [ ] A GSTR-3B file (or manual entry) imports into `TBL_RECON_GSTR3B_SUMMARY` with normalised table numbers.
- [ ] BOOK_VS_GSTR1, BOOK_VS_GSTR2B, GSTR1_VS_3B, GSTR2B_VS_3B and BOOK_VS_GSTR3B scopes all run.
- [ ] A 26AS/AIS file imports and produces normalized deductor/section/quarter rows.
- [ ] `MIGRATED` and `LEGACY` adapters produce identical `TBL_RECON_BOOK_DOC` shapes; the
      matcher, workbench and reports contain no direct reads of `TBL_CHALLEN_*` or `*_SALES`.
- [ ] On FTCUAT, GST is detected from tax charge lines: the extracted tax total matches
      `TBL_CHALLEN_DETAILS` CGST/SGST/IGST (₹5.62 cr / ₹5.67 cr / ₹1.59 cr as at the study date).
- [ ] On FTCUAT, TDS receivable extract matches `TBL_BILL_CHALLANS_DET.tds` totals (₹2.05 crore).
- [ ] Book extract totals agree with the existing legacy reports for the same period.
- [ ] Auto-match runs set-based for one company/month within the performance target.
- [ ] Every unmatched row has a status and a reason code from the configured list.
- [ ] Manual accept / force-match / unmatch / ignore / assign / note all persist and audit.
- [ ] Re-running import or match does not duplicate rows or erase manual decisions.
- [ ] Dashboard totals reconcile book vs portal taxable/tax/TDS, with drill-down.
- [ ] CSV export and mismatch report work for auditor/counterparty use.
- [ ] Period lock blocks edits; unlock requires approval and is audited.
- [ ] Company/branch/role restrictions are enforced server-side.
- [ ] No changes to existing transactional tables or existing GSTR/TDS reports.
- [ ] SQL scripts are idempotent and added to the ongoing deployment list.
- [ ] No secrets or portal credentials committed.
- [ ] A developer who knows `TDSDataService` / `gstrreport` can read the new module without
      a walkthrough (same layering, same naming, same request contract).

---

## 12. Codebase glossary (so new developers can navigate)

| Term | Meaning |
|---|---|
| `ComponentId` | Logical backend module key, e.g. `LGT_RECON_GST`; resolved to a class in `AppGlobalConfigData` |
| `FlowContext` | Action name inside a component, e.g. `getGstReconWorkbench` |
| `ApiInputWrap` | Request envelope: component, flow context, data packets, session |
| `ApiOutputWrap` | Response envelope: `Result`, `ErrorMsg`, `DataOutPackets`, `oDataOutPackets` |
| `BaseUiDataServicesHandler` | Base class every UI data service inherits |
| `DataAccess` | Static class holding SQL/ORM logic for one area |
| `DataState.DBAction` | ORM state: Create / Update / Delete |
| `s_report_config` | DB registry that maps a report id to a logical SQL id and page-load method (absent in legacy FTCUAT; see Gate G0) |
| `GridReportApiContext` | Enum controlling run-only vs run-and-export in the report framework |
| `ComponentList` | Session JSON that drives the Angular sidebar |
| `row_id` | Standard integer primary key, sequence-generated |
| `TBL_RECON_BOOK_DOC` | Normalized book side; the only table the matcher reads for book data |
| `TBL_RECON_GST_DOC` | Imported GSTR-1 / GSTR-2B document (`return_type` + `section`) |
| `TBL_RECON_GSTR3B_SUMMARY` | Imported GSTR-3B table/row summary; the final return control |
| `schema_variant` | `MIGRATED` (new `*_SALES` tables) or `LEGACY` (FTCUAT `TBL_CHALLEN_*` + tax lines) |
| `2` reference | FK-style column naming, e.g. `import2recon_import` |
| `lgt_` / `rwf_` / `jwf_` | Logistics / Rafai workflow / JWF stored-procedure prefixes |

---

## 13. Open business decisions (must be closed before build starts)

1. **Delivery path for FTCUAT:** migrate the framework baseline to the Angular product
   (Path A, recommended) or deliver the screens on the legacy ASPX / `TBL_REPORT_HEAD` stack
   (Path B). This determines the entire UI/framework workstream.
2. Phase 1 is **A + C** as written; confirm that B and D are Phase 2.
3. Which company/GSTIN/branches and which FY are in the first rollout. Recommended first FY:
   **2023-24** (FTCUAT has full GST + TDS history from 2022-23).
4. Confirm the B2C treatment: GSTR-1 B2C is carried as **aggregate** (`B2CS`) and not
   invoice-matched; customers without a valid GSTIN are reported as `NOT_APPLICABLE` in
   document-level scopes, not as unmatched.
5. Confirm that **GSTR-3B is a summary control only** (no invoice-level match) and whether
   the module must also prepare 3B or only reconcile an already-filed 3B.
6. Are GSTR-1 and GSTR-2B supplied as JSON, Excel, or both? Is GSTR-3B supplied as JSON or
   entered manually from the portal?
7. Is QRMP (quarterly GSTR-1 with monthly 3B) in scope for the first release?
8. Is the **TDS receivable gap** (receipt-level TDS ₹2.05 crore vs ledger `TDS Receivable`
   ₹3.95 crore in FTCUAT) a known control issue or a data error to be corrected?
9. Which exact portal exports will be supplied (GSTR-1 JSON, GSTR-2B JSON/Excel, GSTR-3B
   JSON/PDF, 26AS text/PDF, AIS JSON/CSV, 16A PDF). Sample files from this client are required
   before parser work starts.
10. Acceptable tolerances and write-off limits (defaults proposed: 0 days for exact, ±3 days
    fuzzy, ₹1 rounding, 0.5% amount for fuzzy).
11. Who approves force matches, write-offs, ITC eligibility decisions and period unlocks.
12. Whether mismatches create tasks/notifications and to whom.
13. Whether reconciliation remains advisory or must generate adjustment suggestions/exports.
14. Expected go-live period and monthly volumes per company.

---

## 14. Summary for the team

- **Where it lives:** `DataServices/Reconciliation/`, `DataModel/RafaiWFOrm/Reconciliation/`,
  `domain/reconciliation/`, and new `TBL_RECON_*` / `lgt_sp_recon_*` SQL objects.
- **How it absorbs schema differences:** two book adapters (`MIGRATED`, `LEGACY`) normalize
  into `TBL_RECON_BOOK_DOC`; the matcher, workbench and reports never read transaction tables.
- **How GST is structured:** return-native — GSTR-1 and GSTR-2B are imported as documents,
  GSTR-3B is imported as a summary; the book side is compared to them, and 3B is the final
  control total. See `2026-12-06-gstr1-2b-3b-reconciliation-plan.md`.
- **How it plugs in:** two `Component` entries, two Angular routes, two component names in
  the session menu list, and report-config rows. Nothing else in the existing product changes.
- **How it is understood:** it uses the same dispatcher, the same envelopes, the same
  DataService/DataAccess split, the same AG Grid report pattern, and the same SQL deployment
  process as the modules the team already maintains.
- **What must be fixed first:** Gate G0 (framework baseline on the target DB), company
  GSTIN/TAN, and TDS master data. Without those, matching results will not be trustworthy
  regardless of code quality.
