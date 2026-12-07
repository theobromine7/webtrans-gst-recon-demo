# FTCUAT Legacy Source + GSTR-2B - Implementation Notes

Date: 2026-12-06
Status: implemented and smoke-tested against `WEBTRANS_FTCUAT`.

This is the follow-up to
`2026-12-06-ftcuat-legacy-gstr2b-assessment.md`. It records what was actually
built, how it is wired, and what was verified.

---

## 1. Delivery model

The Angular shell and login remain on `WEBTRANS_NCCGROUPTEST`. Only the GST
reconciliation module reads and writes `WEBTRANS_FTCUAT`.

```
Angular login/session/menu  ->  Webtrans_Main_MSSQL_Conn  ->  WEBTRANS_NCCGROUPTEST
GST reconciliation module   ->  Webtrans_Recon_MSSQL_Conn ->  WEBTRANS_FTCUAT
```

This avoids porting the missing migration framework objects into FTCUAT
(`rwf_sp_getLoginSessionData`, `TBL_COMPONENT_MASTER`, `s_report_config`,
etc.), while still letting the report run on the real FTCUAT data.

### Configuration

The local `04-DevProjects/LogisticsUI/appsettings.json` (git-ignored; copy it from
`appsettings.example.json`):

```json
"Webtrans_Main_MSSQL_Conn": "Server=<server>,<port>;Initial Catalog=<main-database>;User Id=<user>;Password=<password>;trustServerCertificate=true;",
"Webtrans_Recon_MSSQL_Conn": "Server=<server>,<port>;Initial Catalog=<recon-database>;User Id=<user>;Password=<password>;trustServerCertificate=true;",
"Webtrans_Recon_Label": "<label>"
```

- `Webtrans_Recon_MSSQL_Conn` blank -> reconciliation falls back to the main
  connection (previous behaviour).
- `Webtrans_Recon_Label` is displayed as the "Recon source" badge.
- The company row id still comes from the login session. FTCUAT company
  `268435457` is `FAST TRANSPORT CARRIER PVT LTD`; the page resolves the name
  and GSTIN from the reconciliation database, not from the session database.

---

## 2. Files added

### SQL

| File | Purpose |
| --- | --- |
| `05-SqlScripts/05-Reports/GridReports/lgt_sp_recon_gst_book_extract_legacy.sql` | Reads `TBL_VMASTER` / `TBL_VOUCHER_DETAIL` / `TBL_LEDGERS` for both sales and GST-bearing purchases. Stores remarks in `raw_ref`; uses the source voucher id as the book row id so refresh preserves manual decisions. |
| `05-SqlScripts/05-Reports/GridReports/lgt_sp_recon_gst_match_run_2b.sql` | `BOOK_VS_GSTR2B` document match plus supplier-period aggregate fallback. Cleans orphaned match rows at the start. |

### C#

| File | Purpose |
| --- | --- |
| `04-DevProjects/LogisticsCoreApi/DataServices/Reconciliation/ReconParsers/LegacyBookNormalizer.cs` | Extracts `BILL NO` and bill date from purchase remarks; normalises and validates GSTINs. |
| `Gstr2BParser` inside `GstReturnParsers.cs` | Parses the portal GSTR-2B `data.docdata.b2b` / `cdnr` shape and a simple `docs[]` fixture shape. |

### Angular

The existing `gst-reconciliation` component now has:

- a **GSTR-2B ITC** tab with its own workbench grid, filters, decisions and CSV export;
- **Refresh Purchase Extract** and **Run Book vs GSTR-2B** buttons;
- four purchase/ITC dashboard cards;
- a recon-source badge showing `FTCUAT - LEGACY - company - GSTIN`;
- `GSTR-2B (purchase ITC)` in the import screen.

---

## 3. Files changed

