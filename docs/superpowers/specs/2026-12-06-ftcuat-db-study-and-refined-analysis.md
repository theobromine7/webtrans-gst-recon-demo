# WEBTRANS_FTCUAT — Database Study & Refined Analysis

**Date:** 06-Dec-2026
**Database:** `WEBTRANS_FTCUAT` (SQL Server 2019; connection details supplied locally, never committed)
**Purpose:** Re-validate the GST/TDS reconciliation design against the new target database.
**Companion:** `2026-12-05-gst-tds-reconciliation-development-requirements.md`

---

## 1. Executive verdict

`WEBTRANS_FTCUAT` is **not the same schema** as the earlier studied `WEBTRANS_NCCGROUPTEST`.
It is a **legacy, pre-migration database**:

- It has **none of the new framework objects** (no `rwf_sp_*` session procs, no
  `lgt_sp_getUserCred`, no `s_report_config`, no `TBL_COMPONENT_MASTER`).
- Sales invoices are stored in `TBL_CHALLEN_HEAD` / `TBL_CHALLEN_DETAILS`, not
  `TBL_CHALLEN_HEAD_SALES`.
- GST is recorded as **charge lines** (CGST/SGST/IGST), not as header columns or a tax table.
- There are **no sequences** and no report-config metadata tables.

**Consequence:** the Angular/.NET reconciliation module cannot simply be pointed at this DB.
Before UI integration, one of two paths must be chosen:

| Path | What it means | Recommendation |
|---|---|---|
| **A. Framework baseline first** | Deploy the missing framework SQL (session procs, report config, sequences) to FTCUAT, then add the reconciliation module | **Recommended** if FTCUAT is moving to the Angular product |
| **B. Legacy delivery** | Build the screens on the ASPX/`TBL_REPORT_HEAD` stack instead of Angular | Only if FTCUAT will remain on the old UI |

The rest of this document assumes Path A, with a hard readiness gate.

---

## 2. Framework readiness check (blocking)

| Object | Status in FTCUAT | Impact |
|---|---|---|
| `rwf_sp_getLoginSessionData` | **MISSING** | Angular login/session cannot be built |
| `rwf_sp_getLegacySessionData` | **MISSING** | Session restore for new UI fails |
| `lgt_sp_getUserCred` | **MISSING** | New login endpoint fails |
| `lgt_sp_updateUserPassword` | **MISSING** | Password flows fail |
| `s_report_config` | **MISSING** | Metadata-driven grid reports cannot load |
| `s_logical_sql_config` | **MISSING** | Report logical-SQL mapping absent |
| `TBL_COMPONENT_MASTER` | **MISSING** | Menu-head registry absent |
| `TBL_STATEWISEUSERDATA` | **MISSING** (only `..._EINVOICE` variant) | Company/state GSTIN mapping incomplete |
| `TBL_TDS_DETAIL`, `TBL_PARTY_TDSCAT` | **MISSING** | TDS rate/party mapping absent |
| Sequences | **0** | New row-id strategy must be defined |

**Gate G0:** do not start Angular integration until login, session, report config and
component/menu seeding work against FTCUAT. Prove it with one existing migrated screen.

> The existing legacy report registry is `TBL_REPORT_HEAD` (name, title, source, rank,
> active) with report-specific procedures such as `SP_GSTR1_MAN`, `SP_GSTR2_MAN`,
> `RVPT_GETGSTDATA_REPORT`, `Usp_Tds_Payable_Report`, `usp_get_tds_receipt`.

---

## 3. Schema mapping: legacy vs migrated

