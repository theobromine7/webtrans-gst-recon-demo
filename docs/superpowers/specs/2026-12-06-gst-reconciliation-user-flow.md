# GST Reconciliation - User Flow Guide

This guide is for the person who reconciles GST manually. It explains what to
click, in what order, and what to do with every result the screen shows.

The screen compares three things:

| Short name | What it is | Where it comes from |
| --- | --- | --- |
| **Books** | Your sales and purchase invoices recorded in Webtrans | Automatically read from the system |
| **GSTR-1** | The outward (sales) return you filed on the GST portal | JSON file downloaded from the portal |
| **GSTR-2B** | The purchase/ITC data generated from your suppliers' filings | JSON file downloaded from the portal |
| **GSTR-3B** | The summary return you filed | JSON file downloaded from the portal |

The report answers three questions:

1. **Books vs GSTR-1** - invoice by invoice, did every sales invoice reach the
   return, and do the values agree?
2. **Books vs GSTR-2B** - invoice by invoice (or supplier-month total where the
   book has no invoice number), did every GST purchase reach the 2B, and does
   the ITC agree?
3. **GSTR-1 vs GSTR-3B** - do the totals in the summary return agree with the
   detailed return? (GSTR-3B is only ever compared at total level, never invoice
   by invoice.)

> This screen only records your reconciliation decisions inside Webtrans. It does
> **not** file, amend or upload anything to the GST portal.

---

## 1. Before you start

Make sure you have:

- [ ] Logged in to Webtrans with a user who can open **Reports > GST Reconciliation**.
- [ ] The **return period** you want to reconcile (for example `October 2026`).
- [ ] The **GSTR-1 JSON file** downloaded from the GST portal for that period.
- [ ] The **GSTR-2B JSON file** for the same period (purchase/ITC).
- [ ] The **GSTR-3B JSON file** for the same period (you can do this later).
- [ ] The **company GSTIN** that was used on the return.
- [ ] Confirmed that the sales and GST-bearing purchase invoices for that month
      are entered in Webtrans.

If the company GSTIN is not filled in the company master, type it in the
**Our GSTIN** box on screen. It must be exactly the same GSTIN that appears in
the GSTR-1 file, otherwise nothing will match.

---

## 2. The screen at a glance

### Top filter bar

| Field / button | What it does |
| --- | --- |
| **Return Period** | The month you are reconciling. Always set this first. |
| **Book From / Book To** | The date range of your sales invoices. It fills in automatically from the return period. Change it only if you need a different range. |
| **Our GSTIN (optional)** | Your company GSTIN as used on the return. Use this if the company master has no GSTIN. |
| **Refresh Book Extract** | Pulls the sales invoices for the date range into the reconciliation tables. Run this whenever invoices were added or changed. |
| **Refresh Purchase Extract** | Pulls the GST-bearing purchase invoices for the date range. This is the book side of the GSTR-2B comparison. |
| **Run Book vs GSTR-1** | Compares your sales books with the imported GSTR-1 file. |
| **Run Book vs GSTR-2B** | Compares your purchase books with the imported GSTR-2B file. |
| **Run GSTR-1 vs 3B** | Compares the GSTR-1 totals with the imported GSTR-3B summary. |
| **Recon source badge** | Shows which database the reconciliation module is reading. `FTCUAT - LEGACY` means the legacy FTCUAT database. `MAIN` means the same database as the login. |

### Dashboard cards

