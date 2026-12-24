# GST Reconciliation — Phase 1 Implementation Backlog

**Purpose:** Turn the restructured product specification into a build sequence.  
**Scope:** Phase 1 only. No portal APIs, no filing, no PDF automation, no changes to existing business tables.

Phase 1 must prove that a CA can work without a parallel reconciliation Excel sheet.

---

## Implementation status

Implemented and smoke-tested end to end against the reconciliation test database:

- [x] Product specification and page map.
- [x] Phase 1 backlog and build order.
- [x] Import preview backend action (`previewGstReconFile`).
- [x] Import preview screen with detected GSTIN/period, counts, totals, warnings, parse errors and the first ten rows.
- [x] Confirm-import guard: the file, source type, period and GSTIN must still match the preview.
- [x] Import versioning, replace and delete (soft delete keeps the import row as history).
- [x] Row-level import error table (`TBL_RECON_IMPORT_ERROR`) with a View Errors screen.
- [x] Manual match candidate search, link and unlink (`manual_origin` restores the original bucket).
- [x] Reasons, notes, review, waiting-on-client and reopen with timestamps.
- [x] Full filtered export from the server (not just the visible page).
- [x] GSTR-3B manual entry including 4D (`itc_inelg`), plus portal/rows JSON.
- [x] Period status and lock (DRAFT / IN_REVIEW / APPROVED / LOCKED) with reopen reason.
- [x] Vendor follow-up summary and header (status, owner, last contact, note).
- [x] Purchase register CSV upload for MIGRATED so Books vs GSTR-2B works without Excel.
- [x] Rules-based AI exception agent for GST (invoice number, date, amount, missing, duplicate, GSTIN, RCM, ineligible ITC and 3B/ITC control summaries) with recommended action, detail, confidence and suggested candidate. Runs automatically after a match and from the AI Exceptions page.
- [x] Rules-based AI exception agent for TDS (missing credit, short/excess credit, duplicate, quarter/period, PAN/TAN, section, gross and receipt-ledger gap) with recommended action and detail.
- [x] GST and TDS screens split into route-based pages (Overview, Imports, Sales/Receivable, Purchase/Receipt-vs-Ledger, 3B, AI Exceptions, Vendors, Period Close, History) instead of one dense tabbed screen.
- [x] Migration `TBL_RECON_AI_EXCEPTIONS.sql` (applied to WEBTRANS_FTCUAT).

- [x] Phase 1 UX polish within existing screens and FlowContexts: plain-language labels, colour badges, default key columns + show-all toggle, clickable overview/checklist/next-action, data freshness + stale warnings, data-quality counts, exception type chips, right-side detail panel inside the existing component, contextual next-step buttons, purchase CSV template download, provided TDS statement missing fields and high-signal empty states.
- [x] GST API provider seam (`IGstApiProvider`, `GstApiProviderRegistry`, `NotConfiguredGstApiProvider`, `ProviderStatus` in page data, `fetchGstReconApiStatement` FlowContext) so an approved GSP/ASP can be plugged in later without changing reconciliation code. No provider endpoint or filing capability is invented or enabled yet.

Remaining (post-Phase-1 polish, not blockers):

- [ ] Overview page with a readiness checklist and clickable summary cards.
- [ ] Column-mapping preview for purchase register uploads (currently fixed CSV header names).
- [ ] Richer workbench filters (GSTIN, document number, value range, date range).
- [ ] Bulk manual match and bulk decisions across pages.
- [ ] Vendor follow-up reporting/export.
- [ ] Import validation rules beyond parser warnings.

---

## 1. Phase 1 outcome

At the end of Phase 1, the CA can:

1. Import a file with a preview and a GSTIN/period warning.
2. Correct or delete a bad import without creating duplicates.
3. See row-level import errors.
4. Manually link or unlink a book document and a portal document.
5. Add a real reason and note to an exception.
6. Reopen a closed exception.
7. Export the full filtered result, not one page.
8. Enter GSTR-3B manually or by JSON, including 4D.
9. Move the period through draft, review, approved and locked.

---

## 2. Build order

Do not build everything at once. Deliver in vertical slices.

### Slice 1 — Trustworthy imports

**Why first:** duplicates and wrong files make every later number unreliable.

**Database**

