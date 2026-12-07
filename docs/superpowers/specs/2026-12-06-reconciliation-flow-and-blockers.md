# Reconciliation — Schema Deviation, Blockers and End-to-End Flow

**Date:** 06-Dec-2026
**Purpose:** Answer three questions: how far the legacy DB is from the migrated DB, what the
real blocker is, and what the reconciliation flow should be.
**Companions:**
- `2026-12-06-gstr1-2b-3b-reconciliation-plan.md`
- `2026-12-05-gst-tds-reconciliation-development-requirements.md`
- `2026-12-06-ftcuat-db-study-and-refined-analysis.md`

---

## 1. Schema deviation scorecard

Both databases are on the same SQL Server instance (connection details supplied locally,
never committed), so this is a direct comparison, not an estimate.

| Object | FTCUAT (legacy) | NCCGROUPTEST (migrated) | Common | Legacy-only | Migrated-only |
|---|---:|---:|---:|---:|---:|
| Tables | 794 | 1,486 | 611 | 183 | 875 |
| Stored procedures | 1,462 | 3,608 | 1,021 | 441 | 2,587 |
| Views | 1,611 | 1,112 | 936 | 675 | 176 |
| Sequences | 0 | 196 | 0 | 0 | 196 |

### Reading the numbers

- **77% of legacy tables still exist in the new DB.** It is not a greenfield rewrite.
- The new DB is a **superset** — roughly 1.9× tables and 2.5× procedures — with new
  framework, report and transaction objects added.
- But the **deviation is concentrated exactly where reconciliation lives**: sales,
  receipts, payments, purchase orders, GRN, TDS detail, report config and sequences.

### Key-object matrix

| Object | FTCUAT | NCCGROUPTEST |
|---|:---:|:---:|
| `TBL_CHALLEN_HEAD` / `TBL_CHALLEN_DETAILS` | YES | YES |
| `TBL_CHALLEN_HEAD_SALES` / `TBL_CHALLEN_DETAILS_SALES` | NO | YES |
| `TBL_BILL_RECEIPTS` / `TBL_BILL_CHALLANS_DET` | YES | YES |
| `TBL_RECEIPT_DET` | NO | YES |
| `TBL_PAYMENT_HEAD` / `TBL_PAYMENT_DET` | NO | YES |
| `TBL_PURCHASE_ORDER_HEAD` / `TBL_GRN_HEAD` | NO | YES |
| `TBL_TDS_DETAIL` / `TBL_PARTY_TDSCAT` | NO | YES |
| `TBL_VOUCHER_DETAIL` / `TBL_LEDGERS` | YES | YES |
| `TBL_COMPONENT_MASTER` | NO | YES |
| `s_report_config` / `s_logical_sql_config` | NO | YES |
| `TBL_STATEWISEUSERDATA` | NO | YES |
| Sequences | 0 | 196 |

**Conclusion:** the two DBs are not “old vs new names”. They are two generations of the same
product. The legacy DB keeps the old transaction shape and lacks the new framework/report/TDS
objects. A reconciliation module must therefore do two things:

1. **Normalize both book sides** into one table (`TBL_RECON_BOOK_DOC`) via adapters.
2. **Gate the UI** on the framework baseline (`s_report_config`, sequences, session procs) or
   deliver on the legacy report stack.

---

## 2. Is “only government portal APIs” enough?

Conceptually, yes — reconciliation sits at the **mouth of report generation**:

```
Government returns ──┐
                     ├──▶ normalize ──▶ match against books ──▶ workbench ──▶ dashboard/export
Books (reports)  ────┘
```

If the existing reports already produce the book side, then the **only external input** the
module needs is the government-return data. That is the correct architectural simplification.

But **“only APIs” is too strong**. Portal APIs are an *ingestion mechanism*, not the
reconciliation itself. You still need:

| Need | Why |
|---|---|
| Return storage tables | Portal data must be persisted, versioned and audited |
| Parsers / normalizers | JSON/Excel/PDF structures differ by return and by portal version |
| Book-side adapter | Legacy and migrated books have different transaction tables |
| Match engine | Set-based matching, tolerances, amendments, aggregates |
| Decision persistence | Accept / ignore / force-match / write-off with audit |
| Period + GSTIN scoping | Multi-company, multi-state, monthly/quarterly periods |
| Master data | GSTIN, PAN, TAN, section, place of supply |

Also:

- **APIs are not required for the first release.** File upload of portal JSON/Excel is
  sufficient and lower risk. The connector can be added later without changing the matcher.
