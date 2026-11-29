# PRCM — GDM page (WEBTRANS_PRCMUAT)

Backend for the Ionic/mobile **GDM (Goods Dispatch Memo)** page on the PRCM client.
Deployed 2026-11-27 to `WEBTRANS_PRCMUAT` (178.63.40.241,61958). Run with `sqlcmd -I`.

## Run order
1. `01_columns_save_path.sql` — 3 columns the GDM **save** needs (ORM insert into `tbl_gdm_head`/`tbl_gdm_details`):
   `tbl_gdm_head.gdm_head2fleet_lhs_head`, `tbl_gdm_details.consolidateewaybillresult`, `tbl_gdm_details.new_data`.
2. `02_columns_additional.sql` — 4 columns the GDM **module SPs** need (dropdowns + e-way consolidation):
   `tbl_gdm_head.gdm2lhs_headftl`, `tbl_bus_cust.tds2tds_mastr`, `tbl_tds_master.taxrate`, `TBL_STATEWISEUSERDATA.dept_row_id`.
3. `03_sps_missing.sql` — the **16 GDM SPs** PRCM lacked, snapshotted from `05-SqlScripts/03-Migration/Gdm/`.

All scripts are add-only / `drop`+`create`, idempotent, safe to re-run.

## What PRCM already had (not touched)
~11 GDM SPs incl. `lgt_sp_postSaveGdmEntity`, `lgt_sp_getGdmEntityGraph`, `lgt_sp_getGdmList`,
`lgt_sp_updateVehicleStatus`, `lgt_sp_checkChallanFinalStatus`, `lgt_SP_CheckLRAlreadyUsedIn_GDM`,
the `tbl_gdm_*` tables, and most GDM data-model columns. Only the delta above was deployed.

## The 16 SPs deployed (step 03)
Save/list/scan: `lgt_sp_saveGdmEntityGraph`, `lgt_sp_getLhsNoToLinkGdm`, `lgt_sp_IsVehicleInTransit`,
`GetRevert_GDMDetails_Failuer_Consoledate`.
Entry dropdowns: `lgt_sp_SelectGcListAvailableForGdm`, `lgt_sp_SelectGdmToCity`, `lgt_sp_SelectCommonContact`,
`lgt_sp_SelectCommonSupervisor`, `lgt_sp_SelectCommonVehicleType`, `lgt_sp_SelectCommonVehicleVendor`,
`lgt_sp_getControllingReportingBranches`, `lgt_sp_getRouteConfigToBranchList`.
Dashboard counts: `lgt_sp_getPreviousDayGdmCountPendingForLhs`, `lgt_sp_GetUnSettledCashInvoiceCount`.
E-way: `USP_CONSOLIDATEEWAYBILL_GENERATION`, `USP_VALID_UPTO_DATE_UPDATE_FROM_DLL`.

## Save path (verified self-contained)
ORM inserts `tbl_gdm_head` + `tbl_gdm_details`, then `lgt_sp_postSaveGdmEntity` runs →
`lgt_sp_getNewGdmId` / `lgt_sp_updateVehicleStatus` / `lgt_sp_upsert_lr_tracking` (all present).

## Gotchas
- **DO NOT create the filtered unique index `unique_gdm_details_gc`** (in `lgt_gdm_data_model_changes.sql`,
  on `tbl_gdm_details where new_data=1`). A filtered index on a legacy `tbl_*` table makes the RafaiWFOrm
  connection's DML fail with **err 1934** (no `ARITHABORT ON`) → breaks the GDM save. Columns only.
- Two source files (`USP_CONSOLIDATEEWAYBILL_GENERATION`, `USP_VALID_UPTO_DATE_UPDATE_FROM_DLL`) were missing
  a `GO` before `CREATE PROC` (Msg 111); fixed in `03_sps_missing.sql` here. **Follow-up:** fix the source
  files in `03-Migration/Gdm/` too.
- `tbl_tds_master.taxrate` and `TBL_STATEWISEUSERDATA.dept_row_id` were added empty so the SPs compile;
  the TDS% / state-wise e-way values populate via normal client config.

## Validated (SQL level)
All 16 SPs create cleanly; save-path SPs present; capture showed no app errors after the column fixes.
Not yet confirmed in the running app — needs the Ionic app pointed at WEBTRANS_PRCMUAT, an RCPL sign-in,
and a GDM save + list + entry-dropdown pass.

## Diagnostics
XE session `prcm_cn_capture` (server-scoped, `error_reported` severity>=11, db=WEBTRANS_PRCMUAT, ring_buffer)
is left **armed** for the app test. Tear down when GDM testing is confirmed:
`drop event session [prcm_cn_capture] on server;`
