/* 
	Date			: 13-02-2025
	Condig Id	: SelectFleetFromArea-Version-0
	Description	: Select Fleet From Area
*/
SET QUOTED_IDENTIFIER ON

if exists(select 1 from s_combo_dialog_config where lower(id) = 'SelectFleetFromArea' and version = 0)
begin
   delete from s_combo_dialog_config where lower(id) = 'SelectFleetFromArea' and version = 0;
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
	'SelectFleetFromArea', 0, 0, 0, 1,'Select From Area',
	2, 1, 200, 0,
	'[
		{ "title": "Area Name", "data": "Text", "width": 180 }, 
		{ "title": "Pincode", "data": "Pincode", "width": 130 },
		{ "title": "City", "data": "City_Text", "width": 150 },
		{ "title": "State", "data": "State", "width": 150 }
	]',
	1,'',
	'lgt_sp_SelectFleetArea'	
);

go

