set quoted_identifier on

if exists(select 1 from s_combo_dialog_config where lower(id) = 'SelectDocNo' and version = 0)
begin
   delete from s_combo_dialog_config where lower(id) = 'SelectDocNo' and version = 0;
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
	'SelectDocNo', 0, 0, 0, 1,'Select Doc No ',
	2, 1, 250, 0,
	'[{ "title": "Doc No ", "data": "Text", "width": 170 },{ "title": "Vendor", "data": "VendorName", "width": 170 },
	{ "title": "Vehicle No", "data": "VehicleNo", "width": 170 },{ "title": "Branch Name", "data": "BranchName", "width": 170 }]', 
	1,'',
	'lgt_sp_SelectDoc'	
);

go
