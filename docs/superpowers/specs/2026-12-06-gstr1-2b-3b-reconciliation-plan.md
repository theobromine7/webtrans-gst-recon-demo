# GSTR-1 / GSTR-2B / GSTR-3B — Reconciliation Plan
### Return-native design for the Webtrans GST reconciliation module

**Date:** 06-Dec-2026
**Status:** Plan — supersedes the GST data-source assumptions in the 05-Dec build spec
**Companion documents:**
- `2026-12-05-gst-tds-reconciliation-development-requirements.md` (build spec)
- `2026-12-06-ftcuat-db-study-and-refined-analysis.md` (target-DB study)
- `2026-12-05-project-structure-and-practices.md` (architecture)

---

## 0. The model being adopted

The GST side is **return-native**:

| GST return | Role | Grain | Authoritative for |
|---|---|---|---|
| **GSTR-1** | Sales / outward supplies filed | Invoice / credit-note / section | What we reported as outward supply |
| **GSTR-2B** | Purchase / ITC statement received | Supplier document / ITC line | What the portal says is available as ITC |
| **GSTR-3B** | Final monthly summary filed | Return table / row | The final self-assessed liability and ITC claim |

The reconciliation is therefore **not** a single books-vs-portal match. It is a
**three-return control model**:

```
                 ┌─────────────────────┐
 Sales books ───▶│ TBL_RECON_BOOK_DOC  │──┐
                 └─────────────────────┘  │   ┌──────────────────────┐
                                          ├──▶│ BOOK ↔ GSTR-1 match  │──▶ outward control
 GSTR-1 (filed) ──────────────────────────┘   └──────────────────────┘

                 ┌─────────────────────┐
 Purchase / ITC ─│ TBL_RECON_BOOK_DOC  │──┐
 books           └─────────────────────┘  │   ┌──────────────────────┐
                                          ├──▶│ BOOK ↔ GSTR-2B match │──▶ ITC control
 GSTR-2B (portal) ────────────────────────┘   └──────────────────────┘

 GSTR-1 totals ──┐
 GSTR-2B totals ─┼──▶ GSTR-3B summary match ──▶ final filed-return control
 GSTR-3B (filed) ┘
```

**Rule:** GSTR-3B is an aggregate return. It is reconciled at **summary level**,
never at invoice level.

---

## 1. What the existing FTCUAT GST reports actually are

This matters because the names are misleading.

| `TBL_REPORT_HEAD` entry | Title | Underlying SQL found | What it really is |
|---|---|---|---|
| `313` `GSTR_GSTREPORT` | GSTR1 Report | `SP_GSTR1_MAN`, `RVPT_GETGSTDATA_REPORT`, `SP_GSTR1_MAN_SUMMARY_NEW` | **Book-side outward register**, not the filed GSTR-1 |
| `171` `turontime` | GSTR_2B | `SP_GSTR2_MAN` | **Purchase voucher / GST-ledger summary**, not the portal GSTR-2B |
| `1027` `GSTR_Summary_Report` | GSTR 3B | `SP_GSTR_MAN` | **Outward tax summary only** — no ITC, not a full 3B |
| `1019` `New_GST_DATA` | GST Report | `RVPT_GETGSTDATA_REPORT` family | Invoice-level GST extract |

### Consequences

1. **`SP_GSTR2_MAN` must not be labelled GSTR-2B.** It reads `TBL_VMASTER`,
   `TBL_VOUCHER_DETAIL`, `TBL_LEDGERS` for purchase voucher type `268435461` and
   pivots taxable/tax by month. It is the **book purchase source**, i.e. the left
   side of the 2B comparison.
2. **`SP_GSTR_MAN` is not a full GSTR-3B.** It returns only monthly outward
   SGST/CGST/IGST/UGST. It can seed the 3B outward control but cannot represent
   ITC, reversals, or payment.
3. **`RVPT_GETGSTDATA_REPORT` is the best existing invoice-level extract.** Its
   columns are the right shape for the book side and for historical backfill:
   `bill_no`, `bill_date`, `branchgstno`, `billingparty`, `partygst_no`,
   `billamt`, `sac`, `gstrate`, `rcm`, `CGST/SGST/IGST/UGST`, `BILLSTATUS`,
   `chal_sale_sub_type`, `VchNo/VchDate`, `auxi_no`, `bill_series_type`.
4. **FTCUAT stores no return data.** There is no `TBL_GSTR1`, `TBL_GSTR2B` or
   `TBL_GSTR3B` table. The returns must be imported and stored by this module.

