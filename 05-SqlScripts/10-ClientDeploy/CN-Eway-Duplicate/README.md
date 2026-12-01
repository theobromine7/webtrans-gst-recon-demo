# CN e-way bill: one bill per CN, record synced to tbl_lr_ewaybills (2026-10-28)

An e-way bill may be used on only one CN. `tbl_lr_ewaybills` (row_id, eway_bill_no, lr_detail_id2lr_details,
lr_id2lr_head) records which CN/detail holds each e-way number. The legacy web app fills it from
`Insert_LR_SP` -> `jwf_sp_lr_ewaybill_inser_update`; the Ionic/Angular save did not (the call was commented
out in `lgt_sp_postSaveLrEntity`), so app-saved CNs left no rows here and nothing stopped a duplicate.

## What changed

- **`lgt_sp_lr_ewaybill_sync @lr_row_id`** (new): after an app save, re-syncs this LR's rows to its current
  item details' `eway_bill_no` (delete all for the LR, reinsert). So adding an e-way inserts a row, and
  clearing it / deleting the item removes the row on the next save. First it refuses the save (RAISERROR,
  which rolls back the whole save) if any of the LR's e-way numbers is already recorded against a different
  CN. E-way strings are split inline (recursive CTE), NOT `dbo.Split` — that TVF's result column differs by
  client (`Data` on CTS, `Items` on Swayambhu).
- **`lgt_sp_lr_ewaybill_check @sEwayBillNo, @nExcludeLrHead`** (new): the fetch-time check. Returns
  status (1 = already used elsewhere), ExistingCnId, ReturnMSg. `@nExcludeLrHead` is the CN being edited
  (-1 for a new CN).
- **`lgt_sp_postSaveLrEntity`**: the commented legacy e-way call replaced with `exec dbo.lgt_sp_lr_ewaybill_sync @nNewLrRowId`.
- **App** `cnentry.page.ts` `fetchEwayBill`: calls `lgt_sp_lr_ewaybill_check` (via LGT_TOOLS/executesp)
  before the provider fetch; if the number is already on another CN it shows the message and does not fetch.
  If the check call fails it still fetches (the save guard is the hard stop). Global change, no .NET change.

The save-time guard is the guarantee; the fetch check is the early, friendly warning.

## Scripts (run with `sqlcmd -I`)

| File | Scope |
|---|---|
| 01_lgt_sp_lr_ewaybill_sync.sql | same on every client |
| 02_lgt_sp_lr_ewaybill_check.sql | same on every client |
| 03_<CLIENT>_postSaveLrEntity.sql | per client (generated from that DB's live postSave; only adds the sync call) |

| DB | 01 | 02 | 03 | Status |
|---|---|---|---|---|
| Webtrans_NG_CTS | yes | yes | 03_CTS | **applied 2026-10-28** |
| WEBTRANS_SWAYAMBHUUAT (UAT) | yes | yes | 03_SWAYAMBHUUAT | **applied 2026-10-28** |
| WEBTRANS_SWAYAMBHU (prod 103.117.50.169,1044) | yes | yes | 03_SWAYAMBHU-PROD | generated + dry-run OK, **NOT applied** (do with live) |

To add another client: run 01 and 02 as-is, and generate 03 from that DB's live `lgt_sp_postSaveLrEntity`
(the gen script replaces the commented `--exec jwf_sp_lr_ewaybill_inser_update @nNewLrRowId` line).

## Verified (SQL level, each DB, rolled back)

- check: existing number -> status 1 + its CN; excluding its own head -> 0; unused -> 0.
- guard: putting an in-use number on another LR's detail and running sync raises
  "E-Way Bill X is already used in CN Y" and inserts nothing.
- comma list on one detail -> one row per number.
- Data unchanged on CTS/UAT (no eway is in >1 CN today); prod dry-run rolled back, live untouched.

Not yet tested in the running app (needs the API pointed at the DB + sign-in): the real app save writing
rows through postSave, and the fetch-check round-trip. The hosted/local API needs no code change for this.