- Add import version fields:
  - version number,
  - active flag,
  - deleted flag,
  - replaced import id,
  - amendment flag.
- Add `TBL_RECON_IMPORT_ERROR` for row-level errors.
- Add a unique active-version rule per company/GSTIN/source/period.
- Keep existing imports readable.

**Backend**

- Add `previewGstReconImport`.
  - Parse the file without writing.
  - Return GSTIN, period, counts, totals, first rows and warnings.
- Add `commitGstReconImport`.
  - Write the import and documents only after preview confirmation.
- Add `deleteGstReconImport`.
  - Soft-delete the batch, deactivate its documents, clear affected matches.
- Add `activateGstReconImport`.
  - Activate one version and deactivate the previous one.
- Add `getGstReconImportErrors`.
  - Return row number, field, raw value and error message.

**Frontend**

- Import screen with:
  - choose source,
  - choose file or manual entry,
  - preview panel,
  - warning panel,
  - confirm/cancel.
- Import history with:
  - version,
  - active marker,
  - error count,
  - view errors,
  - replace,
  - delete,
  - activate.

**Acceptance**

- Importing a GSTR-1 file for another period shows a warning before commit.
- A corrected file creates version 2; version 2 becomes active; version 1 no longer affects matches.
- Deleting version 2 removes its documents from the match and restores the previous active version if one exists.
- Re-importing the same hash is blocked or clearly flagged.

---

### Slice 2 — Real reasons, notes and full export

**Why second:** without reasons, the CA still needs Excel. Without full export, the working paper is incomplete.

**Database**

- Add to `TBL_RECON_GST_MATCH`:
  - reason code,
  - internal note,
  - reviewed by/on,
  - reopened by/on,
  - reopen reason.
- Extend the audit entry so old and new values are readable.

**Backend**

- Extend decision save to accept:
  - action,
  - reason code,
  - note,
  - reopen flag.
- Add a note history action.
- Add a full-filtered export action for the sales and purchase workbenches.
- Add a full-filtered export for 3B controls.

**Frontend**

- Row detail panel with:
  - action,
  - reason,
  - note,
  - history.
- Reopen button for closed rows.
- Export button that exports all filtered rows.
- Export progress/notification for large results.

**Acceptance**

- A closed row can be reopened with a reason.
- The row detail shows who changed what and when.
- Export contains every filtered row, not just the visible page.
- A reviewer can understand an exception without opening a separate Excel sheet.

---

### Slice 3 — Manual matching

**Why third:** automatic matching will never cover every real-world invoice. The CA must be able to correct it.

**Database**

- Add `TBL_RECON_GST_MATCH_LINK`.
- Support one book row linked to one portal row in Phase 1.
- Store:
  - match id,
  - book row id,
  - portal row id,
  - linked by/on,
  - unlink reason.

**Backend**

- `getGstReconMatchCandidates`:
  - search portal rows by GSTIN, invoice number, date and amount.
  - return a ranked list with the reason for each suggestion.
- `saveGstReconManualMatch`:
  - create a manual link.
  - mark the automatic rows as superseded.
- `removeGstReconManualMatch`:
  - unlink and return the rows to the unmatched buckets.
- Preserve manual links when a match is re-run.

**Frontend**

- Side-by-side unmatched panels:
  - book side,
  - portal side.
- Candidate search drawer.
- Link and unlink actions.
- Clear warning that a manual match is a CA decision, not an automatic match.

**Acceptance**

- A CA can link an unmatched book invoice to the correct portal invoice.
- A wrong automatic match can be unlinked.
- Manual links survive a re-run.
- Every link and unlink is audited.

---

### Slice 4 — 3B entry and 4D

**Why fourth:** the current 3B path is the biggest hard block for a real CA month.

**Database**

- Reuse the existing 3B summary table.
- Add an entry-source field:
  - portal JSON,
  - rows JSON,
  - manual entry.

**Backend**

- Extend the 3B parser to accept 4D from a rows file.
- Add validation:
  - required tables,
  - duplicate table rows,
  - totals.
- Add a manual 3B save action.
- Add a delete/replace path for the active 3B version.

**Frontend**

- 3B load screen with three options:
  - portal JSON,
  - rows JSON,
  - manual form.