- **GST and TDS use different portals.** GST returns come via GSTN/GSP; 26AS/AIS come via
  TRACES / TDS CPC. They are separate onboarding exercises.

**So:** the external dependency is *authorized access to return data*, and the API is one way
to get it. The main blocker is not the API — it is that **there is no return-data layer and
the master data is not fit for matching**.

---

## 3. Main blockers, ranked

### Cross-cutting

| Rank | Blocker | Evidence | Impact |
|---|---|---|---|
| 1 | **No return-data store in legacy** | FTCUAT has no GSTR-1/2B/3B tables and no 26AS/AIS tables | Nothing to reconcile against until returns are imported |
| 2 | **Framework gap for the new UI** | No `s_report_config`, no sequences, no session/component procs | Angular module cannot run without Gate G0 or a legacy-UI delivery |
| 3 | **Volume** | 306,320 invoices / 1,770,990 lines / 237,399 receipt lines | Match and workbench must be period-scoped and paged |

### GST

| Rank | Blocker | Evidence |
|---|---|---|
| 1 | **No real GSTR-2B** | `SP_GSTR2_MAN` is a purchase voucher/GST-ledger summary, not portal 2B |
| 2 | **GSTIN / place-of-supply quality** | Only 3,072 of 12,927 customers have a 15-char GSTIN; `inv_state2app_elm` is NULL on every invoice |
| 3 | **Company GSTIN conflict** | `TBL_BUS_ACC.GST_NO` = `27AACCF8185G2ZC` vs `TBL_BUS_ACC_GST_DETAILS.gststate_no` = `27AADCD2200M1ZX` (different PANs) |
| 4 | **HSN absent** | `hsnsac_no` is NULL on 306,316 of 306,320 invoices |
| 5 | **3B is summary-only** | No invoice detail; cannot be invoice-matched |

### TDS

| Rank | Blocker | Evidence |
|---|---|---|
| 1 | **No 26AS/AIS data** | No return tables; `usp_get_tds_receipt` reads books, not TRACES |
| 2 | **Deductor identity** | Only ~1,503 customers have PAN and ~1,502 have TAN |
| 3 | **Section mapping** | No `TBL_TDS_DETAIL` / `TBL_PARTY_TDSCAT`; sections exist only inside `TBL_TDS_MASTER` titles |
| 4 | **Company TAN invalid** | `TBL_BUS_ACC.tan` = `123452222222` |
| 5 | **Two book representations** | Receipt-level TDS ₹2.05 crore vs ledger `TDS Receivable` ₹3.95 crore |

### Portal access

| Blocker | Nature |
|---|---|
| GSTN/GSP onboarding | Commercial + authorization lead time |
| TRACES / TDS CPC access | Separate authorization, separate data format |
| Client consent / DSC / API credentials | Client-side dependency |

This is the **easiest to schedule but longest to procure**. It should start in parallel with
development, not block it — file upload covers the interim.

---

## 4. End-to-end flow

### 4.1 Target flow

```
┌───────────────────── EXTERNAL ─────────────────────┐
│  GSTN / GSP          TRACES / TDS CPC              │
│  GSTR-1, 2B, 3B      26AS, AIS, 16A, 26Q           │
└──────────┬───────────────────┬─────────────────────┘
           │ API or file        │ API or file
           ▼                    ▼
   ┌──────────────────────────────────────┐
   │ INGEST                               │
   │  TBL_RECON_IMPORT (file hash, period)│
   │  duplicate guard + row errors        │
   └──────────┬───────────────────────────┘
              │
     ┌────────┴─────────┐
     ▼                  ▼
┌───────────────┐  ┌──────────────────┐
│ GST PARSER    │  │ TDS PARSER       │
│ GSTR-1        │  │ 26AS / AIS / 16A │
│ GSTR-2B       │  │ 26Q / challans   │
│ GSTR-3B       │  │                  │
└───────┬───────┘  └────────┬─────────┘
        ▼                   ▼
┌───────────────────┐  ┌──────────────────┐
│ TBL_RECON_GST_DOC │  │ TBL_RECON_TDS_   │
│ _LINE             │  │ ENTRY            │
│ GSTR3B_SUMMARY    │  │                  │
└─────────┬─────────┘  └────────┬─────────┘
          │                     │
          │   ┌─────────────────┴──────────────┐
          │   │ BOOK SIDE (existing reports)   │
          │   │ GST: GSTR1 extract, purchase   │
          │   │ TDS: receipt TDS, ledger TDS   │
          │   │ → TBL_RECON_BOOK_DOC           │
          │   └─────────────────┬──────────────┘
          ▼                     ▼
   ┌──────────────────────────────────────┐
   │ MATCH (set-based SQL, period-scoped) │
   │ GST: BOOK_VS_GSTR1 / BOOK_VS_GSTR2B  │
   │      / GSTR1_VS_3B / GSTR2B_VS_3B    │
   │ TDS: BOOK_VS_26AS / LEDGER_CONTROL   │
   └──────────┬───────────────────────────┘
              ▼
   ┌──────────────────────────────────────┐
   │ REVIEW                               │
   │ workbench tabs, decisions, audit     │
   │ tolerances, assignments, notes       │
   └──────────┬───────────────────────────┘
              ▼
   ┌──────────────────────────────────────┐
   │ CONTROL & SIGN-OFF                   │
   │ 3B summary vs 1/2B, TDS quarter vs   │
   │ 26AS, ledger gap, period lock        │
   └──────────┬───────────────────────────┘
              ▼
   ┌──────────────────────────────────────┐
   │ OUTPUT                               │
   │ dashboard, exception export, audit   │
   └──────────────────────────────────────┘
```

