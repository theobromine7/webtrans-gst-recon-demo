# FTCUAT Legacy Database + GSTR-2B - Difficulty Assessment

Date: 2026-12-06
Purpose: decide whether the GST reconciliation module can run against
`WEBTRANS_FTCUAT` instead of `WEBTRANS_NCCGROUPTEST`, and add the missing
purchase-side reconciliation (`BOOK_VS_GSTR2B`) without removing the existing
GSTR-1 / GSTR-3B capability.

This is the pre-implementation assessment. The recommended approach was
implemented on 2026-12-06; see
`2026-12-06-ftcuat-gstr2b-implementation.md` for the code, deployment and
verification record.

---

## 1. Verdict

It is **possible**, but FTCUAT is not a drop-in replacement.

There are two separate problems:

1. **Framework problem (blocks the screen):** FTCUAT does not contain the
   migrated login/session/menu objects. The Angular application cannot log in
   against FTCUAT, so the screen cannot be opened there by simply changing
   `appsettings.json`.
2. **Data problem (does not block the flow, but limits match quality):**
   purchase invoice numbers are not stored in a column. They are free text
   inside `TBL_VMASTER.vch_remarks`. Supplier GSTIN coverage is 84%, and many
   stored GSTINs are dirty. Only about 60 GST-bearing purchases per month exist.

The existing GSTR-1 work should stay. The correct comparison is:

| Comparison | Source of truth | Status |
| --- | --- | --- |
| GSTR-1 vs sales books | GSTR-1 | Already built |
| GSTR-3B vs GSTR-1 totals | GSTR-3B | Already built |
| **GSTR-2B vs purchase books** | **GSTR-2B** | **To be added** |

GSTR-2B only contains GST-bearing purchases. The relevant book population is
therefore **1,478 GST-bearing purchase vouchers in 24 months**, not all 14,817
purchase vouchers.

---

## 2. What FTCUAT actually contains

### 2.1 Framework objects

| Object | NCCGROUPTEST | FTCUAT |
| --- | --- | --- |
| `TBL_COMPONENT_MASTER` | Yes | **No** |
| `TBL_COMPONENT_ROLE_MAPPING` | Yes | **No** |
| `s_report_config` | Yes | **No** |
| `s_logical_sql_config` | Yes | **No** |
| `rwf_sp_getLoginSessionData` | Yes | **No** |
| `UspSaveLoginSessionData` | Yes | **No** |
| `lgt_sp_Get_legacy_session_data` | Yes | **No** |
| `TBL_RECON_*` | Yes | **No** |
| `TBL_CHALLAN_HEAD_SALES` | Yes | **No** |
| `TBL_CHALLEN_DETAILS_SALES` | Yes | **No** |

FTCUAT has its own legacy login procedures (`usp_login_*`,
`usp_GetLoginCompany`, etc.) and legacy menu tables (`AppMenu`,
`TBL_APP_MENU`), but they are not the objects the migrated Angular shell uses.

**Consequence:** the migrated Angular application cannot authenticate and
cannot build its sidebar against FTCUAT. This is the single biggest blocker.

### 2.2 Data objects that do exist

| Object | Rows / value |
| --- | --- |
| `TBL_VMASTER` | 351,487 vouchers |
| Purchase vouchers (all time) | 52,640 |
| Purchase vouchers (24 months) | 14,817 |
| Sales vouchers (all time) | 112,111 |
| Sales vouchers (24 months) | 24,784 |
| `TBL_BUS_CUST` | 12,927 customers |
| Company GSTIN | `27AACCF8185G2ZC` (present, unlike NCCGROUPTEST) |
| Company PAN | `ABYPC9472F` |
| Company TAN | `123452222222` (invalid format, TDS side) |

### 2.3 Voucher model

Purchase and sales are both stored in `TBL_VMASTER` + `TBL_VOUCHER_DETAIL` +
`TBL_LEDGERS`, distinguished by `vmaster2vouchertype`:

| ID | Type |
| --- | --- |
| `268435461` | Purchase |
| `268435462` | Sales |
| `268435458` | Credit Note |
| `268435459` | Debit Note |

There is no `TBL_CHALLAN_HEAD_SALES` in FTCUAT, so the current `MIGRATED`
adapter cannot run there. A `LEGACY` adapter is required.

---

## 3. Purchase-side data quality (the GSTR-2B population)

