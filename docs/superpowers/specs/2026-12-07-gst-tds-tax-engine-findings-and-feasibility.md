# GST/TDS Tax Compliance Engine — Findings & Feasibility Assessment

**Date:** 07-Dec-2026
**Status:** Assessment for decision — no implementation performed
**Primary requirement studied:** `WebTrans_GST_TDS_AI_Agent_Implementation_Specification.md` (untracked at repo root, dated 07-Dec-2026)
**Companion requirements:** tracked `docs/superpowers/specs/*`
**Method:** read-only review of the repository, SQL objects, and `SELECT` queries against `WEBTRANS_FTCUAT` and `WEBTRANS_NCCGROUPTEST`. No code, schema, or data changes were made.

**Status legend:** `READY` = demonstrated in the repo; `PARTIAL` = some code/data exists but is incomplete or unverified; `NOT BUILT` = no implementation; `BLOCKED` = depends on external data/access/decision.

---

## 1. Executive summary

| Verdict | Requirements |
|---|---|
| **Ready / demonstrated** | GST sales vs GSTR-1; GSTR-1 vs GSTR-3B summary; GST purchases vs GSTR-2B for the FTCUAT legacy schema; TDS receivable book extraction; receipt-vs-ledger control; template-based statement import; manual review/audit; paged workbench; dual-database connection |
| **Possible with moderate work** | Full TDS receivable MVP; real GSTR-2B/3B parser validation; B2C/aggregate handling; cancellations/amendments; ITC eligibility and 2B-vs-3B control; period lock; action rights; run/exception/correction tables; AI advisory; TDS payable/26Q/challans; multi-registration model |
| **Real blockers** | No 26AS/AIS/16A sample files; invalid company TAN; almost no customer TAN/PAN; no GSP/TRACES/ERI provider credentials or API documentation; no real GSTR-1/2B/3B files; company GSTIN conflict; FTCUAT framework gap; no approved tax rules/tolerances; no UAT/golden dataset; ₹2L/12–14-week budget vs full spec |
| **Not feasible in one release** | Full immutable run engine + AI workbench + corrections/maker-checker + return preparation + provider filing, within the stated budget and current data quality |

**Bottom line:** the existing GST module is a **working MVP/prototype of the tracked docs plan**, not the full Tax Compliance Engine in the new spec. TDS reconciliation is **greenfield but supported by the shared schema**. The realistic delivery is a **TDS receivable MVP + GST hardening + security/audit foundation**, with AI/corrections/returns/filing as later phases and provider integrations explicitly blocked until external access exists.

---

## 2. Baseline: what the repo and databases actually provide

### 2.1 Runtime and conventions

| Layer | Reality |
|---|---|
| Frontend | Angular 13.2, NgModule-based, AG Grid 27, Bootstrap/Material, `RestApiService`, `oGbThis`, `lPageDataLoaded`, `LegacySessionId`, `ComboDialogService` |
| Request contract | `POST api/UiFlowDispatcher/Main` with `ComponentId`, `FlowContext`, `DataInPackets` (PascalCase strings), `CoreSessionData`, `LogisticSessionData` |
| Backend | `LogisticsUI` net6 host → `LogisticsCoreApi`; `AppGlobalConfigData.UI_API_SERVICE_CACHE` reflection → `BaseUiDataServicesHandler` → static DataAccess → SQL Server 2019 |
| Data access | Raw `Microsoft.Data.SqlClient` for reads/writes; `RafaiWFOrm` for entity graphs (`DataState`, `DBActionState`, `getNewDataObject`, `getSaveSql`, `execSaveSql`) |
| Reports | Metadata-driven `s_report_config` / `s_logical_sql_config` / `s_report_column_config`; report DataAccess is bound to `RafaiWFOrmConfig.Main_MSSQL_Conn` |
| Menu | Sidebar is built from `LogisticSessionData.CustomData.ComponentList`, driven by `TBL_COMPONENT_MASTER` + `TBL_COMPONENT_ROLE_MAPPING`; routes use `componentName` + `SideBar` |
| Deployment | IIS/customer-hosted; SQL deployment via `SQL DEPLOYEMENT/dbking.cfg` + `.lst` + `SqlChanges.bat`; Angular build copied to API `wwwroot` |

### 2.2 Current GST module

`LGT_RECON_GST` is the only reconciliation component registered. It implements:

- `getGstReconPageData`, `getGstReconImportList`
- `refreshGstReconBook`, `refreshGstReconPurchase`
- `importGstReconFile`
- `runGstReconMatch`
- `getGstReconWorkbench` (+ GSTR-1/2B aliases)
- `getGstReconGstr3BSummary`
- `getGstReconDashboard`
- `saveGstReconDecision`

Match scopes: `BOOK_VS_GSTR1`, `BOOK_VS_GSTR2B` (FTCUAT LEGACY only), `GSTR1_VS_3B`.

