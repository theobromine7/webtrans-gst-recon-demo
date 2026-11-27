/* [PRCMUAT-GDM — 2026-11-27] Columns the mobile GDM save (ORM insert into tbl_gdm_head/details
   + lgt_sp_postSaveGdmEntity) needs but PRCM lacked. Found via XE prcm_cn_capture (error 207)
   while saving a GDM; the UI showed the generic "Something went wrong / Nothing was saved".
   Add-only, nullable. sqlcmd -I.

   NOTE: the GDM data-model scripts (lgt_gdm_data_model_changes.sql) also CREATE a FILTERED unique
   index `unique_gdm_details_gc` on tbl_gdm_details (where new_data=1). DO NOT create it on PRCM:
   a filtered index on a legacy tbl_* table makes the RafaiWFOrm connection's DML fail with err 1934
   (ORM connection lacks ARITHABORT ON / required SET options), which would break the GDM save itself.
   See memory filtered-index-arithabort-legacy-orm. Only the columns are needed for the save. */
if col_length('dbo.tbl_gdm_head','gdm_head2fleet_lhs_head') is null alter table dbo.[tbl_gdm_head] add [gdm_head2fleet_lhs_head] int null;
if col_length('dbo.tbl_gdm_details','consolidateewaybillresult') is null alter table dbo.[tbl_gdm_details] add [consolidateewaybillresult] int null;
if col_length('dbo.tbl_gdm_details','new_data') is null alter table dbo.[tbl_gdm_details] add [new_data] bit null;