| File | Change |
| --- | --- |
| `04-DevProjects/LogisticsCoreApi/AppGlobalConfigData.cs` | Added `Webtrans_Recon_MSSQL_Conn` and `Webtrans_Recon_Label`, with fallback to the main connection. |
| `04-DevProjects/LogisticsCoreApi/DataServices/Reconciliation/GstReconciliationDataAccess.cs` | All recon DB access now uses the reconciliation connection. Added `refreshGstReconPurchase`, `BOOK_VS_GSTR2B`, scope-aware workbench, ITC dashboard metrics, schema auto-detection, company/GSTIN resolution, legacy normalisation, latest-period default. |
| `GstReconciliationDataService.cs` | Added `refreshGstReconPurchase` and `getGstReconGstr2BWorkbench` flow contexts. |
| `GstReturnParsers.cs` | Added `Gstr2BParser`; made shared helpers `internal` for reuse. |
| `03-Angular-.../gst-reconciliation.component.ts` | Purchase workbench state, GSTR-2B flows, import option, defaults, CSV export. |
| `.../gst-reconciliation.component.html` | GSTR-2B tab, buttons, dashboard cards, import option, source badge. |
| `.../gst-reconciliation.component.css` | Source badge styling. |
| `TBL_RECON_GST.sql` | Menu seed guarded with dynamic SQL for databases without `TBL_COMPONENT_MASTER`; added aggregate count/party columns to `TBL_RECON_GST_MATCH`. |
| `lgt_sp_recon_gst_match_run.sql` | Allows `schema_variant IN ('MIGRATED','LEGACY')`; cleans orphaned match rows at the start. |
| `lgt_sp_recon_gst_book_extract.sql` | Uses the `TBL_CHALLEN_HEAD_SALES` row id as the book row id so a refresh preserves manual decisions. |

---

## 4. How the legacy data is normalised

### Sales

- Source: `TBL_VMASTER` sales vouchers (`vmaster2vouchertype = 268435462`)
  plus sales credit/debit notes.
- Party: `TBL_LEDGERS.groupname = 'Sundry Debtors'`.
- Tax: GST ledger lines.
- Invoice number: `doc_num` (95% populated in FTCUAT).
- Invoice date: `vch_date`.
- Invoice value: debtor line amount; taxable = invoice value - tax.

### Purchases

- Source: `TBL_VMASTER` purchase vouchers (`268435461`) plus purchase
  credit/debit notes.
- Only vouchers with at least one GST/input-tax ledger line are extracted.
  GSTR-2B only contains GST-bearing purchases.
- Party: `TBL_LEDGERS.groupname = 'Sundry Creditors'`.
- Tax: `groupname IN ('GST','GST (D&T)')` and input/plain CGST/SGST/IGST lines.
- Invoice value: creditor line amount; taxable = invoice value - tax.
- Supplier GSTIN: `TBL_BUS_CUST.billing_party_gst_no` via
  `bus_cust_ledger2ledgers`, normalised and validated.
- Supplier bill number: parsed from `vch_remarks` in C#, because `doc_num` is
  often the internal purchase number, not the supplier invoice number.
- Bill date: parsed from the same remarks; falls back to `vch_date`.
- Remarks are stored in `raw_ref`, so the parse is auditable and repeatable.

Examples handled:

```text
PUR. INV.NO.- 180228894 , VENDOR NAME -NEEL AUTO ... , BILL NO-INEECH2526019545
BILL NO. 043 -2025 DT. 01-12-2025 ...
BILL NO. INV 44/2025-2025 DT. 01-12-2025 ...
BILL NO. A-2733 ,DT. 01/12/2025 ...
BILL NO-2627/0272 Remark : ...
```

Generic tokens (`INV`, `BILL`, `DT`, dates) are rejected.

### Stable book row IDs

Both book adapters use the source transaction row id as
`TBL_RECON_BOOK_DOC.row_id`:

- `TBL_VMASTER.row_id` for the legacy adapter;
- `TBL_CHALLEN_HEAD_SALES.row_id` for the migrated adapter.

A refresh therefore reinserts the same row id for the same voucher. Manual
match decisions stay attached to the book row, and a refresh no longer orphans
them. If a voucher is genuinely removed from the source, its book row is
deleted; the next match run removes the orphaned match row while keeping the
audit entry in `TBL_RECON_AUDIT`.

Refreshing a book extract clears the **automatic** match results for the
period (manual decisions are kept) and changes the status message to remind the
user to re-run the match.

