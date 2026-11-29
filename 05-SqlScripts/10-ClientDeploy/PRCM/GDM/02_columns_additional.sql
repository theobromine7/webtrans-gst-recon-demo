/* [PRCM-GDM — 2026-11-27] Extra columns the GDM module SPs (dropdowns + e-way consolidation)
   reference but PRCM lacked. Found by deploying the SPs and reading error 207 (Invalid column).
   All add-only, nullable, no ORM-ambiguity collision (none are tbl_address columns).
   Values populate via normal client config/data; the columns only need to exist so the SPs compile.
     - tbl_gdm_head.gdm2lhs_headftl        int   : from DataModelChanges_GDM.sql (FTL LHS link)
     - tbl_bus_cust.tds2tds_mastr          int   : lgt_sp_SelectCommonVehicleVendor (FK -> tbl_tds_master)
     - tbl_tds_master.taxrate              float : lgt_sp_SelectCommonVehicleVendor TdsPercentage subquery
     - TBL_STATEWISEUSERDATA.dept_row_id   int   : USP_CONSOLIDATEEWAYBILL_GENERATION state/dept join
   (The save-path columns are in 01_columns_save_path.sql.) sqlcmd -I. */
if col_length('dbo.tbl_gdm_head','gdm2lhs_headftl') is null alter table dbo.[tbl_gdm_head] add [gdm2lhs_headftl] int null;
if col_length('dbo.tbl_bus_cust','tds2tds_mastr') is null alter table dbo.[tbl_bus_cust] add [tds2tds_mastr] int null;
if col_length('dbo.tbl_tds_master','taxrate') is null alter table dbo.[tbl_tds_master] add [taxrate] float null;
if col_length('dbo.TBL_STATEWISEUSERDATA','dept_row_id') is null alter table dbo.[TBL_STATEWISEUSERDATA] add [dept_row_id] int null;
