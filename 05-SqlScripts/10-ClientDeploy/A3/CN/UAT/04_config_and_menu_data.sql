/* A3UAT - framework config and menu data copied from WEBTRANS_SWAYAMBHUUAT (2026-10-15 17:30).
   Each table is filled only when it is still empty on A3, so re-running never duplicates. */
set nocount on;
go
if not exists (select 1 from dbo.[s_combo_dialog_config])
begin
set identity_insert dbo.[s_combo_dialog_config] on;
insert into dbo.[s_combo_dialog_config] ([row_id], [id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], [is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], [user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], [cs_method_id], [sql_query]) values (1, N'SelectLoginUserBranches1', 1, 0, 0, 1, N'Select Branches Assigned to User', null, null, null, null, null, null, 2, 1, 200, 1, null, N'[
		 { "title": "Branch Name", "data": "Text", "width": 180 }, 
		 { "title": "Login User", "data": "LoginUser", "width": 150 } 
	]', 1, N'', N'lgt_sp_login_user_branches');
insert into dbo.[s_combo_dialog_config] ([row_id], [id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], [is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], [user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], [cs_method_id], [sql_query]) values (2, N'SelectLoginUserBranches2', 1, 0, 0, 1, N'Select Branches Assigned to User', null, null, null, null, null, null, 2, 1, 200, 1, null, N'[
		 { "title": "Branch Name", "data": "Text", "width": 180 }, 
		 { "title": "Branch Type", "data": "BranchType", "width": 180 } 
	]', 1, N'', N'lgt_sp_all_branches');
insert into dbo.[s_combo_dialog_config] ([row_id], [id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], [is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], [user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], [cs_method_id], [sql_query]) values (3, N'SelectVehicleVendors', 1, 0, 0, 1, N'Select Vehicle Vendors', null, null, null, null, null, null, 2, 1, 200, 1, null, N'[
		 { "title": "Vehicle Vendor", "data": "Text", "width": 180 } 
	]', 1, N'', N'lgt_sp_getVehicleVendors');
insert into dbo.[s_combo_dialog_config] ([row_id], [id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], [is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], [user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], [cs_method_id], [sql_query]) values (4, N'SelectSiteBranchesForControllingBranches1', 1, 0, 0, 1, N'Select Branch(s) Under Controlling Branch(s)', null, null, null, null, null, null, 2, 1, 200, 1, null, N'[
		 { "title": "Site Branch", "data": "Text", "width": 180 }, 
		 { "title": "Branch Id", "data": "BranchId", "width": 130 }, 
		 { "title": "Branch Type", "data": "BranchType", "width": 180 }, 
		 { "title": "Controlling Branch", "data": "ControllingBranchText", "width": 180 } 
	]', 1, N'', N'lgt_sp_getSiteBranchesForControllingBranches');
insert into dbo.[s_combo_dialog_config] ([row_id], [id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], [is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], [user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], [cs_method_id], [sql_query]) values (5, N'SelectSiteBranchesForControllingBranches', 1, 0, 0, 1, N'Select Branch(s) Under Controlling Branch(s)', null, null, null, null, null, null, 2, 1, 200, 1, null, N'[
		 { "title": "Site Branch", "data": "Text", "width": 180 }, 
		 { "title": "Branch Id", "data": "BranchId", "width": 130 }, 
		 { "title": "Branch Type", "data": "BranchType", "width": 180 }, 
		 { "title": "Controlling Branch", "data": "ControllingBranchText", "width": 180 } 
	]', 1, N'', N'lgt_sp_getSiteBranchesForControllingBranches');
insert into dbo.[s_combo_dialog_config] ([row_id], [id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], [is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], [user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], [cs_method_id], [sql_query]) values (6, N'SelectControllingBranches1', 1, 0, 0, 1, N'Select Controlling Branch(s)', null, null, null, null, null, null, 2, 1, 200, 1, null, N'[
		 { "title": "Controlling Branch", "data": "Text", "width": 150 }, 
		 { "title": "Branch Id", "data": "BranchId", "width": 180 } 
	]', 1, N'', N'lgt_sp_getControllingBranches');
insert into dbo.[s_combo_dialog_config] ([row_id], [id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], [is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], [user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], [cs_method_id], [sql_query]) values (7, N'SelectControllingBranches', 1, 0, 0, 1, N'Select Controlling Branch(s)', null, null, null, null, null, null, 2, 1, 200, 1, null, N'[
		 { "title": "Controlling Branch", "data": "Text", "width": 150 }, 
		 { "title": "Branch Id", "data": "BranchId", "width": 180 } 
	]', 1, N'', N'lgt_sp_getControllingBranches');
insert into dbo.[s_combo_dialog_config] ([row_id], [id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], [is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], [user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], [cs_method_id], [sql_query]) values (8, N'SelectVehicleNos', 1, 0, 0, 1, N'Select Vehicle(s)', null, null, null, null, null, null, 2, 1, 200, 1, null, N'[{ "title": "Vendor RTO No", "data": "Text", "width": 170 }, 
	 { "title": "Vehicle Type", "data": "VehicleType", "width": 200 },
	 { "title": "Vehicle Vendor", "data": "VehicleVendor", "width": 200 }
	 ]', 1, N'', N'lgt_sp_SelectVehicleNos');
insert into dbo.[s_combo_dialog_config] ([row_id], [id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], [is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], [user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], [cs_method_id], [sql_query]) values (9, N'SelectAllLedgersByType', 1, 0, 0, 1, N'Select All Ledgers', null, null, null, null, null, null, 2, 1, 200, 1, null, N'[
		 { "title": "Ledger Name", "data": "Text", "width": 150 }
	]', 1, N'', N'lgt_sp_getAllLedgersByType');
insert into dbo.[s_combo_dialog_config] ([row_id], [id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], [is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], [user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], [cs_method_id], [sql_query]) values (10, N'SelectCollArea', 1, 0, 0, 1, N'Select Area', null, null, null, null, null, null, 2, 1, 200, 1, null, N'[{ "title": "Area Name", "data": "Text", "width": 170 }]', 1, N'', N'lgt_sp_SelectCollArea');
insert into dbo.[s_combo_dialog_config] ([row_id], [id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], [is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], [user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], [cs_method_id], [sql_query]) values (11, N'SelectAllDivisionForReports', 1, 0, 0, 1, N'Select All Division', null, null, null, null, null, null, 2, 1, 200, 1, null, N'[
		 { "title": "Division Name", "data": "Text", "width": 150 }
	]', 1, N'', N'lgt_sp_getAllDivisionForReports');
insert into dbo.[s_combo_dialog_config] ([row_id], [id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], [is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], [user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], [cs_method_id], [sql_query]) values (12, N'SelectAllZoneForReports', 1, 0, 0, 1, N'Select All Zone', null, null, null, null, null, null, 2, 1, 200, 1, null, N'[
		 { "title": "Zone Name", "data": "Text", "width": 150 },
		 { "title": "Division Name", "data": "DivisionText", "width": 150 }
	]', 1, N'', N'lgt_sp_getAllZoneForReports');
insert into dbo.[s_combo_dialog_config] ([row_id], [id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], [is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], [user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], [cs_method_id], [sql_query]) values (13, N'SelectControllingBranchesCustom', 1, 0, 0, 1, N'Select Clusture OU(s)', null, null, null, null, null, null, 2, 1, 200, 1, null, N'[
		 { "title": "Clusture Branch", "data": "Text", "width": 150 }, 
		 { "title": "Clusture Id", "data": "BranchId", "width": 180 } ,
		 { "title": "Zone", "data": "ZoneText", "width": 180 } ,
		 { "title": "Division", "data": "DivisionText", "width": 180 } 

	]', 1, N'', N'lgt_sp_getControllingBranchesCustom');
insert into dbo.[s_combo_dialog_config] ([row_id], [id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], [is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], [user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], [cs_method_id], [sql_query]) values (14, N'SelectSiteBranchesForControllingBranchesCustom', 1, 0, 0, 1, N'Select OU(s) Under Clusture ', null, null, null, null, null, null, 2, 1, 200, 1, null, N'[
		 { "title": "OU Name", "data": "Text", "width": 180 }, 
		 { "title": "OU Id", "data": "BranchId", "width": 130 }, 
		 { "title": "OU Type", "data": "BranchType", "width": 180 }, 
		 { "title": "Clusture Branch", "data": "ControllingBranchText", "width": 180 } ,
		 { "title": "Zone", "data": "ZoneText", "width": 180 } ,
		 { "title": "Division", "data": "DivisionText", "width": 180 }
	]', 1, N'', N'lgt_sp_getSiteBranchesForControllingBranchesCustom');