| Concept | Migrated DB (`NCCGROUPTEST`) | Legacy DB (`FTCUAT`) |
|---|---|---|
| Sales invoice header | `TBL_CHALLEN_HEAD_SALES` | `TBL_CHALLEN_HEAD` |
| Sales invoice lines | `TBL_CHALLEN_DETAILS_SALES` | `TBL_CHALLEN_DETAILS` |
| Invoice taxes | header `CGST/SGST/IGST/UGST` fields | charge lines via `TBL_CHRG_HEAD` |
| Tax table | — | `TBL_CHALLEN_TAXES` exists but **0 rows** |
| Recipient GSTIN | `partygstno` on header | `TBL_BUS_CUST.billing_party_gst_no` (no address GSTIN) |
| Place of supply | `chal_for2billingState` / `part2state` | billing address state: `TBL_BUS_CUST.bc_billing2address → TBL_ADDRESS.address2state → TBL_STATE.state_code`; `inv_state2app_elm` is NULL for all rows |
| Invoice number | `challen_id` | `challen_id` |
| Invoice type | `chal_sale_sub_type` + flags | `chal_sale_sub_type` (`PR`, `CR`, `CS`, blank) |
| E-invoice | `IRNNo`, `isSubmitted` | `Irn`, `AckNo`, `AckDt`, `Status`, `SignedInvoice`, `SignedQRCode` |
| Receipt TDS | `TBL_RECEIPT_DET.tds` | `TBL_BILL_CHALLANS_DET.tds` + `TBL_BILL_RECEIPTS` |
| TDS payable | `TBL_PAYMENT_DET.tds`, PO/GRN/LHS columns | ledger postings (`TDS Payable` in `TBL_VOUCHER_DETAIL` + `TBL_LEDGERS`); `LHS_CHARGES_TDS` / `LDMCharges_TDS` snapshots |
| Report metadata | `s_report_config` etc. | `TBL_REPORT_HEAD` |
| Row ids | sequences | no sequences |

**Design implication:** the module needs a **schema-variant adapter layer** and must not
read `*_SALES` tables directly. Normalise both variants into one book-side table before
matching.

---

## 4. GST findings

### 4.1 What is actually recorded

- **306,320** invoice headers (30-Aug-2019 → 02-Sep-2026).
- **1,770,990** invoice lines.
- Tax is stored as **charge-head lines**:
  - CGST: 85,200 lines, ₹5.62 crore
  - SGST: 85,277 lines, ₹5.67 crore
  - IGST: 7,122 lines, ₹1.59 crore
- **65,449** invoices have at least one non-zero tax line (≈21% of headers).
- Verified arithmetic: `total_amount` = sum of all charge lines; taxable = non-tax lines;
  tax = tax lines. Example: ₹84,960 total = ₹72,000 taxable + ₹12,960 tax.

### 4.2 Header GST fields are unreliable

- `chkIsgst` = 0 / NULL for **all** 306,320 rows, even where tax lines exist.
- `gst_per` = NULL (232,044) or 0 (74,276).
- `gst_type` = NULL (232,765) or blank (73,555).
- `hsnsac_no` is NULL for **306,316 of 306,320** invoices.
- `TBL_CHALLEN_TAXES` is empty (0 rows).
- `inv_state2app_elm` is NULL for all rows.

**Rule:** detect GST from **tax charge lines**, not from `chkIsgst`, `gst_per`, or `gst_type`.

### 4.3 GST coverage by year

| Year | Invoices with GST lines | Tax amount |
|---|---|---|
| 2021 | 148 | ₹6.50 lakh |
| 2022 | 6,064 | ₹1.55 crore |
| 2023 | 18,333 | ₹3.07 crore |
| 2024 | 18,714 | ₹3.54 crore |
| 2025 | 17,486 | ₹3.26 crore |
| 2026 (to Sep) | 6,780 | ₹1.38 crore |

GST data is meaningful from **FY 2022-23 onward**. Earlier periods are negligible.

### 4.4 E-invoice

- **69,326** invoices carry an IRN.
- IRN invoices have customer GSTINs (samples: `24AACCA7791D1ZS`, `27AACCA7791D1ZM`).
- Because e-invoicing applies to B2B, the GST-bearing subset (65k) and the e-invoiced subset
  (69k) are broadly the same population. This is **coherent**, not missing data:
  B2C/cash invoices legitimately carry no GST.

