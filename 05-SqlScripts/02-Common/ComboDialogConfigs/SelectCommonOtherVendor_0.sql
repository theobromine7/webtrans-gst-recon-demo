/* 
	Date			: 24-06-2024
	Condig Id	: SelectCommonOtherVendor-Version-0
	Description	: Get Other vendor (petrol pump)
*/
set quoted_identifier on

if exists(select 1 from s_combo_dialog_config where lower(id) = 'SelectCommonOtherVendor' and version = 0)
begin
   delete from s_combo_dialog_config where lower(id) = 'SelectCommonOtherVendor' and version = 0;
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
	'SelectCommonOtherVendor', 0, 0, 0, 1,'Select Other Vendor',
	2, 1, 200, 0,
	'[{ "title": "Vendor Name", "data": "Text", "width": 170 }, 
	 { "title": "Account", "data": "Account", "width": 200 }]', 
	1,'',
	'lgt_sp_SelectCommonOtherVendor'	
);

go