Schema variants: `MIGRATED` (`TBL_CHALLEN_HEAD_SALES` + details) and `LEGACY` (`TBL_VMASTER` + `TBL_VOUCHER_DETAIL` + `TBL_LEDGERS`). The matcher reads only `TBL_RECON_BOOK_DOC`, `TBL_RECON_GST_DOC`, and `TBL_RECON_GSTR3B_SUMMARY`.

### 2.3 Recon database state

| Environment | Recon data |
|---|---|
| FTCUAT | 1,230 book rows (1,076 sales + 154 purchases, 2025-12), 153 GSTR-2B docs, 151 match rows, 1 import; setting: date tolerance 7, aggregate matching ON |
| NCCGROUPTEST | 17 sales book rows, 9 GSTR-1 docs, 8 lines, 28 match rows, 9 GSTR-3B rows, 2 imports; setting: date tolerance 0, aggregate OFF |

### 2.4 Security/config posture

- Real `appsettings.json` files are now git-ignored; committed templates are `appsettings.example.json` / `appsettings.Example.json`.
- Recon connection is `Webtrans_Recon_MSSQL_Conn`; when blank it falls back to the main connection. Login/session/menu remain on `Webtrans_Main_MSSQL_Conn`.
- The dispatcher logs full request bodies, including imported file content; this needs masking/redaction.
- `resolveCompanyRowId` falls back to a client-supplied `CompanyRowId` if the session cannot be resolved; this is a production security gap.
- No action-level rights checks (import/match/approve/unlock); the component list controls menu visibility only.

---

## 3. Requirement traceability

### 3.1 Platform, tenancy, and provider setup

| ID | Requirement (spec) | Evidence / current state | Status | Feasibility / blocker |
|---|---|---|---|---|
| PLAT-01 | Tenant profile, legal name, timezone, currency, WebTrans ID | `TBL_BUS_ACC` + session `LoginAccount`; no timezone/currency/tenant profile | PARTIAL | Add a settings layer; company row can be the tenant key |
| PLAT-02 | GST registrations: GSTIN, state, type, frequency, effective dates, provider | `TBL_BUS_ACC_GST_DETAILS` exists but is incomplete/invalid; one company GSTIN used | PARTIAL | Master-data remediation; multi-state mapping not usable |
| PLAT-03 | TAN/PAN deductor profile, tax-year applicability, statement types | Company `tan`/`pan` columns; TAN invalid in both DBs; no statement types | PARTIAL | Company TAN correction is a prerequisite |
| PLAT-04 | Multiple GSTINs/TANs per tenant, branch mapping | One GSTIN/TAN per company; `TBL_STATEWISEUSERDATA` empty in NCC; GSTIN conflict in FTCUAT | NOT BUILT | Blocker for multi-state/multi-TAN; needs registration model + master data |
| PLAT-05 | Provider onboarding, consent, encrypted token reference, health | No provider adapter/credentials/consent | NOT BUILT | Blocked by external provider selection/onboarding |

### 3.2 Source extraction

| ID | Requirement (spec) | Evidence / current state | Status | Feasibility / blocker |
|---|---|---|---|---|
| EXT-01 | Read-only extraction via approved views/procs/APIs; no undocumented tables | Recon reads `TBL_VMASTER`, `TBL_VOUCHER_DETAIL`, `TBL_LEDGERS`, `TBL_CHALLEN_*` directly | PARTIAL | Tables are documented in repo specs; formal views would reduce risk |
| EXT-02 | Full + incremental extraction, checkpoints, retryable background jobs, throttling | Manual period refresh; synchronous DataAccess; no job processor | NOT BUILT | Add a background/queued refresh for production; manual refresh is workable for MVP |
| EXT-03 | Source system/table/PK/modified timestamp/batch/hash per record | `source_table`, `source_row_id`, `raw_ref`, `schema_variant`; no modified timestamp/batch/hash per row | PARTIAL | Add source hash/last-modified columns; file hash exists per import |
| EXT-04 | Validate and quarantine invalid records; no silent drops | Parsers collect errors; GSTIN normalization; no quarantine table | PARTIAL | Add reject/error rows; current error report is a string array |
| EXT-05 | Retry-safe jobs; duplicate detection; idempotency | File hash guard on import; match re-run preserves manual decisions; no job/idempotency keys | PARTIAL | Add import/provider idempotency keys and run retry |

### 3.3 Run lifecycle and exceptions