---

## 2. Return-native tables

All new objects follow `TBL_RECON_*`, `lgt_sp_recon_*`, `seq_RECON_*`.

### 2.1 `TBL_RECON_GST_DOC` — extend the existing portal-document table

One row per **document** in GSTR-1 or GSTR-2B. `return_type` separates the two.

| Column | Type | Notes |
|---|---|---|
| `row_id` | int | PK, `seq_RECON_GST_DOC` |
| `import2recon_import` | int | source file |
| `return_type` | varchar(10) | `GSTR1`, `GSTR2B` |
| `section` | varchar(20) | `B2B`, `B2BA`, `B2CL`, `B2CS`, `CDNR`, `CDNRA`, `CDNUR`, `EXP`, `NIL`, `ISD`, `IMPG`, `IMPGSEZ` |
| `doc_type` | varchar(10) | `INV`, `CRN`, `DBN`, `ISD`, `IMPG` |
| `our_gstin` | varchar(15) | company GSTIN for the return |
| `return_period` | varchar(7) | `YYYY-MM` |
| `counterparty_gstin` | varchar(15) | recipient (GSTR-1) or supplier (GSTR-2B) |
| `counterparty_name` | varchar(200) | |
| `doc_no` | varchar(50) | normalised: trimmed, upper, no leading zeros |
| `doc_no_raw` | varchar(50) | exactly as filed |
| `doc_date` | date | |
| `original_doc_no` / `original_doc_date` | varchar(50) / date | for amendments and credit notes |
| `place_of_supply` | varchar(2) | state code |
| `reverse_charge` | bit | |
| `taxable_value` | decimal(18,2) | |
| `igst` / `cgst` / `sgst` / `cess` | decimal(18,2) | |
| `invoice_value` | decimal(18,2) | |
| `gst_rate` | decimal(18,4) | header rate if single-rate; else use lines |
| `hsn_sac` | varchar(8) | |
| `irn` | varchar(64) | e-invoice reference |
| `itc_available` | bit | GSTR-2B only |
| `itc_eligibility` | varchar(20) | `ELIGIBLE`, `BLOCKED_17_5`, `REVERSED`, `INELIGIBLE` |
| `itc_period` | varchar(7) | GSTR-2B ITC period |
| `match_key` | varchar(200) | normalised key used by the matcher |
| `raw_json` | nvarchar(max) | source row/document |
| audit columns | | standard `TBL_RECON_*` audit set |

### 2.2 `TBL_RECON_GST_DOC_LINE` — new

One row per rate/HSN line inside a document. Needed because GSTR-1 and 2B are
rate-wise and HSN-wise, not just header-wise.

| Column | Type | Notes |
|---|---|---|
| `row_id` | int | PK |
| `doc2recon_gst_doc` | int | FK to `TBL_RECON_GST_DOC` |
| `line_no` | int | |
| `hsn_sac` | varchar(8) | |
| `gst_rate` | decimal(18,4) | |
| `taxable_value` | decimal(18,2) | |
| `igst` / `cgst` / `sgst` / `cess` | decimal(18,2) | |
| `itc_available` | bit | |
| `itc_eligibility` | varchar(20) | |
| `raw_json` | nvarchar(max) | |

### 2.3 `TBL_RECON_GSTR3B_SUMMARY` — new

One row per table/row of the filed 3B. This is the final control total.

| Column | Type | Notes |
|---|---|---|
| `row_id` | int | PK |
| `import2recon_import` | int | source file / manual entry |
| `our_gstin` | varchar(15) | |
| `return_period` | varchar(7) | `YYYY-MM` |
| `table_no` | varchar(10) | `3.1(a)`, `3.1(b)`, `3.2`, `4A(1)`, `4A(4)`, `4B(1)`, `4D(1)`, `5`, `6.1` |
| `description` | varchar(200) | |
| `taxable_value` | decimal(18,2) | |
| `igst` / `cgst` / `sgst` / `cess` | decimal(18,2) | |
| `itc_available` | decimal(18,2) | |
| `itc_reversed` | decimal(18,2) | |
| `itc_net` | decimal(18,2) | |
| `paid_cash` / `paid_credit` | decimal(18,2) | |
| `raw_json` | nvarchar(max) | |
| audit columns | | |

### 2.4 `TBL_RECON_GST_MATCH` — extend the existing match table

Add a `match_scope` so one table serves all controls:

