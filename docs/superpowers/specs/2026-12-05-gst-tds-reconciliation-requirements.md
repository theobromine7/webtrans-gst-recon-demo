# GST & TDS Reconciliation — Requirements Analysis

**Date:** 05-Dec-2026
**Status:** Draft for business review
**Database studied:** `WEBTRANS_NCCGROUPTEST` (connection string in `04-DevProjects/LogisticsUI/appsettings.json`)
**Code studied:** `LogisticsCoreApi`, `webtrans-angular`, GST/TDS SQL scripts and reports

---

## 1. Executive summary

Webtrans today records all the commercial data needed for GST and TDS, and already has
**registers** for both (a GSTR sales register and a TDS report). What it does **not** have is:

1. A place to store the **government/counterparty data** (GSTR-1 filed data, GSTR-2A/2B,
   26AS/AIS, Form 16A).
2. A **matching engine** that compares Webtrans books against that data.
3. A **workbench** for the accounts team to review, resolve, and report mismatches.

The new feature is therefore not "another report". It is a **new reconciliation module**
made of four parts:

- **Import** of government/counterparty files
- **Normalisation** into a common, queryable model
- **Matching** against Webtrans transactions with configurable rules/tolerances
- **Review, resolution, audit, and reporting**

Recommended Phase 1 scope: **GST outward reconciliation** (books vs GSTR-1 vs GSTR-2A/2B)
and **TDS receivable reconciliation** (customer deductions vs 26AS/AIS/Form 16A).
Phase 2: **GST inward/ITC reconciliation** (purchase/expense register vs GSTR-2B) and
**TDS payable compliance** (our deductions vs 26Q/challans).

---

## 2. What exists today (evidence from the DB and code)

### 2.1 GST

| Purpose | Table(s) / object | Key columns |
|---|---|---|
| Sales invoice header (outward) | `TBL_CHALLEN_HEAD_SALES` | `challen_id`, `create_dt`, `partygstno`, `part2state`, `chal_for2billingState`, `hsnsac_no`, `IRNNo`, `isSubmitted`, `old_inv_num`, `old_inv_date`, `chal_sale_sub_type`, `chal_status`, `chal_createdby2branch`, `chal_createdfor2bus_acc`, `chal_createdfor2bus_dept` |
| Sales invoice lines | `TBL_CHALLEN_DETAILS_SALES` | `Rate`, `CGST`, `SGST`, `IGST`, `UGST`, `grand_Total`, `IsGstApplicable`, `Lr_Id`, `Description` |
| Sales invoice taxes | `TBL_CHALLEN_TAXES`, `TBL_GST_TAX_DTLS` | tax head/amount, registered vs non-registered split |
| Customer master | `TBL_BUS_CUST`, `TBL_ADDRESS` | `pan`, `tan`, `billing_party_gst_no`, `gst_cust_wise`, `is_gst_applicable`, address `gst_no` |
| Our GSTINs | `TBL_BUS_ACC`, `TBL_BUS_ACC_GST_DETAILS`, `TBL_STATEWISEUSERDATA`, branch address | `gstin`, `gststate_no`, `gst_no2state`, `GSTIN`, `STATEROW_ID`, `company2bus_acc`, `dept_row_id`, `TBL_ADDRESS.gst_no` |
| Inward purchase (goods) | `TBL_GRN_HEAD` + `TBL_GRN_DETAIL`, `TBL_PURCHASE_ORDER_HEAD` + `TBL_PURCHASE_ORDER_DETAILS` | supplier ref, bill no/date, taxable, CGST/SGST/IGST/UGST, TDS |
| Inward services/expenses | `TBL_REPAIR_RECEIVE_HEAD/DET`, `TBL_LHS_HEAD/TBL_LHS_CHARGES`, `TBL_PAYMENT_HEAD/DET`, `TBL_LEDGERS.gstin` | vendor, invoice no/date, taxable, taxes |
| Existing GST output | `lgt_sp_gstr1_report_grid`, `rpt_Gstr_Report`, legacy `RVPT_GETGSTDATA_REPORT` | outward invoice register only; **no reconciliation status** |