| ID | Requirement (spec) | Evidence / current state | Status | Feasibility / blocker |
|---|---|---|---|---|
| RUN-01 | `CREATED → SOURCE_SYNC → EXTERNAL_SYNC → NORMALIZATION → MATCHING → RULE_VALIDATION → EXCEPTION_GENERATION → AI_ENRICHMENT → REVIEW → APPROVED/CORRECTED → RECONCILED → PERIOD_REVIEWED` | No run table/state machine | NOT BUILT | Add `TBL_RECON_RUN`; moderate work |
| RUN-02 | Immutable snapshots; new run references prior; rule/code version | Re-run deletes/recreates auto matches; manual decisions preserved; no run history | PARTIAL | Current behavior is idempotent but not immutable; add run IDs/append-only versions |
| RUN-03 | Preserve historical results; never overwrite | Manual decisions kept; auto matches replaced; audit rows for decisions only | PARTIAL | Add run/match history and full action audit |
| EXC-01 | Exception statuses `DETECTED/ASSIGNED/UNDER_REVIEW/CORRECTION_PROPOSED/APPROVED/APPLIED/RECONCILED/CLOSED/TIMING_DIFFERENCE/EXTERNAL_ACTION_PENDING/APPROVED_CARRY_FORWARD/DISPUTED/STATUTORY_BLOCKER` | Current `match_status` + `action_status` (`OPEN/ACCEPTED/IGNORED/RESOLVED`) | PARTIAL | Add exception lifecycle/owner/severity; map current statuses |
| EXC-02 | “100% reconciliation” = matched or explicit approved disposition | No disposition/carry-forward model | NOT BUILT | Add disposition + approval; do not force-match |

### 3.4 GST requirements

| ID | Requirement (spec) | Evidence / current state | Status | Feasibility / blocker |
|---|---|---|---|---|
| GST-S1 | Sales source fields: GSTIN, invoice no/date, customer GSTIN/name, place of supply, supply type, taxable/tax, RCM, status | MIGRATED/LEGACY adapters; missing reliable place of supply in legacy (uses GSTIN prefix), cancellation, `CR` doc type, HSN | PARTIAL | Fix source mapping; master-data cleanup |
| GST-S2 | Sales vs GSTR-1: exact → normalized → tolerance; classify missing/mismatch/duplicate/GSTIN/POS/cancelled/amended/period; evidence + correction | Exact document match, value/tax diff, missing both sides | PARTIAL | B2C/B2CS false missing, date in key, no cancellation/amendment; fixable |
| GST-P1 | Purchase source fields: supplier GSTIN/PAN/name, invoice no/date, taxable/tax, expense category, ITC eligibility, RCM, source ID | Legacy GST-bearing purchases; no migrated purchase adapter; no supplier PAN/category/ITC/RCM | PARTIAL | NCC has 0 GST-bearing purchase vouchers; migrated adapter blocked by data |
| GST-P2 | Purchases vs GSTR-2B: exact → normalized → tolerance → aggregate; classify missing/duplicate/GSTIN/period/credit note; ITC rules | Document match + supplier-period aggregate for LEGACY; synthetic 2B only; no ITC rules | PARTIAL | Real 2B file validation is a blocker for acceptance |
| GST-3B | GSTR-3B preparation: derive summaries from approved data; compare 1/2B/ledgers; reconciliation bridge; overrides with approval | Only 3B import/control; 3.1(a)/(b)/(c) compared; no drafting/bridge | PARTIAL | Phase 2/3; requires frozen run and tax rules |
| GST-ITC | ITC eligibility (`17(5)`, 42/43), 2B-vs-3B control, reversals | Imported flags displayed; not reconciled | NOT BUILT | Needs tax-expert-approved rules |
| GST-EX | Exception codes: `GST_MISSING_PORTAL`, `GST_MISSING_BOOKS`, `GST_GSTIN_MISMATCH`, `GST_TAXABLE_VALUE_DIFF`, `GST_TAX_COMPONENT_DIFF`, `GST_DUPLICATE`, `GST_ITC_REVIEW`, `GST_PERIOD_DIFF` | Current statuses cover missing/value diff only | PARTIAL | Add reason codes/status mapping |

### 3.5 TDS requirements

| ID | Requirement (spec) | Evidence / current state | Status | Feasibility / blocker |
|---|---|---|---|---|
| TDS-R1 | Receivable extraction: receipts, invoices, customer/deductor, TDS section/date/gross/TDS ledger | Data exists: FTCUAT 72,666 non-zero bill-challan TDS lines (₹2.05 cr); NCC 7,812 (₹1.09 cr); ledger ₹3.95 cr / ₹1.09 cr | PARTIAL | Book adapter feasible now; no module code |
| TDS-R2 | Retrieve/import 26AS/AIS/16A through authorized channel | No tables, parsers, samples, or provider | NOT BUILT | Blocked for format-specific parsing; CSV/Excel template is the interim |
| TDS-R3 | Normalize TAN/PAN, tax year, quarter, section, gross, TDS, statement IDs | No TDS entry table | NOT BUILT | Straightforward once schema/template exists |
| TDS-R4 | Exact + aggregate + one-to-many/many-to-one matching | No TDS match proc | NOT BUILT | Build on the 2B aggregate pattern |
| TDS-R5 | Flag missing/short/excess/wrong TAN/period/duplicate/section/unmatched | No TDS status model | NOT BUILT | Add statuses/reason codes |
| TDS-R6 | Follow-up draft; no false invoice linkage; revised statement rerun | No communication/versioning layer | NOT BUILT | Phase 2/3; AI can draft later |
| TDS-P1 | Payable extraction: vendor/payee bills, advances, payments, PAN, category, section, base, rate, threshold, TDS/date/ledger | FTCUAT ledger `TDS Payable` ₹86.15 lakh; NCC payment/PO/GRN sparse; no code | PARTIAL | Phase 2; FTCUAT feasible, NCC not yet |
| TDS-P2 | Expected vs actual deduction; challan/CIN/BSR; 26Q; defaults | No code | NOT BUILT | Phase 2; needs tax rules + provider/statement data |
| TDS-P3 | Form 16A bulk import/parse | No parser/tables | NOT BUILT | Phase 2; PDF best-effort, template/manual first |
| TDS-EX | `TDS_CREDIT_MISSING/SHORT/DUPLICATE`, `TDS_CHALLAN_UNMATCHED`, `TDS_SHORT_DEDUCTION`, `TDS_LATE_DEPOSIT_RISK`, `TDS_RETURN_DEFAULT` | Not built | NOT BUILT | Add to app lists/status model |