### 4.5 Party GSTIN quality

| Length of `billing_party_gst_no` | Customers |
|---|---|
| 15 (valid shape) | **3,072** |
| 14 | 34 |
| 12 | 1 |
| empty | 9,820 |

Only **3,072 of 12,927 customers (23.8%)** have a 15-character GSTIN. The rest are B2C or
unmaintained. This is acceptable for B2B reconciliation **if** the module targets the
GSTIN-bearing/e-invoiced subset and treats the rest as out of scope for 2B matching.

### 4.6 Company GSTIN conflict (must fix)

| Source | Value |
|---|---|
| `TBL_BUS_ACC.GST_NO` | `27AACCF8185G2ZC` |
| `TBL_BUS_ACC_GST_DETAILS.gststate_no` | `27AADCD2200M1ZX` |
| `TBL_STATEWISEUSERDATA_EINVOICE.GSTIN` | `27AACCF8185G2ZC` |

- Company: **FAST TRANSPORT CARRIER PVT LTD**, PAN `ABYPC9472F`.
- `TBL_BUS_ACC_GST_DETAILS.gst_no2state` = 268435457 (the company row), not a state row.
- The two GSTINs have **different PANs** (`AACCF` vs `AADCD`), so one is wrong.
- TAN is `123452222222`, which is **not a valid TAN format**.

**Rule:** use `TBL_BUS_ACC.GST_NO` / EINVOICE GSTIN as provisional truth, and correct
`TBL_BUS_ACC_GST_DETAILS` before go-live.

### 4.7 Place of supply

Derive from the customer's billing address state:
`TBL_BUS_CUST.bc_billing2address → TBL_ADDRESS.address2state → TBL_STATE.state_code`.
Company state is Maharashtra (27). This supports intra-state vs inter-state determination.

---

## 5. TDS findings

### 5.1 TDS receivable (customer deducted) — rich data

- `TBL_BILL_CHALLANS_DET` has **237,399** lines; **237,353** with a TDS value.
- Total TDS recorded: **₹2.05 crore** (20,515,413).
- Linked to `TBL_BILL_RECEIPTS` (158,119 receipts) and `TBL_CHALLEN_HEAD` via
  `bill_chal2challan`.
- Coverage by year:

| Year | TDS lines | TDS amount |
|---|---|---|
| 2022 | 12,358 | ₹33.98 lakh |
| 2023 | 17,402 | ₹47.53 lakh |
| 2024 | 18,961 | ₹56.67 lakh |
| 2025 | 18,467 | ₹51.87 lakh |
| 2026 (to Sep) | 5,478 | ₹15.11 lakh |

This is the strongest data set for Phase 1.

### 5.2 Deductor identity coverage — the main constraint

| Field | Customers with value |
|---|---|
| PAN | 1,503 |
| TAN | 1,502 |
| `tds_allow = 1` | 389 |
| `tds_percentage` populated | 1,382 |

Only ~1,500 customers have PAN/TAN, but those are likely the large B2B customers who deduct
TDS. **26AS/AIS matching is deductor-wise**, so Phase 1 must start with this population and
treat TAN/PAN enrichment as a prerequisite.

### 5.3 TDS payable (we deducted) — ledger-based

- Ledger postings named `TDS Payable` (group `TDS (D&T)`): **7,972** voucher lines,
  **₹86.15 lakh**.
- `LHS_CHARGES_TDS` (868 rows) and `LDMCharges_TDS` (4,113 rows) are charge snapshots and
  contain **no TDS amount column**.
- `TBL_VOUCHER_DETAIL` has no TDS column; `tbl_voucher_detail_tds_bckup` (789 rows) confirms
  the field was backed up/removed.
- `Usp_Tds_Payable_Report` reads `TBL_VOUCHER_DETAIL`, `TBL_VMASTER`, `TBL_LEDGERS`,
  `TBL_MAINGROUP`, `TBL_REFERENCE`, `TBL_BUS_CUST`.

