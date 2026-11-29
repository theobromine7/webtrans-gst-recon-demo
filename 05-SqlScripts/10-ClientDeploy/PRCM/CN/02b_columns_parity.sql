/* [PRCMUAT-CN parity fix — 2026-11-27]
   The app's INSERT into tbl_lr_head (and the cancel/delete SP) reference columns that were
   present on A3 UAT but missing from PRCM. Discovered via prcm_cn_capture (error 207
   "Invalid column name") while saving a CN on PRCM:
     - IsFromApp        : app save marks mobile-created rows
     - Cancel_Remark    : lgt_sp_CRUD_OPERATION_CANCEL_DELETE
     - franchise_ref_no : in the app's tbl_lr_head INSERT column list (missed in step 02)
   All add-only, nullable, no collision with tbl_lr_details. TBL_INDENT_HEAD does not exist on
   PRCM (indent removed for this client) so its Cancel_Remark add is guarded and skipped.
   Safe to re-run. sqlcmd -I. */
if col_length('dbo.tbl_lr_head','IsFromApp') is null alter table dbo.[tbl_lr_head] add [IsFromApp] int null;
if col_length('dbo.tbl_lr_head','Cancel_Remark') is null alter table dbo.[tbl_lr_head] add [Cancel_Remark] varchar(300) null;
if col_length('dbo.tbl_lr_head','franchise_ref_no') is null alter table dbo.[tbl_lr_head] add [franchise_ref_no] varchar(300) null;
if col_length('dbo.TBL_INDENT_HEAD','Cancel_Remark') is null and object_id('dbo.TBL_INDENT_HEAD') is not null alter table dbo.[TBL_INDENT_HEAD] add [Cancel_Remark] varchar(300) null;
-- Second pass (same capture): app also inserts volumetric_weight into tbl_lr_details and
-- updates tbl_bus_cust.podnotrequired. Types match the A3 CN package 02_columns_add_only.sql.
if col_length('dbo.tbl_lr_details','volumetric_weight') is null alter table dbo.[tbl_lr_details] add [volumetric_weight] varchar(200) null;
if col_length('dbo.tbl_bus_cust','podnotrequired') is null alter table dbo.[tbl_bus_cust] add [podnotrequired] bit null;
