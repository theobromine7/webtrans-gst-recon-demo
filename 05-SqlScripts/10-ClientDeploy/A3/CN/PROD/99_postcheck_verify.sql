/* [A3-PROD] POST-CHECK - read-only. Run on WEBTRANS_A3 AFTER deploying all steps.
   Everything should report present / ok. Changes nothing. Run with sqlcmd -I. */
set nocount on;

DECLARE @o TABLE(nm sysname, cat varchar(10)); INSERT @o VALUES ('s_combo_dialog_config','table'),('s_legacy_session_data','table'),('s_logical_sql_config','table'),('s_report_column_config','table'),('s_report_config','table'),('tbl_business_unit','table'),('tbl_challen_charges_sales','table'),('tbl_challen_details_sales','table'),('tbl_challen_head_sales','table'),('tbl_component_master','table'),('tbl_component_role_mapping','table'),('tbl_location','table'),('tbl_lr_tracking','table'),('tbl_settlement_detail','table'),('tbl_settlement_head','table'),('tbl_user_branch','table'),('tbl_user_role','table'),('fun_applistelmtbl','routine'),('lgt_sp_all_branches','routine'),('lgt_sp_booking_register_grid','routine'),('lgt_sp_booking_register_grid_custom1','routine'),('lgt_sp_cash_statement_detail_grid','routine'),('lgt_sp_dcs_register_detail_grid','routine'),('lgt_sp_dcs_register_summary_grid','routine'),('lgt_sp_drs_register_detail_grid','routine'),('lgt_sp_drs_register_summary_grid','routine'),('lgt_sp_gdm_register_detail','routine'),('lgt_sp_gdm_register_summary','routine'),('lgt_sp_gdm_summary_grid','routine'),('lgt_sp_generate_doc_seriesnumber','routine'),('lgt_sp_getalldivisionforreports','routine'),('lgt_sp_getallledgersbytype','routine'),('lgt_sp_getallzoneforreports','routine'),('lgt_sp_getareadetailsbypincode','routine'),('lgt_sp_getbranchstaterowid','routine'),('lgt_sp_getcontrollingbranches','routine'),('lgt_sp_getcontrollingbranchescustom','routine'),('lgt_sp_getewaybilldata','routine'),('lgt_sp_getlrentitygraph','routine'),('lgt_sp_getpartydetailsbygst','routine'),('lgt_sp_getseriesnumber_lr','routine'),('lgt_sp_getsitebranchesforcontrollingbranches','routine'),('lgt_sp_getsitebranchesforcontrollingbranchescustom','routine'),('lgt_sp_getvehiclevendors','routine'),('lgt_sp_godown_stock_detail_grid','routine'),('lgt_sp_godown_stock_summary_grid','routine'),('lgt_sp_home_dashboard','routine'),('lgt_sp_lcm_register_detail_grid','routine'),('lgt_sp_lhs_register_grid','routine'),('lgt_sp_login_user_branches','routine'),('lgt_sp_lr_getsearchbrowseresult','routine'),('lgt_sp_lr_tracking_grid','routine'),('lgt_sp_postsavelrentity','routine'),('lgt_sp_resolveewaybillentities','routine'),('lgt_sp_select_consignorparty','routine'),('lgt_sp_selectarea_party_master','routine'),('lgt_sp_selectbranch','routine'),('lgt_sp_selectbranch_vehicle_tat','routine'),('lgt_sp_selectcollarea','routine'),('lgt_sp_selectconsigneeparty','routine'),('lgt_sp_selectcustomermulti','routine'),('lgt_sp_selectitemscn','routine'),('lgt_sp_selectpartyforindent','routine'),('lgt_sp_selectsupplierparts','routine'),('lgt_sp_selectvehiclenos','routine'),('lgt_sp_selectvehiclenumber','routine'),('lgt_sp_selectvehicletype','routine'),('lgt_sp_to_pay_paid_pending_detail_grid','routine'),('rwf_fn_getapplistelmrowid','routine'),('rwf_sp_getactivereportconfiguration','routine'),('rwf_sp_getactualsqlobjectnameorquery','routine'),('rwf_sp_getallreporttypewiseconfigurations','routine'),('rwf_sp_getappvariables','routine'),('rwf_sp_getlegacysessiondata','routine'),('rwf_sp_getnewrowid','routine'),('rwf_sp_getpagedropdownlists','routine'),('rwf_sp_getsearchdatacombodialogconfig','routine'),('rwf_sp_getsubscribedcombodialogconfigs','routine'),('rwf_sp_setreportcolumnconfigasactive','routine'),('rwf_sp_setsqlobjectversionasactive','routine'),('split','routine'),('udf_getnumeric','routine');

print '--- any package object STILL missing after deploy (expect 0 rows, except none) ---';
select x.cat as kind, x.nm as object_name
from @o x left join sys.objects o on o.name = x.nm
where o.name is null order by x.cat, x.nm;

print '--- counts (expect tables 17, routines 65 incl. pre-existing Split) ---';
select cat, count(o.name) as present, count(*) as expected
from @o x left join sys.objects o on o.name=x.nm group by cat;

print '--- sequences (expect 4) ---';
select name, current_value from sys.sequences
where name in ('seq_lr_head','seq_lr_det','seq_bus_cust','seq_address') order by name;

print '--- CN app vars (expect both; ToBranch=FTL BRANCH in default) ---';
select var_name, def_value from tbl_app_config_var
where var_name in ('CN_default_Val_mob','CN_mandatory_flds_mob');

print '--- RCPL login wiring (expect a role-map row and branches) ---';
if object_id('dbo.TBL_USER_ROLE_MAPPING') is not null and object_id('dbo.tbl_user_branch') is not null
    exec('select (select count(*) from TBL_USER_ROLE_MAPPING where user_role_map2user = 268435584) as rcpl_role_rows,
                 (select count(*) from tbl_user_branch where branch2user = 268435584) as rcpl_branch_rows;');
else
    print '  tables not present yet - run after step 01/06';

print '--- e-way add-on (only if steps 20-22 were run; informational) ---';
select 'lgt_sp_lr_ewaybill_sync' o, case when object_id('dbo.lgt_sp_lr_ewaybill_sync') is null then 'not deployed' else 'present' end s
union all select 'lgt_sp_lr_ewaybill_check', case when object_id('dbo.lgt_sp_lr_ewaybill_check') is null then 'not deployed' else 'present' end
union all select 'postSave has sync call',
  isnull((select case when sm.definition like '%lgt_sp_lr_ewaybill_sync%' then 'yes (step 22 applied)' else 'no (step 11 only)' end
          from sys.sql_modules sm join sys.objects o on o.object_id=sm.object_id where o.name='lgt_sp_postSaveLrEntity'), 'postSave missing');

print '--- SelectCustomerMulti is the Split-safe variant (expect fn_String_To_Table, no dbo.Split) ---';
select case when sm.definition like '%SELECT CAST(Val AS INT) FROM dbo.fn_String_To_Table%'
            then 'ok - split-safe (code uses fn_String_To_Table)' else 'CHECK - code may still use dbo.Split' end as status
from sys.sql_modules sm join sys.objects o on o.object_id=sm.object_id
where o.name='lgt_sp_SelectCustomerMulti';
