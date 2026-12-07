# GST Reconciliation MVP - Implementation Notes

Date: 2026-12-06
Scope: GSTR-1 import, books vs GSTR-1 document match, and GSTR-1 vs GSTR-3B
summary control, inside the existing `webtrans-migration` Angular + LogisticsCoreApi
application. This document is written against the actual code paths in this repo.

> Follow-up: the FTCUAT legacy source and GSTR-2B purchase reconciliation were
> added on 2026-12-06. See `2026-12-06-ftcuat-gstr2b-implementation.md` for the
> dual-connection setup, legacy adapters, 2B parser and verification.

## 1. What was built

The feature is an additive dispatcher/DataService/DataAccess module, not a new
application. It follows the same request path as every other screen:

```
Angular component
  -> RestApiService.getPostApiResponse(ComponentId, FlowContext, DataInPackets)
  -> POST /api/UiFlowDispatcher/Main
  -> AppGlobalConfigData.UI_API_SERVICE_CACHE[ComponentId]
  -> GstReconciliationDataService.invokeDataService()
  -> GstReconciliationDataAccess
  -> SQL Server stored procedures / TBL_RECON_* tables
```

Registered component id: `LGT_RECON_GST`.

### 1.1 Backend files

| File | Purpose |
| --- | --- |
| `04-DevProjects/LogisticsCoreApi/DataServices/Reconciliation/GstReconciliationDataService.cs` | Flow-context dispatcher for `LGT_RECON_GST`. Same shape as `TDSDataService`. |
| `04-DevProjects/LogisticsCoreApi/DataServices/Reconciliation/GstReconciliationDataAccess.cs` | All DB access for the module. Uses `RafaiWFOrmConfig.Main_MSSQL_Conn` and `AppDataAccess.retrieveLegacyLoginSessionData`. |
| `04-DevProjects/LogisticsCoreApi/DataServices/Reconciliation/ReconParsers/GstReturnParsers.cs` | Pure parsers for GSTR-1 and GSTR-3B JSON. No DB access. |
| `04-DevProjects/LogisticsCoreApi/DataModel/RafaiWFOrm/Reconciliation/ReconGstDataModel.cs` | DTOs (`ReconGstDoc`, `ReconGstDocLine`, `ReconGstr3BRow`, `ReconImportResult`). |
| `04-DevProjects/LogisticsCoreApi/AppGlobalConfigData.cs` | One added line registering `LGT_RECON_GST`. |

### 1.2 Angular files

| File | Purpose |
| --- | --- |
| `03-Angular-Projects/webtrans-angular/src/app/domain/reconciliation/gst-reconciliation/gst-reconciliation.component.ts` | Screens, filters, AG Grids, import, match and decision calls. |
| `.../gst-reconciliation.component.html` | Workbench, GSTR-3B control, import and history tabs. |
| `.../gst-reconciliation.component.css` | Local styling only. |
| `app.module.ts` | Import + declaration of `GstReconciliationComponent`. |
| `domain/domain-routing.module.ts` | Route `path: 'GstReconciliation'`, `componentName: 'GstReconciliationComponent'`, `SideBar: true`. |

### 1.3 Database files

| File | Purpose |
| --- | --- |
| `05-SqlScripts/03-Migration/Reconciliation/TBL_RECON_GST.sql` | Tables, sequences, default settings and menu seed. Deployed to `WEBTRANS_NCCGROUPTEST`. |
| `05-SqlScripts/05-Reports/GridReports/lgt_sp_recon_gst_book_extract.sql` | MIGRATED adapter: `TBL_CHALLEN_HEAD_SALES` / `TBL_CHALLEN_DETAILS_SALES` -> `TBL_RECON_BOOK_DOC`. |
| `05-SqlScripts/05-Reports/GridReports/lgt_sp_recon_gst_match_run.sql` | `BOOK_VS_GSTR1` match run. Preserves manual decisions. |
| `05-SqlScripts/05-Reports/GridReports/lgt_sp_recon_gstr3b_control_run.sql` | `GSTR1_VS_3B` summary-level control. Never invoice-matches 3B. |

## 2. Flow contexts

The Angular component calls these `FlowContext` values:

| Flow | Direction | What it does |
| --- | --- | --- |
| `getGstReconPageData` | page load | Company, settings, recent imports, session data. |
| `getGstReconImportList` | refresh | Import history for the company. |
| `refreshGstReconBook` | action | Runs the book adapter for a date window and our GSTIN. |
| `importGstReconFile` | action | Parses GSTR-1 or GSTR-3B text sent in `FileContent`, inserts import batch + normalized rows. |
| `runGstReconMatch` | action | `BOOK_VS_GSTR1` -> match proc; `GSTR1_VS_3B` -> 3B control proc. |
| `getGstReconWorkbench` | read | Paged book-vs-return match rows. |
| `getGstReconGstr3BSummary` | read | 3B control rows + imported 3B summary rows. |
| `getGstReconDashboard` | read | Counts and taxable totals for the header cards. |
| `saveGstReconDecision` | action | Sets `ACCEPTED` / `IGNORED` / `RESOLVED` / `OPEN`, marks row `MANUAL`, writes `TBL_RECON_AUDIT`. |

## 3. Matching rules (MVP)

### BOOK_VS_GSTR1

1. Book rows are extracted only from `TBL_CHALLEN_HEAD_SALES` and its detail table
   by the adapter. The matcher never reads the legacy transaction tables directly.
2. Match key = `our_gstin | counterparty_gstin | normalised_doc_no | doc_date | doc_type`.
3. Invoice numbers are normalised the same way in SQL and C#: uppercase, whitespace
   removed, leading zeros removed only for purely numeric numbers.
4. Tolerance comes from `TBL_RECON_SETTING.amount_tolerance_abs` (default 1.00),
   never hardcoded.
5. Result statuses: `MATCHED`, `MATCHED_WITH_DIFFERENCE`, `MISSING_IN_GSTR1`,
   `MISSING_IN_BOOKS`.
6. Re-running a match deletes only auto rows (`match_type <> 'MANUAL'`), so
   operator decisions survive.

### GSTR1_VS_3B

- GSTR-3B is aggregate-only; it is never invoice-matched.
- GSTR-1 totals are grouped into outward taxable / export / nil buckets and compared
  with the imported 3B table rows (`3.1(a)`, `3.1(b)`, `3.1(c)`).
- Result statuses: `MATCHED`, `OVER_REPORTED_IN_3B`, `UNDER_REPORTED_IN_3B`,
  `NOT_COMPARABLE` (e.g. ITC rows with no GSTR-1 baseline).

## 4. Import formats

### GSTR-1

Accepts the portal JSON shape with `gstin`, `fp`, and any of `b2b`, `b2ba`,
`b2cl`, `b2cla`, `cdnr`, `cdnra`, `cdnur`, `b2cs`, `exp`, `nil`. Document totals
are summed from `itms[].itm_det`; `B2CS` and `NIL` are stored as aggregate rows.

`fp` is portal-style `MMYYYY` (for example `102026` -> `2026-10`). The page's
`ReturnPeriod` packet can override it.

### GSTR-3B

Accepts either:
- a simple `{ "rows": [ { "table_no": "3.1(a)", "taxable_value": ..., ... } ] }`
  template, or
- a portal-shaped object with `sup_details`, `itc_elg` and `tx_pmt` keys.

Portal keys supported: `osup_det`, `osup_zero`, `osup_nil_exmp`, `isup_rev`,
`osup_nongst`, `itc_avl`, `itc_rev`, `itc_net`.

## 5. Deployment steps

1. Run `TBL_RECON_GST.sql` against the target database.
2. Run the three grid-report scripts:
   - `lgt_sp_recon_gst_book_extract.sql`
   - `lgt_sp_recon_gst_match_run.sql`
   - `lgt_sp_recon_gstr3b_control_run.sql`
3. Build the backend: `dotnet build 04-DevProjects/LogisticsUI/LogisticsUI.sln`.
4. Build Angular: `npx ng build` in `03-Angular-Projects/webtrans-angular`.
5. The menu entry is created by the schema script as
   `GstReconciliationComponent` under `NavManuHead = 2004` (Reports) for roles
   `268435456` and `268435540`. Existing users pick it up on next login because
   the sidebar is built from `rwf_sp_getLoginSessionData`.

## 6. Verification performed (2026-12-06)

Against `WEBTRANS_NCCGROUPTEST`, company `268435457` (NCC GROUP), period `2026-10`:

- `dotnet build LogisticsUI.sln` - succeeded.
- `npx ng build` - succeeded (development configuration).
- Book extract returned 15 October invoices, taxable `521005.00`.
- Imported a constructed GSTR-1 file: 9 portal documents, 0 errors.
- `BOOK_VS_GSTR1` result: 17 match rows - 6 `MATCHED`, 1
  `MATCHED_WITH_DIFFERENCE`, 8 `MISSING_IN_GSTR1`, 2 `MISSING_IN_BOOKS`.
- Imported a constructed GSTR-3B file: 9 summary rows, 0 errors.
- `GSTR1_VS_3B` result: 9 control rows - 1 matched, 2 differences.
- `saveGstReconDecision` on a `MISSING_IN_BOOKS` row changed it to
  `ACCEPTED` / `MANUAL` and wrote a `TBL_RECON_AUDIT` row.
- Dashboard `ByStatus` returned the expected grouping.

Test artefacts used during verification:
- `C:/Users/91982/AppData/Local/Temp/opencode/gstr1-test.json`
- `C:/Users/91982/AppData/Local/Temp/opencode/gstr3b-test.json`

The test imports (`TBL_RECON_IMPORT` rows 1-2) and match rows remain in
`WEBTRANS_NCCGROUPTEST` for demonstration. To reset only the reconciliation data:

```sql
DELETE FROM TBL_RECON_AUDIT      WHERE company2bus_acc = 268435457;
DELETE FROM TBL_RECON_GST_MATCH  WHERE company2bus_acc = 268435457;
DELETE FROM TBL_RECON_GST_DOC_LINE;
DELETE FROM TBL_RECON_GST_DOC    WHERE company2bus_acc = 268435457;
DELETE FROM TBL_RECON_GSTR3B_SUMMARY WHERE company2bus_acc = 268435457;
DELETE FROM TBL_RECON_IMPORT     WHERE company2bus_acc = 268435457;
DELETE FROM TBL_RECON_BOOK_DOC   WHERE company2bus_acc = 268435457;
```

## 7. Known limitations of this MVP

- **GSTR-2B is implemented for the LEGACY (FTCUAT) schema.** See
  `2026-12-06-ftcuat-gstr2b-implementation.md`. There is still no MIGRATED
  purchase adapter because NCCGROUPTEST has no usable purchase data.
- **TDS reconciliation is not implemented yet.** The shared `TBL_RECON_*` schema is
  designed for it, but no TDS data service, deductor parser or 26AS/AIS import
  exists.
- **Company GSTIN is NULL in `WEBTRANS_NCCGROUPTEST`.** Enter the GSTIN used on the
  return in the page's "Our GSTIN" field for the demo so book and portal match keys
  align. Production should read it from `TBL_BUS_ACC.gstin`.
- **No real GST data in `WEBTRANS_NCCGROUPTEST`.** All sales invoices have zero GST
  tax and most customers have no GSTIN, so value/tax differences are not meaningful
  beyond exercising the flow.
- **File upload is text through the existing dispatcher.** There is no multipart
  endpoint. `FileContent` is sent in `DataInPackets` and parsed server-side. Very
  large portal files may need a dedicated upload endpoint later.
- **Duplicate guard is by SHA-256 of file content + company + source + period.**
  Re-importing the same file requires `ReplaceBatch=1` support to be wired into the
  UI (the backend already accepts the flag).
- **No GST portal API connector.** The design is file-first on purpose; a connector
  can be added behind the same import data service later.
- **Both schema adapters exist for sales.** The original `MIGRATED` sales adapter is
  unchanged; the `LEGACY` adapter handles FTCUAT sales and GST-bearing purchases.

## 8. Recommended next steps

1. ~~Add `GSTR-2B` parser + purchase book adapter + `BOOK_VS_GSTR2B` match
   scope.~~ Done for the LEGACY schema; see
   `2026-12-06-ftcuat-gstr2b-implementation.md`.
2. ~~Add the `LEGACY` book adapter and schema-variant switch for FTCUAT.~~ Done.
3. Obtain a real GSTR-2B file and validate the parser and match quality against
   portal data.
4. Populate/validate `TBL_BUS_ACC.gstin` before go-live; use it as the default
   "Our GSTIN".
5. Add `ReplaceBatch` UI control for correction re-imports.
6. Add TDS module (`LGT_RECON_TDS`) once GST is accepted: 26AS/AIS import,
   deductor PAN/TAN normalisation, and the same manual-decision audit trail.