| Card | Meaning |
| --- | --- |
| **Book Invoices** | Number of sales invoices found in your books for the period, with total taxable value. |
| **GSTR-1 Documents** | Number of documents imported from the GSTR-1 file. |
| **GSTR-3B 3.1(a)** | Taxable value declared in GSTR-3B table 3.1(a). |
| **Matched** | Invoices found in both books and GSTR-1 with the same values. The note shows how many matched but had a value difference. |
| **Missing in GSTR-1** | Invoices in your books that did not appear in the return. The note shows how many return documents were not found in your books. |
| **Purchase Invoices (GST)** | GST-bearing purchase invoices found in your books for the period, with taxable value. |
| **GSTR-2B Documents** | Documents imported from the GSTR-2B file, with taxable value. |
| **ITC Matched** | Purchase documents found on both sides with agreeing values. The note shows value differences and aggregate rows. |
| **Missing in GSTR-2B** | Purchases in your books that did not appear in the 2B. The note shows 2B documents that are not in your books. |

### Tabs

| Tab | Use it for |
| --- | --- |
| **GSTR-1 Workbench** | Invoice-level review and decisions. This is the main working screen for sales. |
| **GSTR-2B ITC** | Purchase-level review and decisions for input tax credit. Aggregate rows are shown as `AGG (n docs)`. |
| **GSTR-3B Control** | Total-level comparison of GSTR-1 and GSTR-3B. |
| **Import Returns** | Upload the GSTR-1 / GSTR-3B JSON files. |
| **Import History** | See which files were imported, when, and whether there were errors. |

---

## 3. Monthly process - step by step

Follow these steps in order. Do not skip the book refresh.

### Step 1 - Open the screen and choose the period

1. Go to **Reports > GST Reconciliation**.
2. In **Return Period**, choose the month you are reconciling.
3. Check that **Book From** and **Book To** show the first and last day of that
   month.

### Step 2 - Enter your GSTIN (if needed)

If the company master already has the GSTIN, leave the box empty. If not, type the
GSTIN exactly as it appears on the return, for example `27AAXFN1477D1ZV`.

### Step 3 - Refresh the book extract

1. Click **Refresh Book Extract**.
2. Wait for the green message.
3. Check the **Book Invoices** card. It should show the number of sales invoices
   for the month.

If it shows `0`:

- confirm invoices exist in Webtrans for those dates;
- confirm **Book From / Book To** cover the invoice dates;
- if you changed **Our GSTIN**, refresh again.

Refreshing clears the automatic match results for the period but keeps your
manual decisions. Re-run **Book vs GSTR-1** after a refresh.

### Step 4 - Import the GSTR-1 file

1. Open the **Import Returns** tab.
2. Set **Return Type** to `GSTR-1 (outward)`.
3. Click **Choose File** (or the file box) and select the GSTR-1 JSON file.
4. Click **Import**.
5. Confirm the green message says how many rows were imported.
6. Check **Import History** if the message mentions errors.

The **GSTR-1 Documents** card should now show the imported count.

### Step 5 - Run the match

1. Click **Run Book vs GSTR-1**.
2. Wait for the green message.
3. Read the dashboard cards:
   - **Matched** - clean matches.
   - **Matched** note - matches where the value differs.
   - **Missing in GSTR-1** - book invoices not in the return.
   - **Missing in books** (note under Missing in GSTR-1) - return documents not in
     your books.

### Step 6 - Work the GSTR-1 Workbench

Open the **GSTR-1 Workbench** tab.

Use the filters:

- **Match Status** - choose one status at a time and clear it before moving on.
- **Action** - show only `Open` items so you work through what is left.

Work in this order:

1. **Matched with difference** - same invoice, different value. Investigate the
   amount.
2. **Missing in GSTR-1** - invoice is in your books but not in the return.
3. **Missing in books** - invoice is in the return but not in your books.
4. **Matched** - spot-check a few, then accept the rest.

For each row, read both sides:

- **Book ...** columns come from Webtrans.
- **Portal ...** columns come from the GSTR-1 file.
- **Diff Value / Diff Tax** show the difference.

### Step 7 - Record a decision

Select one or more rows (use the checkboxes on the left) and click:

| Button | Use when |
| --- | --- |
| **Accept** | You have reviewed the row and agree with the result. Example: a small rounding difference you are happy to accept. |
| **Ignore** | The row is not relevant to this reconciliation, or you will handle it outside this period. It stays on record. |
| **Resolve** | You have corrected the underlying issue (for example, entered the missing invoice) and the row is closed. |
| **Export CSV** | You want the current rows in Excel for a working paper or to send to someone. |

Every decision is saved with your user ID and a remark, and appears in the audit
trail. The row changes from `Open` to `Accepted`, `Ignored` or `Resolved`.

> Re-running the match later will **not** overwrite your manual decisions. Only
> automatic results are rebuilt. Refreshing the book extract also keeps manual
> decisions; it clears only the automatic matches.

### Step 8 - Refresh the purchase extract

1. Click **Refresh Purchase Extract**.
2. Wait for the green message.
3. Check the **Purchase Invoices (GST)** card. It should show the GST-bearing
   purchases for the month.

Only purchases with a GST/input-tax line are included. Non-GST expenses are
deliberately excluded because GSTR-2B only contains GST invoices.

Refreshing clears the automatic 2B matches but keeps your manual decisions.
Re-run **Book vs GSTR-2B** after a refresh.

### Step 9 - Import the GSTR-2B file

1. Open **Import Returns**.
2. Set **Return Type** to `GSTR-2B (purchase ITC)`.
3. Select the GSTR-2B JSON file and click **Import**.
4. Check **Import History** if the message mentions errors.

The **GSTR-2B Documents** card should now show the imported count.

### Step 10 - Run and work the GSTR-2B match

1. Click **Run Book vs GSTR-2B**.
2. Open the **GSTR-2B ITC** tab.
3. Review `Matched with difference`, `Missing in GSTR-2B` and
   `Missing in books`, exactly as in the GSTR-1 workbench.
4. Accept / Ignore / Resolve the rows.

Rows marked **AGG (n docs)** are supplier-month totals, not single invoices.
They are used when the legacy book has no usable supplier invoice number. The
reason `AGGREGATE_SUPPLIER_PERIOD` confirms this. Check the supplier GSTIN,
document counts and totals before accepting.

You can run the 2B match independently of the GSTR-1 match.

### Step 11 - Repeat for the GSTR-3B control

1. Open **Import Returns**.
2. Set **Return Type** to `GSTR-3B (summary)`.
3. Select the GSTR-3B JSON file and click **Import**.
4. Click **Run GSTR-1 vs 3B**.
5. Open the **GSTR-3B Control** tab.

Review each table row:

- **GSTR-1 Value** - total calculated from the imported GSTR-1.
- **3B Value** - total declared in GSTR-3B.
- **Diff Value / Diff Tax** - the difference.
- **Status** - see the status table below.

The second grid on this tab shows the raw imported GSTR-3B summary rows, so you
can see exactly what was declared.

### Step 12 - Finish and sign off

1. Export the workbench CSV if you need a working paper.
2. Confirm every `Open` row has been reviewed, or is deliberately left open with a
   reason.
3. Record the period as reconciled in your normal month-end checklist.

---

## 4. What each status means

### Book vs GSTR-1

| Status | Meaning | Normal action |
| --- | --- | --- |
| **Matched** | Invoice found on both sides with the same taxable value and tax. | Spot-check, then Accept. |
| **Matched with difference** | Invoice found on both sides, but the value or tax differs. | Investigate the difference. Accept if immaterial, otherwise correct the return/books and Resolve. |
| **Missing in GSTR-1** | Invoice exists in your books but not in the return. | Check whether it was missed, cancelled, or belongs to another period. File an amendment or Resolve after correction. |
| **Missing in books** | The return contains a document that is not in your books. | Check for unrecorded sales, a wrong GSTIN, a duplicate, or a document belonging to another company/period. |

### Book vs GSTR-2B

