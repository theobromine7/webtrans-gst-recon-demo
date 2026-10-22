/* 
	Date			: 05-09-2025
	Condig Id	: SelectVehicleVendors-Version-0
	Description	: select vehicle vendors for LHS register report parms form on Angular screen 
*/
SET QUOTED_IDENTIFIER ON

if exists(select 1 from s_combo_dialog_config where lower(id) = 'SelectVehicleVendors' and version = 0)
begin
   delete from s_combo_dialog_config where lower(id) = 'SelectVehicleVendors' and version = 0;
end

go

insert into s_combo_dialog_config (
	id, combo_dialog_mode, is_dual_setup, version, active, title,
	user_search_text_min_size, go_to_page_no, data_page_size, is_multi_select,
	data_view_columns,
	method_type, cs_method_id,
	sql_query
)	
values
(
	'SelectVehicleVendors', 1, 0, 0, 1,'Select Vehicle Vendors',
	2, 1, 200, 1,
	'[
		 { "title": "Vehicle Vendor", "data": "Text", "width": 180 } 
	]',
	1,'',
	'lgt_sp_getVehicleVendors'	
);

go

