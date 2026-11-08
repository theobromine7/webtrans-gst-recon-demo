# Insert_LR_SP (legacy web JWF LR save) - row ids from the shared sequences (2026-10-27)

CTS is not changed. For SWAYAMBHUUAT, A3UAT, ONKARTEST and NCCGROUPTEST the Angular / Ionic ORM numbers
new LR heads and details from `seq_lr_head` / `seq_lr_det`, while `Insert_LR_SP` took them from
`tbl_rowids` offsets (tbl_id 20 / 25). Two counters for one table can hand out the same row_id.

| DB | seq_lr_head now | legacy next LR head (2^28 + offset 20) | risk before this change |
|---|---|---|---|
| SWAYAMBHUUAT | 368,435,460 | 268,793,416 | none yet: the sequences start in their own block at 2^28 + 100M |
| A3UAT | 368,435,460 | 268,468,440 | none yet: same separate block |
| ONKARTEST | 269,529,900 | 269,527,915 | **collision ahead**: the legacy counter reaches row ids the app already used after ~2,000 legacy LRs (details: 269,540,436 vs 269,542,421) |
| NCCGROUPTEST | 268,461,641 | 268,459,723 | **collision ahead**: same, ~1,900 legacy LRs |

## Scripts (run with `sqlcmd -I`; NOT applied - you update Insert_LR_SP yourself)

`<CLIENT>_Insert_LR_SP_rowid_sequence.sql` = that DB's live `Insert_LR_SP` with only these blocks changed
(old lines kept as comments). Each was compile-tested on its DB inside a rolled-back transaction.

| Block | Before | After |
|---|---|---|
| LR head | `select @offsetvalue = offset from tbl_rowids with (updlock) where tbl_id = 20` / `update tbl_rowids set offset = offset +1 where tbl_id = 20` / `select @row_id_1 = POWER(2,28)*@siteid + isnull(@offsetvalue,1)` | `select @row_id_1 = next value for dbo.seq_lr_head` |
| LR detail (loop over new item lines) | same three lines with tbl_id = 25 and `@row_id_LR_details` | `select @row_id_LR_details = next value for dbo.seq_lr_det` |

Not changed: LR charges (tbl_id 21 - the ORM also uses that tbl_rowids counter via `jwf_sp_getNewRowId`, so
it is already shared), walk-in party (224), number scheme rows (66), and the LR number logic.

**A3UAT and NCCGROUPTEST also need:** `tbl_num_sch` there has a 9th column `dept2bus_dept` (added after
Insert_LR_SP was compiled), so the autonum branch's positional `insert into tbl_num_sch values(...)` no
longer compiles and the ALTER fails with Msg 213. The scripts name the 8 columns it fills
(`row_id, src_tbl_id, des_tbl_id, rel_nm, des_row_id, cntr, createdate, updatedate`). Same values.
Do the same if you edit by hand. (At run time that branch was already broken there, but A3 / NCC
branches are PREPRINTED and never reach it.)

`NEXT VALUE FOR` works at compatibility level 100 (Swayambhu, A3): tested.

**Other SPs still on the tbl_rowids 20 / 25 counters** (not changed; only matters if they are used):
`Insert_LR_SP1`, `Insert_LR_SP2`, `Insert_LR_SP_ORG`, `Insert_GDM_SP`, `InsertUpdate_GDM_SP`,
`sp_CreateRowID` (generic, any caller with tbl_id 20 / 25), and on ONKARTEST `USP_SAVELR`.

## LR number (lr_id) cross-check: Insert_LR_SP vs lgt_sp_GetSeriesNumber_LR (CN app)

Next number per busiest branches, computed inside a rolled-back transaction:

| DB | Branch stationery | Legacy Insert_LR_SP | CN app (our SP) | Result |
|---|---|---|---|---|
| SWAYAMBHUUAT | autonum (no series rows) | branch_id + pad to 12 + tbl_num_sch.cntr, e.g. `BWD000117926`, `PMP000040692` | identical | **matches** (same counter, same format) |
| A3UAT | PREPRINTED (8 branches) | typed number (`120426`) | typed if given; else YY + full branch_id + pad to 10 (`2600100006`) | matches when typed; auto fallback is different by design (legacy autonum cuts branch_id to 2 chars: PUNE/KOLKATA/DHARWAD would all give `2600000001`) |
| NCCGROUPTEST | PREPRINTED (9 branches) | typed number (`2285132`, `YASH748`) | typed number compulsory (`ManualCN`) | **matches**. NCC's own lgt_sp_GetSeriesNumber_LR fails ("Cannot insert the value NULL" when tbl_num_sch_forlr is empty) but is never called |
| ONKARTEST | POSTPRINTED series (alfa 1702 / 1705 / 1723 ...), PREPRINTED series (SKF 2526-2529 ...), rest autonum | POSTPRINTED: alfa + pad to 10 + TBL_BRANCH_MAX_IDS.cur_id + 1, e.g. CHAKAN `1702279702`; PREPRINTED: typed (`2529022642`) | NG series tbl_num_sch_forlr: YY + branch + counter, e.g. CHAKAN `2602000003`, SKF `2692900001` | **does NOT match** |