**Finding:** the existing "GSTR Report" is a **sales register**, not a reconciliation. It
derives branch GSTIN from the branch address (`TBL_ADDRESS.gst_no`), which may not be the
same as the legal GSTIN registered for that state in `TBL_BUS_ACC_GST_DETAILS`.

### 2.2 TDS

| Purpose | Table(s) | Key columns |
|---|---|---|
| TDS masters | `TBL_TDS_MASTER`, `TBL_TDS_NATURE`, `TBL_TDS_DETAIL`, `TBL_PARTY_TDSCAT`, `TBL_VENDOR_TDSNATURE` | rates, thresholds, ledger, party→category |
| TDS receivable (customer deducted) | `TBL_RECEIPT_DET` (`tds`), `TBL_BILL_CHALLANS_DET` (`tds`), header `TBL_BILL_RECEIPTS` | receipt, invoice reference, TDS amount |
| TDS payable (we deducted) | `TBL_PAYMENT_DET.tds`, `TBL_LHS_HEAD.tds_amount/tds_percentage/calculated_tds`, `TBL_PURCHASE_ORDER_HEAD.total_tds`, `TBL_GRN_HEAD.total_tds`, `TBL_REPAIR_RECEIVE_HEAD.total_tds` | vendor, base, rate, TDS |
| Existing TDS output | `lgt_sp_TdsReport` / `tds_report` | vendor TDS, **section hardcoded `194C`**, no deductor TAN/quarter/certificate |

**Findings:**
- The TDS transaction tables store the **amount and rate**, but not the **section code,
  deductor TAN, financial year/quarter, certificate number, or 26AS reference**.
- `TBL_TDS_DETAIL` and `TBL_PARTY_TDSCAT` are empty in the studied DB; `TBL_TDS_MASTER`
  rates are inconsistent (`0.75 / 1.5 / 1.0 / 2.0`, `totalpercentage` of `2.25 / 4.5 / 3.0 …`).
- The current TDS report is a **payable** report (vendor side), not the customer-deduction
  reconciliation the business describes.

### 2.3 Data volumes (studied UAT DB — indicative only)

| Table | Rows |
|---|---|
| `TBL_CHALLEN_HEAD_SALES` | 17 (Oct–Nov 2026) |
| `TBL_CHALLEN_DETAILS_SALES` | 18 |
| `TBL_LHS_HEAD` | 11,456 |
| `TBL_BUS_CUST` | 816 |
| `TBL_BUS_ACC_GST_DETAILS` | 2 |
| `TBL_RECEIPT_DET` | 16 |
| `TBL_TDS_DETAIL` / `TBL_PARTY_TDSCAT` | 0 |

Production volumes must be confirmed (see open questions).

### 2.4 What does not exist

- No GSTR-2A/2B, 26AS, AIS, or Form 16A storage/import tables.
- No reconciliation/import batch, match, status, or audit tables.
- No GSTR-1 filing metadata (period, ARN, filing date, status) on invoices; `isSubmitted`
  exists but is not used by the GSTR report.
- No credit-note/debit-note document-type model (invoice `chal_sale_sub_type` values seen:
  `CR` = credit invoice, `CS` = cash memo).
- No IRP/e-invoice payload (only the `IRNNo` string field).
- No exchange of mismatch reports with customers/vendors.

---

## 3. Problem statement and current manual process

Today the accounts team presumably:

1. Exports the Webtrans sales/tax register to Excel.
2. Downloads GSTR-1/2B (and for TDS, 26AS/AIS/Form 16A) from the portals.
3. Manually matches invoice-by-invoice (or deductor-by-deductor).
4. Investigates differences, follows up with customers/vendors, and records conclusions
   in Excel.
5. Has no system audit trail, no repeatable rules, and no consolidated management view.

The module must digitise steps 1–5 while keeping the raw downloaded files for audit.

---

## 4. Scope (recommended)

### 4.1 Reconciliation directions