Last 24 months, only vouchers with a GST ledger line:

| Metric | Count | Share |
| --- | --- | --- |
| GST-bearing purchase vouchers | 1,478 | 100% |
| Have a `Sundry Creditors` party line | 1,478 | 100% |
| Map to `TBL_BUS_CUST` via the creditor ledger | 1,455 | 98.4% |
| Have a 15-character supplier GSTIN | 1,242 | 84.0% |
| No supplier GSTIN at all | 236 | 16.0% |
| Have `doc_num` populated | 46 | 3.1% |
| Have `BILL` somewhere in `vch_remarks` | 1,429 | 96.7% |
| Have `INV` somewhere in `vch_remarks` | 262 | 17.7% |
| Have a usable `TBL_VOUCHER_DETAIL.narration` | 0 | 0% |

### 3.1 Where the invoice number really is

The invoice number is not in `doc_num`. It is inside the free-text remarks,
in several formats:

```text
PUR. INV.NO.- 180232511 , VENDOR NAME -NEEL AUTO EXPERTS PVT. LTD. , BILL NO-8888
BILL NO. 08/2025-2026, DT. 1/6/2025, PER. DT. 1/5/25 TON 31/5/25.
BILL NO. INEECH2526004350, DT. 1/6/2025, VEH. NO. MH14KQ0343.
BILL NO. 2025-26/464, DTD.1/6/2025, VEH. NO. MH14KQ0491.
BILL NO. A-201, DT. 2/6/2025, VEH. NO. MH14DM1836
```

Important detail: in the `PUR. INV.NO.` format, `doc_num` matches
`PUR. INV.NO.` (the internal purchase number), while `BILL NO` is the
supplier's GST invoice number. GSTR-2B will contain the supplier's invoice
number (`8888`), not `180232511`. **Using `doc_num` for 2B matching would be
wrong even when `doc_num` is populated.**

A remarks parser can recover `BILL NO` for 96.7% of GST purchases, but the
formats are inconsistent and the bill date is also embedded in the text.

### 3.2 Supplier GSTIN quality

Of the 3,107 customers with any GSTIN:

| Length | Count |
| --- | --- |
| 15 | 3,072 |
| 14 | 34 |
| 12 | 1 |

Real examples of dirty data:

```text
27aabct7841g1z7        lower-case
:24AADCP4575F1Z        leading colon
???????????????        placeholder characters
27AAE CV965 7M1        embedded space
27AADCF4658b1zs        mixed case
```

Normalisation (upper-case, strip non-alphanumeric, validate the 15-character
GSTIN pattern) is mandatory. Rows that fail validation must be flagged, not
matched.

### 3.3 Tax ledger quality

Input tax is not recorded with a fixed ledger name. In purchase vouchers the
names include:

```text
Input CGST 9 %       Input SGST 9 %
INPUT CGST 6 %       INPUT SGST 6 %
Input CGST 14%       Input SGST 14%
Input CGST 2.5%      Input SGST 2.5%
INPUT IGST 18 %      INPUT CGST       INPUT SGST
INPUT IGST           INPUT IGST 28 %
INPUT SGST 125       INPUT CGST 125   (invalid rate text)
IGST                 CGST             SGST   (plain, no INPUT prefix)
```

A fixed list will not work. Classification must be by `groupname IN
('GST','GST (D&T)')` plus name pattern, and must tolerate the plain
`IGST/CGST/SGST` lines that appear inside purchase vouchers.

### 3.4 Volume per month

GST-bearing purchases:

| Period | Vouchers | Has `doc_num` | Has `BILL` in remarks |
| --- | --- | --- | --- |
| 2026-07 | 2 | 2 | 2 |
| 2026-06 | 14 | 0 | 2 |
| 2026-05 | 52 | 10 | 31 |
| 2026-04 | 39 | 2 | 19 |
| 2026-03 | 58 | 0 | 21 |
| 2026-02 | 42 | 8 | 22 |
| 2026-01 | 37 | 10 | 20 |
| 2025-12 | 154 | 14 | 107 |
| 2025-11 | 52 | 0 | 0 |
| 2025-10 | 57 | 0 | 0 |
| 2025-09 | 59 | 0 | 0 |
| 2025-08 | 64 | 0 | 0 |
| 2025-07 | 96 | 0 | 0 |
| 2025-06 | 83 | 0 | 0 |
| 2025-05 | 65 | 0 | 0 |
| 2025-04 | 104 | 0 | 0 |
| 2025-03 | 149 | 0 | 0 |
| 2025-02 | 119 | 0 | 0 |
| 2025-01 | 127 | 0 | 0 |
| 2024-12 | 105 | 0 | 0 |