| `match_scope` | Book side | Return side | Grain |
|---|---|---|---|
| `BOOK_VS_GSTR1` | `TBL_RECON_BOOK_DOC` | `TBL_RECON_GST_DOC` (`GSTR1`) | document |
| `BOOK_VS_GSTR2B` | `TBL_RECON_BOOK_DOC` | `TBL_RECON_GST_DOC` (`GSTR2B`) | document |
| `GSTR1_VS_3B` | `TBL_RECON_GST_DOC` (`GSTR1`) | `TBL_RECON_GSTR3B_SUMMARY` | period + table |
| `GSTR2B_VS_3B` | `TBL_RECON_GST_DOC` (`GSTR2B`) | `TBL_RECON_GSTR3B_SUMMARY` | period + table |
| `BOOK_VS_GSTR3B` | `TBL_RECON_BOOK_DOC` | `TBL_RECON_GSTR3B_SUMMARY` | period + ledger/return table |

New columns: `match_scope`, `return_period`, `book_value`, `return_value`,
`book_tax`, `return_tax`, `difference_value`, `difference_tax`, `section`,
`reason_code`, `action_status`, `assigned_to`, `resolved_by/on`, `remarks`.

### 2.5 Reused tables

- `TBL_RECON_IMPORT` — one row per GSTR-1 / 2B / 3B file, with file hash and parser version.
- `TBL_RECON_BOOK_DOC` — normalized book side, populated by schema adapters.
- `TBL_RECON_SETTING`, `TBL_RECON_PERIOD_LOCK`, `TBL_RECON_AUDIT` — unchanged.

---

## 3. Section mapping

### 3.1 GSTR-1 → `TBL_RECON_GST_DOC.section`

| GSTR-1 JSON section | `section` | Meaning |
|---|---|---|
| `b2b`, `b2ba` | `B2B`, `B2BA` | B2B invoices / amendments |
| `b2cl`, `b2cla` | `B2CL`, `B2CLA` | B2C large |
| `b2cs`, `b2csa` | `B2CS`, `B2CSA` | B2C small, usually state/rate aggregate |
| `cdnr`, `cdnra` | `CDNR`, `CDNRA` | Credit/debit notes to registered persons |
| `cdnur`, `cdnura` | `CDNUR`, `CDNURA` | Credit/debit notes to unregistered persons |
| `exp`, `expa` | `EXP`, `EXPA` | Exports |
| `nil` | `NIL` | Nil/exempt |
| `doc_issue` | `DOC` | Document series issued |
| `hsn` | `HSN` | HSN summary |
| `at`, `txpd` | `AT`, `TXPD` | Advance tax / tax paid on advances |

### 3.2 GSTR-2B → `TBL_RECON_GST_DOC.section`

| GSTR-2B JSON section | `section` | Meaning |
|---|---|---|
| `b2b`, `b2ba` | `B2B`, `B2BA` | Supplier invoices / amendments |
| `cdnr`, `cdnra` | `CDNR`, `CDNRA` | Supplier credit/debit notes |
| `isd`, `isda` | `ISD`, `ISDA` | Input service distributor |
| `impg`, `impgsez` | `IMPG`, `IMPGSEZ` | Imports |
| `itc_avl` / `itc_rev` | derived | ITC available / reversed |
| `itc_net` | derived | Net ITC |

### 3.3 GSTR-3B → `TBL_RECON_GSTR3B_SUMMARY.table_no`

| 3B table | Meaning | Compared against |
|---|---|---|
| `3.1(a)` | Outward taxable supplies (other than zero-rated, nil, exempt) | GSTR-1 taxable total |
| `3.1(b)` | Zero-rated outward supplies | GSTR-1 exports / zero-rated |
| `3.1(c)` | Nil-rated / exempted outward supplies | GSTR-1 nil/exempt |
| `3.1(d)` | Inward supplies liable to reverse charge | 2B reverse-charge / books |
| `3.1(e)` | Non-GST outward supplies | books |
| `3.2` | Inter-state supplies to unregistered / composition | GSTR-1 place-of-supply split |
| `4A(1)`–`4A(4)` | ITC available (imports, ISD, other) | GSTR-2B ITC available |
| `4B(1)`, `4B(2)` | ITC reversed (rule 42/43, others) | books / working |
| `4D(1)`, `4D(2)` | Ineligible ITC (section 17(5), others) | 2B eligibility / books |
| `5` | Exempt / nil-rated inward | books |
| `6.1` | Payment of tax | books / challans |

---

## 4. Ingestion plan