### 3.6 Matching, AI, corrections, returns

| ID | Requirement (spec) | Evidence / current state | Status | Feasibility / blocker |
|---|---|---|---|---|
| MAT-01 | Deterministic, explainable, reproducible matching | GST SQL procs are set-based/deterministic; no rule version/explanation | PARTIAL | Add rule ID/version and match evidence |
| MAT-02 | Exact → normalized → tolerance → aggregate → AI suggestion → exception | Exact + aggregate (2B); no normalized/tolerance for GSTR-1; no AI | PARTIAL | Add tiers; AI optional |
| MAT-03 | Store method/rule version/source IDs/confidence/diff/explanation | `match_type`, `match_score`, differences; no rule version/explanation | PARTIAL | Add columns |
| MAT-04 | Prevent multiple consumption; partial allocation/residual | `ROW_NUMBER`/unique keys; no allocation model | PARTIAL | Add match groups/allocation for TDS |
| AI-01 | Advisory explanations, candidate ranking, strict JSON, evidence, confidence | Existing AI chat/vision only; no recon AI | NOT BUILT | Feasible optional layer; not required for correctness |
| AI-02 | Mask PAN/GSTIN; no full sensitive payloads; schema validation; prompt-injection handling; audit | Not built | NOT BUILT | Needs security review and provider approval |
| COR-01 | Correction proposal: before/after, reason, evidence | Only accept/ignore/resolve; no proposal | NOT BUILT | Needs approved WebTrans write APIs |
| COR-02 | Maker-checker; self-approval disabled | Not built | NOT BUILT | Phase 2 |
| COR-03 | Apply via WebTrans API/business layer; rerun dependents; preserve history | Manual rerun only | PARTIAL | No write-back; manual rerun works |
| RET-01 | Return draft from frozen run; bridge; pre-submit validation | Not built | NOT BUILT | Phase 3 |
| RET-02 | Maker/checker/signatory; provider submission; ARN/status; idempotency | Not built | BLOCKED | No GSP/TRACES/ERI access |
| RET-03 | Do not mark filed on HTTP success; verify authoritative status | No filing code | READY (by absence) | Keep the rule if filing is added |

### 3.7 Security, NFR, reporting, deliverables

| ID | Requirement (spec) | Evidence / current state | Status | Feasibility / blocker |
|---|---|---|---|---|
| SEC-01 | Least privilege; tenant/registration scope; server-side authorization | Company from session; fallback to client `CompanyRowId`; no action rights | PARTIAL | Fix before production; use AI module `resolveUserScope` pattern |
| SEC-02 | No logging passwords/OTP/full PAN/GSTIN/sensitive payloads | Dispatcher logs full request body, including file content | NOT BUILT | Add masking/redaction; high priority |
| SEC-03 | Maker-checker, MFA for sensitive actions | Only menu visibility | NOT BUILT | Phase 2 |
| SEC-04 | Append-only audit for every action | `TBL_RECON_AUDIT`; manual decisions only | PARTIAL | Extend to import/refresh/match/run/lock |
| NFR-01 | 100k normalized records in 5 minutes | Plausible with set-based procs; unbenchmarked; 306k invoices/1.77M lines/237k receipt lines | PARTIAL | Benchmark with client volumes |
| NFR-02 | 95% paginated queries under 3s | Workbench paged/indexed; dashboard uses many subqueries | PARTIAL | Tune/aggregate dashboards |
| NFR-03 | Retry-safe; no duplicate import/posting/filing | File hash guard; match idempotent; no job/filing | PARTIAL | Add idempotency keys |
| NFR-04 | Backup/restore/job resume/runbook | Not defined | NOT BUILT | Add runbook |
| REP-01 | Period dashboard: source, matched, exceptions, carry-forward, external action, blockers | GST cards only | PARTIAL | Add TDS/exception dashboard |
| REP-02 | GST reports: sales/1, purchases/2B, ITC bridge, 1-vs-3B, supplier-wise | Sales/2B/3B cards; no ITC bridge/supplier-wise | PARTIAL | Add reports |
| REP-03 | TDS receivable/payable reports, deductor-wise, short/missing, ageing | Not built | NOT BUILT | Phase 1/2 |
| REP-04 | Exception ageing, owner workload, repeat issues, correction history | Not built | NOT BUILT | Phase 2 |
| REP-05 | Return filing register | Not built | NOT BUILT | Phase 3 |
| DEL-01 | Schema diagram, data dictionary, migrations/rollback, source mapping | SQL scripts/docs; no diagram/rollback | PARTIAL | Add |
| DEL-02 | OpenAPI/Swagger, provider capability matrix | Not built | NOT BUILT | Add |
| DEL-03 | Build/deploy/runbook, config/secrets inventory | `RUNNING.md`, deploy notes; no runbook/secrets inventory | PARTIAL | Add |
| DEL-04 | Automated tests, fixtures, UAT evidence, performance/security reports | Default specs; no recon fixtures | NOT BUILT | Add |

