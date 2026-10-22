--select * from s_combo_dialog_config where id='select_Billing_station'

if exists(select 1 from s_combo_dialog_config where lower(id) = lower('select_Billing_station') and version = 0)
begin
   delete from s_combo_dialog_config where lower(id) =  lower('select_Billing_station') and version = 0;
end

go

INSERT INTO s_combo_dialog_config 
(id, combo_dialog_mode, is_dual_setup, version, active, title, is_combo_and_dialog, core_element_id, filter_handler, close_Handler, user_search_text, umbrella_search_text, user_search_text_min_size, go_to_page_no, data_page_size, is_multi_select, search_parms, data_view_columns, method_type, cs_method_id, sql_query)
VALUES ('select_Billing_station',	0,	0,	0,	1,	'Select Billing Station',	
NULL,	NULL,	NULL,	NULL,	NULL,	NULL,	2,	1,	200,	0,	NULL,
'[{ "title": "Billing Station", "data": "Text", "width": 170 }]',
1,	'',	'lgt_sp_SelectBranchForIndent')