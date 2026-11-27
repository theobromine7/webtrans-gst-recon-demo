/* [A3-PROD] PRE-FLIGHT - read-only. Run on WEBTRANS_A3 (production) BEFORE deploying.
   Reports the gap this package fills and the one known conflict (Split). Changes nothing.
   Run with: sqlcmd -S 103.91.246.109 -d WEBTRANS_A3 -U A3webtrans -P <pwd> -I -i 00_preflight_verify.sql */
set nocount on;
select DB_NAME() as database_name, (select compatibility_level from sys.databases where name=DB_NAME()) as compat_level;

DECLARE @o TABLE(nm sysname, cat varchar(10)); INSERT @o VALUES ('s_combo_dialog_config','table'),('s_legacy_session_data','table'),('s_logical_sql_config','table'),('s_report_column_config','table'),('s_report_config','table'),('tbl_business_unit','table'),('tbl_challen_charges_sales','table'),('tbl_challen_details_sales','table'),('tbl_challen_head_sales','table'),('tbl_component_master','table'),('tbl_component_role_mapping','table'),('tbl_location','table'),('tbl_lr_tracking','table'),('tbl_settlement_detail','table'),('tbl_settlement_head','table'),('tbl_user_branch','table'),('tbl_user_role','table'),('fun_applistelmtbl','routine'),('lgt_sp_all_branches','routine'),('lgt_sp_booking_register_grid','routine'),('lgt_sp_booking_register_grid_custom1','routine'),('lgt_sp_cash_statement_detail_grid','routine'),('lgt_sp_dcs_register_detail_grid','routine'),('lgt_sp_dcs_register_summary_grid','routine'),('lgt_sp_drs_register_detail_grid','routine'),('lgt_sp_drs_register_summary_grid','routine'),('lgt_sp_gdm_register_detail','routine'),('lgt_sp_gdm_register_summary','routine'),('lgt_sp_gdm_summary_grid','routine'),('lgt_sp_generate_doc_seriesnumber','routine'),('lgt_sp_getalldivisionforreports','routine'),('lgt_sp_getallledgersbytype','routine'),('lgt_sp_getallzoneforreports','routine'),('lgt_sp_getareadetailsbypincode','routine'),('lgt_sp_getbranchstaterowid','routine'),('lgt_sp_getcontrollingbranches','routine'),('lgt_sp_getcontrollingbranchescustom','routine'),('lgt_sp_getewaybilldata','routine'),('lgt_sp_getlrentitygraph','routine'),('lgt_sp_getpartydetailsbygst','routine'),('lgt_sp_getseriesnumber_lr','routine'),('lgt_sp_getsitebranchesforcontrollingbranches','routine'),('lgt_sp_getsitebranchesforcontrollingbranchescustom','routine'),('lgt_sp_getvehiclevendors','routine'),('lgt_sp_godown_stock_detail_grid','routine'),('lgt_sp_godown_stock_summary_grid','routine'),('lgt_sp_home_dashboard','routine'),('lgt_sp_lcm_register_detail_grid','routine'),('lgt_sp_lhs_register_grid','routine'),('lgt_sp_login_user_branches','routine'),('lgt_sp_lr_getsearchbrowseresult','routine'),('lgt_sp_lr_tracking_grid','routine'),('lgt_sp_postsavelrentity','routine'),('lgt_sp_resolveewaybillentities','routine'),('lgt_sp_select_consignorparty','routine'),('lgt_sp_selectarea_party_master','routine'),('lgt_sp_selectbranch','routine'),('lgt_sp_selectbranch_vehicle_tat','routine'),('lgt_sp_selectcollarea','routine'),('lgt_sp_selectconsigneeparty','routine'),('lgt_sp_selectcustomermulti','routine'),('lgt_sp_selectitemscn','routine'),('lgt_sp_selectpartyforindent','routine'),('lgt_sp_selectsupplierparts','routine'),('lgt_sp_selectvehiclenos','routine'),('lgt_sp_selectvehiclenumber','routine'),('lgt_sp_selectvehicletype','routine'),('lgt_sp_to_pay_paid_pending_detail_grid','routine'),('rwf_fn_getapplistelmrowid','routine'),('rwf_sp_getactivereportconfiguration','routine'),('rwf_sp_getactualsqlobjectnameorquery','routine'),('rwf_sp_getallreporttypewiseconfigurations','routine'),('rwf_sp_getappvariables','routine'),('rwf_sp_getlegacysessiondata','routine'),('rwf_sp_getnewrowid','routine'),('rwf_sp_getpagedropdownlists','routine'),('rwf_sp_getsearchdatacombodialogconfig','routine'),('rwf_sp_getsubscribedcombodialogconfigs','routine'),('rwf_sp_setreportcolumnconfigasactive','routine'),('rwf_sp_setsqlobjectversionasactive','routine'),('split','routine'),('udf_getnumeric','routine');

select cat as object_kind,
       sum(case when o.name is null then 1 else 0 end) as missing_count,
       count(*) as expected_count
from @o x left join sys.objects o on o.name = x.nm
group by cat;

print '--- objects still MISSING on production (this package creates them) ---';
select x.cat as kind, x.nm as object_name
from @o x left join sys.objects o on o.name = x.nm
where o.name is null order by x.cat, x.nm;

print '--- Split conflict check ---';
select 'Split' as fn,
       case when object_id('dbo.Split') is null then 'absent (05 will create app version)'
            else 'PRESENT - preserved; 05 will NOT replace it (see 05b)' end as status,
       (select type_desc from sys.objects where name='Split') as prod_type;

print '--- shared helpers that must match UAT (identical checksum expected) ---';
select o.name, checksum(cast(sm.definition as nvarchar(max))) as def_checksum
from sys.sql_modules sm join sys.objects o on o.object_id=sm.object_id
where o.name in ('fn_String_To_Table','sp_CreateRowID');

print '--- core tables the CN save/load path needs (must already exist) ---';
select t as table_name, case when object_id('dbo.'+t) is null then '*** MISSING - STOP ***' else 'ok' end as state
from (values('TBL_LR_HEAD'),('tbl_lr_details'),('TBL_LR_CHARGES'),('TBL_BRANCH'),('tbl_bus_cust'),
            ('TBL_ADDRESS'),('TBL_USER'),('tbl_rowids')) v(t);

print '--- informational: not required for CN ---';
-- tbl_warehouseStock is absent on A3 UAT too; the only consumer, lgt_sp_SelectCustomerMulti,
-- is never called by the Ionic app. The SP is created (deferred name resolution) but never runs.
select 'tbl_warehouseStock' as object_name,
       case when object_id('dbo.tbl_warehouseStock') is null then 'absent (same as UAT - ok, SelectCustomerMulti is unused by CN)'
            else 'present' end as note;
