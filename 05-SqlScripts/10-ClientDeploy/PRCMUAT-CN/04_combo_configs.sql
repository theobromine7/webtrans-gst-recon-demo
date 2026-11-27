/* [PRCMUAT-CN] 04 - CN-entry combo dialog configs copied from A3 UAT (same-server cross-db).
   PRCM has its own report combos; these 12 CN-entry combos were missing. New row_ids above PRCM's max.
   Idempotent (skips ids already present). Run with sqlcmd -I on WEBTRANS_PRCMUAT. */
set nocount on;
declare @base int = (select isnull(max(row_id),0) from dbo.s_combo_dialog_config);
set identity_insert dbo.s_combo_dialog_config on;
insert into dbo.s_combo_dialog_config
 (row_id, id, combo_dialog_mode, is_dual_setup, version, active, title, is_combo_and_dialog, core_element_id,
  filter_handler, close_Handler, user_search_text, umbrella_search_text, user_search_text_min_size, go_to_page_no,
  data_page_size, is_multi_select, search_parms, data_view_columns, method_type, cs_method_id, sql_query)
select @base + row_number() over (order by s.row_id),
  s.id, s.combo_dialog_mode, s.is_dual_setup, s.version, s.active, s.title, s.is_combo_and_dialog, s.core_element_id,
  s.filter_handler, s.close_Handler, s.user_search_text, s.umbrella_search_text, s.user_search_text_min_size, s.go_to_page_no,
  s.data_page_size, s.is_multi_select, s.search_parms, s.data_view_columns, s.method_type, s.cs_method_id, s.sql_query
from WEBTRANS_A3UAT.dbo.s_combo_dialog_config s
where s.id in ('SelectFromBranch','SelectFromLocation','SelectSupplierParts','SelectToBranchForVehicleTat',
 'SelectToLocation','SelectVehicleRtoNumberForLhs','SelectVehicleTypeForLhs','selectItem','select_Billing_party',
 'selectparty_consignee','selectparty_consignor','selectparty_customer')
 and not exists (select 1 from dbo.s_combo_dialog_config d where d.id = s.id);
set identity_insert dbo.s_combo_dialog_config off;
print cast(@@rowcount as varchar(5)) + ' CN combo configs inserted';
go