insert into dbo.[s_combo_dialog_config] ([row_id], [id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], [is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], [user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], [cs_method_id], [sql_query]) values (15, N'select_Billing_party', 0, 0, 0, 1, N'Select Billing Party', null, null, null, null, null, null, 2, 1, 200, 0, null, N'[{ "title": "Party Name", "data": "Text", "width": 170 },
{ "title": "Address", "data": "AddressText", "width": 170 },
{ "title": "Area", "data": "AreaText", "width": 170 }]', 1, N'', N'lgt_sp_SelectPartyForIndent');
insert into dbo.[s_combo_dialog_config] ([row_id], [id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], [is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], [user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], [cs_method_id], [sql_query]) values (16, N'SelectFromBranch', 0, 0, 0, 1, N'From Branch', null, null, null, null, null, null, 2, 1, 200, 0, null, N'[{ "title": "Branch Name", "data": "Text", "width": 170 }]', 1, N'', N'lgt_sp_SelectBranch');
insert into dbo.[s_combo_dialog_config] ([row_id], [id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], [is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], [user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], [cs_method_id], [sql_query]) values (17, N'SelectFromLocation', 0, 0, 0, 1, N'Select Location', null, null, null, null, null, null, 2, 1, 200, 0, null, N'[{ "title": "Name", "data": "Text", "width": 170 },
{ "title": "Pincode", "data": "pincode", "width": 170 },
{ "title": "City", "data": "cityname_Text", "width": 170 },
{ "title": "District", "data": "districtname_Text", "width": 170 },
{ "title": "State", "data": "state_Text", "width": 170 },
{ "title": "Country", "data": "country_Text", "width": 170 }]', 1, N'', N'lgt_sp_SelectArea_Party_Master');
insert into dbo.[s_combo_dialog_config] ([row_id], [id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], [is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], [user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], [cs_method_id], [sql_query]) values (18, N'selectItem', 0, 0, 0, 1, N'Select Items', null, null, null, null, null, null, 2, 1, 200, 0, null, N'[{ "title": "Items Name", "data": "Text", "width": 170 }]', 1, N'', N'lgt_sp_SelectItemsCn');
insert into dbo.[s_combo_dialog_config] ([row_id], [id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], [is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], [user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], [cs_method_id], [sql_query]) values (19, N'selectparty_consignee', 0, 0, 0, 1, N'Select Consignee', null, null, null, null, null, null, 2, 1, 200, 0, null, N'[{ "title": "Consignee", "data": "Text", "width": 170 },
{ "title": "Address", "data": "AddressText", "width": 170 },
{ "title": "Area", "data": "AreaText", "width": 170},{ "title": "Supplier Type", "data": "CustType", "width": 170}]', 1, N'', N'lgt_sp_SelectConsigneeParty');
insert into dbo.[s_combo_dialog_config] ([row_id], [id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], [is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], [user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], [cs_method_id], [sql_query]) values (20, N'selectparty_consignor', 0, 0, 0, 1, N'Select Consignor', null, null, null, null, null, null, 2, 1, 200, 0, null, N'[{ "title": "Consignor Name", "data": "Text", "width": 250 },
{ "title": "Address", "data": "AddressText", "width": 250 },
{ "title": "Area", "data": "AreaText", "width": 250 },
{ "title": "Supplier Type", "data": "CustType", "width": 250 }]', 1, N'', N'lgt_sp_Select_ConsignorParty');
insert into dbo.[s_combo_dialog_config] ([row_id], [id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], [is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], [user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], [cs_method_id], [sql_query]) values (21, N'selectparty_customer', 0, 0, 0, 1, N'Select Customer', null, null, null, null, null, null, 2, 1, 200, 0, null, N'[{ "title": "Customer Name", "data": "Text", "width": 300 }]', 1, N'', N'lgt_sp_SelectCustomerMulti  ');
insert into dbo.[s_combo_dialog_config] ([row_id], [id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], [is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], [user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], [cs_method_id], [sql_query]) values (22, N'SelectSupplierParts', 0, 0, 0, 1, N'Supplier Parts', null, null, null, null, null, null, 2, 1, 200, 0, null, N'[{ "title": "Part No", "data": "Text", "width": 170 },
{ "title": "Part Discription", "data": "part_discription", "width": 170 }]', 1, N'', N'lgt_sp_SelectSupplierParts');
insert into dbo.[s_combo_dialog_config] ([row_id], [id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], [is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], [user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], [cs_method_id], [sql_query]) values (23, N'SelectToBranchForVehicleTat', 0, 0, 0, 1, N'Select Branch', null, null, null, null, null, null, 2, 1, 200, 0, null, N'[{ "title": "Branch Name", "data": "Text", "width": 170 }]', 1, N'', N'lgt_sp_SelectBranch_Vehicle_Tat');
insert into dbo.[s_combo_dialog_config] ([row_id], [id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], [is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], [user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], [cs_method_id], [sql_query]) values (24, N'SelectToLocation', 0, 0, 0, 1, N'Select Location', null, null, null, null, null, null, 2, 1, 200, 0, null, N'[{ "title": "Name", "data": "Text", "width": 170 },
{ "title": "Pincode", "data": "pincode", "width": 170 },
{ "title": "City", "data": "cityname_Text", "width": 170 },
{ "title": "District", "data": "districtname_Text", "width": 170 },
{ "title": "State", "data": "state_Text", "width": 170 },
{ "title": "Country", "data": "country_Text", "width": 170 }]', 1, N'', N'lgt_sp_SelectArea_Party_Master');
insert into dbo.[s_combo_dialog_config] ([row_id], [id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], [is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], [user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], [cs_method_id], [sql_query]) values (25, N'SelectVehicleRtoNumberForLhs', 0, 0, 0, 1, N'Vehicle No', null, null, null, null, null, null, 2, 1, 200, 0, null, N'[{ "title": "RTO Number", "data": "Text", "width": 100 },{ "title": "Vehicle Type", "data": "VehicleType_Text", "width": 100 },{ "title": "Vendor Name", "data": "VehicleVendor_Text", "width": 100 }]', 1, N'', N'lgt_sp_SelectVehicleNumber');
insert into dbo.[s_combo_dialog_config] ([row_id], [id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], [is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], [user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], [cs_method_id], [sql_query]) values (26, N'SelectVehicleTypeForLhs', 0, 0, 0, 1, N'Vehicle Type', null, null, null, null, null, null, 2, 1, 200, 0, null, N'[{ "title": "Type Id", "data": "Text", "width": 170 }]', 1, N'', N'lgt_sp_SelectVehicleType');
set identity_insert dbo.[s_combo_dialog_config] off;
print 'filled s_combo_dialog_config (26 rows)';
end
go
if not exists (select 1 from dbo.[s_logical_sql_config])
begin
set identity_insert dbo.[s_logical_sql_config] on;
insert into dbo.[s_logical_sql_config] ([row_id], [sql_logical_id], [version], [active], [version_comments], [sql_actual_name], [sql_type], [sql_query], [create_date], [modify_date]) values (1, N'rpt_booking_register', 0, 1, N'standard version org from dnx', N'lgt_sp_booking_register_grid', 0, null, '2026-02-24T19:00:44.737', '2026-02-24T19:00:44.737');
insert into dbo.[s_logical_sql_config] ([row_id], [sql_logical_id], [version], [active], [version_comments], [sql_actual_name], [sql_type], [sql_query], [create_date], [modify_date]) values (2, N'rpt_booking_register', 1, 0, N'BATCO version with extendeded data model', N'lgt_sp_booking_register_grid_custom1', 0, null, '2026-02-24T19:00:44.780', '2026-02-24T19:00:44.780');
insert into dbo.[s_logical_sql_config] ([row_id], [sql_logical_id], [version], [active], [version_comments], [sql_actual_name], [sql_type], [sql_query], [create_date], [modify_date]) values (3, N'rpt_booking_register', 2, 0, N'CTS version with extendeded data model', N'lgt_sp_booking_register_grid_custom2', 0, null, '2026-02-24T19:00:44.783', '2026-02-24T19:00:44.783');
insert into dbo.[s_logical_sql_config] ([row_id], [sql_logical_id], [version], [active], [version_comments], [sql_actual_name], [sql_type], [sql_query], [create_date], [modify_date]) values (4, N'rpt_gdm_summary', 0, 1, N'initial version', N'lgt_sp_gdm_summary_grid', 0, null, '2026-02-24T19:00:45.143', '2026-02-24T19:00:45.143');
insert into dbo.[s_logical_sql_config] ([row_id], [sql_logical_id], [version], [active], [version_comments], [sql_actual_name], [sql_type], [sql_query], [create_date], [modify_date]) values (5, N'rpt_lhs_register', 0, 1, N'initial version', N'lgt_sp_lhs_register_grid', 0, null, '2026-02-24T19:00:45.463', '2026-02-24T19:00:45.463');
insert into dbo.[s_logical_sql_config] ([row_id], [sql_logical_id], [version], [active], [version_comments], [sql_actual_name], [sql_type], [sql_query], [create_date], [modify_date]) values (6, N'rpt_lr_transaction_history', 0, 1, N'initial version', N'lgt_sp_lr_tracking_grid', 0, null, '2026-02-24T19:00:45.850', '2026-02-24T19:00:45.850');
insert into dbo.[s_logical_sql_config] ([row_id], [sql_logical_id], [version], [active], [version_comments], [sql_actual_name], [sql_type], [sql_query], [create_date], [modify_date]) values (7, N'rpt_gdm_register_detail', 0, 1, N'initial version', N'lgt_sp_gdm_register_detail', 0, null, '2026-02-24T19:00:48.250', '2026-02-24T19:00:48.250');
insert into dbo.[s_logical_sql_config] ([row_id], [sql_logical_id], [version], [active], [version_comments], [sql_actual_name], [sql_type], [sql_query], [create_date], [modify_date]) values (8, N'rpt_gdm_register_summary', 0, 1, N'initial version', N'lgt_sp_gdm_register_summary', 0, null, '2026-02-24T19:00:48.613', '2026-02-24T19:00:48.613');
insert into dbo.[s_logical_sql_config] ([row_id], [sql_logical_id], [version], [active], [version_comments], [sql_actual_name], [sql_type], [sql_query], [create_date], [modify_date]) values (9, N'rpt_godown_stock_detail', 0, 1, N'standard version not for specific client', N'lgt_sp_godown_stock_detail_grid', 0, null, '2026-02-24T19:00:50.573', '2026-02-24T19:00:50.573');
insert into dbo.[s_logical_sql_config] ([row_id], [sql_logical_id], [version], [active], [version_comments], [sql_actual_name], [sql_type], [sql_query], [create_date], [modify_date]) values (10, N'rpt_godown_stock_summary', 0, 1, N'standard version not for specific client', N'lgt_sp_godown_stock_summary_grid', 0, null, '2026-02-24T19:00:53.273', '2026-02-24T19:00:53.273');
insert into dbo.[s_logical_sql_config] ([row_id], [sql_logical_id], [version], [active], [version_comments], [sql_actual_name], [sql_type], [sql_query], [create_date], [modify_date]) values (11, N'rpt_to_pay_paid_pending_detail', 0, 1, N'standard version not for specific client', N'lgt_sp_to_pay_paid_pending_detail_grid', 0, null, '2026-02-24T19:00:55.683', '2026-02-24T19:00:55.683');
insert into dbo.[s_logical_sql_config] ([row_id], [sql_logical_id], [version], [active], [version_comments], [sql_actual_name], [sql_type], [sql_query], [create_date], [modify_date]) values (12, N'rpt_payabale_outstanding_detail', 0, 1, N'standard version not for specific client', N'rpt_payabale_outstanding_detail_grid', 0, null, '2026-02-24T19:00:58.023', '2026-02-24T19:00:58.023');
insert into dbo.[s_logical_sql_config] ([row_id], [sql_logical_id], [version], [active], [version_comments], [sql_actual_name], [sql_type], [sql_query], [create_date], [modify_date]) values (13, N'rpt_receivable_outstanding_detail', 0, 1, N'standard version not for specific client', N'rpt_receivable_outstanding_detail_grid', 0, null, '2026-02-24T19:00:59.383', '2026-02-24T19:00:59.383');
insert into dbo.[s_logical_sql_config] ([row_id], [sql_logical_id], [version], [active], [version_comments], [sql_actual_name], [sql_type], [sql_query], [create_date], [modify_date]) values (14, N'rpt_dcs_register_detail', 0, 1, N'standard version not for specific client', N'lgt_sp_dcs_register_detail_grid', 0, null, '2026-02-24T19:01:00.527', '2026-02-24T19:01:00.527');
insert into dbo.[s_logical_sql_config] ([row_id], [sql_logical_id], [version], [active], [version_comments], [sql_actual_name], [sql_type], [sql_query], [create_date], [modify_date]) values (15, N'rpt_dcs_register_summary', 0, 1, N'standard version not for specific client', N'lgt_sp_dcs_register_summary_grid', 0, null, '2026-02-24T19:01:01.773', '2026-02-24T19:01:01.773');
insert into dbo.[s_logical_sql_config] ([row_id], [sql_logical_id], [version], [active], [version_comments], [sql_actual_name], [sql_type], [sql_query], [create_date], [modify_date]) values (16, N'rpt_drs_register_detail', 0, 1, N'standard version not for specific client', N'lgt_sp_drs_register_detail_grid', 0, null, '2026-02-24T19:01:02.950', '2026-02-24T19:01:02.950');
insert into dbo.[s_logical_sql_config] ([row_id], [sql_logical_id], [version], [active], [version_comments], [sql_actual_name], [sql_type], [sql_query], [create_date], [modify_date]) values (17, N'rpt_drs_register_summary', 0, 1, N'standard version not for specific client', N'lgt_sp_drs_register_summary_grid', 0, null, '2026-02-24T19:01:04.230', '2026-02-24T19:01:04.230');
insert into dbo.[s_logical_sql_config] ([row_id], [sql_logical_id], [version], [active], [version_comments], [sql_actual_name], [sql_type], [sql_query], [create_date], [modify_date]) values (18, N'rpt_cash_statement_detail', 0, 1, N'standard version not for specific client', N'lgt_sp_cash_statement_detail_grid', 0, null, '2026-02-24T19:01:05.477', '2026-02-24T19:01:05.477');
insert into dbo.[s_logical_sql_config] ([row_id], [sql_logical_id], [version], [active], [version_comments], [sql_actual_name], [sql_type], [sql_query], [create_date], [modify_date]) values (19, N'rpt_lcm_register_detail', 0, 1, N'standard version not for specific client', N'lgt_sp_lcm_register_detail_grid', 0, null, '2026-02-24T19:01:08.417', '2026-02-24T19:01:08.417');
insert into dbo.[s_logical_sql_config] ([row_id], [sql_logical_id], [version], [active], [version_comments], [sql_actual_name], [sql_type], [sql_query], [create_date], [modify_date]) values (20, N'rpt_receivable_outstanding_detail_custom', 0, 1, N'standard version not for specific client', N'rpt_receivable_outstanding_detail_grid_custom', 0, null, '2026-02-24T19:01:15.153', '2026-02-24T19:01:15.153');
insert into dbo.[s_logical_sql_config] ([row_id], [sql_logical_id], [version], [active], [version_comments], [sql_actual_name], [sql_type], [sql_query], [create_date], [modify_date]) values (21, N'rpt_payabale_outstanding_detail_custom', 0, 1, N'standard version not for specific client', N'rpt_payabale_outstanding_detail_grid_custom', 0, null, '2026-02-24T19:01:16.400', '2026-02-24T19:01:16.400');
set identity_insert dbo.[s_logical_sql_config] off;
print 'filled s_logical_sql_config (21 rows)';
end
go
if not exists (select 1 from dbo.[s_report_config])
begin
set identity_insert dbo.[s_report_config] on;
insert into dbo.[s_report_config] ([row_id], [report_id], [report_type], [active], [title], [logical_sql_id], [pageload_method_name], [comments], [create_date], [modify_date]) values (1, N'booking_register', 0, 1, N'Booking Register', N'rpt_booking_register', N'getBookingRegisterPageData', N'inserted', '2026-02-24T19:00:46.253', '2026-02-24T19:00:46.253');
insert into dbo.[s_report_config] ([row_id], [report_id], [report_type], [active], [title], [logical_sql_id], [pageload_method_name], [comments], [create_date], [modify_date]) values (2, N'gdm_summary', 0, 1, N'Gdm Summary', N'rpt_gdm_summary', N'getGdmSummaryPageData', N'inserted', '2026-02-24T19:00:46.660', '2026-02-24T19:00:46.660');
insert into dbo.[s_report_config] ([row_id], [report_id], [report_type], [active], [title], [logical_sql_id], [pageload_method_name], [comments], [create_date], [modify_date]) values (3, N'lhs_register', 0, 1, N'Lhs Register', N'rpt_lhs_register', N'getLhsRegisterPageData', N'inserted', '2026-02-24T19:00:47.030', '2026-02-24T19:00:47.030');
insert into dbo.[s_report_config] ([row_id], [report_id], [report_type], [active], [title], [logical_sql_id], [pageload_method_name], [comments], [create_date], [modify_date]) values (4, N'lr_transaction_history', 0, 1, N'Lr Transaction History', N'rpt_lr_transaction_history', N'getLrTransactionHistoryPageData', N'inserted', '2026-02-24T19:00:47.440', '2026-02-24T19:00:47.440');
insert into dbo.[s_report_config] ([row_id], [report_id], [report_type], [active], [title], [logical_sql_id], [pageload_method_name], [comments], [create_date], [modify_date]) values (5, N'gdm_register_detail', 0, 1, N'Gdm Register', N'rpt_gdm_register_detail', N'getGdmRegisterPageData', N'updated', '2026-02-24T19:00:48.973', '2026-02-24T19:00:51.677');
insert into dbo.[s_report_config] ([row_id], [report_id], [report_type], [active], [title], [logical_sql_id], [pageload_method_name], [comments], [create_date], [modify_date]) values (6, N'gdm_register_summary', 0, 1, N'Gdm Register', N'rpt_gdm_register_summary', N'getGdmRegisterPageData', N'updated', '2026-02-24T19:00:49.380', '2026-02-24T19:00:52.063');
insert into dbo.[s_report_config] ([row_id], [report_id], [report_type], [active], [title], [logical_sql_id], [pageload_method_name], [comments], [create_date], [modify_date]) values (7, N'godown_stock_detail', 0, 1, N'Godown Stock Detail', N'rpt_godown_stock_detail', N'getGodownStockPageData', N'inserted', '2026-02-24T19:00:53.660', '2026-02-24T19:00:53.660');
insert into dbo.[s_report_config] ([row_id], [report_id], [report_type], [active], [title], [logical_sql_id], [pageload_method_name], [comments], [create_date], [modify_date]) values (8, N'godown_stock_summary', 0, 1, N'Godown Stock Summary', N'rpt_godown_stock_summary', N'getGodownStockPageData', N'inserted', '2026-02-24T19:00:54.073', '2026-02-24T19:00:54.073');
insert into dbo.[s_report_config] ([row_id], [report_id], [report_type], [active], [title], [logical_sql_id], [pageload_method_name], [comments], [create_date], [modify_date]) values (9, N'to_pay_paid_pending_detail', 0, 1, N'To Pay/Paid Outstanding', N'rpt_to_pay_paid_pending_detail', N'getToPayPaidPendingPageData', N'inserted', '2026-02-24T19:00:55.293', '2026-02-24T19:00:55.293');
insert into dbo.[s_report_config] ([row_id], [report_id], [report_type], [active], [title], [logical_sql_id], [pageload_method_name], [comments], [create_date], [modify_date]) values (10, N'payabale_outstanding_detail', 0, 1, N'Payable Outstanding Detail', N'rpt_payabale_outstanding_detail', N'getPayabaleOutstandingPageData', N'inserted', '2026-02-24T19:00:57.663', '2026-02-24T19:00:57.663');
insert into dbo.[s_report_config] ([row_id], [report_id], [report_type], [active], [title], [logical_sql_id], [pageload_method_name], [comments], [create_date], [modify_date]) values (11, N'receivable_outstanding_detail', 0, 1, N'Receivable Outstanding Detail', N'rpt_receivable_outstanding_detail', N'getReceivableOutstandingPageData', N'inserted', '2026-02-24T19:00:59.013', '2026-02-24T19:00:59.013');
insert into dbo.[s_report_config] ([row_id], [report_id], [report_type], [active], [title], [logical_sql_id], [pageload_method_name], [comments], [create_date], [modify_date]) values (12, N'dcs_register_detail', 0, 1, N'DCS Register Detail', N'rpt_dcs_register_detail', N'getDCSRegisterPageData', N'inserted', '2026-02-24T19:01:00.160', '2026-02-24T19:01:00.160');
insert into dbo.[s_report_config] ([row_id], [report_id], [report_type], [active], [title], [logical_sql_id], [pageload_method_name], [comments], [create_date], [modify_date]) values (13, N'dcs_register_summary', 0, 1, N'DCS Register Summary', N'rpt_dcs_register_summary', N'getDCSRegisterPageData', N'inserted', '2026-02-24T19:01:01.407', '2026-02-24T19:01:01.407');
insert into dbo.[s_report_config] ([row_id], [report_id], [report_type], [active], [title], [logical_sql_id], [pageload_method_name], [comments], [create_date], [modify_date]) values (14, N'drs_register_detail', 0, 1, N'DRS Register Detail', N'rpt_drs_register_detail', N'getDRSRegisterPageData', N'inserted', '2026-02-24T19:01:02.580', '2026-02-24T19:01:02.580');
insert into dbo.[s_report_config] ([row_id], [report_id], [report_type], [active], [title], [logical_sql_id], [pageload_method_name], [comments], [create_date], [modify_date]) values (15, N'drs_register_summary', 0, 1, N'DRS Register Summary', N'rpt_drs_register_summary', N'getDRSRegisterPageData', N'inserted', '2026-02-24T19:01:03.877', '2026-02-24T19:01:03.877');
insert into dbo.[s_report_config] ([row_id], [report_id], [report_type], [active], [title], [logical_sql_id], [pageload_method_name], [comments], [create_date], [modify_date]) values (16, N'cash_statement_detail', 0, 1, N'Cash Statement', N'rpt_cash_statement_detail', N'getCashStatementPageData', N'inserted', '2026-02-24T19:01:05.087', '2026-02-24T19:01:05.087');
insert into dbo.[s_report_config] ([row_id], [report_id], [report_type], [active], [title], [logical_sql_id], [pageload_method_name], [comments], [create_date], [modify_date]) values (17, N'lcm_register_detail', 0, 1, N'LCM Register', N'rpt_lcm_register_detail', N'getLCMRegisterPageData', N'inserted', '2026-02-24T19:01:08.030', '2026-02-24T19:01:08.030');
insert into dbo.[s_report_config] ([row_id], [report_id], [report_type], [active], [title], [logical_sql_id], [pageload_method_name], [comments], [create_date], [modify_date]) values (18, N'receivable_outstanding_detail_custom', 0, 1, N'Receivable Outstanding Detail', N'rpt_receivable_outstanding_detail_custom', N'getReceivableOutstandingCustomPageData', N'inserted', '2026-02-24T19:01:14.767', '2026-02-24T19:01:14.767');
insert into dbo.[s_report_config] ([row_id], [report_id], [report_type], [active], [title], [logical_sql_id], [pageload_method_name], [comments], [create_date], [modify_date]) values (19, N'payabale_outstanding_detail_custom', 0, 1, N'Payable Outstanding Detail', N'rpt_payabale_outstanding_detail_custom', N'getPayabaleOutstandingCustomPageData', N'inserted', '2026-02-24T19:01:16.017', '2026-02-24T19:01:16.017');
set identity_insert dbo.[s_report_config] off;
print 'filled s_report_config (19 rows)';
end
go
if not exists (select 1 from dbo.[s_report_column_config])
begin
set identity_insert dbo.[s_report_column_config] on;
insert into dbo.[s_report_column_config] ([row_id], [column_config2report], [version], [active], [column_definations], [report_unique_column], [comments], [create_date], [modify_date]) values (1, 1, 0, 1, N'[
		{ "headerName":"LR NO", "field": "GcNo" },
		{ "headerName":"DATE", "field": "GcDate" },
		{ "headerName":"FROM BRANCH", "field": "FromBranch" },
		{ "headerName":"TO BRANCH", "field": "ToBranch" },
		{ "headerName":"CONSIGNER", "field": "Consignor" },
		{ "headerName":"CONSIGNEE", "field": "Consignee" },
		{ "headerName":"BILLING PARTY", "field": "BillingParty" },
		{ "headerName":"DELIVERY AT", "field": "DeliveryArea" },
		{ "headerName":"DELIVERY PINCODE", "field": "DeliveryPincode" },
		{ "headerName":"QTY", "field": "Quantity" },	 
		{ "headerName":"ACTUAL WT", "field": "Weight" },
		{ "headerName":"CHARGE WT", "field": "ChargedWeight" },	 
		{ "headerName":"INV NO", "field": "InvoiceNos" },
		{ "headerName":"INV VALUE", "field": "InvoiceValue" },
		{ "headerName":"PAY TYPE", "field": "PayType" },
		{ "headerName":"MODE", "field": "transport_mode" },
		{ "headerName":"STATUS", "field": "custom_status" },
		{ "headerName":"POD STATUS WITH DATE", "field": "pod_status" },
		{ "headerName":"LAST STATUS DATE", "field": "last_status_date" },	 
		{ "headerName":"SCHEDULE DATE", "field": "scheduled_date" },
		{ "headerName":"REMARK", "field": "remarks" },
		{ "headerName":"Ref No", "field": "reference_no" }        
	]', N'GcNo', N'DNX orginated colmns made as std version 0', '2026-02-24T19:00:46.260', '2026-02-24T19:00:46.260');
