/* WEBTRANS_SWAYAMBHU (production, 103.117.50.169,1044) - 04 lookup configs and menu / role data from WEBTRANS_SWAYAMBHUUAT (2026-10-27 19:09).
   s_combo_dialog_config: adds only the ids production does not have (the CN page lookups).
   Menu tables (new on production): filled only while empty. Re-running never duplicates. */
set nocount on;
go
if not exists (select 1 from s_combo_dialog_config where [id] = N'select_Billing_party')
    insert into s_combo_dialog_config ([id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], [is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], [user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], [cs_method_id], [sql_query])
    values (N'select_Billing_party', 0, 0, 0, 1, N'Select Billing Party', null, null, null, null, null, null, 2, 1, 200, 0, null, N'[{ "title": "Party Name", "data": "Text", "width": 170 },
{ "title": "Address", "data": "AddressText", "width": 170 },
{ "title": "Area", "data": "AreaText", "width": 170 }]', 1, N'', N'lgt_sp_SelectPartyForIndent');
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
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2282, N'CnlistPage', N'CN', 2307, 1, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2283, N'CnentryPage', N'CN Entry', 2307, 2, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2284, N'ShortGCListPage', N'Short GC', 2307, 3, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2285, N'ShortGCentryPage', N'Short GC Entry', 2307, 4, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2286, N'IndentListPage', N'Indent', 2307, 5, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2287, N'IndenentrytPage', N'Indent Entry', 2307, 6, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2288, N'LARviewlistPage', N'LAR', 2308, 7, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2289, N'LARentrypagePage', N'LAR Entry', 2308, 8, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2290, N'LhslistPage', N'LHS', 2309, 9, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2291, N'LhsentryPage', N'LHS Entry', 2309, 10, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2292, N'LhsApprovalListPage', N'LHS Approval', 2309, 11, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2293, N'LhsApprovalEntryPage', N'LHS Approval Entry', 2309, 12, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2294, N'GdmviewlistPage', N'GDM', 2308, 13, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2295, N'GdmentryPage', N'GDM Entry', 2308, 14, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2296, N'DeliveryentryviewlistPage', N'Delivery', 2310, 15, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2297, N'DeliveryentryPage', N'Delivery Entry', 2310, 16, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2298, N'DrslistPage', N'DRS', 2310, 17, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2299, N'DrsentryPage', N'DRS Entry', 2310, 18, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2300, N'PoduploadPage', N'POD Upload', 2310, 19, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2301, N'SettlementlistPage', N'Settlement', 2311, 20, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2302, N'SettlemententryPage', N'Settlement Entry', 2311, 21, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2303, N'PartyPage', N'Party', 2312, 22, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2304, N'VehiclePage', N'Vehicle', 2312, 23, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2305, N'ParkdispatchPage', N'Park Dispatch', 2313, 24, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2306, N'LrprintPage', N'LR Print', 2313, 25, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2307, N'Mobile Booking', N'Mobile Booking', null, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2308, N'Mobile Dispatch', N'Mobile Dispatch', null, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2309, N'Mobile Operations', N'Mobile Operations', null, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2310, N'Mobile Delivery', N'Mobile Delivery', null, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2311, N'Mobile Finance', N'Mobile Finance', null, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2312, N'Mobile Masters', N'Mobile Masters', null, null, 1);
insert into dbo.[TBL_COMPONENT_MASTER] ([row_id], [name], [description], [NavManuHead], [position], [IsActive]) values (2313, N'Mobile Tools', N'Mobile Tools', null, null, 1);
print 'filled TBL_COMPONENT_MASTER (313 rows)';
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
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2087, 268435456, 2282);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2088, 268435456, 2283);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2089, 268435456, 2284);
insert into dbo.[TBL_COMPONENT_ROLE_MAPPING] ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master]) values (2090, 268435456, 2285);
print 'filled TBL_COMPONENT_ROLE_MAPPING (86 rows)';
end
go

