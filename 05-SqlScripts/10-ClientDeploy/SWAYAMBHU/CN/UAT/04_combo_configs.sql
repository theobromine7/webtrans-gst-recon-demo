/* SWAYAMBHUUAT - combo dialog configs the Ionic CN page uses (copied from WEBTRANS_ONKARTEST).
   row_id is an identity here, so it is not copied. Skips any id that already exists. */
set nocount on;
if not exists (select 1 from s_combo_dialog_config where [id] = N'select_Billing_party')
    insert into s_combo_dialog_config ([id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], [is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], [user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], [cs_method_id], [sql_query])
    values (N'select_Billing_party', 0, 0, 0, 1, N'Select Billing Party', null, null, null, null, null, null, 2, 1, 200, 0, null, N'[{ "title": "Party Name", "data": "Text", "width": 170 },
{ "title": "Address", "data": "AddressText", "width": 170 },
{ "title": "Area", "data": "AreaText", "width": 170 }]', 1, N'', N'lgt_sp_SelectPartyForIndent');
if not exists (select 1 from s_combo_dialog_config where [id] = N'SelectFromBranch')
    insert into s_combo_dialog_config ([id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], [is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], [user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], [cs_method_id], [sql_query])
    values (N'SelectFromBranch', 0, 0, 0, 1, N'From Branch', null, null, null, null, null, null, 2, 1, 200, 0, null, N'[{ "title": "Branch Name", "data": "Text", "width": 170 }]', 1, N'', N'lgt_sp_SelectBranch');
if not exists (select 1 from s_combo_dialog_config where [id] = N'SelectFromLocation')
    insert into s_combo_dialog_config ([id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], [is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], [user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], [cs_method_id], [sql_query])
    values (N'SelectFromLocation', 0, 0, 0, 1, N'Select Location', null, null, null, null, null, null, 2, 1, 200, 0, null, N'[{ "title": "Name", "data": "Text", "width": 170 },
{ "title": "Pincode", "data": "pincode", "width": 170 },
{ "title": "City", "data": "cityname_Text", "width": 170 },
{ "title": "District", "data": "districtname_Text", "width": 170 },
{ "title": "State", "data": "state_Text", "width": 170 },
{ "title": "Country", "data": "country_Text", "width": 170 }]', 1, N'', N'lgt_sp_SelectArea_Party_Master');
if not exists (select 1 from s_combo_dialog_config where [id] = N'selectItem')
    insert into s_combo_dialog_config ([id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], [is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], [user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], [cs_method_id], [sql_query])
    values (N'selectItem', 0, 0, 0, 1, N'Select Items', null, null, null, null, null, null, 2, 1, 200, 0, null, N'[{ "title": "Items Name", "data": "Text", "width": 170 }]', 1, N'', N'lgt_sp_SelectItemsCn');
if not exists (select 1 from s_combo_dialog_config where [id] = N'selectparty_consignee')
    insert into s_combo_dialog_config ([id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], [is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], [user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], [cs_method_id], [sql_query])
    values (N'selectparty_consignee', 0, 0, 0, 1, N'Select Consignee', null, null, null, null, null, null, 2, 1, 200, 0, null, N'[{ "title": "Consignee", "data": "Text", "width": 170 },
{ "title": "Address", "data": "AddressText", "width": 170 },
{ "title": "Area", "data": "AreaText", "width": 170},{ "title": "Supplier Type", "data": "CustType", "width": 170}]', 1, N'', N'lgt_sp_SelectConsigneeParty');
if not exists (select 1 from s_combo_dialog_config where [id] = N'selectparty_consignor')
    insert into s_combo_dialog_config ([id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], [is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], [user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], [cs_method_id], [sql_query])
    values (N'selectparty_consignor', 0, 0, 0, 1, N'Select Consignor', null, null, null, null, null, null, 2, 1, 200, 0, null, N'[{ "title": "Consignor Name", "data": "Text", "width": 250 },
{ "title": "Address", "data": "AddressText", "width": 250 },
{ "title": "Area", "data": "AreaText", "width": 250 },
{ "title": "Supplier Type", "data": "CustType", "width": 250 }]', 1, N'', N'lgt_sp_Select_ConsignorParty');
if not exists (select 1 from s_combo_dialog_config where [id] = N'selectparty_customer')
    insert into s_combo_dialog_config ([id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], [is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], [user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], [cs_method_id], [sql_query])
    values (N'selectparty_customer', 0, 0, 0, 1, N'Select Customer', null, null, null, null, null, null, 2, 1, 200, 0, null, N'[{ "title": "Customer Name", "data": "Text", "width": 300 }]', 1, N'', N'lgt_sp_SelectCustomerMulti  ');