### 4.2 Operating sequence (per period)

1. **Open period** — company, GSTIN, FY, month/quarter.
2. **Ingest returns** — GSTR-1, GSTR-2B, GSTR-3B; 26AS/AIS/16A.
3. **Validate & stage** — row errors, duplicate file, period/GSTIN mismatch.
4. **Build book snapshot** — run the adapter for the period into `TBL_RECON_BOOK_DOC`.
5. **Run match** — per scope, set-based, idempotent.
6. **Review exceptions** — workbench; accept/ignore/force-match/note.
7. **Resolve** — mark ITC blocks, short/excess TDS, write-offs.
8. **Run controls** — 3B summary, TDS deductor/quarter, ledger-vs-receipt gap.
9. **Lock & export** — sign-off, CSV/Excel, audit trail.

### 4.3 Where the API sits

The API is **only step 2**. It writes into the same `TBL_RECON_IMPORT` and normalized tables
as file upload. That means:

- MVP: manual/scheduled file download + upload.
- Later: GSP/TRACES connector writes to the same tables.
- The matcher, workbench and reports never know which ingestion path was used.

---

## 5. Minimum viable flow

If the goal is to prove the concept quickly:

1. Import one month of **GSTR-1 JSON** and **GSTR-2B JSON**.
2. Build the book side from `RVPT_GETGSTDATA_REPORT` (sales) and the purchase voucher/ledger
   query behind `SP_GSTR2_MAN` (purchases).
3. Run `BOOK_VS_GSTR1` and `BOOK_VS_GSTR2B`.
4. Show a workbench with matched / missing / value-mismatch rows.
5. Import one month of **GSTR-3B** and show the 3B summary control.
6. Repeat for TDS with one quarter of 26AS/AIS.

This MVP needs **no portal API**. It needs the return files, the tables, the parsers and the
match procs.

---

## 6. What to build vs reuse

| Layer | Reuse | Build |
|---|---|---|
| Book GST extract | `RVPT_GETGSTDATA_REPORT`, `SP_GSTR1_MAN`, purchase voucher query behind `SP_GSTR2_MAN`, `SP_GSTR_MAN` | Adapter into `TBL_RECON_BOOK_DOC` |
| Book TDS extract | `usp_get_tds_receipt`, `Usp_Tds_Payable_Report` logic | Adapter into `TBL_RECON_BOOK_DOC` / TDS book rows |
| Return data | — | `TBL_RECON_GST_DOC`, `_LINE`, `TBL_RECON_GSTR3B_SUMMARY`, `TBL_RECON_TDS_ENTRY` |
| Ingest | — | Parsers + `TBL_RECON_IMPORT` |
| Match | — | `lgt_sp_recon_*_match_run` |
| UI | Dispatcher, DataService/DataAccess, Angular report patterns | Reconciliation component + workbench |
| Report framework | `s_report_config` where available | Config rows or direct `executesp` fallback |

---

## 7. Bottom line

- The legacy DB is **not a different product**, but it is **missing the exact objects**
  reconciliation depends on. 183 legacy-only tables, 875 new-only tables, and 0 vs 196
  sequences tell the story.
- Reconciliation does sit at the mouth of report generation, so **return data is the key
  external input** — but **APIs are optional**, and they are not the main blocker.
- The main blocker is the **absence of a normalized return-data layer**, followed by
  **master-data identity quality** (GSTIN, place of supply, PAN/TAN, TAN, section).
- The flow is: **ingest → normalize → build book side → match → review → control → lock/export**.
  Portal APIs only touch the first step.