Older periods (2025-11 and earlier) have neither `doc_num` nor the structured
`PUR. INV.NO.` remarks template. Their remarks still contain `BILL NO`, but
the extraction has to be generic.

Practical test periods:

- **2025-12** - 154 GST vouchers, 107 with `BILL` remarks, good for document
  matching.
- **2026-05** - 52 GST vouchers, recent and small.
- **2025-06** - 83 GST vouchers, but no `doc_num` and no structured template;
  good for testing the free-text parser.

### 3.5 Sales-side data quality (for the existing GSTR-1 tab)

| Metric | Count | Share |
| --- | --- | --- |
| Sales vouchers (18 months) | 15,298 | 100% |
| Have `doc_num` | 14,579 | 95.3% |
| Have a GST ledger line | 14,523 | 94.9% |

Sales data is in much better shape than purchase data. A `LEGACY` sales
adapter is feasible and would make the existing GSTR-1 tab work in FTCUAT as
well.

---

## 4. Difficulties, ranked

### D1 - The migrated app cannot log in to FTCUAT (hard blocker for the UI)

**Why:** `rwf_sp_getLoginSessionData`, `TBL_COMPONENT_MASTER`,
`s_report_config` and related objects do not exist in FTCUAT.

**Options:**

| Option | What it means | Cost | Risk |
| --- | --- | --- | --- |
| **A. Dual connection (recommended)** | Keep the app/session on NCCGROUPTEST. Point only the reconciliation module at FTCUAT through a second connection string. | Medium | Low. No framework port. |
| B. API-only on FTCUAT | Point the API at FTCUAT and test the flows with the Node/Postman harness. The Angular screen cannot be used. | Low | Low, but does not meet "use the report" |
| C. Port the framework baseline | Deploy login/session/menu/report-config objects into FTCUAT. | High | High; many other screens would still need more objects. |

Option A is the only one that gives a working screen against FTCUAT without
pretending the whole legacy database is migration-ready.

### D2 - No legacy sales adapter

**Why:** the current adapter reads `TBL_CHALLEN_HEAD_SALES`, which does not
exist in FTCUAT. The existing GSTR-1 tab will return 0 rows or fail.

**Mitigation:** add `lgt_sp_recon_gst_book_extract_legacy` that reads
`TBL_VMASTER` for both sales and purchase, or separate `_legacy_sales` and
`_legacy_purchase` procedures. Keep the `MIGRATED` adapter untouched.

### D3 - Purchase invoice number is free text

**Why:** only 3.1% of GST purchases have `doc_num`. 96.7% have `BILL` in
remarks, but the formats vary and `doc_num` is sometimes the internal
purchase number, not the supplier invoice number.

**Mitigation:** parse `vch_remarks` in C# (regex) and write the normalised
`doc_no` / `doc_date` back to `TBL_RECON_BOOK_DOC`. Store the raw remarks in
`raw_ref` so the parse can be audited or re-run. Do not try to do this with
fragile nested `CHARINDEX` in T-SQL.

### D4 - 16% of GST purchases have no supplier GSTIN

**Why:** the vendor master has no GSTIN for 236 of the 1,478 GST vouchers.

**Mitigation:** mark them `COUNTERPARTY_GSTIN_MISSING` and leave them for
manual review. Do not attempt a name-only match to 2B; that produces false
positives. This is a data-cleanup task, not a code task.

### D5 - No real GSTR-2B file exists yet

**Why:** FTCUAT has no portal return tables and no downloaded 2B files.

**Mitigation:** generate a synthetic 2B from the FTCUAT purchase extract for a
chosen period, then deliberately remove some invoices, change some values and
add some extra invoices. This proves the flow and the exception handling. It is
**not** a data-quality validation; that needs a real portal file later.

### D6 - Entry date vs invoice date

**Why:** `vch_date` is the accounting entry date. GSTR-2B `idt` is the
supplier invoice date. They can differ by days or cross a month-end. The bill
date is embedded in remarks, not in a column.