---

## 4. What is genuinely possible now

1. **GST outward MVP** for the FTCUAT B2B/e-invoiced subset:
   - Sales book extract from `TBL_VMASTER` / `TBL_VOUCHER_DETAIL` / `TBL_LEDGERS`.
   - GSTR-1 import/normalization.
   - Exact document match, value/tax difference, missing both sides.
   - Workbench, decisions, audit, dashboard, CSV.
2. **GST purchase/ITC MVP** for the FTCUAT legacy schema:
   - GST-bearing purchase extract.
   - GSTR-2B import (synthetic tested).
   - Document match + supplier-period aggregate fallback.
3. **GSTR-1 vs GSTR-3B summary control** for 3.1(a)/(b)/(c).
4. **TDS receivable book side**:
   - Receipt TDS from `TBL_BILL_CHALLANS_DET` + `TBL_BILL_RECEIPTS` (and `TBL_RECEIPT_DET` where populated).
   - Ledger TDS from `TBL_VOUCHER_DETAIL` + `TBL_LEDGERS`.
   - Receipt-vs-ledger control; FTCUAT ₹1.9 crore gap and NCC near-match already measured.
5. **TDS statement ingestion via a documented CSV/Excel template** — the only responsible option until 26AS/AIS samples are supplied.
6. **TDS workbench/dashboard/import/history** using the same dispatcher/DataAccess/Angular/AG Grid patterns.
7. **Security/audit hardening** within the existing module: period lock, action rights, log masking, raw file retention, full audit.
8. **GST correctness fixes** that do not need new external data: B2CS/NIL disposition, `CR` doc type, TDS-rate bug, date tolerance, cancellation/amendment fields.

---

## 5. What is possible with moderate work

| Capability | Work needed |
|---|---|
| Real GSTR-2B parser validation | Obtain a portal 2B file; align `items`/`itm_det`, `itc_avl`/`itc_rev`, `isd`/`impg` |
| Full GSTR-3B control | Map 3.1(d)/(e), 3.2, 4A/4B/4D, 5, 6.1; add 2B-vs-3B |
| Cancellations/amendments | Read `cflag`, original doc refs; exclude cancelled; link amendments |
| B2C/B2CL aggregation | Treat as `B2C_NOT_APPLICABLE`/aggregate, not missing-in-books |
| TDS receivable MVP | New `TBL_RECON_TDS_ENTRY`/`_MATCH`, adapters, template parser, match/control procs, Angular screen |
| Receipt-vs-ledger control | New control proc + dashboard card; data measured already |
| Period lock/rights/audit | New `TBL_RECON_PERIOD_LOCK`, rights table/checks, audit every action |
| Run/exception/correction model | Add `TBL_RECON_RUN`, exception columns/tables, correction/approval workflow |
| AI advisory | Provider-neutral text LLM adapter + strict JSON + masking + audit; not required for matching |
| TDS payable/26Q/challans | Phase 2; FTCUAT ledger data exists, NCC data is sparse |
| Multi-registration | Add `TaxRegistration` mapping and clean `TBL_BUS_ACC_GST_DETAILS`/`TAN` |

---

## 6. Real blockers (ranked)

