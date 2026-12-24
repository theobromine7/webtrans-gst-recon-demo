# GST Reconciliation — CA Operating Guide

**Audience:** Chartered Accountants, tax reviewers and article staff performing the monthly GST close in Webtrans.  
**Screen:** `Reports > GST Reconciliation` (route `GstReconciliation`).  
**Scope:** GST only. TDS reconciliation is a separate screen and is not covered here.  
**Applies to:** the current implementation in this workspace. This guide describes what the screen actually does today, including the current gaps. It does not describe a future or ideal workflow.

> **This screen never files, amends or uploads anything to the GST portal.** It reads the books, imports portal JSON files, compares the data and records review decisions in Webtrans. Filing, amendment, e-way bill actions and portal communication remain outside this screen.

---

## 1. Read this first — current limitations that affect the workflow

These points are not optional caveats. They directly affect how a CA must use the screen.

| Area | Current behaviour |
| --- | --- |
| **GSTR-3B file format** | The screen accepts **JSON/text only** for the importer. A PDF is not read; use portal/rows JSON or the on-screen manual entry form. |
| **GSTR-3B manual entry** | The **GSTR-3B Control** tab has a manual entry form (table, description, taxable, IGST/CGST/SGST/cess and optional ITC fields). **Copy Current Rows** seeds it from the imported summary; **Save 3B Version** writes it. |
| **GSTR-3B portal JSON** | The portal-JSON parser reads 3.1(a)–(e), 4A, 4B, 4C and 4D (`itc_inelg`). 3.1.1, 3.2, 5 and 6 are still not mapped; load them manually if they matter for the working paper. |
| **GSTR-3B rows JSON** | A `rows` JSON can include 4D and any other table. The supported fields are listed in section 3.3. |
| **Re-import / correction** | One **active** import is allowed per company/source/period. A corrected file creates a new version and replaces the old one: the old documents are removed and the old import row is kept as history. Replace and Delete are on the Import History tab. |
| **Import errors** | Import History has a **View Errors** button that opens the row-level errors (row number, field, raw value, message). |
| **GSTIN / period validation** | The import preview reports the file GSTIN and period and warns when they do not match the selected GSTIN/period. A warning must be acknowledged before import. |
| **GSTR-2B scope** | Only document-level B2B/B2BA/CDNR/CDNRA rows are imported. `itcsumm`, `cpsumm`, `isd`, `impg`, `impgsez` and `revsup` are not imported. |
| **GSTR-1 amendments** | The parser reads `b2b`, `b2ba`, `b2cl`, `b2cla`, `cdnr`, `cdnra`, `cdnur`, `b2cs`, `exp` and `nil`. It does not read `b2csa`, `expa` or `cdnura`. |
| **Purchase side** | On **LEGACY**, use Refresh Purchase Extract. On **MIGRATED**, upload a **purchase register CSV** on the GSTR-2B tab (headers: Invoice No, Invoice Date, Supplier GSTIN, Supplier Name, Taxable Value, IGST, CGST, SGST, Cess, Invoice Value), then run Books vs GSTR-2B. |
| **Decisions** | Accept/Ignore/Resolve/**In Review**/**Waiting on client** are available on the workbenches, with a **reason** dropdown and a free-text **CA note** stored on the row. A closed row can be **Reopened** with a reason. |
| **3B decisions** | The GSTR-1 vs 3B first grid remains **read-only**. Only the GSTR-2B vs 3B ITC grid supports decisions. |
| **Export** | **Export All** on the GSTR-1 and GSTR-2B tabs downloads the **full filtered result set** from the server, not just the visible page. There is no 3B export. |
| **Vendor follow-up** | A **Vendors** tab groups GSTR-2B exceptions by supplier and records follow-up status, owner, last contact and note. |
| **Period close** | A **Period Close** tab moves the period through Draft, In Review, Approved and Locked. A locked period blocks imports, matching and decisions until reopened. |
| **Books date filter** | `Book From`/`Book To` control extraction. The match itself filters book rows by `ReturnPeriod`. Widening the dates alone does not bring adjacent-month invoices into the current match. |
| **Business data** | The module only writes to the new `TBL_RECON_*` tables. It does not update sales, purchase or voucher tables. |

---

## 2. What the screen reconciles

The screen has four controls and five tabs.

| Control | Book side | Portal side | Level |
| --- | --- | --- | --- |
| **Books vs GSTR-1** | Sales invoices extracted from Webtrans | GSTR-1 B2B/B2C/credit-note/export/nil data | Document level |
| **Books vs GSTR-2B** | GST-bearing purchase invoices (LEGACY only) | GSTR-2B document data | Document level, with supplier-period aggregate fallback |
| **GSTR-1 vs GSTR-3B** | GSTR-1 taxable values and tax | GSTR-3B summary tables | Summary/table level only |
| **GSTR-2B vs GSTR-3B ITC** | GSTR-2B eligible/reversed/ineligible ITC | GSTR-3B 4A/4B/4D | Summary/table level only |

**GSTR-3B is never invoice-matched.** It is an aggregate return and is compared only at table level.

---

## 3. Files and supported formats

### 3.1 GSTR-1

**What to upload:** the JSON downloaded from the GST portal for the return period.

**Accepted shape:** a flat GSTR-1 JSON object, or the same data inside a `data` envelope. The screen reads the sections below.

| Section | What is read | Effect in the workbench |
| --- | --- | --- |
| `b2b` / `b2ba` | Counterparty GSTIN/name, invoice number/date/value, item tax details | Invoice-level matching |
| `b2cl` / `b2cla` | Invoice-level B2C large data | Portal rows; may match if a book key exists |
| `cdnr` / `cdnra` / `cdnur` | Credit/debit notes, note number/date/value | Invoice-level matching; CRN/DBN sign matters for 3B control |
| `b2cs` | Rate/POS aggregate rows | Shown in the B2C/NIL card; not treated as a normal book invoice |
| `exp` | Export invoices | Portal rows |
| `nil` | Nil/exempt/non-GST aggregate | Shown in the B2C/NIL card; not a normal book invoice |

