
if exists(select 1 from s_combo_dialog_config where lower(id) = lower('SelectVehiclesForJobCard') and version = 0)
begin
   delete from s_combo_dialog_config where lower(id) =  lower('SelectVehiclesForJobCard') and version = 0;
end

go

INSERT [dbo].[s_combo_dialog_config] ( [id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], 
[is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], 
[user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], 
[cs_method_id], [sql_query]) VALUES ( N'SelectVehiclesForJobCard', 0, 0, 0, 1, N'Common config for select vehicle No for screens', NULL, NULL, NULL, NULL, NULL, 
NULL, 2, 1, 200, 0, NULL,  N'[{ "title": "RTO Number", "data": "Text", "width": 100 },{ "title": "Vehicle Type", "data": "VehicleType_Text", "width": 100 },{ "title": "Vehicle Model", "data": "VehicleModel_Text", "width": 100 },{ "title": "Customer", "data": "Customer_Text", "width": 100 },{ "title": "TrailerNo", "data": "TrailerNo_Text", "width": 100 },{ "title": "Vendor Name", "data": "VehicleVendor_Text", "width": 100 }]', 1, N'', N'lgt_sp_SelectVehicleForJobCard')



go