---

## 5. Matching rules

### Document match (`AUTO_EXACT`)

Key:

```text
our_gstin | supplier_gstin | normalised_bill_no | doc_type
```

- Date is compared separately using `date_tolerance_days` (default 0; set to 7
  in FTCUAT), so a date drift does not break an otherwise correct invoice.
- Amount tolerance uses `amount_tolerance_abs` + `amount_tolerance_percent`.
- Statuses: `MATCHED`, `MATCHED_WITH_DIFFERENCE`, `MISSING_IN_GSTR2B`,
  `MISSING_IN_BOOKS`.
- Reason codes include `VALUE_DIFFERENCE`, `DATE_DIFFERENCE`,
  `COUNTERPARTY_GSTIN_MISSING`, `NOT_IN_GSTR2B`, `NOT_IN_BOOKS`.

### Aggregate fallback (`AUTO_AGGREGATE`)

Enabled by `TBL_RECON_SETTING.allow_aggregate_match = 1`.

After document matching, the remaining book and 2B documents are grouped by:

```text
our_gstin | supplier_gstin | period
```

and compared on document count, taxable value and total tax. This is required
for FTCUAT because most legacy purchase vouchers have no usable invoice number
in a column. The workbench shows these rows as `AGG (n docs)`.

A manual decision on an aggregate row is preserved on re-run and prevents a
duplicate aggregate row for the same supplier.

---

## 6. Deployment

### 6.1 Database (FTCUAT)

Run in this order:

```text
05-SqlScripts/03-Migration/Reconciliation/TBL_RECON_GST.sql
05-SqlScripts/05-Reports/GridReports/lgt_sp_recon_gst_book_extract_legacy.sql
05-SqlScripts/05-Reports/GridReports/lgt_sp_recon_gst_match_run_2b.sql
05-SqlScripts/05-Reports/GridReports/lgt_sp_recon_gst_match_run.sql
05-SqlScripts/05-Reports/GridReports/lgt_sp_recon_gstr3b_control_run.sql
```

The schema script is safe on FTCUAT: the menu seed is skipped because
`TBL_COMPONENT_MASTER` does not exist there.

Enable aggregate matching for the company:

```sql
UPDATE TBL_RECON_SETTING
SET allow_aggregate_match = 1,
    date_tolerance_days = 7
WHERE company2bus_acc = 268435457
  AND recon_type = 'GST';
```

### 6.2 Application

1. Set `Webtrans_Recon_MSSQL_Conn` to FTCUAT and `Webtrans_Recon_Label` to
   `FTCUAT` in `04-DevProjects/LogisticsUI/appsettings.json`.
2. `dotnet build 04-DevProjects/LogisticsUI/LogisticsUI.sln`.
3. `npx ng build` (or let `ng serve` recompile).
4. Restart the API and refresh the browser.

To go back to NCCGROUPTEST, blank `Webtrans_Recon_MSSQL_Conn` and restart.
No code change is required.

---

## 7. Verification performed (2026-12-06)

Database: `WEBTRANS_FTCUAT`
Company: `268435457` (FAST TRANSPORT CARRIER PVT LTD)
Period: `2025-12`
Our GSTIN: `27AACCF8185G2ZC`

### Extracts

| Source | Rows | Taxable value | Tax |
| --- | --- | --- | --- |
| Sales (legacy) | 1,076 | 12,942,583.28 | 2,210,382.72 |
| GST-bearing purchases (legacy) | 154 | 1,589,398.89 | 216,128.82 |

Purchase normalisation:

- 154 / 154 rows have a document number after parsing remarks.
- 153 / 154 rows have a valid supplier GSTIN.
- 0 generic tokens (`INV`, `BILL`, dates) left in `doc_no`.

### Synthetic GSTR-2B

Built from the 154 real FTCUAT purchase documents, then deliberately changed:

- 3 documents removed;
- 3 documents had taxable/tax increased;
- 5 documents had the invoice number prefixed with `X-`;
- 2 documents added for a supplier not in the books.

### Result