**Not parsed:** `b2csa`, `expa`, `cdnura`. If a file contains only those amendment variants, the screen may report that no documents were found.

**Fields used by the parser**

- File/company: `gstin`, `fp` (return period).
- B2B group: `ctin`, `cname` / `trdnm`, `inv[]`.
- Invoice: `inum`, `idt`, `val`, `pos`, `rchrg`, `itms[].itm_det`.
- Item tax: `txval`, `rt`, `iamt`, `camt`, `samt`, `csamt`.
- Credit/debit note: `nt_num`, `nt_dt`, `ntty`, `val`, item tax details, plus original document fields where present.
- B2CS: `pos`, `rt`, `txval`, `iamt`, `camt`, `samt`, `csamt`.
- NIL: `expt_amt`, `nil_amt`, `ngsup_amt`.

**What is ignored:** `gt` / `cur_gt` totals, HSN summary, document issue details, e-way bill details and other non-invoice sections. The tab does not reconcile the GSTR-1 summary total; it uses the imported detail.

**If the supplied sample is used:** the sample is a flat monthly GSTR-1 with 27 B2B supplier groups, 33 B2B invoices and 3 B2CS aggregate rows (one with a negative value). It has no CDNR, export or NIL rows. The `gt`/`cur_gt` totals in that sample do not tie to the invoice detail; the tab deliberately uses the detail, not those summary fields. The sample filename has no `.json` extension in the workspace; rename it to `.json` before selecting it in the browser.

---

### 3.2 GSTR-2B

**What to upload:** the JSON downloaded from the GST portal for the relevant 2B period.

**Accepted shape:** portal 2B JSON with a `data` object and `docdata`. A simple `docs[]` template is also supported by the parser, but the portal download is the normal input.

**Sections read:** `docdata.b2b`, `docdata.b2ba`, `docdata.cdnr`, `docdata.cdnra`.

**Fields used**

- File/company: `data.gstin` (or `rtin`), `data.rtnprd` (or `ret_period`).
- Supplier: `ctin`, `trdnm` / `cname`.
- Invoice: `inum`, `dt`, `val`, `txval`, `igst`, `cgst`, `sgst`, `cess`, `pos`, `itcavl`, `rev`, `itc_elig`, `typ`, `srctyp`.
- Credit/debit note: note number/date/value/tax, note type, original document fields where present.

**ITC mapping used by the screen**

| 2B value | Stored as | Effect |
| --- | --- | --- |
| `itcavl = Y` | ITC available | Included in 2B eligible ITC, unless later overridden |
| `itcavl = N` | `INELIGIBLE` | Included in 2B ineligible ITC, compared with 3B 4D |
| `rev = Y` | `REVERSED` | Included in 2B reversed ITC, compared with 3B 4B |
| `itc_elig` text | Stored as-is (for example `INELIGIBLE`, `BLOCKED_17_5`, `REVERSED`) | The control recognises those exact values; other text is not automatically treated as ineligible |

**What is not imported:** `itcsumm`, `cpsumm`, `isd`, `impg`, `impgsez`, `revsup`, and other non-B2B document sections. This means the 2B side of the ITC control is built from invoice-level documents, not from the 2B summary tables.

**If the supplied sample is used:** it contains 9 suppliers, 17 B2B invoices, 16 invoices with `itcavl=Y` and 1 with `itcavl=N`; no invoice is marked reversed. `itcsumm` ties to the invoice-level B2B totals in that file, but the importer does not read `itcsumm`. The one `itcavl=N` invoice should show in the 2B ineligible total; to compare it with 3B, import a 3B `4D` row (see section 3.3).

**Important:** 2B has no item lines. The screen treats each 2B invoice/note as a **document-level** row and uses the document-level tax values.

---

### 3.3 GSTR-3B

GSTR-3B is summary-level. The screen compares table totals and never tries to attach a 3B value to an invoice.

#### A. Portal JSON

The portal shape is read as follows:

| 3B source | Table shown | Used by |
| --- | --- | --- |
| `sup_details.osup_det` | `3.1(a)` | GSTR-1 vs 3B control |
| `sup_details.osup_zero` | `3.1(b)` | GSTR-1 vs 3B control |
| `sup_details.osup_nil_exmp` | `3.1(c)` | GSTR-1 vs 3B control |
| `sup_details.isup_rev` | `3.1(d)` | Displayed; no GSTR-1 baseline, so `NOT_COMPARABLE` |
| `sup_details.osup_nongst` | `3.1(e)` | Displayed; no GSTR-1 baseline, so `NOT_COMPARABLE` |
| `itc_elg.itc_avl[]` | `4A(1)`, `4A(2)` … | GSTR-2B vs 3B ITC control |
| `itc_elg.itc_rev[]` | `4B(1)`, `4B(2)` … | GSTR-2B vs 3B ITC control |
| `itc_elg.itc_net` | `4C` | Displayed in the imported summary; not used as a control baseline |

**Current portal-JSON gap:** `itc_elg.itc_inelg` (table 4D) is **not parsed**. Tables 3.1.1, 3.2, 5 and 6 are also not parsed. If the 3B has a 4D value, a portal-JSON import will not capture it.

#### B. Rows JSON — the current workaround

A valid JSON file containing a top-level array, or an object with a `rows` array, is accepted. This is the supported way to load 4D and any table the portal parser does not map.

Supported row fields:

| Field | Meaning |
| --- | --- |
| `table_no` (or `table` / `tab`) | Table identifier, e.g. `3.1(a)`, `4A(5)`, `4B(1)`, `4D(2)` |
| `description` | Free text shown in the summary |
| `taxable_value` (or `txval`) | Taxable value |
| `igst` (or `iamt`), `cgst` (`camt`), `sgst` (`samt`), `cess` (`csamt`) | Tax amounts |
| `itc_available` | Optional; summary display only |
| `itc_reversed` | Optional; summary display only |
| `itc_net` | Optional; summary display only |
| `paid_cash`, `paid_credit` | Optional; stored but not displayed in the summary grid |

The controls use the **tax columns**, not only the ITC display fields. For 4A/4B/4D rows, put the amount in `igst` / `cgst` / `sgst` / `cess` as well.

**Minimal template** — replace every `0` with the values from the 3B being reviewed. Do not import this template unchanged.

```json
{
  "rows": [
    {
      "table_no": "3.1(a)",
      "description": "Outward taxable supplies (other than zero-rated, nil and exempt)",
      "taxable_value": 0,
      "igst": 0,
      "cgst": 0,
      "sgst": 0,
      "cess": 0
    },
    {
      "table_no": "3.1(b)",
      "description": "Zero-rated outward supplies",
      "taxable_value": 0,
      "igst": 0,
      "cgst": 0,
      "sgst": 0,
      "cess": 0
    },
    {
      "table_no": "3.1(c)",
      "description": "Nil-rated, exempt and non-GST outward supplies",
      "taxable_value": 0,
      "igst": 0,
      "cgst": 0,
      "sgst": 0,
      "cess": 0
    },
    {
      "table_no": "3.1(d)",
      "description": "Inward supplies liable to reverse charge",
      "taxable_value": 0,
      "igst": 0,
      "cgst": 0,
      "sgst": 0,
      "cess": 0
    },
    {
      "table_no": "3.1(e)",
      "description": "Non-GST outward supplies",
      "taxable_value": 0,
      "igst": 0,
      "cgst": 0,
      "sgst": 0,
      "cess": 0
    },
    {
      "table_no": "4A(5)",
      "description": "All other ITC — eligible",
      "igst": 0,
      "cgst": 0,
      "sgst": 0,
      "cess": 0
    },
    {
      "table_no": "4B(1)",
      "description": "ITC reversed — rules 42/43 and section 17(5)",
      "igst": 0,
      "cgst": 0,
      "sgst": 0,
      "cess": 0
    },
    {
      "table_no": "4D(1)",
      "description": "Ineligible ITC — section 17(5)",
      "igst": 0,
      "cgst": 0,
      "sgst": 0,
      "cess": 0
    },
    {
      "table_no": "4D(2)",
      "description": "Ineligible ITC — others",
      "igst": 0,
      "cgst": 0,
      "sgst": 0,
      "cess": 0
    }
  ]
}
```

**How the tables are used**

- **GSTR-1 vs 3B control:** compares 3.1(a), 3.1(b) and 3.1(c) only. 3.1(d) and 3.1(e) are displayed but marked `NOT_COMPARABLE` because there is no GSTR-1 baseline. 3.1.1, 3.2, 5 and 6 are ignored by the control.
- **GSTR-2B vs 3B ITC control:** sums all rows whose table starts with `4A`, `4B` or `4D`. 4C, 5 and 6 are not control baselines.
- Extra rows can be imported for the record, but they may appear in the first grid as `NOT_COMPARABLE` and add noise. Import only what is needed, or accept the extra display rows.

**Sign convention:** the 3B control subtracts outward credit-note values from the GSTR-1 baseline. Enter the credit-note / CRN values as they appear on the source; do not pre-flip the sign in a rows file.

#### C. The supplied GSTR-3B PDF

The supplied GSTR-3B PDF contains 3.1(a)–(e), 3.1.1, 3.2, 4A(1)–(5), 4B, 4C, 4D, 5, 5.1 and 6.1. **The current screen cannot read this PDF.** There is no PDF parser and no manual-entry form.

Use one of these two routes:

1. **Preferred:** obtain the portal GSTR-3B JSON for the same period and import it. Then separately load the missing 4D as a rows file if 4D is non-zero (because the portal-JSON parser omits 4D).
2. **If only the PDF is available:** transcribe the relevant tables into the rows template above, save it as a `.json` file and import it. At minimum load 3.1(a)–(c), 4A, 4B and 4D. Keep the PDF with the working paper and have a second person verify the transcription because the screen cannot detect a transcription error that is internally consistent.

Do **not** import the PDF as `.txt` and expect it to work; it is binary, not JSON.

**Cross-check for the supplied samples:** the 3B PDF's 3.1(a), 4A(5) and 4D(2) are the figures to compare with the GSTR-1 sample's B2B/B2CS/DBN/CRN detail, the 2B sample's eligible total and the 2B sample's one ineligible invoice respectively. The 2B sample's `itcsumm` agrees with its invoice detail, but the screen uses the invoice detail. The exact figures are intentionally not reproduced here; use the source files and keep them out of version control.

---

## 4. Screen map

### 4.1 Header and filters

At the top of the page:

- **Recon source badge** — shows the configured recon source label, schema variant (`LEGACY`/`MIGRATED`), company name and company GSTIN. If the recon connection is not configured separately, the main database is used and the badge reflects that.
- **Return Period** — the GST return month (`yyyy-MM`). On first load the screen uses the backend's latest available period; if none, the previous month.
- **Book From / Book To** — date range used when extracting sales/purchase book rows. Changing the period resets these to the month's first and last day.
- **Our GSTIN (optional)** — defaults to the company GSTIN. It is used for the book extract and passed to the importer as a fallback. It is not a substitute for validating the file's GSTIN.
- **Refresh Book Extract** — rebuilds sales book rows for the date range.
- **Refresh Purchase Extract** — rebuilds purchase book rows. Disabled on `MIGRATED`.
- **Run Book vs GSTR-1** — rebuilds the GSTR-1 match.
- **Run Book vs GSTR-2B** — rebuilds the purchase/2B match. Disabled on `MIGRATED`.
- **Run GSTR-1 vs 3B** — rebuilds the 3B summary control.
- **Run GSTR-2B vs 3B** — rebuilds the ITC control.

