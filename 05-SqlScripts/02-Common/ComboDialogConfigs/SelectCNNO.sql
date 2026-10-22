set quoted_identifier on

if exists(select 1 from s_combo_dialog_config where lower(id) = 'SelectCNNO' and version = 0)
begin
   delete from s_combo_dialog_config where lower(id) = 'SelectCNNO' and version = 0;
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
	'SelectCNNO', 0, 0, 0, 1,'Select CN No',
	2, 1, 250, 0,
	'[{ "title": "CN NO", "data": "Text", "width": 170 },
	{ "title": "Row Id", "data": "Code", "width": 170 },
	{ "title": "Consignor", "data": "Consignor", "width": 200 },
    { "title": "Consignee", "data": "Consignee", "width": 200 }]', 
	1,'',
	'lgt_sp_SelectCNComboData'
);

go