| Rank | Blocker | Evidence | Why it blocks |
|---|---|---|---|
| 1 | **No GSP/TRACES/ERI provider access** | No credentials, API docs, consent, sandbox, or capability matrix | Real portal retrieval/filing cannot be built or claimed. Only file upload/template/mocks are possible. |
| 2 | **No 26AS/AIS/16A sample files** | No TDS statement tables/parsers/samples | Format-specific parsers cannot be validated. The template is the safe interim; do not invent formats. |
| 3 | **Company TAN invalid** | FTCUAT `123452222222`; NCC `AAXFN1477D` (PAN-shaped) | 26AS/26Q matching and filing are unreliable; correct master data before TDS UAT. |
| 4 | **Almost no customer TAN/PAN** | FTCUAT: 28 TAN / 302 PAN non-blank (of 12,927); NCC: 0 TAN / 90 PAN (of 816) | 26AS is deductor/TAN-wise; match rates will be low. Needs enrichment or a TAN-to-customer mapping workflow. |
| 5 | **Section mapping absent** | FTCUAT sections only in `TBL_TDS_NATURE` titles (typos); NCC titles blank; `TBL_TDS_DETAIL`/`TBL_PARTY_TDSCAT` empty | Cannot compare section/rate reliably; configure an explicit section master. |
| 6 | **Company GSTIN conflict / coverage** | FTCUAT `TBL_BUS_ACC.GST_NO` vs `TBL_BUS_ACC_GST_DETAILS.gststate_no` have different PANs; customer GSTIN 23.8% FTCUAT / 14.8% NCC; HSN absent | GST match quality and multi-state reconciliation are limited; needs master-data correction. |
| 7 | **No real portal return files** | GSTR-1/2B/3B tested with constructed/synthetic files | Parser acceptance and match quality cannot be proven until real client files are supplied. |
| 8 | **FTCUAT framework gap** | No `rwf_sp_getLoginSessionData`, `TBL_COMPONENT_MASTER`, `s_report_config`, sequences | Angular shell cannot log in/run directly on FTCUAT. Current workaround: login/menu on NCC + recon connection to FTCUAT. Full engine on FTCUAT needs Gate G0 or legacy UI. |
| 9 | **TDS receipt-vs-ledger gap** | FTCUAT receipt ₹2.05 cr vs ledger ₹3.95 cr; 2025 spike ₹2.27 cr ledger vs ₹0.52 cr receipt | A control finding, not a code bug. Business must classify/correct before sign-off. |
| 10 | **No approved tax rules/tolerances** | No tax-expert-approved rate/threshold/ITC/tolerance matrix | Cannot safely automate statutory calculations or approvals; rules must be versioned/configurable. |
| 11 | **No UAT/golden dataset** | No anonymized fixtures or expected exception sets | Acceptance/regression cannot be measured; the spec’s acceptance checklist cannot be signed. |
| 12 | **Budget/schedule** | ₹2L, 12–14 weeks; full spec includes AI, corrections, returns, filing, provider adapters | Full spec is not feasible in one pass; must slice. |

---

## 7. What is not a real blocker

| Assumption | Reality |
|---|---|
| “SQL Server/Angular/.NET cannot handle the volume” | The stack can; 306k invoices/1.77M lines/237k receipt lines are manageable with period-scoped, indexed, set-based SQL. Performance is unbenchmarked, not impossible. |
| “We need a separate microservice/database engine” | No. The existing `LogisticsCoreApi` + SQL Server + `Webtrans_Recon_MSSQL_Conn` can host the module. A dedicated tax DB/schema is an option, not a prerequisite. |
| “TDS needs a new UI framework” | No. The existing dispatcher, AG Grid, `RestApiService`, `oGbThis`, `lPageDataLoaded`, combo/search patterns are sufficient. |
| “AI is required to reconcile” | No. Matching is deterministic; AI is advisory only and out of Phase 1. |
| “We can reuse the existing TDS report” | It is a payable/vendor report and is not wired (`tds_report` config/proc missing). TDS receivable needs its own module. |
| “The docs’ 1,500 PAN/TAN customers are usable” | The counts are non-NULL but mostly blank; usable values are 302/28 in FTCUAT and 90/0 in NCC. |
| “`TBL_RECEIPT_DET` is the migrated TDS source” | In NCC it has only 5 TDS lines; `TBL_BILL_CHALLANS_DET` has 7,812. Use bill challan as primary. |
| “GST is in `TBL_CHALLEN_DETAILS` tax columns” | In FTCUAT the reliable GST amounts are voucher/ledger lines; the implemented legacy adapter correctly uses them. |

---

## 8. Recommended release slicing

| Spec stage | Current state | Realistic delivery |
|---|---|---|
| 0 Discovery | Done (tracked docs + this assessment) | Complete; keep the repo/DB assessment current |
| 1 Foundation | Partial (GST recon schema/service) | Harden security/scope, rights, period lock, run/exception schema, TDS schema, master-data config |
| 2 WebTrans ingestion | Partial (GST adapters) | Add TDS book adapters, incremental/refresh audit, raw file retention, quarantine/error rows |
| 3 GST reconciliation | Partial MVP | Fix B2C/CR/TDS-rate/date/cancellation; validate real 2B/3B; add ITC/2B-vs-3B |
| 4 TDS reconciliation | Not started | TDS receivable MVP: template import, exact/aggregate match, receipt-vs-ledger, workbench/dashboard |
| 5 AI workbench | Not started | Optional advisory layer after matching is trusted; masked input, strict JSON, audit |
| 6 Returns | Not started | GSTR-1/3B/26Q drafts after frozen runs/rules; provider adapters only where proven |
| 7 Hardening | Not started | Performance, security, UAT, runbook, deployment |

