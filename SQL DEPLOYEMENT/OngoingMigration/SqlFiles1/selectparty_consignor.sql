

if exists(select 1 from s_combo_dialog_config where lower(id) = lower('selectparty_consignor') and version = 0)
begin
   delete from s_combo_dialog_config where lower(id) =  lower('selectparty_consignor') and version = 0;
end

go

INSERT [dbo].[s_combo_dialog_config] ( [id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], 
[is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], 
[user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], 
[cs_method_id], [sql_query]) 
VALUES ( N'selectparty_consignor', 0, 0, 0, 1, N'Select Consignor', NULL, NULL, NULL, NULL, NULL, 
NULL, 2, 1, 200, 0, NULL,  N'[{ "title": "Consignor Name", "data": "Text", "width": 250 },
{ "title": "Address", "data": "AddressText", "width": 250 },
{ "title": "Area", "data": "AreaText", "width": 250 },
{ "title": "Supplier Type", "data": "CustType", "width": 250 }]', 1, N'', N'lgt_sp_Select_ConsignorParty')

go