| # | Direction | Webtrans side | Government / counterparty side | Phase |
|---|---|---|---|---|
| A | **GST outward** | Sales invoices / credit notes (`TBL_CHALLEN_HEAD_SALES`) | GSTR-1 (what we filed) and GSTR-2A/2B (what customers reported of us) | 1 |
| B | **GST inward / ITC** | GRN, PO, repair, LHS vendor bills, expense/payment vouchers | GSTR-2A/2B (what suppliers reported) | 2 |
| C | **TDS receivable** | Customer receipts TDS (`TBL_RECEIPT_DET.tds`, bill challan TDS) | 26AS / AIS / Form 16A (what deductors filed) | 1 |
| D | **TDS payable / compliance** | Vendor TDS (LHS, PO, GRN, repair, payments) | 26Q filed + challans + vendor 26AS | 2 |

> **Decision required:** whether Phase 1 must include B and D, or only A + C.

### 4.2 In scope for the module

- File import, validation, duplicate detection, and re-import.
- Book-side extraction adapters for each Webtrans document source.
- Configurable matching with auto-match and manual workbench.
- Mismatch classification, reason codes, notes, assignment, and resolution.
- Dashboards, MIS, and exports for auditors/management.
- Full audit trail and period locking.
- Role-based access and company/branch/dept scoping.

### 4.3 Out of scope (unless separately agreed)

- Filing returns directly on the GST/income-tax portals (we may **prepare** data, not file).
- Replacing the accounting/general ledger or posting adjustment journal vouchers.
- Automatic legal interpretation of GST/TDS law; rules remain configurable and reviewable.
- E-invoice/IRP generation (IRN field exists, but no IRP integration today).

---

## 5. Stakeholders and roles

| Role | Needs |
|---|---|
| Accounts executive | Import files, run match, investigate, add notes, export |
| Accounts manager / CA | Approve write-offs and forced matches, review MIS, sign off period |
| Branch / business user | See status of their customers/invoices, respond to follow-ups |
| Auditor | Read-only access to imports, matches, and audit trail |
| Administrator | Configure GSTINs, sections, tolerances, mappings, period locks |

---

## 6. Data sources

### 6.1 Book side (Webtrans)

**GST outward (A):**
- Header `TBL_CHALLEN_HEAD_SALES`; lines `TBL_CHALLEN_DETAILS_SALES`.
- Header-level recipient GSTIN `partygstno`, place of supply `chal_for2billingState`,
  party state `part2state`, SAC `hsnsac_no`, branch `chal_createdby2branch`,
  company/dept, invoice number `challen_id`, date `create_dt`, type `chal_sale_sub_type`,
  cancellation/amendment fields `chal_status`, `old_inv_num`, `old_inv_date`.
- Line-level rate/tax/taxable and LR reference.
- **Normalisation needed:** derive `taxable_value = grand_Total − taxes` per line/rate;
  map invoice type to GSTR-1 document type (`INV`, `CRN`, `DBN`, cancelled); resolve the
  supplier GSTIN from the correct company/state master.

**GST inward (B):** one adapter per source document, because the tables differ:
`TBL_GRN_HEAD/DETAIL`, `TBL_PURCHASE_ORDER_HEAD/DETAILS`, `TBL_REPAIR_RECEIVE_HEAD/DET`,
`TBL_LHS_HEAD/CHARGES`, `TBL_PAYMENT_HEAD/DET`, `TBL_LEDGERS.gstin`.
Supplier GSTIN must be resolved from `TBL_BUS_CUST` / `TBL_ADDRESS`.

**TDS receivable (C):** `TBL_RECEIPT_DET.tds` joined to `TBL_BILL_RECEIPTS` and the sales
invoice; `TBL_BILL_CHALLANS_DET.tds`. Deductor = customer (`TBL_BUS_CUST.pan/tan`).
Expected section/rate from `TBL_TDS_MASTER` / `TBL_TDS_NATURE` / `TBL_PARTY_TDSCAT`.

**TDS payable (D):** `TBL_PAYMENT_DET.tds`, `TBL_LHS_HEAD` TDS columns, PO/GRN/repair TDS.

### 6.2 Government / counterparty side

| Data | Typical source | Typical format |
|---|---|---|
| GSTR-1 (filed outward) | GST portal download / offline tool | JSON (preferred), Excel |
| GSTR-2A / 2B | GST portal download | JSON, Excel |
| Form 26AS | TRACES | text/PDF (JSON where available) |
| AIS / TIS | Income-tax portal | JSON/CSV/PDF |
| Form 16A | TRACES / deductor | PDF (bulk parse or manual entry) |
| 26Q / challans (TDS payable) | Protean/TRACES | text/Excel/PDF |