### 4.2 Dashboard cards

The cards are a quick control total, not a navigation mechanism. None of the cards is clickable.

| Card | What it counts | How to read it |
| --- | --- | --- |
| **Book Invoices** | Sales book rows in the period | Taxable value underneath |
| **GSTR-1 Documents** | Imported GSTR-1 rows in the period | Includes B2B/B2C/notes/etc. as imported |
| **GSTR-3B 3.1(a)** | 3B 3.1(a) taxable value | Number of imported 3B summary rows underneath |
| **Matched** | GSTR-1 rows with status `MATCHED` only | `With difference` is shown separately; do not add it to Matched |
| **Missing in GSTR-1 / Missing in books** | The two GSTR-1 exception counts | Inspect the workbench for the actual rows |
| **B2C / Nil (aggregate)** | Portal B2CS/B2CSA/B2CL/B2CLA/NIL rows | Taxable total; not invoice-matched in the missing list |
| **Purchase Invoices (GST)** | Purchase book rows | Taxable value underneath |
| **GSTR-2B Documents** | Imported 2B rows | Taxable value underneath |
| **ITC Matched / With difference / Aggregate** | 2B document match counts | `Aggregate` shows supplier-period fallback rows |
| **Missing in GSTR-2B / Missing in books** | The two purchase exception counts | Inspect the GSTR-2B ITC tab |
| **ITC 2B vs 3B** | Matched ITC control rows | `Short` and `Excess` are status counts, not amounts |

### 4.3 Pages

Each function is a separate page (route) with its own address, for example `/App/GstReconciliation/purchase`.

| Page | What it is for |
| --- | --- |
| **Overview** | Month status, workflow links, AI exception summary and the main operation buttons. |
| **Imports** | Upload a GSTR-1, GSTR-2B or GSTR-3B file; GSTR-3B manual entry is on the GSTR-3B page. |
| **GSTR-1 Sales** | Review invoice-level sales vs GSTR-1 differences, record reasons/notes or manual matches. |
| **GSTR-2B Purchase** | Upload the purchase register, review purchase vs 2B differences and take ITC decisions. |
| **GSTR-3B** | Review GSTR-1 vs 3B and 2B vs 3B ITC differences, raw 3B rows and manual 3B entry including 4D. |
| **AI Exceptions** | Queue of exceptions detected beyond simple missing records: invoice number, date, amount, duplicate, GSTIN, RCM, ineligible ITC, etc., with the recommended action and detail. |
| **Vendors** | Group GSTR-2B exceptions by supplier and record follow-up status, owner, last contact and note. |
| **Period Close** | Move the period through Draft, In Review, Approved and Locked, with a reopen reason. |
| **Import History** | See import versions, active marker and errors; Replace or Delete an old version. |

The **AI exception agent** is a deterministic rules engine (not an autonomous decision maker). It runs after each match and also from the **Run AI Exception Review** button. It stores an exception type, recommended action, explanation and confidence on the row. The action is advisory: a CA still accepts, ignores or resolves the row. Typical exceptions and actions:

| Exception | Recommended action |
| --- | --- |
| Invoice number mismatch | Suggest reference mapping |
| Invoice date mismatch | Identify probable reporting period |
| Missing in GSTR-2B | Initiate supplier follow-up |
| Missing in WebTrans | Request purchase entry verification |
| GST amount mismatch | Identify tax or taxable-value difference |
| Duplicate invoice | Flag potential duplicate ITC |
| Incorrect GSTIN | Suggest master-data verification |
| RCM mismatch | Review applicable GTA tax treatment |
| Ineligible ITC | Flag for eligibility review |

**TDS reconciliation** now has the same separate-page layout (Overview, Statement Import, TDS Receivable, Receipt vs Ledger, AI Exceptions, Import History) and its own TDS exception agent (missing credit, short/excess credit, duplicate, quarter/period, PAN/TAN, section, gross and receipt-ledger gap).

The tabs share the same company and Return Period but do not navigate to each other. Changing the period reloads all workbench/summary/dashboard data; it does not automatically re-extract books or re-run a match.

---

## 5. The CA's monthly workflow

### Step 0 — Set up the period and prove the source

1. Open `Reports > GST Reconciliation`.
2. Check the source badge: company, GSTIN and schema.
3. Select the **Return Period** being reviewed.
4. Confirm **Book From/To** cover the month. If the books are complete but the prior month had cut-off invoices, do not simply widen the dates; the match uses the invoice's `ReturnPeriod`. Extract the correct period's books and resolve the cut-off in the books/return.
5. Check **Our GSTIN**. It must match the GSTIN on the portal files.

### Step 1 — Refresh the sales book extract

1. Click **Refresh Book Extract**.
2. Confirm the success message and that the **Book Invoices** card is non-zero.
3. If the count is zero, check the date range, company and GSTIN before proceeding. Do not import portal files into a period with no books unless you are intentionally reconciling a nil-book period.

The extract writes only to the reconciliation book table. It does not modify sales vouchers.

### Step 2 — Import GSTR-1

1. Click the **Import Returns** tab.
2. Choose **GSTR-1 (outward)**.
3. Select the portal JSON file. If the supplied sample is used, rename it to a `.json` file first.
4. Click **Import**.
5. Read the success message. Verify the **GSTR-1 Documents** card and the Import History counts.
6. Open the **GSTR-1 Workbench** and inspect the status mix before running the match if you want to see the imported population; otherwise proceed to the match.