insert into dbo.[s_report_column_config] ([row_id], [column_config2report], [version], [active], [column_definations], [report_unique_column], [comments], [create_date], [modify_date]) values (2, 1, 1, 0, N'[
      { "headerName": "Gc Date", "field": "GcDate" },
      { "headerName": "GcNo", "field": "GcNo" }, 
      { "headerName": "Pay Type", "field": "PayType" },
      { "headerName": "Paid Cs", "field": "PaidCs" },
      { "headerName": "Cash Invoice", "field": "CashInvoice" },
      { "headerName": "Cash Invoice Date", "field": "CashInvoiceDate" },
      { "headerName": "From Controlling Branch", "field": "FromCntrBranchName" },
      { "headerName": "From Branch", "field": "FromBranch" },
      { "headerName": "To Controlling Branch", "field": "ToCntrBranchName" },    
      { "headerName": "To Branch", "field": "ToBranch" },
      { "headerName": "Delivery Type", "field": "DeliveryType" },
      { "headerName": "Consignor", "field": "Consignor" },
      { "headerName": "Consignee", "field": "Consignee" },
      { "headerName": "Billing Party", "field": "BillingParty" },
      { "headerName": "Rate", "field": "Rate" },
      { "headerName": "Quantity", "field": "Quantity" },
      { "headerName": "Actual Weight", "field": "ActualWeight" },
      { "headerName": "Charged Weight", "field": "ChargedWeight" },
      { "headerName": "Eway Bill No", "field": "EwayBillNo" },
      { "headerName": "User Name", "field": "UserName" },
      { "headerName": "Quotation No", "field": "QuotationNo" },
      { "headerName": "Invoice Nos", "field": "InvoiceNos" },
      { "headerName": "Item Descriptions", "field": "ItemDescriptions" },
      { "headerName": "Freight", "field": "Freight" },
      { "headerName": "BC", "field": "BC" },
      { "headerName": "Hamali", "field": "Hamali" },
      { "headerName": "Door Delivery", "field": "DoorDel" },
      { "headerName": "Handling", "field": "Handling" },
      { "headerName": "Cartaige", "field": "Cartaige" },
      { "headerName": "Bulky", "field": "Bulky" },
      { "headerName": "Covid", "field": "Covid" },
      { "headerName": "Others", "field": "Others" },
      { "headerName": "GrandTotal", "field": "GrandTotal" }        
	]', N'GcNo', N'BATCO orginated columns made as version 1', '2026-02-24T19:00:46.267', '2026-02-24T19:00:46.267');