### 4.1 Sources

| Return | Preferred | Fallback | Not acceptable |
|---|---|---|---|
| GSTR-1 | Portal JSON (offline tool / GSP) | Excel template | Scraping or manual retyping |
| GSTR-2B | Portal JSON | Excel template | Treating `SP_GSTR2_MAN` as 2B |
| GSTR-3B | Portal JSON | Manual summary entry with maker/checker | PDF-only parsing without a fallback |

### 4.2 Parser rules

- Store the raw file and `file_hash` in `TBL_RECON_IMPORT`; reject duplicate file + period + GSTIN.
- Parse into `TBL_RECON_GST_DOC` and `TBL_RECON_GST_DOC_LINE`; one transaction per file.
- Row-level validation report: missing GSTIN, bad period, bad doc date, duplicate doc key,
  rate mismatch, tax not equal to rate × taxable within tolerance.
- GSTR-3B is parsed/manual into `TBL_RECON_GSTR3B_SUMMARY` with `table_no` normalisation.
- Never derive GSTR-1/2B from book tables. Book data goes only to `TBL_RECON_BOOK_DOC`.

### 4.3 Historical backfill

- For periods before portal files are available, use `RVPT_GETGSTDATA_REPORT` to populate
  the **book side only**, clearly marked `book_source = 'LEGACY_GSTR_EXTRACT'`.
- Do not label historical book extracts as filed GSTR-1. They are baseline data, not returns.

---

## 5. Matching rules

### 5.1 Book ↔ GSTR-1 (outward)

1. Scope by company, GSTIN, return period.
2. Exact key: `our_gstin + counterparty_gstin + normalised doc_no + doc_date + doc_type`.
3. Compare taxable value, IGST/CGST/SGST/cess, invoice value, place of supply, reverse charge.
4. Secondary key: IRN when both sides carry it.
5. B2C invoices are aggregated into `B2CS` by place of supply and rate; match at aggregate,
   not invoice, level.
6. Statuses: `MATCHED`, `MATCHED_WITH_DIFFERENCE`, `MISSING_IN_GSTR1`, `MISSING_IN_BOOKS`,
   `GSTIN_MISMATCH`, `DOC_NO_MISMATCH`, `DATE_MISMATCH`, `TAX_MISMATCH`, `AMOUNT_MISMATCH`,
   `B2C_AGGREGATE`, `AMENDED`, `CANCELLED`.
7. Do not use FTCUAT header fields `chkIsgst`, `gst_per`, `gst_type`, `hsnsac_no`, or
   `inv_state2app_elm` — they are empty/zero on every row.

### 5.2 Book ↔ GSTR-2B (ITC)

1. Scope by company, GSTIN, return period, ITC period.
2. Exact key: `our_gstin + supplier_gstin + normalised doc_no + doc_date + doc_type`.
3. Compare taxable value, tax, ITC availability, ITC eligibility.
4. Handle amendments (`B2BA`, `CDNRA`) and original-document references.
5. Handle imports (`IMPG`, `IMPGSEZ`) separately — no supplier invoice number.
6. Statuses: `MATCHED`, `MATCHED_WITH_DIFFERENCE`, `MISSING_IN_2B`, `MISSING_IN_BOOKS`,
   `ITC_NOT_AVAILABLE`, `ITC_BLOCKED`, `ITC_PERIOD_MISMATCH`, `AMENDED`, `DUPLICATE`.
7. Book purchase/ITC source is `TBL_RECON_BOOK_DOC` populated from `SP_GSTR2_MAN`-equivalent
   data: `TBL_VMASTER` + `TBL_VOUCHER_DETAIL` + `TBL_LEDGERS`, purchase voucher type
   `268435461`. Do not read `SP_GSTR2_MAN` output as the portal 2B.

### 5.3 GSTR-1 ↔ GSTR-3B (outward summary)

1. Aggregate GSTR-1 by return period and section/rate.
2. Map to 3B: `3.1(a)`, `3.1(b)`, `3.1(c)`, `3.1(e)`, `3.2`.
3. Compare taxable value and each tax head.
4. Statuses: `MATCHED`, `UNDER_REPORTED_IN_3B`, `OVER_REPORTED_IN_3B`, `SECTION_MISMATCH`,
   `TAX_HEAD_MISMATCH`.
5. No invoice-level match — 3B has no invoice detail.

### 5.4 GSTR-2B ↔ GSTR-3B (ITC summary)