**Requirements:**
- Support at least **one machine-readable format per source** (JSON/CSV/Excel) for Phase 1.
- Keep the **raw uploaded file** (or its content hash + storage path) for audit and reprocessing.
- Version the parser per schema/format; portal schemas change.
- Provide a **defined Excel/CSV template** for any source with no stable export.
- PDF parsing for 16A is a Phase 2/best-effort item; manual grid entry must be available.

---

## 7. Functional requirements

### 7.1 Import and validation

- FR-IMP-01: Upload one or more files for a selected company, GSTIN, reconciliation type,
  financial year, and period.
- FR-IMP-02: Detect and reject duplicate files (hash + period + type + GSTIN); allow
  explicit "replace batch".
- FR-IMP-03: Validate file structure and required fields; produce a row-level error report.
- FR-IMP-04: Validate GSTIN (format + checksum), PAN, TAN, dates, numeric values, and
  tax arithmetic (`taxable + taxes = total`) where the source provides them.
- FR-IMP-05: Preview the parsed data and mapping before commit.
- FR-IMP-06: Import must be atomic: all rows or a clearly marked partial batch.
- FR-IMP-07: Keep import history with user, timestamp, file name, counts, and status.
- FR-IMP-08: Allow reprocessing a batch after a parser fix without duplicating matches.

### 7.2 Normalisation

- Common invoice model across GSTR-1/2A/2B: our GSTIN, counterparty GSTIN/name, document
  type, document number, document date, financial year, period, taxable value, IGST, CGST,
  SGST, UGST/cess, invoice value, place of supply, reverse charge, ITC eligibility/category,
  original invoice reference (for notes), IRN if present.
- Common TDS model across 26AS/AIS/16A: deductor name, TAN, PAN, section, FY, quarter,
  certificate number, date, amount paid/credited, TDS deducted, TDS deposited, status.
- Invoice-number normalisation: trim, upper-case, remove internal spaces, compare with and
  without prefixes/leading zeros (configurable).
- Date normalisation: all internal dates `date`; display `dd/MM/yyyy`; Indian FY (Apr–Mar).

### 7.3 Matching engine

- FR-MAT-01: Automatic matching on a configurable key hierarchy, producing a match score
  and a match type (`AUTO_EXACT`, `AUTO_FUZZY`, `MANUAL`).
- FR-MAT-02: Never silently overwrite a manual decision when re-running a match.
- FR-MAT-03: Support one-to-one, one-to-many (one invoice ↔ multiple portal lines/rates),
  and many-to-one matches.
- FR-MAT-04: Support matching at **document level** and **aggregate level** (needed for
  26AS, which often has no invoice number).
- FR-MAT-05: Configurable tolerances per company/recon type: date window (days), amount
  tolerance (absolute and %), tax tolerance, and rounding write-off limit.
- FR-MAT-06: A "force match" action requires a reason and (optionally) manager approval.
- FR-MAT-07: Re-running must be idempotent and produce a before/after audit record.

### 7.4 Status model and reason codes

Every book row, portal row, and match must carry a status. Suggested statuses:

**GST**
- `MATCHED`
- `MATCHED_WITH_DIFFERENCE` (value/tax/date)
- `MISSING_IN_PORTAL` (booked, not reported by counterparty)
- `MISSING_IN_BOOKS` (reported, not in Webtrans)
- `GSTIN_MISMATCH`
- `INVOICE_NO_MISMATCH`
- `DATE_MISMATCH`
- `TAX_TYPE_MISMATCH` (IGST vs CGST+SGST)
- `AMOUNT_MISMATCH`
- `DUPLICATE_IN_PORTAL`
- `CANCELLED_IN_PORTAL` / `CANCELLED_IN_BOOKS`
- `ITC_INELIGIBLE` / `ITC_BLOCKED` (inward)
- `MANUALLY_ACCEPTED` / `IGNORED` / `RESOLVED`

