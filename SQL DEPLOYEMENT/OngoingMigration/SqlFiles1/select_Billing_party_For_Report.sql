if exists(select 1 from s_combo_dialog_config where lower(id) = lower('select_Billing_party_For_Report') and version = 0)
begin
   delete from s_combo_dialog_config where lower(id) =  lower('select_Billing_party_For_Report') and version = 0;
end

go

INSERT INTO s_combo_dialog_config 
(id, combo_dialog_mode, is_dual_setup, version, active, title, is_combo_and_dialog, core_element_id, filter_handler, close_Handler, user_search_text, umbrella_search_text, user_search_text_min_size, go_to_page_no, data_page_size, is_multi_select, search_parms, data_view_columns, method_type, cs_method_id, sql_query)
VALUES ('select_Billing_party_For_Report',	1,	0,	0,	1,	'Select Billing Party',	NULL,	NULL,	NULL,	NULL,	NULL,	NULL,
2,	1,	200,	1,	NULL,	'[{ "title": "Party Name", "data": "Text", "width": 170 },
{ "title": "Address", "data": "AddressText", "width": 170 },
{ "title": "Area", "data": "AreaText", "width": 170 }]',	1,	'',	'lgt_sp_SelectPartyForBilling_Report')