insert into dbo.[s_report_column_config] ([row_id], [column_config2report], [version], [active], [column_definations], [report_unique_column], [comments], [create_date], [modify_date]) values (3, 1, 2, 0, N'[
		{ "headerName": "GC no","field":"lr_id" },
		{ "headerName": "GC Date","field":"lr_date" },
		{ "headerName": "Ref No","field":"reference_no" },
		{ "headerName": "From Branch","field":"from_branch_name" },
		{ "headerName": "To Branch","field":"to_branch_name" },
		{ "headerName": "Consigner","field":"consigner" },
		{ "headerName": "Consigner GST No","field":"consigner_gst_no" },
		{ "headerName": "Consignee","field":"consignee" },
		{ "headerName": "Consignee GST No","field":"consignee_gst_no" },
		{ "headerName": "Billling Party","field":"billing_party" },
		{ "headerName": "Billing Party GST No","field":"billing_party_gst_no" },
		{ "headerName": "Billing Station","field":"billing_station" },
		{ "headerName": "Sales Executive","field":"sales_executive" },
		{ "headerName": "Coll Type","field":"collection_type" },
		{ "headerName": "Del Type","field":"delivery_type" },
		{ "headerName": "Item Description","field":"item_descriptions" },
		{ "headerName": "Packing Type","field":"packing_type" },
		{ "headerName": "Quantity","field":"total_quantity" },
		{ "headerName": "Weight","field":"total_actual_weight" },
		{ "headerName": "Charged Weight","field":"total_charged_weight" },
		{ "headerName": "GC Amount","field":"gc_amount" },
		{ "headerName": "Deduction","field":"deduction_amount" },
		{ "headerName": "Net Amount","field":"net_amount" },
		{ "headerName": "CGST","field":"cgst_amount" },
		{ "headerName": "SGST","field":"sgst_amount" },
		{ "headerName": "IGST","field":"igst_amount" },
		{ "headerName": "Service Tax","field":"service_tax" },
		{ "headerName": "Invoice Nos","field":"invoice_nos" },
		{ "headerName": "Invoice Value","field":"invoice_value" },
		{ "headerName": "Pay Type","field":"pay_type" },
		{ "headerName": "Eway Bill No","field":"eway_bill_no" },
		{ "headerName": "DS No","field":"ds_id" },
		{ "headerName": "DS Date","field":"ds_date" },
		{ "headerName": "Del Date","field":"pod_upload_date" },
		{ "headerName": "Bill No","field":"bill_no" },
		{ "headerName": "Bill Date","field":"bill_date" },
		{ "headerName": "CS No","field":"cs_no" },
		{ "headerName": "MR No","field":"mr_no" },
		{ "headerName": "Delivery At","field":"delivery_area" },
		{ "headerName": "GC Type","field":"gc_type" },
		{ "headerName": "LCM No","field":"lcm_id" },
		{ "headerName": "LCM Date","field":"lcm_date" },
		{ "headerName": "Gdm Id","field":"gdm_id", "columnDrilldownSpec": { "navigateType": "newtab", "navigateTag": "GdmEntry", "entityRowIdField" : "gdm_row_id", "entityDocIdField": "gdm_id" } },				
		{ "headerName": "TCS No","field":"lhs_no", "columnDrilldownSpec": { "navigateType": "newtab", "navigateTag": "LhsEntry", "entityRowIdField" : "lhs_row_id", "entityDocIdField": "lhs_no" } },
		{ "headerName": "TUR No","field":"tur_no" },
		{ "headerName": "TUR Date","field":"tur_date" },
		{ "headerName": "DRS No","field":"drs_no" },
		{ "headerName": "DRS Date","field":"drs_date" },
		{ "headerName": "DRS Closed No","field":"settlement_no" },
		{ "headerName": "DRS Closed Date","field":"settlement_date" },
		{ "headerName": "User Name","field":"user_name" },
		{ "headerName": "Rec Date","field":"rec_date" },
		{ "headerName": "POD Upload","field":"pod_status" }
	]', N'GcNo', N'CTS orginated columns made as version 2', '2026-02-24T19:00:46.270', '2026-02-24T19:00:46.270');
insert into dbo.[s_report_column_config] ([row_id], [column_config2report], [version], [active], [column_definations], [report_unique_column], [comments], [create_date], [modify_date]) values (4, 2, 0, 1, N'[
			{ "headerName": "Gdm To", "field": "ToBranchName" },
			{ "headerName": "Gdm No", "field": "GdmNo" },
			{ "headerName": "Date", "field": "GdmDate" },
			{ "headerName": "Vehicle No", "field": "VehicleRtoNo" },
			{ "headerName": "From", "field": "FromBranchName" },
			{ "headerName": "GC Count", "field": "GCCount" },
			{ "headerName": "Weight", "field": "GdmWeight" },
			{ "headerName": "Quantity", "field": "GdmQuantity" },
			{ "headerName": "To Pay", "field": "ToPayAmount" },
			{ "headerName": "Paid", "field": "PaidAmount" },
			{ "headerName": "TBB", "field": "TbbAmount" },
			{ "headerName": "Total", "field": "Total" },
			{ "headerName": "Lhs No", "field": "LhsNo" },
			{ "headerName": "Lhs To Branch", "field": "LhsToBranch" },
			{ "headerName": "Lhs Freight", "field": "LhsFreight" },
			{ "headerName": "Lhs Advance", "field": "LhsAdvance" },
			{ "headerName": "Lhs Balance", "field": "LhsBalance" }	 
	]', N'GdmNo', N'initial version', '2026-02-24T19:00:46.660', '2026-02-24T19:00:46.660');
insert into dbo.[s_report_column_config] ([row_id], [column_config2report], [version], [active], [column_definations], [report_unique_column], [comments], [create_date], [modify_date]) values (5, 3, 0, 1, N'[
 		{ "headerName": "Lhs Date", "field": "lhs_date" },	
		{ "headerName": "From Dept", "field": "from_cntr_branch_name" },	
		{ "headerName": "From", "field": "from_branch_name" },	
		{ "headerName": "To Dept", "field": "to_cntr_branch_name" },	
		{ "headerName": "To", "field": "to_branch_name" },			
		{ "headerName": "Lhs No", "field": "lhs_no" },
		{ "headerName": "Vehicle No", "field": "rto_no" },			
		{ "headerName": "Vehicle Type", "field": "vehicle_type_name" },			
		{ "headerName": "Carry Capacity", "field": "vehicle_carry_capacity" },	
		{ "headerName": "Total Weight", "field": "lhs_total_weight" },	
		{ "headerName": "Total Quantity", "field": "lhs_total_quantity" },			
		{ "headerName": "Remarks", "field": "remarks" },	
		{ "headerName": "Freight", "field": "lhs_freight_amount" },	
		{ "headerName": "Advance", "field": "lhs_advance_amount" },	
		{ "headerName": "Balance", "field": "lhs_balance_amount" },			
		{ "headerName": "Tbb", "field": "lhs_tbb_amount" },	
		{ "headerName": "Paid", "field": "lhs_paid_amount" },	
		{ "headerName": "To Pay", "field": "lhs_to_pay_amount" },	
		{ "headerName": "Total Amount", "field": "lhs_total_amount" },	
		{ "headerName": "Crossing Freight", "field": "lhs_crossing_freight_amount" },	
		{ "headerName": "Own Booking", "field": "own_booking_amount" },	
		{ "headerName": "%", "field": "freight_percentage" }	
	]', N'lhs_no', N'Initial data insert as std version 0', '2026-02-24T19:00:47.030', '2026-02-24T19:00:47.030');