**TDS**
- `MATCHED`
- `SHORT_DEDUCTION`
- `EXCESS_DEDUCTION`
- `NOT_IN_26AS` (deducted in books, not appearing)
- `NOT_IN_BOOKS` (appears in 26AS, not recorded)
- `PAN_MISMATCH`
- `SECTION_MISMATCH`
- `QUARTER_MISMATCH`
- `DUPLICATE`
- `CERTIFICATE_PENDING`
- `WRITTEN_OFF` / `RESOLVED`

Reason codes must be master data (configurable), not hardcoded, and each status change
must record user, timestamp, old/new value, and note.

### 7.5 Workbench and actions

- Split view: book rows on the left, portal rows on the right, differences highlighted.
- Filters: period, company, GSTIN, branch, counterparty, status, amount range, document type.
- Actions: run match, accept difference, force match, unmatch, split/merge, ignore with
  reason, assign to user, add note, create follow-up task, export selection.
- Bulk actions with confirmation and audit.
- "Next unresolved" navigation for efficient review.
- Read-only lock when the period is closed; reopening requires manager approval.

### 7.6 Dashboards and reports

- Period summary: books value/tax, portal value/tax, matched, mismatched, missing, extra,
  net tax at risk (ITC) / TDS receivable.
- Counterparty-wise and GSTIN-wise summaries.
- Ageing of unresolved items.
- Match-rate trend and top reasons.
- Drill-down from every summary tile to the workbench.
- Export to Excel/CSV/PDF; mismatch report suitable for sending to customers/vendors.
- Auditor pack: import log + match log + unresolved items + audit trail for a period.

### 7.7 Settings and masters

- Company ↔ GSTIN ↔ state ↔ branch mapping (single source of truth).
- Recon type enablement per company.
- Match rules and tolerances per company/recon type.
- Section/rate mapping for TDS (194C, 194J, 194I, 194Q, etc.).
- Reason codes, status transitions, and approval limits.
- Period lock/unlock and data-retention settings.

### 7.8 Audit and security

- Append-only audit log for import, match, unmatch, force match, write-off, period lock.
- Role-based permissions (import, match, approve, view, administer).
- Uploaded files and parsed data protected at rest and in transit; no portal credentials
  stored unless a future GSP API integration is approved (then encrypted/secret-managed).
- Company/branch data isolation consistent with the rest of Webtrans.
- Retention aligned with GST record-retention obligations (at least 6 years; confirm).

---

## 8. Detailed matching rules

### 8.1 GST outward (Phase 1)

**A. Books vs GSTR-1 (our filed data)**
1. Key: our GSTIN + document type + invoice number + FY.
2. Compare: invoice date, recipient GSTIN, taxable value, IGST/CGST/SGST/UGST, invoice value,
   place of supply, reverse charge.
3. Statuses: matched / value or tax mismatch / missing in GSTR-1 / extra in GSTR-1 /
   cancelled or amended.
4. Purpose: prove that what was filed equals what was booked, before comparing to 2B.

