# GST Reconciliation — Restructured Product Specification

**Status:** Starting point for implementation  
**Scope:** Indian GST reconciliation inside Webtrans. No portal filing. GST portal APIs are a later phase.  
**Goal:** Remove Excel as the place where reconciliation is actually performed. Excel may remain an input and a final report format.

---

## 1. The product in one sentence

A CA should be able to open one workspace, import the books and GST return files, match them, review every exception, record a reason, get approval, lock the month, and produce a complete working paper — without maintaining a parallel reconciliation spreadsheet.

---

## 2. What we keep and what we change

### Keep

- The existing reconciliation tables and automatic matching engine.
- The existing GSTR-1, GSTR-2B and GSTR-3B parsers.
- The existing Webtrans login, company, menu and API pattern.
- The existing dashboards and match statuses as a starting point.
- The rule that only new `TBL_RECON_*` objects may be written.

### Change

- Imports become versioned and correctable.
- The screen becomes a workflow, not five disconnected tabs.
- Every exception gets a proper reason, owner, status and history.
- Manual matching becomes possible.
- Purchase reconciliation becomes available for MIGRATED clients through book import.
- 3B gets a proper entry path and full table visibility.
- Reports and period close happen inside the app.

**Recommended approach:** restructure around the current engine. Do not rebuild the matching engine from zero unless the product is being separated into a new multi-client platform.

---

## 3. Who uses it

| Role | What they do |
| --- | --- |
| **Preparer** | Imports files, runs matches, investigates exceptions, adds notes, assigns items, prepares the draft. |
| **Reviewer / CA** | Reviews exceptions, accepts or rejects decisions, checks the 3B working, approves the period. |
| **Partner / Admin** | Reopens locked periods, changes settings, manages users, exports final reports. |
| **Read-only user** | Can view the reconciliation but cannot change imports, matches or decisions. |

---

## 4. Navigation

Use one main route, `GstReconciliation`, with a left-side workflow rail. The user should always know where they are and what remains.

1. **Overview**
2. **Imports**
3. **Sales — GSTR-1**
4. **Purchase — GSTR-2B**
5. **3B Working**
6. **Vendors**
7. **Reports**
8. **Close & Audit**
9. **Settings** — admin only

Persistent header:

- company,
- GSTIN selector,
- return period,
- period status (`Draft / In review / Approved / Locked`),
- last refreshed time,
- primary next action.

Example primary next action: `Import GSTR-1`, `Run match`, `Review 14 exceptions`, `Approve period`.

---

## 5. Page-by-page specification

### 5.1 Overview

**Purpose:** tell the CA what is ready, what is missing and what to do next.

**Show**

- Period status.
- Readiness checklist:
  - sales book refreshed,
  - GSTR-1 imported,
  - GSTR-1 match run,
  - purchase book ready,
  - GSTR-2B imported,
  - 2B match run,
  - GSTR-3B loaded,
  - 3B controls run,
  - all exceptions reviewed.
- Summary cards:
  - book invoices and taxable value,
  - GSTR-1 documents and taxable value,
  - matched, difference, missing,
  - B2C/nil aggregate,
  - purchase and 2B counts,
  - ITC matched/short/excess.
- Exception buckets with counts and values.
- Open items assigned to the current user.
- A single **Next action** button.

**Rules**

- Every card is clickable and opens the relevant filtered page.
- A red or amber state must explain exactly what is missing.
- Do not show a green “complete” state while open exceptions or unimported files remain.

**Acceptance**

- A new user can tell within ten seconds whether the month is ready to review.
- No dead-end dashboard cards.

---

### 5.2 Imports

**Purpose:** make file import trustworthy.

**Import screen**

- Source type: GSTR-1, GSTR-2B, GSTR-3B, Sales book, Purchase book.
- File or manual-entry option.
- For GSTR-3B:
  - portal JSON,
  - rows JSON,
  - manual entry form.
- For books:
  - Excel/CSV upload,
  - column mapping,
  - preview.

**Before saving, show a preview**

- GSTIN found in the file.
- Return period found in the file.
- Document count.
- Taxable value and tax totals.
- First few rows.
- Warnings if the file GSTIN or period does not match the selected company/period.
- A clear **Cancel** option.

The user must confirm the preview before data is written.

**After saving, show**

- Import id.
- File name and hash.
- Status: imported / partial / failed.
- Total, success and error row counts.
- Row-level error list with row number and reason.
- Active version indicator.
- Actions:
  - view data,
  - download error file,
  - replace with a corrected file,
  - delete this import,
  - activate an older version.

**Version rules**

- A corrected return creates a new version.
- Only one version per company/GSTIN/source/period is active.
- Older versions remain available for history but do not affect matches.
- Deleting an import must remove its documents from the active match and update counts.
- Re-importing the same file should be blocked or clearly flagged.