**Mitigation:** parse the bill date when present; otherwise use `vch_date`.
Match on our GSTIN + supplier GSTIN + normalised invoice number + doc type
**without requiring the date**, then compare dates separately and raise
`DATE_DIFFERENCE` when outside `date_tolerance_days`. For aggregate matching,
allow a period window.

### D7 - Tax ledger names are inconsistent

**Why:** 20+ variants, including plain `IGST/CGST/SGST` and invalid
`INPUT SGST 125`.

**Mitigation:** classify by `groupname` plus name pattern, sum amounts, and
never match on rate. Use taxable value and total tax as the match dimensions.

### D8 - Credit notes and debit notes

**Why:** 158 credit notes and 9 debit notes exist in 24 months. GSTR-2B
reports them separately from invoices.

**Mitigation:** map voucher type to `doc_type` (`Purchase -> INV`,
`Credit Note -> CRN`, `Debit Note -> DBN`), preserve sign, and match within the
same doc type. Do not net them into invoices.

### D9 - The schema script's menu seed will fail on FTCUAT

**Why:** `TBL_RECON_GST.sql` inserts into `TBL_COMPONENT_MASTER`, which does
not exist in FTCUAT.

**Mitigation:** split the script into (a) reconciliation data schema and
(b) menu seed. Guard the menu seed with `OBJECT_ID('TBL_COMPONENT_MASTER') IS
NOT NULL`. The data schema must deploy cleanly on any database.

### D10 - Company/user context in a dual connection

**Why:** the session comes from NCCGROUPTEST, but the reconciliation data comes
from FTCUAT. `LoginAccount.Code` would be an NCC company id.

**Mitigation:** resolve the company name and GSTIN from the reconciliation
database for display, keep the company row id as the packet value, and show a
clear "Recon source: FTCUAT" badge. All writes (imports, decisions, audit) go
to the reconciliation database. Audit user ids may not exist in FTCUAT's
`TBL_USER`; store the id without a foreign key (already the design).

### D11 - Existing GSTR-1 matching includes the date in the match key

**Why:** `TBL_RECON_BOOK_DOC.match_key` is
`our_gstin | counterparty_gstin | doc_no | date | doc_type`. Any date drift
breaks the match, even when the invoice number is correct.

**Mitigation:** for the legacy adapters, build a document key without the date
and compare dates separately. This is also a general improvement, not only a
FTCUAT issue.

### D12 - Sequences and identity

FTCUAT has no existing sequences. The reconciliation script creates its own
`seq_RECON_*` sequences. This is safe and additive; it does not depend on the
legacy numbering.

---

## 5. What GSTR-2B matching should do

### 5.1 Document match (preferred)

Key:

```text
our_gstin | supplier_gstin | normalised_bill_no | doc_type
```

- Invoice number from `BILL NO` in remarks, normalised the same way as the
  GSTR-1 parser (upper-case, remove whitespace, strip leading zeros only for
  purely numeric numbers).
- Date compared separately against `idt`, with `date_tolerance_days`.
- Amounts compared with `amount_tolerance_abs` and
  `amount_tolerance_percent`.
- Statuses: `MATCHED`, `MATCHED_WITH_DIFFERENCE`, `MISSING_IN_GSTR2B`,
  `MISSING_IN_BOOKS`.

### 5.2 Aggregate fallback (required for FTCUAT)

Because 81% of GST purchases have no reliable invoice number, document-only
matching will leave most rows unmatched. When
`TBL_RECON_SETTING.allow_aggregate_match = 1`, group both sides by:

```text
our_gstin | supplier_gstin | period
```

and compare:

- number of documents
- taxable value
- IGST / CGST / SGST / Cess

Statuses are the same, with `match_type = 'AUTO_AGGREGATE'` and
`reason_code = 'AGGREGATE_SUPPLIER_PERIOD'`. The workbench must show that the
row is an aggregate, not a single invoice.

Recommended FTCUAT setting:

```text
allow_aggregate_match = 1
amount_tolerance_abs = 1.00 (or higher for aggregate rows)
date_tolerance_days = 7
```

### 5.3 ITC-specific columns

GSTR-2B supplies `itcavl` (ITC available) and `rev` (reversal). The schema
already has `itc_available`, `itc_eligibility` and `itc_period` on
`TBL_RECON_GST_DOC`. Import them and display them, but do not try to reconcile
them against books in the MVP; the legacy books have no equivalent field.

---

## 6. Proposed additive changes

### 6.1 Connection