**Before relying on the result:** confirm that the GSTIN and period inside the file are the ones you intended. The screen does not enforce this.

### Step 3 — Run Books vs GSTR-1

1. Click **Run Book vs GSTR-1**.
2. The screen rebuilds automatic matches for the current period. Manual decisions are preserved; auto rows are rebuilt.
3. Review the dashboard cards and then the workbench.
4. Work the exceptions:
   - **Missing in GSTR-1** — book invoice not found on the portal side. Check whether it belongs to another period, is a B2C aggregate, is cancelled, or is genuinely omitted.
   - **Missing in books** — portal invoice not found in the books. Check supplier/customer GSTIN, invoice number, date, credit note and whether the purchase/sale is recorded in another entity.
   - **Matched with difference** — the key matched but value/date is outside tolerance. Check tax rate, taxable value, round-off, credit note and date tolerance.
5. Use **Accept**, **Ignore** or **Resolve** only after the exception has been investigated. See section 8 for the exact limitations of these actions.
6. Export the current filtered page if a CSV extract is needed for the working paper.

### Step 4 — Purchase and GSTR-2B

1. Build the purchase side:
   - **LEGACY:** click **Refresh Purchase Extract** and confirm the **Purchase Invoices (GST)** card is non-zero.
   - **MIGRATED:** on the **GSTR-2B ITC** tab, upload a **purchase register CSV** (headers: Invoice No, Invoice Date, Supplier GSTIN, Supplier Name, Taxable Value, IGST, CGST, SGST, Cess, Invoice Value). Click **Preview Purchase Register**, check the warnings, then **Import Purchase Register**. The CSV becomes the purchase book for the period.
2. Import GSTR-2B from the **Import Returns** tab.
3. Click **Run Book vs GSTR-2B**.
4. Review the **GSTR-2B ITC** tab:
   - `AUTO_EXACT` rows are document-level matches.
   - `AUTO_AGGREGATE` rows are supplier-period totals. They are useful when invoice numbers differ or are missing, but they are not proof that each invoice matched. Read the **Book Docs** and **2B Docs** counts.
   - `MISSING_IN_GSTR2B` / `MISSING_IN_BOOKS` rows need the same investigation as the sales side.
5. Take decisions on the purchase workbench if appropriate.
6. Use the **Vendors** tab to record who you contacted and the outcome for the largest missing/unmatched suppliers.

**2B scope warning:** because `itcsumm`, ISD, imports and reversal summaries are not imported, a 2B total in this tab may not equal the portal's 2B summary if the file contains those sections. Reconcile the imported document population, not just the `itcsumm` total.

### Step 5 — Import GSTR-3B

This is the step most affected by the current format gap.

**If you have portal GSTR-3B JSON:**

1. Choose **GSTR-3B (summary)**.
2. Select the JSON file and import.
3. Check the **Imported GSTR-3B summary rows** grid. It should show 3.1(a)–(e), 4A/4B/4C. It will **not** show 4D from a portal JSON.
4. If 4D is non-zero, create a rows JSON containing 4D (and optionally the other rows) and import it. Because imports append, the 4D rows will be added to the summary; the control sums all matching 4D rows.

**Do not import a complete rows file and a portal JSON containing the same tables for the same period.** Imports append, so the control would sum both copies. Use one source per table: portal JSON for 3.1/4A/4B/4C and a rows-only file for 4D, or a single rows file for everything.

**If you only have the supplied PDF (or no portal JSON):**

1. On the **GSTR-3B Control** tab, use the **Manual GSTR-3B entry** form.
2. Click **Add Row** (or **Copy Current Rows** to edit what is already imported) and transcribe 3.1(a)–(c), 4A, 4B and 4D from the PDF. Add 3.1(d)/(e) if you want them displayed; they will be `NOT_COMPARABLE` in the first grid.
3. Click **Save 3B Version**. The save creates a new GSTR-3B version for the period.
4. Verify every value in the **Imported GSTR-3B summary rows** grid against the PDF before running a control.
5. Keep the PDF and the transcription in the working paper. Have a second person verify the transcription because the screen cannot detect a transcription error that is internally consistent.

Do not import a GSTR-3B PDF directly. The importer expects JSON/text; use the manual entry form instead.

### Step 6 — Run the 3B controls

1. Click **Run GSTR-1 vs 3B**.
2. Review the **GSTR-1 vs 3B summary control** grid. This grid is read-only.
   - `3.1(a)` compares GSTR-1 outward taxable supplies plus DBN minus CRN.
   - `3.1(b)` compares GSTR-1 exports.
   - `3.1(c)` compares GSTR-1 nil/exempt.
   - `3.1(d)`/`3.1(e)` show `NOT_COMPARABLE` because there is no GSTR-1 baseline.