| Status | Meaning | Normal action |
| --- | --- | --- |
| **Matched** | Purchase found on both sides with the same taxable value and tax. | Spot-check, then Accept. |
| **Matched with difference** | Purchase found on both sides, but the value or tax differs. | Investigate. Accept if immaterial, otherwise correct the books/2B and Resolve. |
| **Missing in GSTR-2B** | GST purchase exists in your books but not in the 2B. | Check whether the supplier filed it, whether it belongs to another period, or whether the invoice details are wrong. |
| **Missing in books** | The 2B contains a purchase that is not in your books. | Check for an unrecorded purchase, a wrong GSTIN, a duplicate, or a document belonging to another company/period. |
| **AGG (n docs)** | Supplier-month aggregate, used when the book invoice number is missing or differs. | Check supplier GSTIN, document counts and totals before accepting. |

### GSTR-1 vs GSTR-3B

| Status | Meaning | Normal action |
| --- | --- | --- |
| **Matched** | The totals agree within tolerance. | Accept. |
| **Over reported in 3B** | GSTR-3B shows more than GSTR-1. | Check whether the summary includes items not in GSTR-1. |
| **Under reported in 3B** | GSTR-3B shows less than GSTR-1. | Check whether a section of GSTR-1 was left out of the summary. |
| **Not comparable** | The 3B row has no GSTR-1 baseline (for example ITC rows). | Review manually; no automatic comparison is possible. |

### Action status

| Action | Meaning |
| --- | --- |
| **Open** | Not yet reviewed. |
| **Accepted** | Reviewed and agreed. |
| **Ignored** | Reviewed and deliberately excluded. |
| **Resolved** | Corrected at source and closed. |

---

## 5. Exception playbook

### "Book Invoices is 0"
- Check the return period and book dates.
- Confirm invoices exist in Webtrans for that month.
- If the company GSTIN is entered, confirm it is correct, then refresh again.

### "Everything is Missing in GSTR-1"
- The most common cause is that **Our GSTIN** does not match the GSTIN in the
  GSTR-1 file. Check both.
- The second most common cause is importing the wrong month's file.
- Confirm the invoice numbers in the file are the same as in Webtrans. Leading
  spaces, slashes and leading zeros are normalised automatically, but a genuinely
  different invoice number will not match.

### "Everything is Missing in books"
- Wrong company or wrong period selected.
- The return belongs to a different GSTIN.
- Invoices were not entered in Webtrans before the refresh.

### "Everything is Missing in GSTR-2B" on purchases
- Check that **Refresh Purchase Extract** was run for the same dates.
- Confirm **Our GSTIN** matches the GSTIN in the GSTR-2B file.
- Confirm the supplier GSTIN in the purchase master is valid. A purchase with
  no supplier GSTIN cannot be matched to the 2B.
- Confirm the purchase has a GST/input-tax line. Non-GST expenses are not
  extracted.

### "Purchase Invoices (GST) is 0"
- Check the return period and book dates.
- Confirm GST-bearing purchase vouchers exist for that month.
- If the company GSTIN is entered, confirm it is correct, then refresh again.

### "There are many AGG rows"
- This is normal for the legacy FTCUAT book, where most supplier invoice
  numbers are stored in free-text remarks rather than a column.
- The row compares all unmatched documents for one supplier in the period.
- Read the supplier GSTIN, document counts, taxable value and tax before
  accepting.
- To get invoice-level matching, the purchase entry must capture the supplier
  bill number in a structured field.

### "Matched with difference" on many rows
- Check whether the book values include or exclude tax differently from the
  return.
- Check rate differences and rounding.
- If the difference is within your accepted tolerance, Accept; otherwise correct
  and Resolve.

### "Import failed" or "0 rows imported"
- Confirm the file is the JSON downloaded from the portal, not a PDF or Excel.
- Confirm the correct **Return Type** is selected.
- Open **Import History** and check the error count and message.
- If the same file was already imported, the system blocks a duplicate. Use a
  corrected file or the replace option if enabled by your administrator.

### "Import History shows PARTIAL"
- Some rows imported and some were skipped. The skipped rows are listed in the
  import error report. Correct the file or data and import again.