| Metric | Count |
| --- | --- |
| Imported 2B documents | 153 |
| Match rows | 152 |
| `MATCHED` (document) | 140 |
| `MATCHED` (aggregate) | 5 |
| `MATCHED_WITH_DIFFERENCE` | 2 |
| `MISSING_IN_GSTR2B` | 3 |
| `MISSING_IN_BOOKS` | 2 |
| Aggregate rows total | 8 |

- The 5 invoice-number changes were recovered by the supplier-period aggregate
  match, exactly as intended.
- The 2 unknown supplier invoices produced a `MISSING_IN_BOOKS` aggregate row.
- A manual `ACCEPTED` decision on a `MISSING_IN_GSTR2B` row survived a re-run.
- Re-running the match produced identical counts (no duplication).

### Stable-ID / refresh test

- **FTCUAT:** accepted a matched 2B row (`MatchRowId 749`,
  `BookRowId 269829523`), refreshed the purchase extract, and re-ran the match.
  The manual row kept the same id and book row, stayed `ACCEPTED`, and was not
  duplicated.
- **NCCGROUPTEST:** accepted a matched GSTR-1 row (`MatchRowId 99`,
  `BookRowId 2073`), refreshed the sales extract, and re-ran the match. The
  manual row survived with the same ids.
- The legacy book row id equals the `TBL_VMASTER` voucher id; the migrated book
  row id equals the `TBL_CHALLEN_HEAD_SALES` row id.
- A refresh clears automatic matches and shows
  `Re-run Book vs GSTR-... to rebuild matches.`

### UI

- `ng build` succeeded.
- The live `ng serve` bundle contains the `GSTR-2B ITC` tab and the
  `BOOK_VS_GSTR2B` flow.
- Page data returns:
  - `ReconSource = FTCUAT`
  - `SchemaVariant = LEGACY`
  - `LatestPeriod = 2025-12`
  - `CompanyName = FAST TRANSPORT CARRIER PVT LTD`
  - `CompanyGstin = 27AACCF8185G2ZC`

---

## 8. Known limitations

- **No real GSTR-2B file yet.** The verification uses a synthetic 2B built from
  the FTCUAT purchase extract. It proves the flow and exception handling, not
  the portal data quality.
- **16% of GST purchases have no supplier GSTIN** (236 of 1,478 in 24 months).
  They appear as `COUNTERPARTY_GSTIN_MISSING` and need master-data cleanup.
- **Aggregate matching is supplier-period, not invoice-level.** It is the
  correct fallback for a legacy book with missing invoice numbers, but it can
  hide an invoice-number mismatch when the supplier-period totals agree.
  The row is labelled `AGG` and carries `AGGREGATE_SUPPLIER_PERIOD`.
- **ITC eligibility/reversal is imported and displayed but not reconciled.**
  The legacy books have no equivalent field.
- **No GSTR-2B vs GSTR-3B ITC control yet.** That is a separate phase.
- **Legacy sales vs GSTR-1 still uses the date in the match key.** The sales
  adapter is functional, but a GSTR-1 date mismatch will prevent a document
  match. The 2B path is the one designed for legacy date tolerance.
- **Company GSTIN is required.** FTCUAT has it (`27AACCF8185G2ZC`); if another
  company has no GSTIN, enter it in "Our GSTIN".
- **The recon database and the session database must share the company row id.**
  The current FTCUAT/NCCGROUPTEST pair both use `268435457`, so the demo works.
  A different company code needs a matching row in FTCUAT.
- **The Angular dev server must be restarted if it does not hot-reload** after
  a large component change.

---

## 9. Recommended next steps

1. Obtain a real GSTR-2B JSON from the portal and run it for a live period.
2. Clean the 34 fourteen-character GSTINs and the placeholder values in
   `TBL_BUS_CUST`.
3. Add a settings UI for `allow_aggregate_match`, tolerances and date window.
4. Add the `BOOK_VS_GSTR2B` vs GSTR-3B ITC control (table 4A/4B).
5. Add a purchase-invoice-number column to the voucher entry screen so future
   data does not depend on remarks parsing.
6. Decide whether the legacy sales adapter should also relax the GSTR-1 date
   key, using the same tolerance approach as 2B.