- Manual form with table, description, taxable, IGST, CGST, SGST, cess.
- Validation summary before save.
- Full imported 3B grid.
- Clear `Manual review required` state for tables not compared.
- ITC working panel with 4A/4B/4D.

**Acceptance**

- A CA can load a 3B without a PDF.
- 4D is imported and compared.
- A missing 4D row is clearly flagged.
- The 3B summary can be replaced without duplicating rows.

---

### Slice 5 — Overview and period close

**Why fifth:** after the data and review are usable, the month needs a proper close.

**Database**

- Add `TBL_RECON_PERIOD`:
  - company,
  - GSTIN,
  - period,
  - status,
  - prepared by/on,
  - reviewed by/on,
  - locked by/on,
  - reopen reason.

**Backend**

- Get period status.
- Submit for review.
- Approve.
- Lock.
- Reopen with reason.

**Frontend**

- New Overview page:
  - readiness checklist,
  - clickable summary cards,
  - open items,
  - next action.
- Close panel:
  - checklist,
  - approve/lock,
  - reopen.
- Status badge in the header.

**Acceptance**

- A locked period cannot be edited without a reopen.
- The reviewer can see the prepared and reviewed status.
- The overview explains exactly what remains.

---

### Slice 6 — Purchase import for MIGRATED

**Why sixth:** without this, MIGRATED clients still need Excel for the purchase side.

**Backend**

- Add purchase book import from Excel/CSV.
- Provide a standard template.
- Preview columns and totals before commit.
- Map columns to the existing book document fields.
- Reuse the same import version and delete rules.

**Frontend**

- Purchase import screen.
- Column mapping preview.
- Validation errors.
- Import history.

**Acceptance**

- A MIGRATED client can run Books vs GSTR-2B using an imported purchase register.
- The purchase import follows the same version and delete rules as portal files.
- The import does not write to the purchase transaction tables.

---

## 3. First code cut

The first code cut should be **Slice 1 only**:

1. Add the new import fields and error table.
2. Add preview, commit, delete and activate actions.
3. Add the import preview and history screens.
4. Keep the current workbench running against the active import.
5. Add tests for wrong period, wrong GSTIN, duplicate file and replacement.

Do not start manual matching or the UI redesign until Slice 1 is stable.

---

## 4. Existing files likely to change

### SQL

- `05-SqlScripts/03-Migration/Reconciliation/TBL_RECON_GST.sql`
  - Prefer a new additive migration file for Phase 1 rather than editing the base script in place.
- Matching procedures only where they need to respect the active import.

### Backend

- `04-DevProjects/LogisticsCoreApi/DataServices/Reconciliation/GstReconciliationDataAccess.cs`
- `04-DevProjects/LogisticsCoreApi/DataServices/Reconciliation/GstReconciliationDataService.cs`
- `04-DevProjects/LogisticsCoreApi/DataServices/Reconciliation/ReconParsers/GstReturnParsers.cs`
- New request/response models for preview, errors, versions and manual match.

### Frontend

Current single feature:

- `03-Angular-Projects/webtrans-angular/src/app/domain/reconciliation/gst-reconciliation/gst-reconciliation.component.ts`
- `.html`
- `.css`

Recommended split:

- `gst-reconciliation-shell` — header, period, navigation, status.
- `gst-recon-overview` — readiness and cards.
- `gst-recon-imports` — preview, history, errors.
- `gst-recon-sales` — sales workbench.
- `gst-recon-purchase` — purchase workbench and vendor view.
- `gst-recon-3b` — 3B input, controls, ITC.
- `gst-recon-close` — status and audit.
- shared services for API calls, formatting and grid state.

Keep the existing `RestApiService`, NgModule and dispatcher pattern.

---

## 5. What not to do

- Do not rebuild the matching engine in Phase 1.
- Do not add portal APIs in Phase 1.
- Do not attempt automatic PDF extraction in Phase 1.
- Do not build a spreadsheet inside the app.
- Do not allow hard deletes without audit.
- Do not edit business transaction tables.
- Do not promise “100% no Excel”; promise “no Excel as the reconciliation workspace”.

---

## 6. Definition of done for Phase 1

A CA can complete one month for a supported client using only Webtrans for:

- imports,
- matching,
- manual corrections,
- reasons and notes,
- 3B entry and control,
- full export,
- approval and lock.

Excel is used only to receive client data or to share the final report.