if not exists (select 1 from s_combo_dialog_config where [id] = N'SelectSupplierParts')
    insert into s_combo_dialog_config ([id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], [is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], [user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], [cs_method_id], [sql_query])
    values (N'SelectSupplierParts', 0, 0, 0, 1, N'Supplier Parts', null, null, null, null, null, null, 2, 1, 200, 0, null, N'[{ "title": "Part No", "data": "Text", "width": 170 },
{ "title": "Part Discription", "data": "part_discription", "width": 170 }]', 1, N'', N'lgt_sp_SelectSupplierParts');
if not exists (select 1 from s_combo_dialog_config where [id] = N'SelectToBranchForVehicleTat')
    insert into s_combo_dialog_config ([id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], [is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], [user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], [cs_method_id], [sql_query])
    values (N'SelectToBranchForVehicleTat', 0, 0, 0, 1, N'Select Branch', null, null, null, null, null, null, 2, 1, 200, 0, null, N'[{ "title": "Branch Name", "data": "Text", "width": 170 }]', 1, N'', N'lgt_sp_SelectBranch_Vehicle_Tat');
if not exists (select 1 from s_combo_dialog_config where [id] = N'SelectToLocation')
    insert into s_combo_dialog_config ([id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], [is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], [user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], [cs_method_id], [sql_query])
    values (N'SelectToLocation', 0, 0, 0, 1, N'Select Location', null, null, null, null, null, null, 2, 1, 200, 0, null, N'[{ "title": "Name", "data": "Text", "width": 170 },
{ "title": "Pincode", "data": "pincode", "width": 170 },
{ "title": "City", "data": "cityname_Text", "width": 170 },
{ "title": "District", "data": "districtname_Text", "width": 170 },
{ "title": "State", "data": "state_Text", "width": 170 },
{ "title": "Country", "data": "country_Text", "width": 170 }]', 1, N'', N'lgt_sp_SelectArea_Party_Master');
if not exists (select 1 from s_combo_dialog_config where [id] = N'SelectVehicleRtoNumberForLhs')
    insert into s_combo_dialog_config ([id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], [is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], [user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], [cs_method_id], [sql_query])
    values (N'SelectVehicleRtoNumberForLhs', 0, 0, 0, 1, N'Vehicle No', null, null, null, null, null, null, 2, 1, 200, 0, null, N'[{ "title": "RTO Number", "data": "Text", "width": 100 },{ "title": "Vehicle Type", "data": "VehicleType_Text", "width": 100 },{ "title": "Vendor Name", "data": "VehicleVendor_Text", "width": 100 }]', 1, N'', N'lgt_sp_SelectVehicleNumber');
if not exists (select 1 from s_combo_dialog_config where [id] = N'SelectVehicleTypeForLhs')
    insert into s_combo_dialog_config ([id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], [is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], [user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], [cs_method_id], [sql_query])
    values (N'SelectVehicleTypeForLhs', 0, 0, 0, 1, N'Vehicle Type', null, null, null, null, null, null, 2, 1, 200, 0, null, N'[{ "title": "Type Id", "data": "Text", "width": 170 }]', 1, N'', N'lgt_sp_SelectVehicleType');
go