1. Aggregate 2B ITC available by return period.
2. Map to 3B `4A`, `4B`, `4D`.
3. Compare ITC available, reversed, ineligible, net.
4. Statuses: `MATCHED`, `ITC_SHORT_CLAIMED`, `ITC_EXCESS_CLAIMED`, `REVERSAL_MISMATCH`,
   `INELIGIBLE_CLAIMED`.
5. Flag differences that could trigger reversal/interest under section 50.

### 5.5 Book ↔ GSTR-3B (financial control)

1. Compare the ledger-derived output liability and ITC ledger with 3B table totals.
2. This is a control report, not a document match.
3. Statuses: `MATCHED`, `BOOK_LIABILITY_HIGHER`, `BOOK_LIABILITY_LOWER`, `ITC_LEDGER_MISMATCH`.

---

## 6. Workbench and dashboard

### 6.1 Screens

One GST reconciliation component with three tabs, not three components:

| Tab | Contents | Primary action |
|---|---|---|
| **GSTR-1** | Books ↔ GSTR-1 document match, B2C aggregate, exceptions | Accept / force-match / ignore / note |
| **GSTR-2B** | Books ↔ 2B ITC match, eligibility, amendments | Accept / mark ITC blocked / note |
| **GSTR-3B** | Summary control: 1 vs 3B, 2B vs 3B, books vs 3B | Accept / raise adjustment / lock |

### 6.2 Dashboard cards

- Outward: GSTR-1 taxable, 3B taxable, book taxable, difference.
- ITC: 2B available, 3B claimed, book ITC, difference.
- Exceptions by status and ageing.
- Period lock state and sign-off.

### 6.3 Export

- GSTR-1 exception list, 2B exception list, 3B control sheet.
- CSV via the existing client export; server-side export through the report framework where available.

---

## 7. Phased delivery plan

| Phase | Deliverable | Depends on | Indicative effort |
|---|---|---|---|
| **P0** | Schema: extend `TBL_RECON_GST_DOC`, add `TBL_RECON_GST_DOC_LINE`, `TBL_RECON_GSTR3B_SUMMARY`, extend `TBL_RECON_GST_MATCH`; sequences; indexes | Gate G0 decision | 3–4 days |
| **P1** | GSTR-1 JSON/Excel parser; import screen; book-side adapter; BOOK_VS_GSTR1 match; GSTR-1 workbench tab | P0 | 2–3 weeks |
| **P2** | GSTR-2B parser; purchase/ITC book adapter; BOOK_VS_GSTR2B match; 2B workbench tab | P0 | 2–3 weeks |
| **P3** | GSTR-3B parser/manual entry; GSTR1_VS_3B, GSTR2B_VS_3B, BOOK_VS_3B controls; 3B dashboard tab; period lock | P1 + P2 | 1–2 weeks |
| **P4** | TDS receivable (existing plan) | P0 | parallel |
| **P5** | Hardening: tolerance tuning, audit, exports, UAT vs legacy reports, deployment | P1–P4 | 1–2 weeks |

**Recommended first release:** P0 + P1 + P3-outward-control. This gives a complete
outward story (books → GSTR-1 → 3B) before adding 2B/ITC.

---

## 8. SQL / API / Angular deliverables

### SQL

```
03-Migration/Reconciliation/
  TBL_RECON_GST_DOC.sql                 -- extend
  TBL_RECON_GST_DOC_LINE.sql            -- new
  TBL_RECON_GSTR3B_SUMMARY.sql          -- new
  TBL_RECON_GST_MATCH.sql               -- extend
  seq_RECON_GST_DOC_LINE.sql
  seq_RECON_GSTR3B_SUMMARY.sql

05-Reports/GridReports/
  lgt_sp_recon_gstr1_book_extract.sql
  lgt_sp_recon_gstr1_match_run.sql
  lgt_sp_recon_gstr1_workbench.sql
  lgt_sp_recon_gstr1_summary.sql
  lgt_sp_recon_gstr2b_book_extract.sql
  lgt_sp_recon_gstr2b_match_run.sql
  lgt_sp_recon_gstr2b_workbench.sql
  lgt_sp_recon_gstr3b_match_run.sql
  lgt_sp_recon_gstr3b_dashboard.sql
```

### Backend

```
DataServices/Reconciliation/
  GstReconciliationDataService.cs       -- existing, add flow contexts
  GstReconciliationDataAccess.cs
  ReconParsers/Gstr1Parser.cs
  ReconParsers/Gstr2BParser.cs
  ReconParsers/Gstr3BParser.cs
  ReconAdapters/LegacyGstBookAdapter.cs
  ReconAdapters/MigratedGstBookAdapter.cs
```