**Acceptance**

- Importing a wrong period is caught before commit.
- A wrong import can be removed without database help.
- A corrected return does not create duplicate documents.
- Error rows can be identified and corrected.

---

### 5.3 Sales — GSTR-1

**Purpose:** reconcile the sales books with GSTR-1 and resolve every exception.

**Top bar**

- Return period.
- Book from/to dates.
- Our GSTIN.
- Refresh book extract.
- Run match.
- Match status filter.
- Action status filter.
- Search.
- Export full result.
- Bulk action menu.

**Buckets**

- Exact match.
- Probable match — needs confirmation.
- Value difference.
- Date difference.
- Missing in GSTR-1.
- Missing in books.
- B2C / nil aggregate.
- Duplicate or suspect.
- Manual group.
- Reviewed / accepted / ignored / resolved.

Each bucket shows count and total value.

**Grid**

- Book document number, date, party, GSTIN, taxable, tax.
- Portal document number, date, party, GSTIN, taxable, tax.
- Difference value and tax.
- Match type.
- Reason.
- Current action.
- Assigned to.
- Last note.
- Attachment indicator.

**Row detail panel**

When a row is selected, open a side panel with:

- full book details,
- full portal details,
- match key explanation,
- tolerance explanation,
- related documents,
- notes,
- attachments,
- action history.

**Manual match**

The CA can:

- select an unmatched book row,
- search portal candidates by GSTIN, invoice number, date and amount,
- see a ranked candidate list with the reason for each suggestion,
- link one book row to one portal row,
- unlink a manual match,
- mark a pair as “not a match”.

Start with one-to-one linking. Split/merge and one-to-many grouping are Phase 2.

**Actions**

- Accept.
- Reject / ignore.
- Mark waiting on client.
- Mark resolved.
- Reopen.
- Assign to user.
- Add note.
- Attach evidence.
- Bulk apply to selected rows.

**B2C / nil**

- Show a separate summary panel for portal B2C/nil data.
- Explain that this is aggregate and not invoice-matched.
- Allow the CA to mark the aggregate as reviewed.
- Do not include B2C/nil in the normal missing-in-books list.
- If the books contain B2C invoices, show a warning and a link to the relevant book rows.

**Acceptance**

- Every exception can be understood without leaving the screen.
- A false automatic match can be unlinked.
- A correct manual match can be created.
- Every action has a reason and an audit entry.
- The export contains the full filtered population, not one page.

---

### 5.4 Purchase — GSTR-2B

**Purpose:** reconcile GST-bearing purchases with GSTR-2B and manage ITC risk.

Reuse the sales workbench pattern, with these differences:

- Supplier GSTIN and supplier name are primary columns.
- Show document counts for aggregate rows.
- Show 2B available, reversed and ineligible indicators.
- Provide a **Vendor view** toggle.
- Show a separate **Other ITC** panel for 2B summary items that are not invoices:
  - ISD credit,
  - imports,
  - SEZ imports,
  - reversals,
  - other summary credits.
- On MIGRATED, allow purchase book import from Excel/CSV instead of disabling the whole purchase process.

**Aggregate rows**

- Clearly label them as supplier-period totals.
- Show book document count and 2B document count.
- Allow the CA to expand and see the underlying unmatched documents.
- Allow the CA to break an aggregate into individual matches if needed.

**ITC actions**

For each purchase document or group, the CA can set:

- ITC available,
- ITC pending,
- ITC reversed,
- ITC ineligible,
- claim amount,
- claim period.

These are working-paper actions, not portal filing.

**Acceptance**

- A MIGRATED client can still complete purchase reconciliation.
- An aggregate match is never presented as invoice-level proof.
- The CA can see exactly which documents make up an aggregate.
- Other ITC items are visible separately and do not silently distort invoice matching.

---

### 5.5 3B Working

**Purpose:** bring GSTR-3B into the workspace and compare it at the right level.

**Three sections**

1. **Load 3B**
   - portal JSON,
   - rows JSON,
   - manual entry form.
   - Preview before commit.
   - Show table, description, taxable, IGST, CGST, SGST, cess.

2. **3B controls**
   - GSTR-1 vs 3B.
   - GSTR-2B vs 3B ITC.
   - Compare only tables with a clear baseline.
   - Mark other tables `Manual review required`, not `Matched`.
   - Show the full imported 3B table list.
   - Allow notes and a manual “reviewed” status for non-comparable tables.

3. **ITC working**
   - 2B available vs 3B 4A.
   - 2B reversed vs 3B 4B.
   - 2B ineligible vs 3B 4D.
   - Claim amount and claim period.
   - Short/excess/ineligible explanations.
   - Export the ITC working paper.

**Manual entry form**

A simple table where the user can enter:

