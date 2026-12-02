# JAILAXMI - CN number series (Angular / Ionic save)

## Problem

`lgt_sp_getSeriesNumber_LR` and the legacy `jwf_sp_lr_postInsertLrEntry` were
using the same table (`tbl_num_sch_forlr`) but **not the same counter
convention**:

| | legacy `jwf_sp_lr_postInsertLrEntry` (scheme 1) | old `lgt_sp_GetSeriesNumber_LR` |
|---|---|---|
| year | latest `TBL_FIN_YEAR` | current calendar year |
| number used | `cntr` | `cntr + 1` |
| stored after save | `cntr + 1` | `cntr + 1` |
| counter read | `UPDLOCK` | `NOLOCK` |

So after an Angular save (which stored 8 after using 8) the next legacy save
tried 8 again, and after a legacy save Angular skipped a number. On top of
that, the unlocked read let two saves take the same number. `lr_id` has a
unique index (`LR_ID`), so the second save failed.

The live data shows both conventions mixed:

| branch | counter | last LR | next with legacy rule |
|---|---|---|---|
| 103 AHEMDABAD | 994 | 2610300993 | 994 |
| BGM BELGAUM | 8 | 26BGM00008 | **26BGM00008 is used -> 26BGM00009** |
| BNG BANGALORE | 2 | 26BNG00002 | **26BNG00002 is used -> 26BNG00003** |
| VIJ Vijapur | 2 | 26VIJ00002 | **26VIJ00002 is used -> 26VIJ00003** |
| HBL HUBLI | 4 | 26HBL00003 | 26HBL00004 |
| ACB ASLALI CB | 1 | (none) | 26ACB00001 |

## Fix

`01_lgt_sp_GetSeriesNumber_LR.sql`

Reproduces `jwf_sp_lr_postInsertLrEntry` scheme 1 exactly:

* counter row `tbl_num_sch_forlr` (`src_tbl_id = 20`, `des_tbl_id = 12`,
  `rel_nm = 'lr_frm2branch'`, `des_row_id = branch`);
* year = latest `TBL_FIN_YEAR` (`26`);
* number = `YY + branch_id + zero padding to SERIES_LENGTH`
  (`26BGM00009`);
* uses `cntr` as the number and stores `cntr + 1`;
* missing row is created with `sp_CreateRowID 1, 66`, `cntr = 1`;
* reads/locks the row with `UPDLOCK, HOLDLOCK` (the caller is inside the ORM
  save transaction, so the lock is held until commit);
* if the candidate already exists in `tbl_lr_head` it advances the counter and
  tries again, so an old mixed counter cannot fail the unique index.

`02_lgt_sp_postSaveLrEntity.sql`

The client's live post-save body, with only these changes:

* manual CN: `@sIsManualCN` is used and the typed number is read from the
  saved `tbl_lr_head` row (`JSON_VALUE($.LrHead...)` was always NULL because
  the serialized property is `lrHead`);
* manual CN: a duplicate typed number is refused with a readable message;
* numbering branch falls back to `@nLoginBranchRowId` when
  `lr_created_at2branch` is NULL;
* indent / `TBL_INDENT_HEAD_EXT` logic is unchanged.

`jwf_sp_lr_postInsertLrEntry` itself is **not changed**. The generator above now
follows its convention, so both apps consume one series.

`04_sync_counters.sql`

The legacy procedure uses the counter value as the number and does **not** skip
a number that already exists. The counter therefore has to point at the first
unused number, not at the last used one. After the old Angular generator left
VIJ / BGM / BNG counters on used numbers, the legacy jwf page failed with:

```text
Violation of UNIQUE KEY constraint 'LR_ID'. Cannot insert duplicate key in
object 'dbo.TBL_LR_HEAD'. The duplicate key value is (26VIJ00002).
```

This script walks every branch's counter forward until it is the first unused
number (`VIJ 2 -> 3`, `BGM 8 -> 9`, `BNG 2 -> 3`). It is idempotent and does
not consume a number. It should be re-run if a counter is ever restored from an
old backup.

## Applied

Applied to `WEBTRANS_JAILAXMIANGULAR` on 2026-12-02. The previous live
definitions are kept in `_before/` for rollback.

To re-run on another copy of this database:

```bat
sqlcmd -S 103.117.50.171,1044 -U rcpluattrans -P "..." -d WEBTRANS_JAILAXMIANGULAR -I -i 01_lgt_sp_GetSeriesNumber_LR.sql
sqlcmd -S 103.117.50.171,1044 -U rcpluattrans -P "..." -d WEBTRANS_JAILAXMIANGULAR -I -i 02_lgt_sp_postSaveLrEntity.sql
sqlcmd -S 103.117.50.171,1044 -U rcpluattrans -P "..." -d WEBTRANS_JAILAXMIANGULAR -I -i 04_sync_counters.sql
sqlcmd -S 103.117.50.171,1044 -U rcpluattrans -P "..." -d WEBTRANS_JAILAXMIANGULAR -I -i 03_verify.sql
```

`03_verify.sql` calls the generator for every branch inside a transaction and
**rolls back**, so it does not consume numbers.

## Tested

On `WEBTRANS_JAILAXMIANGULAR` (compatibility 130), all in rolled-back
transactions:

* the generator returned `2610300994`, `26VIJ00003`, `26BGM00009`,
  `26BNG00003`, `26HBL00004`, `26ACB00001` (duplicates skipped, counters
  advanced as the legacy procedure does);
* a full `lgt_sp_postSaveLrEntity` auto save on BGM produced `26BGM00009` and
  left the counter at 10;
* a full manual save kept the typed number `TMP-MANUAL-1` and did not touch
  the counter;
* after `04_sync_counters.sql` the legacy candidate for every branch is free:
  `2610300994`, `26VIJ00003`, `26BGM00009`, `26BNG00003`, `26HBL00004`,
  `26ACB00001`.

The test rows and counter changes from the test transactions were rolled back.
The only committed counter change is the reconciliation done by
`04_sync_counters.sql`.