### Flow contexts to add

- `importGstr1File`, `importGstr2BFile`, `importGstr3BFile`
- `getGstReconGstr1Workbench`, `getGstReconGstr2BWorkbench`, `getGstReconGstr3BSummary`
- `runGstReconGstr1Match`, `runGstReconGstr2BMatch`, `runGstReconGstr3BMatch`
- `saveGstReconDecision` (unchanged, scope-aware)

---

## 9. Validation against existing reports

For the same period and company:

| Check | Compare |
|---|---|
| Book outward extract | `RVPT_GETGSTDATA_REPORT` / `SP_GSTR1_MAN` taxable and tax totals |
| Book purchase extract | `SP_GSTR2_MAN` taxable and tax totals |
| Book outward tax | `SP_GSTR_MAN` SGST/CGST/IGST/UGST monthly totals |
| GSTR-1 filed total | portal GSTR-1 summary / 3B 3.1(a) |
| GSTR-2B ITC total | portal 2B ITC summary / 3B 4A |
| 3B filed total | portal 3B JSON / PDF |

Known FTCUAT figures to use as a smoke test (as at 06-Dec-2026):

- CGST charge lines: 85,200, ₹5,62,64,523.27
- SGST charge lines: 85,277, ₹5,67,00,267.32
- IGST charge lines: 7,122, ₹1,58,67,716.49
- Invoices with a non-zero tax line: 65,449
- Invoices with an IRN: 69,326

---

## 10. What must not be done

1. **Do not call `SP_GSTR2_MAN` GSTR-2B.** It is a book purchase summary.
2. **Do not invoice-match GSTR-3B.** It has no invoice detail.
3. **Do not derive GSTR-1/2B from books.** Returns come from portal files; books are the comparison side.
4. **Do not use FTCUAT header GST fields.** Detect GST from tax charge lines.
5. **Do not do HSN-level reconciliation in Phase 1.** HSN is empty on 306,316 of 306,320 invoices.
6. **Do not load a full FY into the browser.** Period-scope and page on the server.
7. **Do not use `totalpercentage` in `TBL_TDS_MASTER`.** It is a legacy 3× formula.

---

## 11. Open decisions

1. Is GSTR-1 the **authoritative sales source**, or do books remain the operational source and GSTR-1 the filed comparison? (Plan assumes: books are the operational source, GSTR-1 is the filed truth.)
2. Which GSTINs / states / FY are in the first rollout?
3. Are GSTR-1 and 2B supplied as JSON, Excel, or both?
4. Is GSTR-3B supplied as JSON, or entered manually from the portal?
5. Should the module **prepare** GSTR-1/3B, or only reconcile already-filed returns?
6. Are QRMP (quarterly GSTR-1) periods in scope?
7. Who owns ITC eligibility decisions (`17(5)`, rule 42/43) and who approves them?
8. Should 3B differences generate adjustment suggestions or only exceptions?
9. Is a GSP/API integration planned, or is file upload sufficient?
10. What is the tolerance for tax rounding and rate-level aggregation?

---

## 12. Acceptance criteria

- [ ] GSTR-1 JSON imports into `TBL_RECON_GST_DOC` + `TBL_RECON_GST_DOC_LINE` with a row-level error report.
- [ ] GSTR-2B JSON imports with ITC availability/eligibility and amendments.
- [ ] GSTR-3B imports (or manual entry) into `TBL_RECON_GSTR3B_SUMMARY` with normalised table numbers.
- [ ] Book outward and purchase extracts reconcile to `RVPT_GETGSTDATA_REPORT`, `SP_GSTR1_MAN`, `SP_GSTR2_MAN`, `SP_GSTR_MAN` for the same period.
- [ ] BOOK_VS_GSTR1 match produces every status in §5.1.
- [ ] BOOK_VS_GSTR2B match produces every status in §5.2.
- [ ] GSTR1_VS_3B and GSTR2B_VS_3B controls produce table-level differences.
- [ ] Re-import and re-match are idempotent and do not erase manual decisions.
- [ ] Period lock prevents edits; unlock is audited.
- [ ] Dashboard totals drill down to documents and exceptions.
- [ ] No direct reads of `TBL_CHALLEN_*`, `TBL_VMASTER`, `TBL_VOUCHER_DETAIL` or `TBL_LEDGERS` from the matcher or UI.