- table number,
- description,
- taxable value,
- IGST,
- CGST,
- SGST,
- cess,
- ITC available,
- ITC reversed,
- ITC net.

The form must validate totals and flag missing required tables before saving.

**Acceptance**

- A 3B PDF no longer blocks the process.
- 4D is loaded and compared.
- The CA can see which 3B tables were compared and which need manual review.
- The control grid is not falsely presented as a full 3B review.

---

### 5.6 Vendors

**Purpose:** turn purchase exceptions into follow-up work.

**Vendor list**

- Supplier name and GSTIN.
- Invoice count and value missing in 2B.
- Invoice count and value missing in books.
- ITC at risk.
- Last follow-up date.
- Follow-up status: not started, contacted, waiting, resolved.
- Assigned to.
- Risk level: high, medium, low.

**Vendor detail**

- List of missing invoices.
- Contact details.
- Email/reminder template.
- Notes and attachments.
- History of communication and status changes.
- Option to export a vendor follow-up report.

**Acceptance**

- The CA can produce a supplier-wise follow-up list without Excel.
- Every follow-up has an owner and a status.
- A vendor’s open items can be seen in one place.

---

### 5.7 Reports

**Purpose:** remove the need to build reconciliation reports in Excel.

**Standard reports**

- Period reconciliation summary.
- Sales exception report.
- Purchase exception report.
- Vendor follow-up report.
- ITC working paper.
- 3B control report.
- Import history and error report.
- Decision and audit report.

**Export rules**

- Export the full filtered population, not the current page.
- Support Excel and PDF.
- Large exports run in the background and notify the user when ready.
- The report must include filters applied, generated by, generated on and period status.

**Acceptance**

- A CA can attach the exported report to the audit file without rebuilding it in Excel.
- No report silently truncates at 100 rows.

---

### 5.8 Close & Audit

**Purpose:** replace the external sign-off spreadsheet.

**Period status**

- Draft.
- In review.
- Approved.
- Locked.

**Close checklist**

- all imports active and validated,
- all matches run,
- no open high-risk exceptions,
- all exceptions have a reason or a documented pending status,
- 3B reviewed,
- reviewer approval.

**Actions**

- Submit for review.
- Approve.
- Lock.
- Reopen with reason.

**Audit timeline**

- import created / replaced / deleted,
- match run,
- manual match / unlink,
- decision changed,
- note added,
- attachment added,
- period status changed.

**Acceptance**

- A locked period cannot be changed without a reopen.
- The reviewer can see who did what and when.
- The final status is visible on the Overview page.

---

### 5.9 Settings

**Purpose:** make the matching rules visible and controllable, without database changes.

**Settings**

- Date tolerance.
- Absolute amount tolerance.
- Percentage amount tolerance.
- Allow fuzzy invoice matching.
- Allow aggregate matching.
- Invoice-number cleanup rules.
- Default reason codes.
- ITC claim defaults.
- User assignments.
- Period lock permissions.

**Preview**

Before saving, show how many current matches would change under the new settings.

**Acceptance**

- The CA or admin can tune matching without a developer.
- Changes are versioned and auditable.
- A settings change does not silently rewrite past decisions.

---

## 6. Exception model

Every exception should have one clear state.

| State | Meaning |
| --- | --- |
| Open | Not yet reviewed |
| In review | Someone is working on it |
| Waiting on client | Query sent, response pending |
| Accepted | Difference understood and accepted |
| Rejected | Difference is not valid or needs correction |
| Resolved | Corrected or otherwise closed |
| Reopened | Previously closed, now under review again |

Every state change needs:

- user,
- date/time,
- reason code,
- free-text note where needed,
- optional attachment.

---

## 7. Matching buckets

Use plain business names on screen.

| Bucket | Meaning |
| --- | --- |
| Exact match | Key and values agree |
| Probable match | Same invoice written differently; needs confirmation |
| Value difference | Same document, different amount/tax |
| Date difference | Same document, date outside tolerance |
| Missing in GSTR-1 / 2B | In books, not in the portal file |
| Missing in books | In portal file, not in books |
| Matched in a later period | Supplier filed late; link to the original book month |
| B2C / nil aggregate | Summary-only data, not invoice-level |
| Duplicate or suspect | Possible duplicate import or repeated document |
| Manual group | CA-created group for items that do not fit standard buckets |
| ITC pending / reversed / ineligible | Purchase-side ITC status |

---

## 8. Data changes required

All changes are additive to the new reconciliation area. No business tables are modified.

### Import

Add to `TBL_RECON_IMPORT`:

- version number,
- active flag,
- deleted flag and deletion audit,
- original import id for a replacement,
- amendment/revised-return flag,
- source file type,
- validation summary.

Add:

- `TBL_RECON_IMPORT_ERROR` for row-level errors.

