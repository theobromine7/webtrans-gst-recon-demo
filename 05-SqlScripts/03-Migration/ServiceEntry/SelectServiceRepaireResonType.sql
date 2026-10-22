



if exists(select 1 from s_combo_dialog_config where lower(id) = 'SelectServiceRepaireResonType' and version = 0)
begin
   delete from s_combo_dialog_config where lower(id) = 'SelectServiceRepaireResonType' and version = 0;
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
	'SelectServiceRepaireResonType', 0, 0, 0, 1,'Select ServiceRepaireResonType',
	2, 1, 2000, 0,
	'[{ "title": "Service Repaire ResonType", "data": "Text", "width": 170 }]', 
	1,'',
	'lgt_sp_SelectServiceRepaireResonType'	
);

go