**Rule:** TDS payable extraction must be ledger-based in this DB, not column-based.

### 5.4 Second TDS-receivable representation

- Ledger postings named `TDS Receivable ...` (group `Duties & Taxes`): **8,233** voucher
  lines, **₹3.95 crore**.
- This differs from the bill-challan TDS total (₹2.05 crore).

**Rule:** the module must reconcile the two book representations (receipt-level TDS vs
ledger TDS receivable) and expose the difference. This is a genuine control finding.

### 5.5 TDS masters

- `TBL_TDS_MASTER`: 7 rates; `TBL_TDS_NATURE`: 8 rows.
- Section codes are embedded in **titles**, not a column:
  `TDS 194C 1 PERC`, `TDS 194C 2 PERC`, `TDS 194I 10 PERC`, `TDS 194J 10 PERC`,
  `TDS 194C 2 PERC RECIEVABLE`, `TDS 194C 1 perc Payable`, `TDS 192B`.
- `totalpercentage` = 3× `tds` (e.g. 1.0 → 3.0); surcharge/cess fields are zero. This is
  probably a legacy formula and must not be used for rate logic.
- **No `TBL_TDS_DETAIL` / `TBL_PARTY_TDSCAT`.** Party-level section mapping is absent.

**Rule:** add an explicit `section_code` mapping table/column; do not parse titles at runtime.

---

## 6. Volumes and performance

| Table | Rows |
|---|---|
| `TBL_CHALLEN_HEAD` | 306,320 |
| `TBL_CHALLEN_DETAILS` | 1,770,990 |
| `TBL_BILL_RECEIPTS` | 158,119 |
| `TBL_BILL_CHALLANS_DET` | 237,399 |
| `TBL_VOUCHER_DETAIL` | 945,165 |
| `TBL_VMASTER` | 351,487 |
| `TBL_LHS_HEAD` | 79,952 |
| `TBL_LHS_CHARGES` | 972,522 |
| `TBL_BUS_CUST` | 12,927 |
| `TBL_ADDRESS` | 51,494 |
| `TBL_LEDGERS` | 3,387 |

This is **3× larger** than the earlier test DB and **not** a small UAT sample. Match runs
must be scoped by company + FY + period + GSTIN, index-supported, and set-based. Loading a
full FY into the browser is not acceptable.

---

## 7. Impact on scope

### 7.1 What changes

1. **GST outward** must target the **B2B/e-invoiced subset** (~65–69k invoices, FY2022-23
   onward), not all 306k invoices. B2C/cash invoices are not part of 2B matching.
2. **Place of supply** must be derived from the customer billing address state, because the
   invoice header field is empty.
3. **GST detection** must use tax charge lines, not header flags.
4. **TDS receivable** is viable and high-value, but limited to customers with PAN/TAN
   (~1,500) until master data is enriched.
5. **TDS payable** must be extracted from ledger postings, not from a TDS column.
6. **Report framework** is absent; the UI must either deploy the framework baseline or use
   server-provided column metadata.
7. **Row ids** need an explicit sequence strategy (create `seq_RECON_*`, since the DB has none).

### 7.2 Recommended Phase 1 sequence (revised)

| Step | Deliverable | Why first |
|---|---|---|
| 1A | TDS receivable recon (receipt TDS vs 26AS/AIS) | Data is present and clean; ₹2.05 crore across 237k lines |
| 1B | GST outward recon for FY2022-23+ B2B/e-invoiced subset | 65k invoices with tax lines; IRN available as a secondary key |
| 1C | Master-data remediation (GSTIN, TAN/PAN, HSN, section codes, place of supply) | Without it, match rates and 26AS matching are unreliable |
| 1D | TDS payable / 26Q, GST inward/ITC | Phase 2 |

### 7.3 What must not be promised

- Reconciling every one of the 306k invoices against GSTR-2B.
- TDS receivable matching for customers with no PAN/TAN.
- HSN-level reconciliation until HSN is populated.
- Multi-state GSTIN reconciliation until the company registration data is corrected.