### Match

Add to `TBL_RECON_GST_MATCH`:

- CA reason code,
- CA note,
- assignment,
- due date,
- review state,
- last action by/on,
- manual-match flag.

Add:

- `TBL_RECON_GST_MATCH_LINK` for manual links and groups.

### Evidence

Add:

- `TBL_RECON_ATTACHMENT` with entity type, entity id, file details and uploader.

### Period

Add:

- `TBL_RECON_PERIOD` with company, GSTIN, period, status, prepared by, reviewed by, locked by/on, reopen reason.

### Vendor

Add:

- `TBL_RECON_VENDOR_FOLLOWUP` with supplier GSTIN, status, owner, contact, last contact date and notes.

### Other ITC

Add:

- `TBL_RECON_GST_OTHER_ITC` for ISD, imports, SEZ and summary-only items that cannot be invoice-matched.

### ITC claim working

Add:

- `TBL_RECON_GST_CLAIM` with document/match reference, claim amount, claim period, claim status and note.

### 3B

Extend the 3B summary model only as needed for manual and full-table entry. Keep the existing table.

---

## 9. What the first build slice should contain

This is the smallest slice that proves the new direction.

1. **Import preview and validation**
   - Show GSTIN, period, counts and totals before commit.
   - Warn on company/period mismatch.

2. **Import versions and correction**
   - Version number.
   - One active version.
   - Replace and delete actions.
   - No duplicate documents after replacement.

3. **Manual match and unlink**
   - One-to-one link from a book row to a portal row.
   - Candidate search.
   - Audit entry.

4. **Reason, note and reopen**
   - Reason code.
   - Free-text note.
   - Reopen action.
   - History visible.

5. **Full export**
   - Export the full filtered result, not one page.

6. **3B manual entry and 4D**
   - Simple manual form.
   - Rows JSON.
   - Portal JSON.
   - 4D included.

7. **Simple period status**
   - Draft, In review, Approved, Locked.
   - Reopen with reason.

This slice removes the biggest reasons for keeping a parallel Excel sheet.

---

## 10. Later phases

### Phase 2 — Complete the CA workspace

- Vendor follow-up screen.
- Attachments.
- User assignment.
- Rule settings screen.
- Purchase book import for MIGRATED.
- Other ITC panel.
- Full reports and background exports.
- Better duplicate detection.

### Phase 3 — Advanced reconciliation

- Late invoice and multi-month rollover.
- Amendment and revised-return history.
- Manual grouping and one-to-many matching.
- Partial ITC claims.
- Advanced vendor risk.
- PDF table extraction with human review.

### Phase 4 — Portal integration

- Direct download of GSTR-1, 2B and 3B.
- Optional 3B working preparation.
- Filing remains outside until a proper government connection is approved.

---

## 11. Difficult items and the practical answer

| Difficult item | Practical answer |
| --- | --- |
| GSTR-3B PDF | Manual entry form first. Add assisted PDF extraction later with mandatory review. |
| Government portal APIs | Keep file upload now. Add a connector later as a separate integration. |
| 2B summary / ISD / imports | Separate “Other ITC” panel; reconcile at total level. |
| Amendments | Versioned imports; one active version; show the delta. |
| Late invoices | “Matched in later period” bucket and carry-forward search. |
| Manual matching | Start with one-to-one linking and candidate search. |
| Partial ITC claims | Claim amount and claim period fields; working paper only. |
| B2C / nil | Separate aggregate bucket; do not force invoice matching. |
| Full 3B review | Load all tables, compare only supported ones, mark the rest manual. |
| MIGRATED purchase | Excel/CSV purchase book import as the first alternative. |
| Multi-GSTIN | GSTIN selector and separate data per registration. |
| Large exports | Background export jobs, not browser-only files. |
| Approval and lock | Simple period status with reopen reason. |
| Duplicate imports | Active version plus delete/replace and cleanup tool. |

---

## 12. Definition of done

The restructured feature is working when a CA can say:

- “I imported the files and the system warned me about a wrong period.”
- “I corrected a wrong import without calling IT.”
- “I linked an invoice manually and the system kept the reason.”
- “I exported the full exception list, not one page.”
- “I reviewed the 3B without typing figures into a separate spreadsheet.”
- “I know which vendor to follow up with and how much ITC is at risk.”
- “My reviewer approved the month and locked it.”
- “I did not maintain a reconciliation Excel file.”

That is the target.

---

## 13. Decisions taken for this specification

To keep the build moving:

- Keep one main route and split the screen into sub-pages.
- Keep the current matching engine for Phase 1.
- Add manual matching in Phase 1.
- Add period status and lock in Phase 1.
- Use Excel as an import and export format, not as the working engine.
- Do not claim portal filing or direct GST API access in this phase.
- Do not modify existing business tables.