---

## 6. Worked example - October 2026 (demo database)

This is what a completed run looks like with the sample data:

1. Return Period: `October 2026`
2. Our GSTIN: `27AAXFN1477D1ZV`
3. Refresh Book Extract -> 15 book invoices, taxable `5,21,005.00`.
4. Import GSTR-1 -> 9 documents.
5. Run Book vs GSTR-1 -> 6 Matched, 1 Matched with difference, 8 Missing in
   GSTR-1, 2 Missing in books.
6. Import GSTR-3B -> 9 summary rows.
7. Run GSTR-1 vs 3B -> 1 Matched, 2 differences, remaining rows Not comparable.

A reviewer can use this to confirm they understand the flow before working on a
live period.

### Worked example - December 2025 (FTCUAT legacy database)

This is the legacy-data demonstration. The screen badge shows
`FTCUAT - LEGACY - FAST TRANSPORT CARRIER PVT LTD - 27AACCF8185G2ZC`.

1. Return Period: `December 2025` (the screen opens on the latest period with
   reconciliation data).
2. Our GSTIN: `27AACCF8185G2ZC` (filled from the company master).
3. Refresh Book Extract -> 1,076 sales invoices, taxable `1,29,42,583.28`.
4. Refresh Purchase Extract -> 154 GST-bearing purchases, taxable
   `15,89,398.89`. All 154 receive an invoice number from the remarks parser.
5. Import GSTR-2B -> 153 documents in the synthetic test file.
6. Run Book vs GSTR-2B -> 145 document matches, 5 supplier-period aggregate
   matches, 2 matches with difference, 3 missing in GSTR-2B, 2 missing in books.
7. The workbench shows 8 `AGG` rows. Five of them reconcile documents whose
   invoice numbers were deliberately changed; the other three represent the
   removed or unknown invoices.
8. Accept a row -> it becomes `ACCEPTED` / `MANUAL`, and re-running the match
   does not duplicate it.

The 2B file used here was generated from the FTCUAT purchases with deliberate
differences, because no real portal file was available. The flow and exception
handling are real; the data quality is not a substitute for a live 2B.

## 7. Do's and don'ts

**Do**
- Set the return period first.
- Refresh the book extract after any invoice change.
- Refresh the purchase extract after any purchase entry or supplier-GSTIN change.
- Work one status at a time.
- Accept only after reading both the book and portal columns.
- Check supplier GSTIN and document counts on `AGG` rows before accepting.
- Export a CSV before major corrections so you have a record.
- Use the remarks field when a decision needs an explanation.

**Don't**
- Don't change **Our GSTIN** halfway through a reconciliation without re-running
  the match.
- Don't assume a missing invoice is a portal problem - check the books first.
- Don't delete or edit reconciliation tables directly in SQL.
- Don't treat GSTR-3B as an invoice-level return; it is summary-only.
- Don't treat an `AGG` row as a single invoice; it is a supplier-period total.
- Don't expect non-GST expenses to appear in GSTR-2B.

---

## 8. Quick reference card

```
1. Reports > GST Reconciliation
2. Return Period = month being reconciled
3. Our GSTIN = GSTIN used on the return (if not in company master)
4. Refresh Book Extract
5. Import Returns > GSTR-1 > Import
6. Run Book vs GSTR-1
7. GSTR-1 Workbench: review Matched-with-difference, Missing in GSTR-1,
   Missing in books; Accept / Ignore / Resolve
8. Refresh Purchase Extract
9. Import Returns > GSTR-2B > Import
10. Run Book vs GSTR-2B
11. GSTR-2B ITC: review Matched-with-difference, Missing in GSTR-2B,
    Missing in books and AGG rows; Accept / Ignore / Resolve
12. Import Returns > GSTR-3B > Import
13. Run GSTR-1 vs 3B
14. GSTR-3B Control: review totals
15. Export CSV and sign off
```