---

## 8. Refined architecture: schema-variant adapters + normalized book table

Add one table to the design:

### `TBL_RECON_BOOK_DOC` (normalized book side)

| Column | Purpose |
|---|---|
| `row_id` | PK |
| `company2bus_acc`, `dept_row_id`, `gstin` | scope |
| `schema_variant` | `MIGRATED` / `LEGACY` |
| `book_source` | `SALES_INVOICE`, `CREDIT_NOTE`, `RECEIPT_TDS`, `TDS_LEDGER`, `PURCHASE_VOUCHER`, … |
| `source_table`, `source_row_id` | traceability to the originating row |
| `doc_type` | invoice / credit note / receipt / ledger |
| `doc_no`, `doc_date`, `fy`, `period` | key fields |
| `counterparty_name`, `counterparty_gstin`, `counterparty_pan`, `counterparty_tan` | counterparty |
| `taxable_value`, `igst`, `cgst`, `sgst`, `cess`, `invoice_value` | GST amounts |
| `tds_amount`, `tds_rate`, `section_code` | TDS amounts |
| `place_of_supply`, `reverse_charge`, `irn` | GST attributes |
| `raw_ref` | source key/JSON for audit |

**Why:** matching then reads only `TBL_RECON_BOOK_DOC` + `TBL_RECON_GST_DOC` /
`TBL_RECON_TDS_ENTRY`. When a new client DB has a different schema, only the adapter that
populates `TBL_RECON_BOOK_DOC` changes; the matcher, workbench and reports stay identical.

Adapters required:

- `LegacyGstBookAdapter` — `TBL_CHALLEN_HEAD` + `TBL_CHALLEN_DETAILS` + `TBL_CHRG_HEAD`.
- `MigratedGstBookAdapter` — `TBL_CHALLEN_HEAD_SALES` + `TBL_CHALLEN_DETAILS_SALES`.
- `LegacyTdsReceivableAdapter` — `TBL_BILL_CHALLANS_DET` + `TBL_BILL_RECEIPTS` + `TBL_CHALLEN_HEAD`.
- `LegacyTdsPayableAdapter` — `TBL_VOUCHER_DETAIL` + `TBL_LEDGERS` (`TDS Payable`).
- `MigratedTdsPayableAdapter` — `TBL_PAYMENT_DET.tds` / LHS / PO / GRN.

---

## 9. Refined matching rules

### 9.1 GST outward (legacy)

1. Key: our GSTIN + customer GSTIN + `challen_id` + FY. Invoice numbers are unique in
   `TBL_CHALLEN_HEAD` (no duplicates found), but still normalise whitespace/case.
2. Compare: date, taxable (sum of non-tax charge lines), CGST/SGST/IGST (tax charge lines),
   invoice value (`total_amount`), place of supply (billing address state code).
3. IRN is a **secondary exact key** when both sides carry it (69,326 invoices).
4. Do not rely on `chkIsgst`, `gst_per`, `gst_type`, HSN, or `inv_state2app_elm`.
5. B2C/blank-GSTIN invoices are excluded from 2B matching and reported separately as
   "not applicable / B2C".

### 9.2 TDS receivable (legacy)

1. Primary key: deductor PAN/TAN (customer) + section + FY + quarter + TDS amount.
2. Secondary: invoice-level match when `bill_chal2challan` and certificate detail exist.
3. Compare `TBL_BILL_CHALLANS_DET.tds` with 26AS/AIS deducted amount.
4. Also compare against the ledger `TDS Receivable` postings and surface the
   ₹2.05 crore vs ₹3.95 crore representation gap.
5. Customers without PAN/TAN are flagged `DEDUCTOR_MASTER_INCOMPLETE`, not silently
   unmatched.

### 9.3 TDS payable (legacy, Phase 2)

1. Source: `TDS Payable` ledger lines + voucher (`TBL_VMASTER`).
2. Compare with 26Q/challans.
3. Section code from the mapped TDS nature, not the title.