- Add `Webtrans_Recon_MSSQL_Conn` to `appsettings.json`.
- If empty, fall back to `Webtrans_Main_MSSQL_Conn` (current behaviour).
- All `GstReconciliationDataAccess` connections use the reconciliation
  connection string.
- Add a `ReconSource` label to the page data (`MAIN` / `FTCUAT`) for the UI
  badge.

### 6.2 SQL

| Script | Change |
| --- | --- |
| `TBL_RECON_GST.sql` | Guard menu seed; add optional aggregate count columns; deploy data schema to FTCUAT |
| `lgt_sp_recon_gst_book_extract_legacy.sql` | **New.** Sales + purchase extract from `TBL_VMASTER` |
| `lgt_sp_recon_gst_match_run.sql` | Extend to `BOOK_VS_GSTR2B`, or add `_2b` variant |
| `lgt_sp_recon_gstr2b_control_run.sql` | Optional phase 2: 2B ITC vs 3B ITC |

### 6.3 C#

| File | Change |
| --- | --- |
| `GstReturnParsers.cs` | Add `Gstr2BParser` (portal `docdata.b2b` shape + simple template) |
| `LegacyPurchaseNormalizer.cs` | **New.** Parse `BILL NO` / bill date from remarks; normalise GSTIN |
| `GstReconciliationDataAccess.cs` | New flows: `refreshGstReconPurchase`, `BOOK_VS_GSTR2B`; parameterise workbench by scope; add ITC dashboard cards |
| `ReconGstDataModel.cs` | Add 2B DTO fields if needed (`ItcAvailable`, `ItcEligibility`, `Reversal`) |

### 6.4 Angular

| Change | Detail |
| --- | --- |
| New tab | **GSTR-2B ITC** with purchase workbench and filters |
| Import type | Add `GSTR-2B (purchase ITC)` |
| Buttons | **Refresh Purchase Extract**, **Run Book vs GSTR-2B** |
| Dashboard | Purchase docs, 2B docs, purchase taxable, 2B taxable, ITC matched, ITC missing |
| Badge | Show recon source and schema variant (`LEGACY - FTCUAT`) |

### 6.5 Tests

- Deploy the data schema and legacy adapter to FTCUAT.
- Run purchase extract for `2025-12` (154 GST vouchers) and `2026-05` (52).
- Generate a synthetic 2B for the same period with deliberate gaps.
- Verify document match, aggregate match, missing-in-books, missing-in-2B,
  decisions and audit.
- Keep the NCCGROUPTEST smoke test green (MIGRATED path unchanged).

---

## 7. Effort estimate

| Work | Estimate |
| --- | --- |
| Legacy purchase adapter + remarks parser | 1.0 - 1.5 days |
| GSTR-2B parser + import | 0.5 day |
| Match procedure (document + aggregate) | 1.0 day |
| Angular 2B tab + dashboard + import option | 0.5 - 1.0 day |
| Legacy sales adapter | 0.5 day |
| Deployment, synthetic fixture, smoke tests, docs | 0.5 - 1.0 day |
| **Total** | **4 - 5.5 dev days** |

---

## 8. Recommendation

1. Use **Option A: dual connection**. Keep the Angular shell and login on
   NCCGROUPTEST; point only reconciliation at FTCUAT through
   `Webtrans_Recon_MSSQL_Conn`. This gives a working screen today and keeps
   NCCGROUPTEST intact.
2. Add **both** legacy adapters (sales and purchase) so the existing GSTR-1 tab
   also works on FTCUAT.
3. Treat **aggregate matching as required** for FTCUAT, not optional, because
   only 19% of GST purchases have a usable invoice number.
4. Test on **2025-12** first (largest recent GST population), then 2026-05.
5. Use a **synthetic 2B** for functional verification and clearly label it as
   synthetic until a real portal file is available.
6. Do **not** port the framework baseline yet. It is a separate decision and
   much larger than the reconciliation feature.

---

## 9. What will still be weak after implementation

- 236 GST purchases have no supplier GSTIN and will remain manual.
- 34 GSTINs are 14 characters and 1 is 12 characters; these will remain
  invalid until the master is cleaned.
- Purchase vouchers with no invoice number will only be matchable at aggregate
  level.
- ITC eligibility and reversal cannot be reconciled against books in the MVP.
- The synthetic 2B proves the flow, not the real portal data quality.
- TDS reconciliation remains a separate module and is not helped by this work.
