/* 
	Date			: 11-11-2025
	Condig Id	: SelectVehicleNos-Version-0
	Description	: Select vehicle nos for reports  
*/
set quoted_identifier on

if exists(select 1 from s_combo_dialog_config where lower(id) = 'SelectVehicleNos' and version = 0)
begin
   delete from s_combo_dialog_config where lower(id) = 'SelectVehicleNos' and version = 0;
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
	'SelectVehicleNos', 1, 0, 0, 1,'Select Vehicle(s)',
	2, 1, 200, 1,
	'[{ "title": "Vendor RTO No", "data": "Text", "width": 170 }, 
	 { "title": "Vehicle Type", "data": "VehicleType", "width": 200 },
	 { "title": "Vehicle Vendor", "data": "VehicleVendor", "width": 200 }
	 ]', 
	1,'',
	'lgt_sp_SelectVehicleNos'	
);

go