**Suggested first release:** Stage 1 + Stage 2 (TDS) + Stage 3 fixes + Stage 7 hardening. This gives a usable TDS receivable module and a safer GST module without pretending to deliver AI/filing.

---

## 9. Decisions required before build

1. **Target:** tracked docs MVP or the full root Tax Compliance Engine? This changes TDS Phase 1 scope, schema, and UI.
2. **TDS Phase 1:** receivable only, or receivable + payable/26Q/challans?
3. **TDS source:** `TBL_BILL_CHALLANS_DET` as primary for both variants, with `TBL_RECEIPT_DET` optional? (Recommended.)
4. **Statement formats:** which 26AS/AIS/16A files will the client supply; is the CSV/Excel template acceptable until then?
5. **Master-data ownership:** who corrects company TAN, customer PAN/TAN, section mapping, GSTIN/state data?
6. **TDS matching policy:** quarter tolerance, amount tolerance, PAN fallback, name matching, write-off limit/approver.
7. **Receipt-vs-ledger gap:** known control issue or data error? Who investigates the FTCUAT 2025 spike?
8. **Book identity:** shared `TBL_RECON_BOOK_DOC` with unique source key + `MERGE`, or a separate `TBL_RECON_TDS_BOOK`?
9. **Combo dialogs:** extend `ComboDialogService` to be recon-aware, or use TDS-specific search endpoints/typeahead?
10. **Roles/rights:** who can import, match, review, approve, unlock? New rights table or existing role mapping?
11. **Deployment:** keep dual-connection FTCUAT workaround, or complete Gate G0 and migrate the framework to FTCUAT?
12. **Report framework:** direct recon SQL/CSV, or extend `ReportsDataAccess` to use the recon connection?
13. **Provider access:** is any GSP/TRACES/ERI provider engaged? If not, the spec’s retrieval/filing sections are out of scope for now.

---

## 10. Definition-of-done impact

| Spec definition-of-done item | Current state |
|---|---|
| Build/deploy in target environment | GST builds; TDS/returns not built |
| Source ingestion repeatable/auditable | Partial; GST only |
| GST/TDS fixtures pass | GST partial; TDS none |
| Exception review/correction/approval/rerun | Partial (accept/ignore/resolve); no correction/approval |
| Return drafts traceable to source | Not built |
| Provider operations demonstrated | Not built/blocked |
| Tenant/security tests | Not built; action rights missing |
| Handover (source, scripts, docs, KT) | Partial; no runbook/OpenAPI/fixtures |

---

## 11. Evidence appendix

### 11.1 Code paths reviewed

| Path | Purpose |
|---|---|
| `04-DevProjects/LogisticsCoreApi/Controllers/UiFlowDispatcherController.cs` | Single UI API entry point |
| `04-DevProjects/LogisticsCoreApi/AppGlobalConfigData.cs` | Component registry; recon connection; config binding |
| `04-DevProjects/LogisticsCoreApi/DataServices/Reconciliation/GstReconciliationDataService.cs` | Flow-context dispatcher |
| `04-DevProjects/LogisticsCoreApi/DataServices/Reconciliation/GstReconciliationDataAccess.cs` | Recon DB access, import, match, workbench, decisions |
| `04-DevProjects/LogisticsCoreApi/DataServices/Reconciliation/ReconParsers/GstReturnParsers.cs` | GSTR-1/2B/3B parsers |
| `04-DevProjects/LogisticsCoreApi/DataServices/Reconciliation/ReconParsers/LegacyBookNormalizer.cs` | Purchase remarks/GSTIN normalization |
| `04-DevProjects/LogisticsCoreApi/DataModel/RafaiWFOrm/Reconciliation/ReconGstDataModel.cs` | DTOs |
| `03-Angular-Projects/webtrans-angular/src/app/domain/reconciliation/gst-reconciliation/*` | GST workbench/import UI |
| `03-Angular-Projects/webtrans-angular/src/app/framework/core/restapi.service.ts` | Request envelope/API call |
| `03-Angular-Projects/webtrans-angular/src/app/framework/dialogs/combo-dialog.service.ts` | Combo dialog framework |
| `03-Angular-Projects/webtrans-angular/src/app/Menu/sidebar/sidebar.component.ts` | Sidebar/component-list menu |
| `04-DevProjects/LogisticsCoreApi/DataServices/Reports/ReportsDataService.cs` | Report page-load cache |
| `04-DevProjects/LogisticsCoreApi/DataServices/Reports/ReportsDataAccess.cs` | Report wrapper/export |
| `04-DevProjects/LogisticsCoreApi/DataServices/Masters/TDS/TDSDataService.cs` / `TDSDataAccess.cs` | TDS master pattern |
| `03-Angular-Projects/webtrans-angular/src/app/domain/reports/tds-report/tds-report.component.ts` | Existing TDS report pattern |

