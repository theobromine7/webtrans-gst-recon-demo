/* 
	Date			: 18-04-2024
	Condig Id	: SelectLhsVehicleWithTds-Version-0
	Description	: Fetch Vehicle with vendor and tds % for LHS 
*/
SET QUOTED_IDENTIFIER ON

if exists(select 1 from s_combo_dialog_config where lower(id) = 'selectlhsvehiclewithvendortds' and version = 0)
begin
   delete from s_combo_dialog_config where lower(id) = 'selectlhsvehiclewithvendortds' and version = 0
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
	'SelectLhsVehicleWithVendorTds', 0, 0, 0, 1,'Select Vehicle No for LHS',
	2, 1, 200, 0,
	'[
		 { "title": "RTO No", "data": "Text", "width": 150 }, 
		 { "title": "Vehicle Vendor", "data": "VehicleVendor_Text", "width": 180 }, 
		 { "title": "Vehicle Type", "data": "VehicleType_Text", "width": 120 }, 
		 { "title": "Transit Status", "data": "VehicleStatus_Text", "width": 180 }
	]',
	1,'',
	'lgt_sp_SelectVehicleWithVendorTds'	
);

go