insert into dbo.[s_report_column_config] ([row_id], [column_config2report], [version], [active], [column_definations], [report_unique_column], [comments], [create_date], [modify_date]) values (6, 4, 0, 1, N'[
		{ "headerName": "From CB", "field": "from_cntr_branch_name" },
		{ "headerName": "From Branch", "field": "from_site_branch_name" },
		{ "headerName": "GC No", "field": "lr_id" },
		{ "headerName": "GC Date", "field": "lr_date" },
		{ "headerName": "To Branch", "field": "to_branch_branch_name" },
		{ "headerName": "Weight", "field": "lr_total_weight" },
		{ "headerName": "Quantity", "field": "lr_total_qty" },
		{ "headerName": "Del At", "field": "delivery_area_name" },
		{ "headerName": "Billingparty", "field": "billing_party_name" },
		{ "headerName": "Consignor", "field": "consignor_name" },
		{ "headerName": "Consignee", "field": "consignee_name" },
		{ "headerName": "Paytype", "field": "pay_type_name" },
		{ "headerName": "Inv No", "field": "invoice_no" },
		{ "headerName": "Inv Value", "field": "invoice_value" },
		{ "headerName": "Remarks", "field": "remarks" },
		{ "headerName": "GC Total", "field": "grand_total" },
		{ "headerName": "GC User", "field": "login_id" },
		{ "headerName": "Del Type", "field": "delivery_type_name" },
		{ "headerName": "GDM No", "field": "gdm_id" },
		{ "headerName": "GDM Date", "field": "gdm_date" },
		{ "headerName": "GDM Branch", "field": "gdm_from_branch_name" },
		{ "headerName": "GDM ToBranch", "field": "gdm_to_branch_name" },
		{ "headerName": "LHS No", "field": "lhs_no" },
		{ "headerName": "LHS Date", "field": "lhs_date" },
		{ "headerName": "LHS Branch", "field": "lhs_orginal_branch_name" },
		{ "headerName": "LAR No", "field": "lar_number" },
		{ "headerName": "LAR Date", "field": "lar_date" },
		{ "headerName": "LAR Branch", "field": "lar_branch_name" }		
	]', N'lr_id', N'Initial data insert as std version 0', '2026-02-24T19:00:47.440', '2026-02-24T19:00:47.440');
insert into dbo.[s_report_column_config] ([row_id], [column_config2report], [version], [active], [column_definations], [report_unique_column], [comments], [create_date], [modify_date]) values (7, 5, 0, 1, N'[
			{ "headerName": "Gdm To", "field": "ToBranchName" },
			{ "headerName": "Gdm No", "field": "GdmNo" },
			{ "headerName": "Date", "field": "GdmDate" },
			{ "headerName": "Vehicle No", "field": "VehicleRtoNo" },
			{ "headerName": "From", "field": "FromBranchName" },
			{ "headerName": "GC Count", "field": "GCCount" },
			{ "headerName": "Weight", "field": "GdmWeight" },
			{ "headerName": "Quantity", "field": "GdmQuantity" },
			{ "headerName": "To Pay", "field": "ToPayAmount" },
			{ "headerName": "Paid", "field": "PaidAmount" },
			{ "headerName": "TBB", "field": "TbbAmount" },
			{ "headerName": "Total", "field": "Total" },
			{ "headerName": "Lhs No", "field": "LhsNo" },
			{ "headerName": "Lhs To Branch", "field": "LhsToBranch" },
			{ "headerName": "Lhs Freight", "field": "LhsFreight" },
			{ "headerName": "Lhs Advance", "field": "LhsAdvance" },
			{ "headerName": "Lhs Balance", "field": "LhsBalance" }	 
	]', N'GdmNo', N'initial version updated', '2026-02-24T19:00:48.973', '2026-02-24T19:00:51.680');
insert into dbo.[s_report_column_config] ([row_id], [column_config2report], [version], [active], [column_definations], [report_unique_column], [comments], [create_date], [modify_date]) values (8, 6, 0, 1, N'[
		{ "headerName": "Gdm No", "field":"gdm_id" },
		{ "headerName": "Entry Date", "field":"entry_date" },
		{ "headerName": "From Branch","field":"from_branch_name" },
		{ "headerName": "To Branch","field":"to_branch_name" },
		{ "headerName": "Rto No","field":"rto_no" },
		{ "headerName": "Vehicle Type","field":"vehicle_type_id" },
		{ "headerName": "Vehicle Nature","field":"vehicle_nature" },
		{ "headerName": "Vehicle No","field":"vehicle_vendor" },
		{ "headerName": "Loader No","field":"loader_name" },
		{ "headerName": "Supervisor No","field":"supervisor_name" },
		{ "headerName": "Consolidated Eway Bill","field":"consolidated_eway_bill_nos" }
	]', N'GdmNo', N'initial version updated', '2026-02-24T19:00:49.383', '2026-02-24T19:00:52.067');