---

## 10. Refined non-functional requirements

| Area | Revised requirement |
|---|---|
| Volume | Up to 350k invoices, 2M invoice lines, 250k receipt lines per company; period-scoped match only |
| Performance | One FY/quarter match run within 5 minutes; workbench paging with server-side filters |
| Indexing | `TBL_RECON_BOOK_DOC (company, fy, doc_no, doc_date)`, `(counterparty_gstin)`, `(counterparty_tan)`, `(book_source, source_row_id)` |
| Idempotency | Adapter reload for a period must replace only that period's book rows, never duplicate |
| Data quality | Every extracted row carries `schema_variant` and `raw_ref` |
| Security | Do not read or copy `TBL_STATEWISEUSERDATA_EINVOICE` credentials; they are stored in clear text and are out of scope |
| Portability | The matcher must work unchanged for legacy and migrated schemas |

---

## 11. Refined integration sequence

1. **Gate G0 — framework baseline.** Deploy/verify login, session, report config and menu
   seeding on FTCUAT; prove an existing Angular screen works.
2. **Correct company masters.** One GSTIN, one valid TAN, state mapping.
3. **Create `TBL_RECON_*` tables + `seq_RECON_*`** (no sequences exist today).
4. **Build book adapters** for the legacy variant; populate `TBL_RECON_BOOK_DOC`.
5. **Build portal parsers** (GSTR-1/2B, 26AS/AIS/16A).
6. **Build matcher** on normalized tables.
7. **Build workbench/dashboard**; if `s_report_config` is deployed, use the report
   framework, otherwise return column metadata from the page-load context.
8. **Seed reasons/statuses** through `TBL_APP_LIST` / `TBL_APP_LIST_ELM`.
9. **Validate against legacy reports**: `SP_GSTR1_MAN`, `RVPT_GETGSTDATA_REPORT`,
   `usp_get_tds_receipt`, `Usp_Tds_Payable_Report` for the same period.
10. **Deploy** via the ongoing SQL list and API/Angular publish.

---

## 12. Risks specific to FTCUAT

| Risk | Impact | Mitigation |
|---|---|---|
| Framework objects missing | Angular feature cannot run | Gate G0; deploy baseline or choose legacy UI |
| Company GSTIN conflict | Wrong supplier GSTIN on every match | Fix master before go-live |
| TAN invalid | 26AS/TDS filing mismatch | Correct company TAN |
| Only 24% customers have GSTIN | 2B match limited | Scope to B2B/e-invoiced subset |
| Only ~1,500 customers have PAN/TAN | 26AS match limited | Enrich deductor masters; flag incomplete |
| HSN absent | No HSN-level recon | Exclude HSN from Phase 1 |
| Two TDS receivable representations | ₹1.9 crore gap unexplained | Add control report comparing receipt TDS vs ledger |
| TDS section only in title text | Wrong section mapping | Add explicit section mapping |
| No sequences | Row-id collisions | Create module sequences; never use MAX+1 |
| Credentials in `TBL_STATEWISEUSERDATA_EINVOICE` | Security exposure | Do not use; plan rotation/encryption |
| 306k invoices / 1.77M lines | Slow screens | Period-scoped, indexed, set-based matching |

---

## 13. Decisions required before build

1. **Path A or B** for FTCUAT: migrate framework baseline to Angular, or deliver on ASPX?
2. Confirm the **first FY** — recommended FY 2023-24 (full GST + TDS history; 2022-23 for
   trend only).
3. Confirm that **B2C invoices are out of scope** for GSTR-2B matching.
4. Approve **master-data remediation** (GSTIN, TAN, PAN, section codes, place of supply)
   as part of the project, not as a later fix.
5. Confirm whether the **TDS receivable ledger vs receipt-level gap** is a known control
   issue or a data error to be corrected.
6. Provide sample portal files for GSTR-1, GSTR-2B, 26AS/AIS and Form 16A from this client.
