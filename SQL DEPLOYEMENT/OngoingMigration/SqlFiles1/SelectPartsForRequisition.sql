

if exists(select 1 from s_combo_dialog_config where lower(id) = lower('SelectPartsForRequisition') and version = 0)
begin
   delete from s_combo_dialog_config where lower(id) =  lower('SelectPartsForRequisition') and version = 0;
end

go

INSERT [dbo].[s_combo_dialog_config] ( [id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], 
[is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], 
[user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], 
[cs_method_id], [sql_query]) VALUES ( N'SelectPartsForRequisition', 0, 0, 0, 1, N'Supplier Parts', NULL, NULL, NULL, NULL, NULL, 
NULL, 2, 1, 200, 0, NULL,  N'[{ "title": "Part No", "data": "Text", "width": 170 },
{ "title": "Part Name", "data": "part_name", "width": 170 },{ "title": "Qty", "data": "quantity", "width": 170 },{ "title": "Rate", "data": "rate", "width": 170 },{ "title": "MAKE", "data": "MAKE", "width": 170 },{ "title": "MODEL", "data": "MODEL", "width": 170 },{ "title": "Item Nature", "data": "ITEM_NATURE_Text", "width": 170 },{ "title": "Unit", "data": "UnitText", "width": 170 },{ "title": "Stock Status", "data": "ReqDetailStockStatus_Text", "width": 170 }]', 1, N'', N'lgt_sp_SelectPartsForRequisition')



go