### 11.2 SQL objects reviewed

| Object | Purpose |
|---|---|
| `05-SqlScripts/03-Migration/Reconciliation/TBL_RECON_GST.sql` | Recon tables/sequences/settings/menu seed |
| `05-SqlScripts/05-Reports/GridReports/lgt_sp_recon_gst_book_extract.sql` | MIGRATED sales adapter |
| `lgt_sp_recon_gst_book_extract_legacy.sql` | LEGACY sales/purchase adapter |
| `lgt_sp_recon_gst_match_run.sql` | BOOK_VS_GSTR1 match |
| `lgt_sp_recon_gst_match_run_2b.sql` | BOOK_VS_GSTR2B match + aggregate |
| `lgt_sp_recon_gstr3b_control_run.sql` | GSTR1_VS_3B control |
| `Usp_Tds_Payable_Report` (FTCUAT) | Existing payable-side TDS report |
| `usp_get_tds_receipt` (FTCUAT) | Receipt/TDS lookup, not a recon report |
| `rwf_sp_getLoginSessionData` (NCC) | Session/menu component list |
| `s_combo_dialog_config` (NCC) | Combo dialog configuration |

### 11.3 Data counts used in this assessment

| Metric | FTCUAT | NCCGROUPTEST |
|---|---:|---:|
| Sales invoice headers / lines | 306,320 / 1,770,990 | 17 / 18 (`*_SALES`) |
| Legacy sales headers / lines | 306,320 / 1,770,990 | 27,007 / 168,866 |
| Bill-challan TDS lines (non-zero) | 72,666 | 7,812 |
| Bill-challan TDS total | ₹2,05,15,413.40 | ₹1,08,81,072.13 |
| `TBL_RECEIPT_DET` TDS lines | Table absent | 5 (₹6,650) |
| Ledger `TDS Receivable%` total | ₹3,94,74,657.92 | ₹1,08,51,835.08 |
| Customers | 12,927 | 816 |
| Customers with non-blank PAN | 302 (286 distinct) | 90 |
| Customers with non-blank TAN | 28 (18 distinct) | 0 |
| Customers with 15-char GSTIN | 3,072 (23.8%) | 121 (14.8%) |
| Company TAN | `123452222222` (invalid) | `AAXFN1477D` (PAN-shaped) |
| Recon book rows | 1,230 | 17 |
| Recon GST docs / match rows | 153 / 151 | 9 / 28 |

### 11.4 Spec corrections discovered

| Earlier assumption | Verified reality |
|---|---|
| “237,353 receipt-TDS lines, ₹2.05 crore” | 237,399 bill-challan lines exist; only 72,666 have non-zero TDS. The ₹2.05 crore total is correct for those. |
| “~1,500 customers have PAN/TAN” | 1,503/1,502 rows are non-NULL but mostly blank. Usable non-blank: 302 PAN / 28 TAN (FTCUAT); 90 PAN / 0 TAN (NCC). |
| “MIGRATED TDS source is `TBL_RECEIPT_DET.tds`” | NCC `TBL_RECEIPT_DET` has 5 TDS lines; `TBL_BILL_CHALLANS_DET` has 7,812. Use bill challan as primary. |
| “GST is stored as charge lines via `TBL_CHRG_HEAD`” | `TBL_CHRG_HEAD` is a 72-row charge master; reliable GST amounts are in `TBL_VOUCHER_DETAIL` + `TBL_LEDGERS`. The legacy adapter correctly uses vouchers/ledgers. |
| “TDS receivable is the strongest Phase 1 data set (237k lines)” | The total value is strong (₹2.05 cr), but the usable line count is 72,666 and deductor identity is the constraint, not volume. |

---

## 12. Final conclusion

| Question | Answer |
|---|---|
| Can the existing GST module satisfy the new spec’s GST sections today? | **No.** It satisfies a narrow outward/purchase/summary MVP for FTCUAT, with known correctness and parser gaps. |
| Can TDS receivable be built now? | **Yes**, on the book side and template import. It cannot be *validated* against real 26AS/AIS until samples and deductor identity data exist. |
| Can TDS payable be built now? | **Partially.** FTCUAT ledger data is usable; NCC migrated payment/PO/GRN data is too sparse. Phase 2. |
| Can AI/corrections/returns/filing be built now? | **AI advisory: yes, optionally. Corrections: only with an approved write-back API. Returns/filing: no, blocked by provider access and tax rules.** |
| Is the full spec feasible within ₹2L/12–14 weeks? | **No.** The realistic scope is the TDS receivable MVP + GST fixes + security/audit foundation; AI/returns/filing need a separate phase and external dependencies. |
| What is the single most important non-code prerequisite? | **Master-data remediation** — company TAN/GSTIN, customer TAN/PAN, section mapping. Without it, TDS matching results will not be trustworthy regardless of code quality. |

---

*This document is an assessment only. No application code, database schema, or data was modified.*
