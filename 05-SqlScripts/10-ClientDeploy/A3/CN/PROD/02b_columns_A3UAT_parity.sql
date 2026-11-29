/* [A3-PROD] A3 UAT -> A3 live column parity (2026-11-26).
   The original 02 was diffed against SWAYAMBHU UAT, so it missed columns that A3 UAT has and the
   A3 SPs reference (e.g. lgt_sp_CRUD_OPERATION_CANCEL_DELETE needs tbl_lr_head.Cancel_Remark;
   the app save marks rows with tbl_lr_head.IsFromApp). These are add-only, nullable, no collision
   with tbl_lr_details. The 6 tbl_bus_cust address columns remain intentionally skipped (ORM ambiguity
   with tbl_address in legacy jwf_sp_lr_getEntityGraph). Safe to re-run. sqlcmd -I. */
set nocount on;
go
if col_length('dbo.TBL_INDENT_HEAD','Cancel_Remark') is null and object_id('dbo.TBL_INDENT_HEAD') is not null alter table dbo.[TBL_INDENT_HEAD] add [Cancel_Remark] varchar(300) null;
if col_length('dbo.tbl_lr_head','Cancel_Remark') is null alter table dbo.[tbl_lr_head] add [Cancel_Remark] varchar(300) null;
if col_length('dbo.tbl_lr_head','IsFromApp') is null alter table dbo.[tbl_lr_head] add [IsFromApp] int null;
go
