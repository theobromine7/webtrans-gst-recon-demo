

if exists(select 1 from s_combo_dialog_config where lower(id) = lower('SelectPendingForBillBulkPartyList') and version = 0)
begin
   delete from s_combo_dialog_config where lower(id) =  lower('SelectPendingForBillBulkPartyList') and version = 0;
end

go

INSERT [dbo].[s_combo_dialog_config] ( [id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], 
[is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], 
[user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], 
[cs_method_id], [sql_query]) VALUES ( N'SelectPendingForBillBulkPartyList', 1, 0, 0, 1, N'Select Party for Pending For Bill', NULL, NULL, NULL, NULL, NULL, 
NULL, 2, 1, 200, 1, NULL,  N'[{ "title": "Party Name", "data": "Text", "width": 220 }, { "title": "Alias", "data": "alias", "width": 150 }, { "title": "Address", "data": "address", "width": 150 }]', 1, N'', N'lgt_sp_SelectPendingForBillPartyList')

go


