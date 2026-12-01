# WEBTRANS_SWAYAMBHU (production, 103.117.50.169,1044) - Ionic CN page (applied 2026-10-27)

Live database: 385,141 LRs, ~800 a week, written by the legacy web app at the same time. Compatibility 130.
Package generated from the tested UAT (WEBTRANS_SWAYAMBHUUAT) by diffing UAT against production.
**Insert_LR_SP is NOT changed** (the planned row-id-from-sequence change is on hold).

| File | What | Result on 2026-10-27 |
|---|---|---|
| 01_tables_add_only.sql | 9 missing tables (TBL_USER_ROLE, TBL_USER_ROLE_MAPPING, TBL_COMPONENT_MASTER, TBL_COMPONENT_ROLE_MAPPING, TBL_USER_BRANCH, tbl_business_unit, tbl_location, tbl_lr_tracking, tbl_num_sch_forlr) | created |
| 02_columns_add_only.sql | 142 nullable columns UAT has (incl. tbl_lr_head.IsFromApp, Cancel_Remark, iscnManual) | added |
| 03_sequences.sql | seq_lr_head / seq_lr_det / seq_bus_cust / seq_address start **200,000 above** the larger of max(row_id) and the legacy tbl_rowids next value, computed when run | lr_head 269,020,886 · lr_det 269,106,386 · bus_cust 268,720,704 · address 268,949,360 |
| 04_config_and_menu_data.sql | the 10 CN lookup configs (only the missing ids), menu + role tables from UAT | 10 configs, 313 menu rows, 86 role grants (CN + Short GC under Mobile Booking for Admin) |
| 05_functions_and_sps.sql | the 27 CN functions / SPs from UAT (legacy cancel variant, fixed e-way resolve, manual-CN post-save fix, legacy tbl_num_sch LR numbering, GST party search, Open-tab paging) | created (none existed on production) |
| 06_session_and_login_rcpl.sql | s_legacy_session_data -> varchar(max); RCPL (268435552) -> Admin (268435456) + 70 active branches | done |
| 07_app_vars.sql | CN_default_Val_mob (Billing Type **To Pay**) and CN_mandatory_flds_mob (set-or-update) | inserted |

Each was dry-run first in one rolled-back transaction on production, then applied file by file, each in
its own transaction (stop on first error). All scripts are idempotent.

## Row-id headroom (Insert_LR_SP unchanged)

The legacy app keeps numbering from tbl_rowids; the app uses the sequences, 200,000 ahead. At ~800 LRs a
week that is several years for lr_head, but the gap is not permanent: **before the legacy counter gets
within reach** (watch `2^28 + tbl_rowids.offset` vs the sequence start), either switch Insert_LR_SP to the
sequences (`../LR-RowId-Sequence/SWAYAMBHUUAT_Insert_LR_SP_rowid_sequence.sql`, regenerate it from this DB)
or move the sequences up again. Same for lr_details, bus_cust and address.

## Verified after applying

27/27 SPs, 10/10 lookup configs, 4 sequences, IsFromApp int, session varchar(max), 2 CN app vars,
Insert_LR_SP untouched; `rwf_sp_getLoginSessionData 268435552` returns RCPL / Admin with
"Mobile Booking: CN, CN Entry, Short GC, Short GC Entry". In the dry run the next CN number for
Bhiwandi was `BWD000129879` right after the last legacy LR `BWD000129878` (same tbl_num_sch series).

Not yet tested in the app: needs the app pointed at this database (registration / API) and a sign-in.
The hosted API must include the 2026-10-24 .NET changes (LrDataAccess.cs, LrDataModel.cs).