**B. Books vs GSTR-2A/2B (customer-reported)**
1. Exact: our GSTIN + customer GSTIN + invoice number + invoice date + total/taxable.
2. Key match, amount tolerance: flag `AMOUNT_MISMATCH` with difference.
3. Invoice number normalisation + date window (± configurable days): `AUTO_FUZZY`.
4. Same invoice number but different recipient GSTIN: `GSTIN_MISMATCH`.
5. Booked but not in 2B: `MISSING_IN_PORTAL` → customer has not reported our invoice
   (follow-up needed; impacts customer's ITC, not necessarily our GST liability).
6. In 2B but not booked: `MISSING_IN_BOOKS` → possible unrecorded/cancelled invoice,
   wrong GSTIN, or duplicate.
7. Tax split mismatch (IGST vs CGST+SGST): `TAX_TYPE_MISMATCH`.
8. Cancelled/credit note handling: match notes to original invoices and exclude cancelled
   documents from open items.
9. Duplicate invoice numbers across branches/companies: require GSTIN + FY in the key;
   report duplicates explicitly.

**C. GSTR-1 vs GSTR-2B**
- Optional cross-check: what we filed vs what customers reported. This is the core
  "filed against us" comparison and should be available as a view even if the primary
  workbench is books-centric.

### 8.2 GST inward / ITC (Phase 2)

- Key: our GSTIN + supplier GSTIN + supplier invoice number + invoice date.
- Compare taxable value, tax amounts, ITC eligibility/category, reverse-charge flag.
- Statuses: matched / missing in 2B (ITC at risk) / in 2B not booked (ITC opportunity) /
  value mismatch / GSTIN mismatch / ineligible or blocked credit / duplicate.
- Book-side sources are multiple (GRN, PO, repair, LHS, expenses); each needs an adapter
  and a document-type mapping.
- Handle supplier invoice amendments, credit notes, and ITC reversal.

### 8.3 TDS receivable (Phase 1)

- Book side: receipt TDS by customer/invoice.
- Portal side: 26AS/AIS/Form 16A by deductor + section + quarter.
- Match levels:
  1. Invoice/receipt level when the portal data has invoice reference or certificate detail.
  2. Deductor + section + quarter aggregate when it does not.
- Compare: amount paid/credited, TDS deducted, rate, section, PAN/TAN, quarter, FY.
- Statuses: matched / short / excess / not in 26AS / not in books / PAN mismatch /
  section mismatch / quarter mismatch / duplicate / certificate pending.
- Configurable rounding tolerance (e.g. ₹1) and write-off limit.
- Support advance receipts and TDS spread across quarters.
- Track expected rate vs actual (no-PAN higher rate, lower-deduction certificate).

### 8.4 TDS payable / compliance (Phase 2)

- Book side: vendor TDS from LHS/PO/GRN/repair/payments.
- Compare with 26Q/challans and vendor 26AS.
- Statuses: deducted vs deposited vs reported; short payment; late payment; vendor mismatch.
- This extends the existing `lgt_sp_TdsReport`, which currently hardcodes section `194C`
  and has no quarter/certificate/TAN.

---

## 9. Proposed data model (new tables)

Prefix with `LGT_RECON_` to match the module convention. Field lists are indicative; final
DDL follows the project's ORM/data-model conventions.

### 9.1 `LGT_RECON_IMPORT`
`row_id`, `company2bus_acc`, `dept_row_id`, `gstin`, `recon_type`
(`GSTR1`/`GSTR2A`/`GSTR2B`/`TDS_26AS`/`TDS_AIS`/`TDS_16A`/`TDS_26Q`), `fy`, `period_from`,
`period_to`, `file_name`, `file_hash`, `file_path`, `source_format`, `status`,
`total_rows`, `success_rows`, `error_rows`, `imported_by`, `imported_on`, `remarks`.

### 9.2 `LGT_RECON_GST_DOC` (normalised portal document)
`row_id`, `import_row_id`, `source`, `doc_type`, `our_gstin`, `counterparty_gstin`,
`counterparty_name`, `doc_no`, `doc_date`, `fy`, `period`, `taxable_value`, `igst`, `cgst`,
`sgst`, `cess`, `invoice_value`, `place_of_supply`, `reverse_charge`, `itc_eligible`,
`itc_category`, `original_doc_no`, `irn`, `raw_json`.

### 9.3 `LGT_RECON_GST_LINE` (optional, per rate/HSN)
`row_id`, `gst_doc_row_id`, `gst_rate`, `hsn_sac`, `taxable_value`, `igst`, `cgst`, `sgst`,
`cess`.

### 9.4 `LGT_RECON_GST_MATCH`
`row_id`, `company2bus_acc`, `fy`, `period`, `book_source`
(`SALES_INVOICE`/`GRN`/`PO`/`REPAIR`/`LHS`/`PAYMENT`), `book_row_id`, `portal_doc_row_id`,
`match_status`, `match_type`, `match_score`, `book_taxable`, `portal_taxable`,
`book_tax`, `portal_tax`, `difference_amount`, `difference_tax`, `reason_code`,
`action_status`, `assigned_to`, `resolved_by`, `resolved_on`, `remarks`.

### 9.5 `LGT_RECON_TDS_ENTRY` (normalised portal TDS)
`row_id`, `import_row_id`, `source`, `deductor_name`, `deductor_tan`, `deductor_pan`,
`section_code`, `fy`, `quarter`, `certificate_no`, `certificate_date`, `amount_paid`,
`tds_deducted`, `tds_deposited`, `status`, `raw_json`.

### 9.6 `LGT_RECON_TDS_MATCH`
`row_id`, `company2bus_acc`, `fy`, `period`, `book_source`
(`RECEIPT_DET`/`BILL_CHALLAN_DET`/`PAYMENT_DET`/`LHS`/`PO`/`GRN`/`REPAIR`), `book_row_id`,
`portal_tds_row_id`, `match_status`, `match_type`, `book_tds`, `portal_tds`,
`difference_amount`, `reason_code`, `action_status`, `assigned_to`, `resolved_by`,
`resolved_on`, `remarks`.

### 9.7 `LGT_RECON_SETTING`
`row_id`, `company2bus_acc`, `recon_type`, `date_tolerance_days`, `amount_tolerance_abs`,
`amount_tolerance_percent`, `rounding_writeoff_limit`, `allow_fuzzy_invoice_no`,
`match_aggregate_allowed`, `active`, audit columns.

### 9.8 `LGT_RECON_AUDIT`
`row_id`, `entity_type`, `entity_row_id`, `action`, `old_value`, `new_value`, `reason`,
`user2user`, `action_on`, `ip`.

> Do not add reconciliation status columns to the transactional tables. Keep the module
> additive and derive status via joins/views. This avoids touching invoice/payment posting
> logic and keeps the feature deployable per client.

---

## 10. Master-data and data-quality prerequisites

These must be fixed before the module can produce trustworthy results:

1. **Authoritative GSTIN mapping.** In the studied DB, `TBL_BUS_ACC.gstin` is null,
   `TBL_STATEWISEUSERDATA` is empty, and only `TBL_BUS_ACC_GST_DETAILS` has two rows.
   The GSTR report uses branch address GSTIN. Define one source of truth:
   company → state → GSTIN → branch(es), and validate GSTINs.
2. **Customer GSTIN quality.** Many sample invoices have null `partygstno`; customers may
   have `billing_party_gst_no` or address `gst_no`. Define B2B vs B2C/B2CL rules and a
   fallback hierarchy.
3. **Document type and cancellation.** Define how invoice, credit note, debit note,
   cash memo, and cancelled/amended invoices are represented. `chal_sale_sub_type` alone
   is not sufficient for GSTR-1 document-type mapping.
4. **TDS configuration.** Populate `TBL_TDS_DETAIL`, `TBL_PARTY_TDSCAT`; rationalise
   `TBL_TDS_MASTER` rates/percentages; add section codes; define rate selection rules
   (party-specific, threshold, no-PAN, lower-deduction certificate).
5. **TDS transaction metadata.** Capture deductor TAN, section, FY/quarter, certificate
   number, and 26AS reference (either as new nullable columns or in a mapping table).
6. **Place of supply.** Confirm whether `chal_for2billingState` or `part2state` is the
   legal place of supply used for GSTR-1.
7. **E-invoice/IRN.** Decide whether IRN data is needed; today only a 30-char string is
   stored with no IRP integration.
8. **Historical data.** Decide which FY to start with and whether historical periods are
   imported/backfilled.

---

## 11. Non-functional requirements

| Area | Requirement |
|---|---|
| Multi-tenant | Company/dept/branch scoping consistent with existing Webtrans security |
| Volume | Handle at least 100k invoices and 100k TDS lines per FY per company without UI degradation; set-based SQL matching |
| Performance | Match run for one month/company within a practical batch window (target: < 2 min for 50k rows); workbench paging |
| Idempotency | Re-import/re-match safe; unique constraints on file hash and normalized keys |
| Audit | Full, append-only trail for every import and manual decision |
| Security | Role-based access; uploaded financial files protected; secrets not in source |
| Compliance | Indian FY, GSTIN/PAN/TAN formats; retention per GST/TDS rules |
| Localisation | INR, `dd/MM/yyyy`, lakh/crore display optional |
| Recoverability | Batch rollback/replace; no orphaned matches |
| Extensibility | Parser and rule configuration without code changes where practical |

---

## 12. Integration points

- **Webtrans API:** new component/service following the existing `ComponentId` +
  `ApiDataServiceClass` pattern (e.g. `LGT_RECON_GST`, `LGT_RECON_TDS`).
- **Angular:** new domain module under `domain/reports` or a new `domain/reconciliation`,
  registered in `app.module.ts`, `domain-routing.module.ts`, and the menu/component master.
- **Existing reports:** reuse the report-config framework (`s_report_config`,
  `s_report_column_config`, `s_logical_sql_config`) for grid metadata and exports.
- **GST/TDS portals:** Phase 1 file upload only. Phase 2 optional GSP/API integration
  (requires provider subscription, credentials/secret management, and legal/IT approval).
- **Accounting:** no automatic JVs in Phase 1; export adjustment suggestions if needed.

---

## 13. Suggested phasing

**Phase 1 — MVP (outward GST + TDS receivable)**
- Import GSTR-1, GSTR-2A/2B, 26AS/AIS (JSON/Excel/CSV).
- Book-side adapters: sales invoices, receipts TDS.
- Auto-match + manual workbench + statuses/reasons + notes.
- Dashboard, exports, audit, settings, period lock.
- Master-data cleanup for company GSTINs and customer PAN/TAN/GSTIN.

**Phase 2 — ITC and TDS payable**
- Inward book adapters (GRN/PO/repair/LHS/expenses).
- GSTR-2B ITC reconciliation, eligibility/blocked credit rules.
- 26Q/challan reconciliation for TDS payable; Form 16A bulk import/parse.

**Phase 3 — Automation and communication**
- GSP/API integration for GSTR-2B/1 and filing status.
- Customer/vendor mismatch communication (email/portal).
- Amendment tracking, GSTR-3B summary reconciliation, AIS full reconciliation.
- Analytics and trend dashboards.

---

## 14. High-level acceptance criteria

1. A user can import GSTR-2B JSON and 26AS/AIS data for a company/period with row-level
   validation and a duplicate-file guard.
2. The system auto-matches a significant share of invoices on GSTIN + invoice no + amount,
   and every unmatched row has a clear status/reason.
3. A reviewer can accept, force-match, unmatch, ignore, assign, and annotate items; every
   action is audited.
4. A period summary reconciles books vs portal values and taxes, with drill-down.
5. Mismatch and auditor reports export to Excel/CSV/PDF.
6. Re-running an import/match does not duplicate data or destroy manual decisions.
7. Access is restricted by role and company/branch scope.
8. A period can be locked; unlocking requires approval and is audited.

---

## 15. Open questions / decisions required

### Scope
1. Phase 1: outward GST only, inward ITC only, or both? TDS receivable only, or also
   TDS payable?
2. Is the goal **reconciliation only**, or also **GSTR-1 preparation/export** for filing?
3. Which legal entities/GSTINs and branches are in the first rollout?

### Data sources and formats
4. Which portal exports will be used (GSTR-1 JSON, 2A/2B JSON or Excel, 26AS text/PDF,
   AIS JSON/CSV, Form 16A PDF)? Please provide sample files for each.
5. Is a GSP/API subscription available or planned, or is file upload the only option?
6. How is the manual reconciliation done today (Excel template, matching keys, tolerance)?

### Matching and process
7. What date/amount tolerances and write-off limits are acceptable?
8. Who approves force matches, write-offs, and period unlocks?
9. Should mismatches create tasks/notifications, and to whom?
10. Do you want customer/vendor mismatch reports generated for follow-up?
11. Should reconciliation results create accounting adjustments/JVs, or remain advisory?

### Volumes and history
12. Monthly invoice/TDS volumes per company; number of companies/GSTINs.
13. Which financial years must be supported; is historical backfill required?
14. What is the expected go-live period?

---

## Appendix — Key evidence queries used

- `INFORMATION_SCHEMA.COLUMNS` for sales, party, GSTIN, TDS, GRN/PO/repair, receipt/payment.
- `TBL_COMPONENT_MASTER` entries: `GstrreportComponent`, `GstrnccreportComponent`,
  `TdsEntryComponent`, `TdslistComponent`, `TDSNatureEntryComponent`.
- `s_report_config`: `gstr_report` (logical SQL `rpt_gstr_report`) and
  `bank_reconciliation`; TDS report exists in Angular code but was not configured in the
  studied DB.
- `lgt_sp_gstr1_report_grid`: outward register by invoice/rate, branch GSTIN from address.
- `lgt_sp_TdsReport`: vendor TDS, section hardcoded `194C`.