3. Click **Run GSTR-2B vs 3B**.
4. Review the **GSTR-2B vs GSTR-3B ITC control** grid:
   - `4A` compares 2B eligible ITC with 3B 4A.
   - `4B` compares 2B reversed ITC with 3B 4B.
   - `4D` compares 2B ineligible ITC with 3B 4D.
   - `ITC_SHORT_CLAIMED` means 3B 4A is lower than 2B available (a short claim in this control's sign convention).
   - `ITC_EXCESS_CLAIMED` means 3B 4A is higher than 2B available.
   - `REVERSAL_MISMATCH` means 3B 4B differs from 2B reversed.
   - `INELIGIBLE_CLAIMED` means 3B 4D differs from 2B ineligible.
5. The ITC grid supports **Accept**, **Ignore** and **Resolve** for selected rows. The first grid does not.

**A zero 4D does not prove there is no 4D.** Check whether the 3B was imported as portal JSON without 4D. If so, the control can report a false `INELIGIBLE_CLAIMED` even when the portal 3B is correct.

### Step 7 — Record decisions and complete the working paper

For each exception, select the row, pick a **Reason** from the dropdown, type a short **CA note**, then record the outcome:

- **Accept** — the difference is understood and accepted for this control.
- **Ignore** — the row is not relevant to this review (for example an already-explained timing or data-quality item).
- **Resolve** — the underlying issue has been corrected/reconciled.
- **In Review** — the row is being worked and is not yet closed.
- **Waiting on client** — you are waiting for the client or supplier before you can close it.
- **Reopen** — return a closed row to `OPEN`. Type a **Reopen reason** first.

The reason code, note and the review/reopen timestamps are stored on the row and written to the audit trail. **Show History** on a selected row displays the action history.

### Step 8 — Export, close the period and sign off

1. Filter each workbench to the population being signed off.
2. Click **Export All** on the GSTR-1 and GSTR-2B tabs. The CSV is the **full filtered result set** fetched from the server. The 3B grids have no export; transcribe the summary or screen-print them.
3. Review the **Vendors** tab and confirm the follow-up notes are complete.
4. Open **Period Close**, review the status, and move the period to **In Review**, then **Approve**, then **Lock** when you are done. Use **Reopen to Draft** (with a reason) if you need to make changes after locking.
5. Attach the CSV, the imported source files, the purchase register (if used), the 3B transcription (if used) and the exception explanations to the working paper.

A locked period blocks imports, matching, review decisions, manual matches and 3B manual saves until it is reopened.

---

## 6. Field dictionary

### 6.1 GSTR-1 Workbench columns

| Column | Meaning |
| --- | --- |
| **Status** | `MATCHED`, `MATCHED_WITH_DIFFERENCE`, `MISSING_IN_GSTR1`, `MISSING_IN_BOOKS` |
| **Action** | `OPEN`, `IN_REVIEW`, `WAITING_ON_CLIENT`, `ACCEPTED`, `IGNORED`, `RESOLVED`, `REOPENED` |
| **Type** | `AUTO_EXACT`, `AUTO_NORMALIZED`, `AUTO_NONE`, or `MANUAL` where present |
| **Section** | GSTR-1 section. For book-only missing rows the section is a `B2B` placeholder, so do not read it as the portal section. |
| **Book Doc No / Date / Party / GSTIN / Taxable / Tax** | Sales-book side |
| **Portal Doc No / Date / Party / GSTIN / Taxable / Tax** | GSTR-1 side. Aggregate rows may show `AGG (...)`-style text only in the 2B tab; the GSTR-1 side uses the imported document number. |
| **Diff Value / Diff Tax** | Portal minus book. Positive means the portal figure is higher. |
| **Reason** | Match reason code (see section 7) or the review reason you selected |
| **Remarks** | The CA note you entered, or the system remark when no note was entered |

### 6.2 GSTR-2B ITC columns

| Column | Meaning |
| --- | --- |
| **Status** | `MATCHED`, `MATCHED_WITH_DIFFERENCE`, `MISSING_IN_GSTR2B`, `MISSING_IN_BOOKS` |
| **Action** | `OPEN`, `ACCEPTED`, `IGNORED`, `RESOLVED` |
| **Type** | `AUTO_EXACT` or `AUTO_AGGREGATE` |
| **Supplier GSTIN / Supplier** | Counterparty on the match |
| **Book Docs / Book Doc No / Date / Taxable / Tax** | Purchase book side. `Book Docs` is the count for aggregate rows. |
| **2B Docs / 2B Doc No / Date / Taxable / Tax** | GSTR-2B side. `2B Docs` is the count for aggregate rows. |
| **Diff Value / Diff Tax** | Portal minus book |
| **Reason** | `DATE_DIFFERENCE`, `VALUE_DIFFERENCE`, `AGGREGATE_SUPPLIER_PERIOD`, `NOT_IN_GSTR2B`, `NOT_IN_BOOKS`, or blank for an exact match |
| **Remarks** | Fixed system remark |

### 6.3 GSTR-3B Control columns

**First grid — GSTR-1 vs 3B summary control**

| Column | Meaning |
| --- | --- |
| **3B Table** | `3.1(a)` … `3.1(e)` and any other imported table |
| **GSTR-1 Value / Tax** | Baseline computed from imported GSTR-1 rows |
| **3B Value / Tax** | Imported 3B summary row |
| **Diff Value / Tax** | 3B minus GSTR-1 |
| **Status** | `MATCHED`, `UNDER_REPORTED_IN_3B`, `OVER_REPORTED_IN_3B`, `NOT_COMPARABLE` |
| **Reason** | `NO_GSTR1_BASELINE` for non-comparable rows; otherwise blank |
| **Action** | Read-only in this grid; no on-screen decision buttons |

**Second grid — GSTR-2B vs 3B ITC control**

| Column | Meaning |
| --- | --- |
| **3B Table** | `4A`, `4B`, `4D` |
| **GSTR-2B ITC** | 2B eligible/reversed/ineligible total |
| **3B ITC** | 3B 4A/4B/4D total |
| **Difference** | 3B minus 2B |
| **Status** | `MATCHED`, `ITC_SHORT_CLAIMED`, `ITC_EXCESS_CLAIMED`, `REVERSAL_MISMATCH`, `INELIGIBLE_CLAIMED` |
| **Reason** | Same code as the exception status, blank when matched |
| **Action** | `OPEN`, `ACCEPTED`, `IGNORED`, `RESOLVED`; supports multi-select decisions |

**Third grid — Imported GSTR-3B summary rows**

| Column | Meaning |
| --- | --- |
| **Table / Description** | Imported table identifier and description |
| **Taxable / IGST / CGST / SGST / Cess** | Imported values |
| **ITC Available / ITC Reversed / ITC Net** | Optional ITC display fields from a rows file |

This grid is read-only and has no export button.

### 6.4 Import History columns

| Column | Meaning |
| --- | --- |
| **Import ID** | Recon import batch id |
| **Source** | `GSTR1`, `GSTR2B`, `GSTR3B` or `PURCHASE_BOOK` |
| **Period** | Period recorded on the batch |
| **Version** | Version number within the company/source/period group |
| **Active** | Whether this version is the active one |
| **File** | Original filename |
| **Status** | Batch status (imported/partial/replaced/deleted as stored) |
| **Total / Success / Errors** | Row counts |
| **Imported On** | Import timestamp |

Select a row and use **View Errors**, **Replace Selected** or **Delete Selected**. Replace removes the old documents and keeps the row as history; Delete soft-deletes the import and removes its documents from the active reconciliation.

---

## 7. How matching works

### 7.1 Books vs GSTR-1

1. The sales book extract creates one `TBL_RECON_BOOK_DOC` row per sales invoice/credit note for the date window.
2. The match reads book rows whose `period` is the selected Return Period.
3. The first pass uses an exact key:

   `our GSTIN | counterparty GSTIN | normalised document number | document date | document type`

4. A second pass uses a normalised key without the date and allows the configured date tolerance.
5. Duplicate document numbers are paired using value/tax proximity, not by allowing one portal row to satisfy multiple book rows.
6. The match uses an absolute amount tolerance (default ₹1) and does not use the percentage tolerance for GSTR-1. The 2B match uses absolute **and** percentage tolerance. The 3B controls use the absolute tolerance.
7. Portal rows with no book row are reported as `MISSING_IN_BOOKS`, except B2C/B2CL/B2CS/NIL rows, which are excluded from that portal-only missing list and summarised in the B2C/NIL card.
8. Book rows with no portal row are reported as `MISSING_IN_GSTR1`. The section on these rows is a `B2B` placeholder.

**Book-side B2C caveat:** the book extract does not separately flag B2C invoices. A book-side B2C invoice can still appear as `MISSING_IN_GSTR1` because the portal B2C data is aggregate. Do not treat every such row as a portal omission; compare it with the B2C/NIL card and the books.

### 7.2 Books vs GSTR-2B

1. Purchase book rows are used only on LEGACY.
2. The match pairs on our GSTIN, supplier GSTIN, document number and document type, with duplicate handling.
3. Exact matches use taxable value, tax and date tolerance (absolute + percentage).
4. If no document match exists, the aggregate fallback groups the unmatched book and 2B rows by supplier GSTIN for the period. The resulting row has `AGG`, a document count and `AUTO_AGGREGATE`.
5. Aggregate rows are a control total, not invoice-level proof. Review the counts and values.

### 7.3 GSTR-1 vs GSTR-3B

1. GSTR-1 3.1(a) baseline = imported B2B/B2BA/B2CL/B2CLA/B2CS rows + DBN − CRN from the imported CDNR/CDNRA/CDNUR rows.
2. GSTR-1 3.1(b) baseline = export taxable value.
3. GSTR-1 3.1(c) baseline = NIL taxable value.
4. 3.1(d) and 3.1(e) have no GSTR-1 baseline and are `NOT_COMPARABLE`.
5. Any other imported 3B table is also `NOT_COMPARABLE` in this first grid.

### 7.4 GSTR-2B vs GSTR-3B ITC

1. 2B available = all 2B rows except `INELIGIBLE`, `BLOCKED_17_5` and `REVERSED`.
2. 2B reversed = rows marked `REVERSED`.
3. 2B ineligible = rows marked `INELIGIBLE` or `BLOCKED_17_5`.
4. 3B 4A, 4B and 4D are summed from the imported 3B summary rows.
5. A difference within the absolute tolerance is `MATCHED`; otherwise the status is selected from short/excess/reversal/ineligible.

### 7.5 Status and reason reference

| Status | Meaning | Where it appears |
| --- | --- | --- |
| `MATCHED` | Values are within tolerance | All controls |
| `MATCHED_WITH_DIFFERENCE` | Document matched, but value/date differs | GSTR-1 and 2B workbenches |
| `MISSING_IN_GSTR1` | Book sales row has no portal row | GSTR-1 workbench |
| `MISSING_IN_GSTR2B` | Purchase row has no 2B row | GSTR-2B workbench |
| `MISSING_IN_BOOKS` | Portal row has no book row | GSTR-1/2B workbenches |
| `UNDER_REPORTED_IN_3B` | 3B value is lower than the GSTR-1 baseline | GSTR-1 vs 3B |
| `OVER_REPORTED_IN_3B` | 3B value is higher than the GSTR-1 baseline | GSTR-1 vs 3B |
| `NOT_COMPARABLE` | No baseline exists for this table | GSTR-1 vs 3B |
| `ITC_SHORT_CLAIMED` | 3B 4A is below 2B available | 2B vs 3B ITC |
| `ITC_EXCESS_CLAIMED` | 3B 4A is above 2B available | 2B vs 3B ITC |
| `REVERSAL_MISMATCH` | 3B 4B differs from 2B reversed | 2B vs 3B ITC |
| `INELIGIBLE_CLAIMED` | 3B 4D differs from 2B ineligible | 2B vs 3B ITC |

| Reason code | Meaning |
| --- | --- |
| `DATE_DIFFERENCE` | Values agree but the date is outside tolerance |
| `VALUE_DIFFERENCE` | Value or tax is outside tolerance |
| `AGGREGATE_SUPPLIER_PERIOD` | Supplier-period aggregate fallback |
| `NOT_IN_GSTR1` | Book row not found in GSTR-1 |
| `NOT_IN_GSTR2B` | Purchase row not found in GSTR-2B |
| `NOT_IN_BOOKS` | Portal row not found in the books |
| `NO_GSTR1_BASELINE` | 3B table has no comparable GSTR-1 baseline |
| `ITC_SHORT_CLAIMED` / `ITC_EXCESS_CLAIMED` / `REVERSAL_MISMATCH` / `INELIGIBLE_CLAIMED` | Same meaning as the status |

---

## 8. Decisions, audit and what is not editable

- **Workbench decisions** are available on the GSTR-1 and GSTR-2B grids. Select one or more rows, then click **Accept**, **Ignore**, **Resolve**, **In Review**, **Waiting** or **Reopen**.
- **ITC control decisions** are available on the 2B vs 3B grid in the same way.
- **The GSTR-1 vs 3B first grid has no decision controls.** It is read-only.
- **The raw 3B summary grid is read-only**, but can be edited through the manual entry form on the same tab.
- A decision stores the selected **Reason** code and the free-text **CA note** on the row, and stamps the review/reopen times.
- **Reopen** returns a closed row to `OPEN`; a **Reopen reason** is required.
- **Show History** on a selected row shows the audit trail (action, old/new value, reason, user, time).
- The decision trail is append-only in `TBL_RECON_AUDIT`.
- Re-running a match rebuilds automatic rows but preserves manual decisions. A decision whose underlying document no longer exists is removed by the match procedure.
- Re-importing a file now **replaces** the active version: the old documents are removed, the old import row is kept as history, and stale automatic matches for the affected scope are cleared. Use **Replace Selected** on the Import History tab for a controlled correction.

---

## 9. Practical exception playbook

| Symptom | First checks | Likely cause |
| --- | --- | --- |
| **Book count is zero** | Company, date range, GSTIN, schema badge | Wrong period/company; book extract not refreshed |
| **GSTR-1 count is zero** | File selected, `.json` extension, correct Source Type | File not valid JSON, wrong section, or file has only unsupported amendment sections |
| **Many `MISSING_IN_GSTR1` rows** | Return Period, invoice dates, B2C/NIL card | Cut-off timing, B2C aggregate, cancelled invoice, wrong period, or genuine omission |
| **Many `MISSING_IN_BOOKS` rows** | Counterparty GSTIN, invoice number normalisation, date | Supplier portal data differs, invoice not booked, wrong entity, credit note timing |
| **`MATCHED_WITH_DIFFERENCE` with zero value diff** | Invoice date, date tolerance | Date difference outside tolerance |
| **2B tab empty on MIGRATED** | Purchase register uploaded | Upload a purchase register CSV on the GSTR-2B tab, then run Books vs GSTR-2B |
| **2B `AGG` rows** | Book Docs / 2B Docs counts, supplier GSTIN | Invoice numbers differ or are missing; aggregate fallback used |
| **3B import fails** | File is PDF, `.txt` binary, invalid JSON, missing `rows` | Current screen accepts JSON only; use portal JSON or the rows template |
| **3B 4D is zero** | Import method | Portal JSON parser does not read `itc_inelg`; load 4D via rows JSON |
| **False `INELIGIBLE_CLAIMED`** | 2B ineligible vs 3B 4D | 4D was not imported, or 2B/3B periods differ |
| **3B `NOT_COMPARABLE` on 3.1(d)/(e)** | Table baseline | Expected; GSTR-1 has no direct baseline for those tables |
| **No Accept button on 3B control** | Which grid | The first grid is read-only; only the ITC grid has actions |
| **CSV is short** | Grid pagination / row count | Use **Export All**, which fetches the full filtered result from the server |
| **Import History shows errors but no detail** | Row selected | Select the row and click **View Errors** |

---

## 10. Working-paper checklist

For each period, retain:

- Company, GSTIN, return period and recon source/schema.
- Date and time of book/purchase extract.
- GSTR-1 source file and import batch id.
- GSTR-2B source file and import batch id; purchase register CSV (if used).
- GSTR-3B source file and import batch id; if a PDF was transcribed manually, retain the PDF and the manual entry.
- Confirmation that the 3B summary grid agrees with the source before the control was run.
- Exception list with status, reason, decision and the CA note entered on the row.
- CSV extracts actually used (Export All) and the follow-up/vendor notes.
- The period-close status and who approved/locked it.
- Note of any known limitations that affected the conclusion (2B scope, B2C aggregation).

---

## 11. Quick reference

1. **Check source and period.**
2. **Refresh sales book.**
3. **Import GSTR-1.**
4. **Run Books vs GSTR-1.**
5. **Clear GSTR-1 exceptions (reason + note) or document why they remain.**
6. **Purchases:** LEGACY refresh purchase extract; MIGRATED upload the purchase register CSV. Import 2B and run Books vs 2B; record vendor follow-up.
7. **Import 3B:** portal JSON, rows JSON, or the manual entry form (including 4D).
8. **Run GSTR-1 vs 3B and GSTR-2B vs 3B.**
9. **Take decisions on the ITC grid; the first grid is read-only.**
10. **Export All for the working paper.**
11. **Period Close:** review, approve, lock (reopen with a reason if needed).

---

## 12. Glossary

| Term | Meaning |
| --- | --- |
| **Book** | Data extracted from Webtrans sales/purchase records into the reconciliation tables |
| **Portal** | Data imported from GSTR-1, GSTR-2B or GSTR-3B |
| **Match** | Comparison of book and portal rows or summary totals |
| **AGG** | Supplier-period aggregate fallback used when document-level 2B matching fails |
| **2B** | GSTR-2B, the auto-drafted ITC statement |
| **3B** | GSTR-3B, the summary return |
| **ITC** | Input tax credit |
| **CRN / DBN** | Credit note / debit note |
| **LEGACY / MIGRATED** | The two source-schema variants detected by the reconciliation adapter |
| **Recon source** | The database connection/label used for reconciliation; may be separate from the main Webtrans database |