insert into dbo.[s_report_column_config] ([row_id], [column_config2report], [version], [active], [column_definations], [report_unique_column], [comments], [create_date], [modify_date]) values (9, 7, 0, 1, N'[
  { "headerName": "Lr Status", "field": "lr_status" },
  { "headerName": "From Branch", "field": "from_branch" },
  { "headerName": "To Branch", "field": "to_branch" },
  { "headerName": "Current Branch", "field": "currunt_branch" },
  { "headerName": "Current Lr Status", "field": "currunt_lr_status" },
  { "headerName": "Lr Id", "field": "GcNo" },
  { "headerName": "Lr Create Date", "field": "lr_create_date" },
  { "headerName": "Consignee", "field": "consignee" },
  { "headerName": "Consignee Contact No", "field": "consignee_contact_no" },
  { "headerName": "Consignor", "field": "consignor" },
  { "headerName": "Consignor Contact No", "field": "consignor_contact_no" },
  { "headerName": "Packaging Type", "field": "packaging_type" },
  { "headerName": "Pay Type", "field": "pay_type" },
  { "headerName": "Booking Type", "field": "booking_type" },
  { "headerName": "Quantity", "field": "item_qty" },
  { "headerName": "Actual Wt", "field": "actual_wt" },
  { "headerName": "Charged Wt", "field": "charged_wt" },
  { "headerName": "Invoice No", "field": "invoice_no" },
  { "headerName": "Invoice Value", "field": "invoice_value" },
  { "headerName": "Lr Total Amount", "field": "lr_total_amount" }
]', N'GcNo', N'columns made as std version 0 not for specific client', '2026-02-24T19:00:53.660', '2026-02-24T19:00:53.660');
insert into dbo.[s_report_column_config] ([row_id], [column_config2report], [version], [active], [column_definations], [report_unique_column], [comments], [create_date], [modify_date]) values (10, 8, 0, 1, N'[
  { "headerName": "LR Status", "field": "lr_status","level":"1"},  
  { "headerName": "LR Count", "field": "lr_count" },   
  { "headerName": "TBB", "field": "pay_type_tbb" },
  { "headerName": "Paid", "field": "pay_type_paid" },
  { "headerName": "To Pay", "field": "pay_type_topay" },
  { "headerName": "FOC", "field": "pay_type_foc" },
  { "headerName": "Quantity", "field": "total_item_qty" },
  { "headerName": "Weight", "field": "total_actual_wt" },
  { "headerName": "LR Total Amount", "field": "total_lr_amount" }
]', N'GcNo', N'columns made as std version 0 not for specific client', '2026-02-24T19:00:54.077', '2026-02-24T19:00:54.077');
insert into dbo.[s_report_column_config] ([row_id], [column_config2report], [version], [active], [column_definations], [report_unique_column], [comments], [create_date], [modify_date]) values (11, 9, 0, 1, N'[
 
 { "headerName": "LR ID", "field": "GcNo" },
  { "headerName": "LR Create Date", "field": "lr_create_date" },
  { "headerName": "Consignee", "field": "consignee" },
  { "headerName": "Consignor", "field": "consignor" }, 
  { "headerName": "Billing Party", "field": "billing_party" }, 
  { "headerName": "Billing Station", "field": "billing_station" }, 
  { "headerName": "From Branch", "field": "from_branch" }, 
  { "headerName": "To Branch", "field": "to_branch" },  
  { "headerName": "Currunt Branch", "field": "currunt_branch" }, 
   { "headerName": "Delivery Type", "field": "delivery_type" }, 
  { "headerName": "Pay Type", "field": "pay_type" }, 
  { "headerName": "LR type", "field": "lr_type" },
  { "headerName": "Currunt LR Status", "field": "lr_status" },  
  { "headerName": "LR Total Amount", "field": "lr_total_amount" },
   { "headerName": "LAR NO", "field": "lar_no" },
  { "headerName": "LAR Date", "field": "lar_date" }
]', N'GcNo', N'columns made as std version 0 not for specific client', '2026-02-24T19:00:55.293', '2026-02-24T19:00:55.293');
insert into dbo.[s_report_column_config] ([row_id], [column_config2report], [version], [active], [column_definations], [report_unique_column], [comments], [create_date], [modify_date]) values (12, 10, 0, 1, N'[
{ "headerName" : "Name", "field" : "sub_name" }, 
  { "headerName" : "Branch ", "field" : "branch_name" },
  { "headerName" : "Reference Type", "field" : "ref_type" },
  { "headerName" : "Reference No", "field" : "referenceid" },
   { "headerName" : "Reference Date", "field" : "ref_date" },
   { "headerName" : "Credit Period", "field" : "credit_period" },
  { "headerName" : "Debit", "field" : "drAmount" },
  { "headerName" : "Credit", "field" : "crAmount" },  
  { "headerName" : "Debit Outstanding", "field" : "debit_outstanding" },
    { "headerName" : "Credit Outstanding ", "field" : "credit_outstanding" },
	{ "headerName" : "Due Date", "field" : "due_date" },
  { "headerName" : "No Due", "field" : "no_due" },
  { "headerName" : "On Account", "field" : "on_account" },
  { "headerName" : "Age 0 to 30", "field" : "age_0_30" },
  { "headerName" : "Age 31 to 60", "field" : "age_31_60" },
  { "headerName" : "Age 61 to 90", "field" : "age_61_90" },
  { "headerName" : "Age 91 to 120", "field" : "age_91_120" },
  { "headerName" : "Age 121 to 150", "field" : "age_121_150" },
  { "headerName" : "Age 151 to 180", "field" : "age_151_180" },
  { "headerName" : "Age 181 to 360", "field" : "age_181_360" },
  { "headerName" : "Above 361", "field" : "plus_361" }
]', N'referenceid', N'columns made as std version 0 not for specific client', '2026-02-24T19:00:57.670', '2026-02-24T19:00:57.670');
insert into dbo.[s_report_column_config] ([row_id], [column_config2report], [version], [active], [column_definations], [report_unique_column], [comments], [create_date], [modify_date]) values (13, 11, 0, 1, N'[
{ "headerName" : "Name", "field" : "sub_name" }, 
  { "headerName" : "Branch ", "field" : "branch_name" },
  { "headerName" : "Reference Type", "field" : "ref_type" },
  { "headerName" : "Reference No", "field" : "referenceid" },
   { "headerName" : "Reference Date", "field" : "ref_date" },
   { "headerName" : "Credit Period", "field" : "credit_period" },
  { "headerName" : "Debit", "field" : "drAmount" },
  { "headerName" : "Credit", "field" : "crAmount" },  
  { "headerName" : "Debit Outstanding", "field" : "debit_outstanding" },
    { "headerName" : "Credit Outstanding ", "field" : "credit_outstanding" },
	{ "headerName" : "Due Date", "field" : "due_date" },
  { "headerName" : "No Due", "field" : "no_due" },
  { "headerName" : "On Account", "field" : "on_account" },
  { "headerName" : "Age 0 to 30", "field" : "age_0_30" },
  { "headerName" : "Age 31 to 60", "field" : "age_31_60" },
  { "headerName" : "Age 61 to 90", "field" : "age_61_90" },
  { "headerName" : "Age 91 to 120", "field" : "age_91_120" },
  { "headerName" : "Age 121 to 150", "field" : "age_121_150" },
  { "headerName" : "Age 151 to 180", "field" : "age_151_180" },
  { "headerName" : "Age 181 to 360", "field" : "age_181_360" },
  { "headerName" : "Above 361", "field" : "plus_361" }
]', N'referenceid', N'columns made as std version 0 not for specific client', '2026-02-24T19:00:59.017', '2026-02-24T19:00:59.017');
insert into dbo.[s_report_column_config] ([row_id], [column_config2report], [version], [active], [column_definations], [report_unique_column], [comments], [create_date], [modify_date]) values (14, 12, 0, 1, N'[
  { "headerName": "Voucher Date", "field": "vch_date" },
  { "headerName": "Branch", "field": "branch" }, 
  { "headerName": "Voucher No", "field": "vch_no" },  
  { "headerName": "Voucher Type", "field": "vch_type" },
  { "headerName": "Particulars", "field": "particulars" },
  { "headerName": "Debit", "field": "debit" }, 
  { "headerName": "Credit", "field": "credit" },
  { "headerName": "Closing", "field": "closing" }, 
  { "headerName": "Remarks", "field": "remarks" }
]', N'vch_no', N'columns made as std version 0 not for specific client', '2026-02-24T19:01:00.163', '2026-02-24T19:01:00.163');
insert into dbo.[s_report_column_config] ([row_id], [column_config2report], [version], [active], [column_definations], [report_unique_column], [comments], [create_date], [modify_date]) values (15, 13, 0, 1, N'[

  { "headerName": "Ledger", "field": "ledger" },
  { "headerName": "Opening Debit", "field": "opening_debit" },
  { "headerName": " Opening Credit", "field": "opening_credit" },
    { "headerName": "Transaction Debit", "field": "transaction_debit" }, 
  { "headerName": " Transaction Credit", "field": "transaction_credit" }, 
  { "headerName": "Closing Debit", "field": "closing_debit" },
  { "headerName": "Closing Credit", "field": "closing_credit" }
 
]', N'ledger', N'columns made as std version 0 not for specific client', '2026-02-24T19:01:01.407', '2026-02-24T19:01:01.407');
insert into dbo.[s_report_column_config] ([row_id], [column_config2report], [version], [active], [column_definations], [report_unique_column], [comments], [create_date], [modify_date]) values (16, 14, 0, 1, N'[
  { "headerName": "Branch", "field": "branch" },
  { "headerName": "TS Date", "field": "ts_date" },
   { "headerName": "TS No", "field": "ts_no" },
  { "headerName": " Vehicle No", "field": "vehicle_no" },
    { "headerName": "Vehicle Vendor", "field": "vehicle_vendor" },  
  { "headerName": "Vehicle Type", "field": "vehicle_type" },
   { "headerName": "Vehicle Capacity", "field": "vehicle_capacity" }, 
    { "headerName": "User Name", "field": "user_name" }, 
  { "headerName": "Driver Name", "field": "driver_name" },
  { "headerName": "GC No", "field": "gc_no" }, 
  { "headerName": "GC Date", "field": "gc_date" },
  { "headerName": "Consignor", "field": "consignor" },
  { "headerName": "Consignee", "field": "consignee" }, 
  { "headerName": "From Branch", "field": "from_branch" },
  { "headerName": "To Branch", "field": "to_branch" },
    { "headerName": "GC Total", "field": "gc_total" }, 
  { "headerName": "Total WT", "field": "total_wt" },
  { "headerName": "Total QTY", "field": "total_qty" },
  { "headerName": "Pay Type", "field": "pay_type" }
]', N'ts_no', N'columns made as std version 0 not for specific client', '2026-02-24T19:01:02.583', '2026-02-24T19:01:02.583');
insert into dbo.[s_report_column_config] ([row_id], [column_config2report], [version], [active], [column_definations], [report_unique_column], [comments], [create_date], [modify_date]) values (17, 15, 0, 1, N'[

  { "headerName": "Branch", "field": "branch" },
  { "headerName": "TS Date", "field": "ts_date" },
  { "headerName": " Vehicle No", "field": "vehicle_no" },
    { "headerName": "Vehicle Vendor", "field": "vehicle_vendor" }, 
  { "headerName": "User Name", "field": "user_name" }, 
  { "headerName": "TS No", "field": "ts_no" },
  { "headerName": "GC Count", "field": "gc_count" },
   { "headerName": "GC Total WT", "field": "gc_total_wt" }, 
  { "headerName": "TS Total", "field": "ts_total" }, 
  { "headerName": "TS Freight", "field": "ts_freight" },
  { "headerName": "TS Advance", "field": "ts_advance" },
  { "headerName": "TS Balance", "field": "ts_balance" }, 
  { "headerName": "Remarks", "field": "remarks" },
  { "headerName": "TS Settlement NO", "field": "ts_settlement_no" }
 
]', N'ts_no', N'columns made as std version 0 not for specific client', '2026-02-24T19:01:03.877', '2026-02-24T19:01:03.877');
insert into dbo.[s_report_column_config] ([row_id], [column_config2report], [version], [active], [column_definations], [report_unique_column], [comments], [create_date], [modify_date]) values (18, 16, 0, 1, N'[
  { "headerName": "CS No", "field": "cs_no" },
  { "headerName": "CS Date", "field": "cs_date" }, 
  { "headerName": "CS Branch", "field": "cs_branch" },  
  { "headerName": "Bill Branch", "field": "bill_branch" },
  { "headerName": "Bill Date", "field": "bill_date" },
  { "headerName": "Bill No", "field": "bill_no" }, 
  { "headerName": "GC No", "field": "gc_no" },
  { "headerName": "GC Date", "field": "gc_date" }, 
  { "headerName": "Pay Type", "field": "pay_type" },
  { "headerName": "Party Name", "field": "party_name" },
  { "headerName": "Invoice Amount", "field": "invoice_amount" }, 
  { "headerName": "Receive Amount", "field": "received_amount" },
  { "headerName": "Deduction", "field": "deduction" },
  { "headerName": "TDS", "field": "tds" },
  { "headerName": "Excess Amount", "field": "excess_amount" }

]', N'cs_no', N'columns made as std version 0 not for specific client', '2026-02-24T19:01:05.090', '2026-02-24T19:01:05.090');
insert into dbo.[s_report_column_config] ([row_id], [column_config2report], [version], [active], [column_definations], [report_unique_column], [comments], [create_date], [modify_date]) values (19, 17, 0, 1, N'[
  { "headerName": "LCM No", "field": "lcm_no" },
  { "headerName": "LCM Date", "field": "lcm_date" },
   { "headerName": "Entry Time", "field": "entry_time" },
  { "headerName": "From Branch", "field": "from_branch" },
    { "headerName": "CN No", "field": "cn_no" },  
  { "headerName": "CN Date", "field": "cn_date" },
   { "headerName": "Consignor", "field": "consignor" }, 
    { "headerName": "Consignee", "field": "consignee" }, 
  { "headerName": "Pincode", "field": "pincode" },
  { "headerName": "Collection Address", "field": "coll_address" }, 
  { "headerName": "Collection Area", "field": "coll_area" },
  { "headerName": "Distance", "field": "distance" },
  { "headerName": "Vehicle Type", "field": "vehicle_type" }, 
  { "headerName": "Vehicle No", "field": "vehilce_no" },
  { "headerName": "Vehilce Vendor", "field": "vehilce_vendor" },
    { "headerName": "Driver", "field": "driver" }, 
  { "headerName": "Total WT", "field": "total_wt" },
  { "headerName": "STD Freight", "field": "std_frt" },
  { "headerName": "Basic Freight", "field": "basic_frt" },
    { "headerName": "Total Purchase Charges", "field": "total_pur_chrg" }, 
  { "headerName": "Total Freight", "field": "total_frt" },
  { "headerName": "Advance", "field": "advance" },
  { "headerName": "Balance Freight", "field": "bal_frt" }

]', N'ts_no', N'columns made as std version 0 not for specific client', '2026-02-24T19:01:08.037', '2026-02-24T19:01:08.037');
insert into dbo.[s_report_column_config] ([row_id], [column_config2report], [version], [active], [column_definations], [report_unique_column], [comments], [create_date], [modify_date]) values (20, 18, 0, 1, N'[
{ "headerName" : "Name", "field" : "sub_name" }, 
{ "headerName" : "Code ", "field" : "ledger_code" },
{ "headerName" : "Division ", "field" : "division" },
{ "headerName" : "Zone ", "field" : "zone" },
{ "headerName" : "Clusture ", "field" : "clusture" },
{ "headerName" : "OU Code ", "field" : "oucode" },
  { "headerName" : "OU Name ", "field" : "branch_name" },
  { "headerName" : "Reference Type", "field" : "ref_type" },
  { "headerName" : "Reference No", "field" : "referenceid" },
   { "headerName" : "Reference Date", "field" : "ref_date" },
   { "headerName" : "Credit Period", "field" : "credit_period" },
  { "headerName" : "Debit", "field" : "drAmount" },
  { "headerName" : "Credit", "field" : "crAmount" },  
  { "headerName" : "Total Outstanding", "field" : "total_outstanding" },
    
	{ "headerName" : "Due Date", "field" : "due_date" },
  { "headerName" : "No Due", "field" : "no_due" },
  { "headerName" : "On Account", "field" : "on_account" },
  { "headerName" : "Age 0 to 30", "field" : "age_0_30" },
  { "headerName" : "Age 31 to 60", "field" : "age_31_60" },
  { "headerName" : "Age 61 to 90", "field" : "age_61_90" },
  { "headerName" : "Age 91 to 120", "field" : "age_91_120" },
  { "headerName" : "Age 121 to 150", "field" : "age_121_150" },
  { "headerName" : "Age 151 to 180", "field" : "age_151_180" },
  { "headerName" : "Age 181 to 360", "field" : "age_181_360" },
  { "headerName" : "Above 361", "field" : "plus_361" }
]', N'referenceid', N'columns made as std version 0 not for specific client', '2026-02-24T19:01:14.767', '2026-02-24T19:01:14.767');
insert into dbo.[s_report_column_config] ([row_id], [column_config2report], [version], [active], [column_definations], [report_unique_column], [comments], [create_date], [modify_date]) values (21, 19, 0, 1, N'[
{ "headerName" : "Name", "field" : "sub_name" }, 
{ "headerName" : "Code ", "field" : "ledger_code" },
{ "headerName" : "Division ", "field" : "division" },
{ "headerName" : "Zone ", "field" : "zone" },
{ "headerName" : "Clusture ", "field" : "clusture" },
{ "headerName" : "OU Code ", "field" : "oucode" },
  { "headerName" : "OU Name ", "field" : "branch_name" },
  { "headerName" : "Reference Type", "field" : "ref_type" },
  { "headerName" : "Reference No", "field" : "referenceid" },
   { "headerName" : "Reference Date", "field" : "ref_date" },
   { "headerName" : "Credit Period", "field" : "credit_period" },
  { "headerName" : "Debit", "field" : "drAmount" },
  { "headerName" : "Credit", "field" : "crAmount" },  
  { "headerName" : "Total Outstanding", "field" : "total_outstanding" },
    
	{ "headerName" : "Due Date", "field" : "due_date" },
  { "headerName" : "No Due", "field" : "no_due" },
  { "headerName" : "On Account", "field" : "on_account" },
  { "headerName" : "Age 0 to 30", "field" : "age_0_30" },
  { "headerName" : "Age 31 to 60", "field" : "age_31_60" },
  { "headerName" : "Age 61 to 90", "field" : "age_61_90" },
  { "headerName" : "Age 91 to 120", "field" : "age_91_120" },
  { "headerName" : "Age 121 to 150", "field" : "age_121_150" },
  { "headerName" : "Age 151 to 180", "field" : "age_151_180" },
  { "headerName" : "Age 181 to 360", "field" : "age_181_360" },
  { "headerName" : "Above 361", "field" : "plus_361" }
]', N'referenceid', N'columns made as std version 0 not for specific client', '2026-02-24T19:01:16.020', '2026-02-24T19:01:16.020');
set identity_insert dbo.[s_report_column_config] off;
print 'filled s_report_column_config (21 rows)';
end
go
if not exists (select 1 from dbo.[TBL_COMPONENT_MASTER])
begin
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2000, N'Masters', N'Masters', null, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2001, N'Operational', N'Operational', null, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2002, N'Billing', N'Billing', null, 3, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2003, N'Purchase', N'Purchase', null, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2004, N'Reports', N'Reports', null, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2005, N'Uploads', N'Uploads', null, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2006, N'Dashboard', N'Dashboard', null, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2007, N'Fleet', N'Fleet', null, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2008, N'MapComponent', N'Map', null, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2009, N'AssetManagement', N'AssetManagement', null, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2010, N'MathadiContractListComponent', N'Mathadi Contract', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2011, N'MathadiContractEntryComponent', N'Mathadi Contract', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2012, N'DistanceviewlistComponent', N'Distance', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2013, N'CTS_jwfCntrMst', N'Contract master', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2014, N'DistanceentryComponent', N'Distance', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2015, N'DockettatviewlistComponent', N'DocketTAT', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2016, N'DocketTATComponent', N'DocketTAT', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2017, N'RouteListComponent', N'Route', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2018, N'RouteEntryComponent', N'Route', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2019, N'VehiclelistComponent', N'Vehicle', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2020, N'VehicleentryComponent', N'Vehicle', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2021, N'SalescontractlistComponent', N'Contract', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2022, N'SalescontractentryComponent', N'Contract', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2023, N'PreContractViewListComponent', N'PreContract', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2024, N'PreContractEntryComponent', N'PreContract', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2025, N'FuellistComponent', N'Fuel', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2026, N'FuelentryComponent', N'Fuel', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2027, N'PartylistComponent', N'Party', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2028, N'PartyentryComponent', N'Party', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2029, N'HsnmasterlistComponent', N'Hsnmaster', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2030, N'HsnmasterentryComponent', N'Hsnmaster', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2031, N'PurchaseViewListComponent', N'Part', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2032, N'PurchaseEntryComponent', N'Part', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2033, N'PartViewlistComponent', N'Product', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2034, N'PartEntryComponent', N'Product', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2035, N'CityviewlistComponent', N'City Zone', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2036, N'PartydivisorviewlistComponent', N'Partydivisor', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2037, N'PartydivisorentryComponent', N'Partydivisor', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2038, N'UserlistComponent', N'User', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2039, N'UserentryComponent', N'User', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2040, N'RoleviewlistComponent', N'Role', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2041, N'RoleentryComponent', N'Role', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2042, N'VechileTatComponent', N'VechileTat', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2043, N'VechiletatentryComponent', N'VechileTat', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2044, N'ItemCategoryViewListComponent', N'ItemCategory', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2045, N'ItemCategoryEntryComponent', N'ItemCategory', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2046, N'TdslistComponent', N'Tds', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2047, N'TdsEntryComponent', N'Tds', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2048, N'RegionViewlistComponent', N'Region', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2049, N'RegionEntyComponent', N'Region', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2050, N'BranchviewlistComponent', N'Branch', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2051, N'BranchentryComponent', N'Branch', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2052, N'TDSNatureEntryComponent', N'TDSNature', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2053, N'TDSNatureListComponent', N'TDSNature', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2054, N'MaingrouplistComponent', N'Maingroup', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2055, N'MaingroupentryComponent', N'Maingroup', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2056, N'VehicalTypeViewlistComponent', N'VehicalType', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2057, N'VehicalTypeEntryComponent', N'VehicalType', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2058, N'LedgersListComponent', N'Ledgers', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2059, N'LedgersEntryComponent', N'Ledgers', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2060, N'CostCenterViewlistComponent', N'CostCenter', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2061, N'CostCenterEntryComponent', N'CostCenter', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2062, N'CostCategoryrEntryComponent', N'CostCategory', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2063, N'CostCategoryViewListComponent', N'CostCategory', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2064, N'VendormasterlistComponent', N'Vendor', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2065, N'VendormasterentryComponent', N'Vendor', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2066, N'PurchasecontractlistComponent', N'PurchaseContract', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2067, N'PurchasecontractentryComponent', N'PurchaseContract', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2068, N'FranchisecontractlistComponent', N'FranchiseContract', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2069, N'FranchisecontractentryComponent', N'FranchiseContract', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2070, N'TripCategoryListComponent', N'TripCategory', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2071, N'TripCategoryEntryComponent', N'TripCategory', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2072, N'CityListComponent', N'City', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2073, N'CityEntryComponent', N'City Zone', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2074, N'TaskmasterlistComponent', N'TaskMaster', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2075, N'TaskmasterentryComponent', N'TaskMaster', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2076, N'ChargeviewlistComponent', N'ChargeHead', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2077, N'ChargeentryComponent', N'ChargeHead', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2078, N'ChargeTemplateViewListComponent', N'ChargeTemplate', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2079, N'ChargeTemplateEntryComponent', N'ChargeTemplate', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2080, N'emplistComponent', N'Employee', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2081, N'empentryComponent', N'Employee', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2082, N'FuelRateListComponent', N'FuelRate', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2083, N'FuelRateEntryComponent', N'FuelRate', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2084, N'New_vmaster_fcl', N'Voucher Master', 2002, 5, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2085, N'AppvariableviewlistComponent', N'AppVariable', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2086, N'AppvariableentryComponent', N'AppVariable', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2087, N'ReasonmasterviewlistComponent', N'Reason Master', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2088, N'ReasonmasterentryComponent', N'Reason Master', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2089, N'StationryMasterListComponent', N'Stationry Master', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2090, N'StationryMasterEntryComponent', N'Stationry Master', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2091, N'VoucherPopupComponent', N'Voucher Print', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2092, N'ReportManagerViewListComponent', N'Report Manager', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2093, N'ReportManagerEntryComponent', N'Report Manager', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2094, N'AreaListComponent', N'Area', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2095, N'AreaEntryComponent', N'Area', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2096, N'TranshipmentRouteListComponent', N'Transhipment Route', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2097, N'TranshipmentRouteEntryComponent', N'Transhipment Route', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2098, N'ComponentMasterListComponent', N'Component Master', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2099, N'ComponentMasterEntryComponent', N'Component Master', 2000, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2100, N'IndentlistComponent', N'Indent', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2101, N'cts_tracking_lrnew', N' LR Tracking ', 2001, 2, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2102, N'IndentComponent', N'Indent', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2103, N'RFQListComponent', N'RFQ', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2104, N'RFQEntryComponent', N'RFQ', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2105, N'ConsignmentListComponent', N'Consignment', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2106, N'ConsignmentEntryComponent', N'Consignment', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2107, N'FirstMileListComponent', N'FirstMile', 2001, 2, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2108, N'FirstMileEntryComponent', N'FirstMile', 2001, 2, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2109, N'GdmviewlistComponent', N'Gdm', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2110, N'GdmentryComponent', N'Gdm', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2111, N'LhsviewlistComponent', N'Lhs', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2112, N'LhsentryComponent', N'Lhs', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2113, N'FtllhsviewlistComponent', N'FtlLhs', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2114, N'FtllhsentryComponent', N'FtlLhs', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2115, N'LarListComponent', N'Lar', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2116, N'LAREntryComponent', N'LAR', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2117, N'Larviewlistc1Component', N'LarC1', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2118, N'Larentryc1Component', N'LarC1', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2119, N'ParkDispatchComponent', N'Park Dispatch', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2120, N'DRSListComponent', N'DRS', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2121, N'DrsEntryComponent', N'DRS', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2122, N'SettlementListComponent', N'DRS Settlement', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2123, N'SettlementEntryComponent', N'DRS Settlement', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2124, N'StocktransferviewlistComponent', N'Stock Transfer', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2125, N'StocktransferentryComponent', N'Stock Transfer', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2126, N'PodforwardinglistComponent', N'Pod Forwarding', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2127, N'PodforwardingentryComponent', N'Pod Forwarding', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2128, N'PodreceivinglistComponent', N'Pod Rceiving', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2129, N'PodreceivingentryComponent', N'Pod Receiving', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2130, N'PodsubmissionlistComponent', N'Pod Submission', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2131, N'PodsubmissionentryComponent', N'Pod Submission', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2132, N'StockreceivelistComponent', N'Stock Receive', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2133, N'LarviewlistcaperComponent', N'LARCaper', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2134, N'LarentrycaperComponent', N'LARCaper', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2135, N'PodListComponent', N'POD Entry', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2136, N'PodEntryComponent', N'POD Entry', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2137, N'OTCinwardviewlistComponent', N'OTC Inward', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2138, N'OTCinwardentryComponent', N'OTC Inward', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2139, N'CTS_JwfLrEntry_C', N'LR Entery', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2140, N'CTS_JwfLrEntry_NonGST', N'LR Entery NonGST', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2141, N'LoadingSheetViewListComponent', N'Loading Sheet', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2142, N'LoadingSheetEntryComponent', N'Loading Sheet', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2143, N'CashMemoListComponent', N'CashMemo', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2144, N'CashMemoEntryComponent', N'CashMemo', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2145, N'MathadiEntryListComponent', N'Mathadi Entry', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2146, N'MathadiEntryComponent', N'Mathadi Entry', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2147, N'CTS_New_TripClosing_Head_OKARAPRCEL', N'Trip Closing', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2148, N'CTS_Short_expence', N'Short_expence', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2149, N'CTS_Bank_RECONCILIATION', N'Bank_RECONCILIATION', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2150, N'CTS_EwayBill_UpdateVehicle', N'EwayBill_UpdateVehicle', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2151, N'CTS_EwayBillDateWise_Report', N'EwayBillDateWise_Report', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2152, N'CTS_EwayBillExtension_log', N'EwayBillExtension_log', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2153, N'CTS_DashBoard', N'DashBoard', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2154, N'CTS_AuditLog', N'AuditLog', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2155, N'CTS_New_ExemptedPartBLR', N'New_ExemptedPartBLR', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2156, N'CTS_Lr_Branch_update', N'Lr_Branch_update', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2157, N'CTS_FrmExport', N'FrmExport', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2158, N'CTS_Sticker_Printing', N'Sticker_Printing', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2159, N'CTS_New_Regular_Report', N'New_Regular_Report', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2160, N'CTS_frmveh_profit', N'frmveh_profit', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2161, N'CTS_LR_WISE_LAR_DETAILS', N'LR_WISE_LAR_DETAILS', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2162, N'CTS_Tally_Sales_Report', N'Tally_Sales_Report', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2163, N'CTS_GST_REPORT_NEW', N'GST_REPORT_NEW', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2164, N'CTS_FrmTallyREPORTS', N'FrmTallyREPORTS', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2165, N'CTS_ALL_PRINT_EXPORT_REPORTS', N'ALL_PRINT_EXPORT_REPORTS', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2166, N'CTS_DataCorrection', N'DataCorrection', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2167, N'CTS_partrequisitionentry', N'partrequisitionentry', 2001, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2168, N'BillforwardinglistComponent', N'Bill Forwarding', 2002, 7, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2169, N'BillforwardingentryComponent', N'Bill Forwarding', 3, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2170, N'CTS_New_credit_challen_head_arco', N'Bulk Billing', 3, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2171, N'BillreceivinglistComponent', N'Bill Receiving', 2002, 8, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2172, N'BillreceivingentryComponent', N'Bill Receiving', 3, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2173, N'SubmissionListComponent', N'Submission', 2002, 5, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2174, N'SubmissionEntryComponent', N'Submission', 3, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2175, N'CsapprovalscreenComponent', N'Csapprovalscreen', 3, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2176, N'PendingForBillEntryComponent', N'PendingForBill', 2002, 10, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2177, N'CreditInvoiceListComponent', N'CreditInvoice', 2002, 1, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2178, N'CreditInvoiceEntryComponent', N'CreditInvoice', 3, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2179, N'ReceiptviewlistComponent', N'Receipt', 2002, 2, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2180, N'ReceiptentryComponent', N'Receipt', 2002, 2, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2181, N'PaymentreceiptviewlistComponent', N'Payment', 2002, 3, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2182, N'PaymentreceiptentryComponent', N'Payment', 2002, 3, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2183, N'CreditrecoverylistComponent', N'CreditRecovery', 3, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2184, N'CreditrecoveryentryComponent', N'CreditRecovery', 3, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2185, N'CTS_New_vmaster_Migration', N'Voucher Entry', 2002, 4, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2186, N'AuxiliaryBillListComponent', N'AuxiliaryBill', 2002, 11, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2187, N'AuxiliaryBillEntryComponent', N'AuxiliaryBill', 2002, 11, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2188, N'WalletrechargelistComponent', N'Wallet Recharge', 3, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2189, N'WalletrechargeComponent', N'Wallet Recharge', 3, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2190, N'CTS_New_DieselImport_challen_head', N'Diesel Import', 3, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2191, N'CTS_frmLedger_data_prevent', N'Ledger Prevent', 3, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2192, N'AdditionalChargesListComponent', N'AdditionalCharges', 4, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2193, N'AdditionalChargesEntryComponent', N'AdditionalCharges', 4, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2194, N'TolltaxdetaillistComponent', N'Tolltaxdetail', 4, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2195, N'TolltaxdetailentryComponent', N'Tolltaxdetail', 4, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2196, N'TripClosinglistComponent', N'TripClosing', 4, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2197, N'TripClosingentryComponent', N'TripClosing', 4, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2198, N'ServiceEntryListComponent', N'Service', 4, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2199, N'ServiceEntryComponent', N'Service', 4, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2200, N'WorkOrderListComponent', N'WorkOrder', 4, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2201, N'WorkOrderEntryComponent', N'WorkOrder', 4, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2202, N'ExpenseListComponent', N'Expense', 4, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2203, N'ExpenseEntryComponent', N'Expense', 4, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2204, N'LhsTransferListComponent', N'LhsTransfer', 4, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2205, N'LhsTransferEntryComponent', N'LhsTransfer', 4, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2206, N'OTCListComponent', N'OTC Outword', 4, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2207, N'OTCEntryComponent', N'OTC Outword', 4, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2208, N'BookingregisterComponent', N'BookingregisterReport', 5, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2209, N'LedgerbookComponent', N'Ledgerbook', 5, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2210, N'PendingtripComponent', N'Pendingtrip', 5, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2211, N'GdmsummaryComponent', N'Gdmsummary', 5, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2212, N'LhssummaryComponent', N'Lhssummary', 5, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2213, N'StocksummaryComponent', N'Stocksummary', 5, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2214, N'GeneralLedgerReportComponentComponent', N'GeneralLedgerReport', 5, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2215, N'DockateCostingReportComponent', N'DockateCostingReport', 5, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2216, N'TrialBalanceComponent', N'TrialBalance', 5, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2217, N'BalanceSheetComponent', N'BalanceSheet', 5, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2218, N'InventoryReportComponent', N'inventoryReport', 5, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2219, N'ProfitandlossreportComponent', N'ProfitandlossReport', 5, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2220, N'ReceivableoutstandingReportComponent', N'Receivablereport', 5, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2221, N'PayableoutstandingComponent', N'Payablereport', 5, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2222, N'TopaypaidpendingComponent', N'topaypending', 5, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2223, N'GodownstockComponent', N'godownstock', 5, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2224, N'LrdashboardreportComponent', N'LrDashboardReport', 5, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2225, N'GeneralLedgerComponent', N'General ledger', 5, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2226, N'GdmpendingforlhcComponent', N'Gdm Pending For Lhs', 5, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2227, N'GcPendingForlcmComponent', N'Gc Pending For Lcm', 5, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2228, N'PendingGcforBillingComponent', N'Pending Gc For Billing', 5, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2229, N'PendingdrsforsettlementComponent', N'Pending Drs For Settlement', 5, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2230, N'LrtransactionhistoryComponent', N'Lr transaction history', 5, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2231, N'DRSRegisterComponent', N'DRS Register', 5, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2232, N'ReceivableoutstandingComponent', N'Receivable outstanding', 5, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2233, N'CashStatementComponent', N'Cash Statement', 5, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2234, N'DCSRegisterComponent', N'DCS Register', 5, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2235, N'LCMRegisterComponent', N'LCM Register', 5, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2236, N'ProfitLossComponent', N'Profit Loss', 5, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2237, N'TrackingComponent', N'Tracking', 5, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2238, N'BillsummaryreportComponent', N'Bill Summary', 5, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2239, N'BookingregistercustomComponent', N'Booking Register Custom', 5, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2240, N'GodownstockcustomComponent', N'Godown Stock Custom', 5, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2241, N'PayableoutstandingcustomComponent', N'Payable OutStanding Custom', 5, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2242, N'ReceivableoutstandingcustomComponent', N'Receivival Outstanding Custom', 5, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2243, N'ServicedashboardComponent', N'Service Dashboard', 5, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2244, N'TopaypaidpendingcustomComponent', N'To Pay-Paid-pending Cstom', 5, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2245, N'TripreportComponent', N'Trip Report', 5, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2246, N'PoduploadComponent', N'Podupload', 6, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2247, N'StockuploadComponent', N'Stockupload', 6, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2248, N'VehicleuploadComponent', N'Vehicleupload', 6, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2249, N'BranchuploadComponent', N'Branchupload', 6, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2250, N'PartyuploadComponent', N'Partyupload', 6, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2251, N'CaperdashboardComponent', N'CaperdashboardComponent', 7, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2252, N'NewdashboardComponent', N'Newdashboard-RightWay', 7, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2253, N'OperationaldashboardComponent', N'Operational Dashboard', 7, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2254, N'CustdashboardComponent', N'Customer Dashboard', 7, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2255, N'DashboardComponent', N'Dashboard', 7, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2256, N'TyreInventoryListComponent', N'TyreInventory', 8, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2257, N'TyreInventoryEntryComponent', N'TyreInventory', 8, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2258, N'BatteryListComponent', N'Battery', 8, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2259, N'BatteryEntryComponent', N'Battery', 8, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2260, N'FleetlhsviewlistComponent', N'FleetLhs', 8, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2261, N'FleetLhsentryComponent', N'FleetLhs', 8, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2262, N'PartRequisitionEntryComponent', N'Requisition', 8, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2263, N'PartRequisitionListComponent', N'Requisition', 8, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2264, N'JobCardListComponent', N'JobCard', 8, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2265, N'JobCardComponent', N'JobCard', 8, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2266, N'PurchaseOrderViewListComponent', N'PurchaseOrder', 8, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2267, N'PurchaseOrderComponent', N'PurchaseOrder', 8, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2268, N'GRNviewlistComponent', N'GRN', 8, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2269, N'GRNentryComponent', N'GRN', 8, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2270, N'AssetAllocationViewlistComponent', N'AssetAllocation', 209, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2271, N'AssetAllocationEntryComponent', N'AssetAllocation', 209, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2272, N'AssetTransferViewlistComponent', N'AssetTransfer', 209, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2273, N'AssetTransferEntryComponent', N'AssetTransfer', 209, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2274, N'AssetRepairViewListComponent', N'AssetRepair', 209, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2275, N'AssetRepairEntryComponent', N'AssetRepair', 209, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2276, N'RepairReceiveEntryComponent', N'RepairReceiveE', 209, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2277, N'RepairReceiveViewListComponent', N'RepairReceive', 209, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2278, N'ManageAssetComponent', N'Manage Asset', 209, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2279, N'SME_JwfLrEntry', N'SME_JwfLrEntry', 2001, 1, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2280, N'JwfLrEntry_BD', N'GC ENTRY', 2001, 1, 1);
print 'filled TBL_COMPONENT_MASTER (281 rows)';
end
go
if not exists (select 1 from dbo.[TBL_COMPONENT_ROLE_MAPPING])
begin
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2000, 268435456, 2098);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2001, 268435456, 2099);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2002, 268435456, 2040);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2003, 268435456, 2041);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2008, 268435456, 2109);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2009, 268435456, 2110);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2010, 268435456, 2111);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2011, 268435456, 2112);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2012, 268435456, 2085);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2013, 268435456, 2086);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2014, 268435456, 2119);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2015, 268435456, 2120);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2016, 268435456, 2121);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2017, 268435456, 2143);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2018, 268435456, 2144);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2019, 268435456, 2233);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2020, 268435456, 2115);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2021, 268435456, 2116);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2023, 268435456, 2280);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2024, 268435456, 2019);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2025, 268435456, 2020);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2026, 268435456, 2027);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2027, 268435456, 2028);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2028, 268435456, 2035);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2029, 268435456, 2038);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2030, 268435456, 2039);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2031, 268435456, 2056);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2032, 268435456, 2057);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2033, 268435456, 2072);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2034, 268435456, 2073);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2035, 268435456, 2078);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2036, 268435456, 2079);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2037, 268435456, 2080);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2038, 268435456, 2081);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2039, 268435456, 2094);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2040, 268435456, 2095);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2041, 268435456, 2122);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2042, 268435456, 2123);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2043, 268435456, 2101);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2044, 268435456, 2000);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2045, 268435456, 2013);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2046, 268435456, 2029);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2047, 268435456, 2030);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2048, 268435456, 2064);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2049, 268435456, 2065);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2050, 268435456, 2074);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2051, 268435456, 2075);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2052, 268435456, 2084);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2053, 268435456, 2087);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2054, 268435456, 2088);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2055, 268435456, 2089);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2056, 268435456, 2090);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2057, 268435456, 2091);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2058, 268435456, 2185);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2059, 268435456, 2002);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2060, 268435456, 2050);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2061, 268435456, 2051);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2062, 268435456, 2128);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2063, 268435456, 2129);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2064, 268435456, 2132);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2065, 268435456, 2171);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2066, 268435456, 2172);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2067, 268435456, 2179);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2068, 268435456, 2180);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2069, 268435456, 2181);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2070, 268435456, 2182);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2071, 268435456, 2220);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2072, 268435456, 2232);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2073, 268435456, 2242);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2074, 268435456, 2276);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2075, 268435456, 2277);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2076, 268435456, 2177);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2077, 268435456, 2178);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2078, 268435456, 2228);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2079, 268435456, 2168);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2080, 268435456, 2169);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2081, 268435456, 2186);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2082, 268435456, 2187);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2083, 268435456, 2124);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2084, 268435456, 2125);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2085, 268435456, 2107);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2086, 268435456, 2108);
print 'filled TBL_COMPONENT_ROLE_MAPPING (82 rows)';
end
go

