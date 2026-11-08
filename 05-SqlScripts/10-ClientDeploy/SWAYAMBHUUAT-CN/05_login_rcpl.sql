/* SWAYAMBHUUAT - Angular/Ionic login for RCPL.
   RCPL = tbl_user 268435552, access class Admin = 268435456 (same ids as WEBTRANS_ONKARTEST).
   rwf_sp_getLoginSessionData needs: a TBL_USER_ROLE_MAPPING row, TBL_COMPONENT_MASTER +
   TBL_COMPONENT_ROLE_MAPPING for the menu, and tbl_user_branch rows for the branch list.
   Components and role rows are copied from WEBTRANS_ONKARTEST. Safe to re-run. */
set nocount on;

-- user roles

-- components (281)
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2000)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2000, N'Masters', N'Masters', null, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2001)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2001, N'Operational', N'Operational', null, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2002)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2002, N'Billing', N'Billing', null, 3, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2003)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2003, N'Purchase', N'Purchase', null, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2004)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2004, N'Reports', N'Reports', null, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2005)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2005, N'Uploads', N'Uploads', null, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2006)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2006, N'Dashboard', N'Dashboard', null, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2007)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2007, N'Fleet', N'Fleet', null, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2008)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2008, N'MapComponent', N'Map', null, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2009)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2009, N'AssetManagement', N'AssetManagement', null, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2010)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2010, N'MathadiContractListComponent', N'Mathadi Contract', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2011)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2011, N'MathadiContractEntryComponent', N'Mathadi Contract', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2012)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2012, N'DistanceviewlistComponent', N'Distance', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2013)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2013, N'CTS_jwfCntrMst', N'Contract master', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2014)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2014, N'DistanceentryComponent', N'Distance', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2015)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2015, N'DockettatviewlistComponent', N'DocketTAT', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2016)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2016, N'DocketTATComponent', N'DocketTAT', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2017)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2017, N'RouteListComponent', N'Route', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2018)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2018, N'RouteEntryComponent', N'Route', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2019)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2019, N'VehiclelistComponent', N'Vehicle', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2020)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2020, N'VehicleentryComponent', N'Vehicle', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2021)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2021, N'SalescontractlistComponent', N'Contract', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2022)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2022, N'SalescontractentryComponent', N'Contract', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2023)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2023, N'PreContractViewListComponent', N'PreContract', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2024)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2024, N'PreContractEntryComponent', N'PreContract', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2025)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2025, N'FuellistComponent', N'Fuel', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2026)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2026, N'FuelentryComponent', N'Fuel', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2027)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2027, N'PartylistComponent', N'Party', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2028)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2028, N'PartyentryComponent', N'Party', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2029)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2029, N'HsnmasterlistComponent', N'Hsnmaster', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2030)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2030, N'HsnmasterentryComponent', N'Hsnmaster', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2031)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2031, N'PurchaseViewListComponent', N'Part', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2032)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2032, N'PurchaseEntryComponent', N'Part', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2033)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2033, N'PartViewlistComponent', N'Product', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2034)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2034, N'PartEntryComponent', N'Product', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2035)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2035, N'CityviewlistComponent', N'City Zone', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2036)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2036, N'PartydivisorviewlistComponent', N'Partydivisor', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2037)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2037, N'PartydivisorentryComponent', N'Partydivisor', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2038)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2038, N'UserlistComponent', N'User', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2039)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2039, N'UserentryComponent', N'User', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2040)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2040, N'RoleviewlistComponent', N'Role', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2041)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2041, N'RoleentryComponent', N'Role', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2042)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2042, N'VechileTatComponent', N'VechileTat', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2043)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2043, N'VechiletatentryComponent', N'VechileTat', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2044)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2044, N'ItemCategoryViewListComponent', N'ItemCategory', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2045)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2045, N'ItemCategoryEntryComponent', N'ItemCategory', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2046)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2046, N'TdslistComponent', N'Tds', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2047)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2047, N'TdsEntryComponent', N'Tds', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2048)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2048, N'RegionViewlistComponent', N'Region', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2049)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2049, N'RegionEntyComponent', N'Region', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2050)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2050, N'BranchviewlistComponent', N'Branch', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2051)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2051, N'BranchentryComponent', N'Branch', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2052)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2052, N'TDSNatureEntryComponent', N'TDSNature', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2053)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2053, N'TDSNatureListComponent', N'TDSNature', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2054)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2054, N'MaingrouplistComponent', N'Maingroup', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2055)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2055, N'MaingroupentryComponent', N'Maingroup', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2056)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2056, N'VehicalTypeViewlistComponent', N'VehicalType', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2057)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2057, N'VehicalTypeEntryComponent', N'VehicalType', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2058)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2058, N'LedgersListComponent', N'Ledgers', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2059)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2059, N'LedgersEntryComponent', N'Ledgers', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2060)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2060, N'CostCenterViewlistComponent', N'CostCenter', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2061)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2061, N'CostCenterEntryComponent', N'CostCenter', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2062)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2062, N'CostCategoryrEntryComponent', N'CostCategory', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2063)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2063, N'CostCategoryViewListComponent', N'CostCategory', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2064)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2064, N'VendormasterlistComponent', N'Vendor', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2065)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2065, N'VendormasterentryComponent', N'Vendor', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2066)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2066, N'PurchasecontractlistComponent', N'PurchaseContract', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2067)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2067, N'PurchasecontractentryComponent', N'PurchaseContract', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2068)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2068, N'FranchisecontractlistComponent', N'FranchiseContract', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2069)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2069, N'FranchisecontractentryComponent', N'FranchiseContract', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2070)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2070, N'TripCategoryListComponent', N'TripCategory', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2071)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2071, N'TripCategoryEntryComponent', N'TripCategory', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2072)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2072, N'CityListComponent', N'City', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2073)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2073, N'CityEntryComponent', N'City Zone', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2074)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2074, N'TaskmasterlistComponent', N'TaskMaster', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2075)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2075, N'TaskmasterentryComponent', N'TaskMaster', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2076)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2076, N'ChargeviewlistComponent', N'ChargeHead', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2077)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2077, N'ChargeentryComponent', N'ChargeHead', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2078)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2078, N'ChargeTemplateViewListComponent', N'ChargeTemplate', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2079)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2079, N'ChargeTemplateEntryComponent', N'ChargeTemplate', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2080)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2080, N'emplistComponent', N'Employee', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2081)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2081, N'empentryComponent', N'Employee', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2082)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2082, N'FuelRateListComponent', N'FuelRate', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2083)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2083, N'FuelRateEntryComponent', N'FuelRate', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2084)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2084, N'New_vmaster_fcl', N'Voucher Master', 2002, 5, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2085)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2085, N'AppvariableviewlistComponent', N'AppVariable', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2086)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2086, N'AppvariableentryComponent', N'AppVariable', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2087)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2087, N'ReasonmasterviewlistComponent', N'Reason Master', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2088)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2088, N'ReasonmasterentryComponent', N'Reason Master', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2089)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2089, N'StationryMasterListComponent', N'Stationry Master', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2090)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2090, N'StationryMasterEntryComponent', N'Stationry Master', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2091)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2091, N'VoucherPopupComponent', N'Voucher Print', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2092)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2092, N'ReportManagerViewListComponent', N'Report Manager', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2093)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2093, N'ReportManagerEntryComponent', N'Report Manager', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2094)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2094, N'AreaListComponent', N'Area', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2095)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2095, N'AreaEntryComponent', N'Area', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2096)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2096, N'TranshipmentRouteListComponent', N'Transhipment Route', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2097)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2097, N'TranshipmentRouteEntryComponent', N'Transhipment Route', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2098)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2098, N'ComponentMasterListComponent', N'Component Master', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2099)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2099, N'ComponentMasterEntryComponent', N'Component Master', 2000, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2100)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2100, N'IndentlistComponent', N'Indent', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2101)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2101, N'cts_tracking_lrnew', N' LR Tracking ', 2001, 2, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2102)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2102, N'IndentComponent', N'Indent', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2103)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2103, N'RFQListComponent', N'RFQ', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2104)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2104, N'RFQEntryComponent', N'RFQ', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2105)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2105, N'ConsignmentListComponent', N'Consignment', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2106)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2106, N'ConsignmentEntryComponent', N'Consignment', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2107)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2107, N'FirstMileListComponent', N'FirstMile', 2001, 2, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2108)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2108, N'FirstMileEntryComponent', N'FirstMile', 2001, 2, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2109)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2109, N'GdmviewlistComponent', N'Gdm', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2110)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2110, N'GdmentryComponent', N'Gdm', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2111)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2111, N'LhsviewlistComponent', N'Lhs', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2112)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2112, N'LhsentryComponent', N'Lhs', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2113)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2113, N'FtllhsviewlistComponent', N'FtlLhs', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2114)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2114, N'FtllhsentryComponent', N'FtlLhs', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2115)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2115, N'LarListComponent', N'Lar', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2116)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2116, N'LAREntryComponent', N'LAR', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2117)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2117, N'Larviewlistc1Component', N'LarC1', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2118)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2118, N'Larentryc1Component', N'LarC1', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2119)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2119, N'ParkDispatchComponent', N'Park Dispatch', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2120)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2120, N'DRSListComponent', N'DRS', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2121)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2121, N'DrsEntryComponent', N'DRS', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2122)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2122, N'SettlementListComponent', N'DRS Settlement', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2123)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2123, N'SettlementEntryComponent', N'DRS Settlement', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2124)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2124, N'StocktransferviewlistComponent', N'Stock Transfer', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2125)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2125, N'StocktransferentryComponent', N'Stock Transfer', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2126)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2126, N'PodforwardinglistComponent', N'Pod Forwarding', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2127)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2127, N'PodforwardingentryComponent', N'Pod Forwarding', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2128)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2128, N'PodreceivinglistComponent', N'Pod Rceiving', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2129)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2129, N'PodreceivingentryComponent', N'Pod Receiving', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2130)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2130, N'PodsubmissionlistComponent', N'Pod Submission', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2131)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2131, N'PodsubmissionentryComponent', N'Pod Submission', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2132)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2132, N'StockreceivelistComponent', N'Stock Receive', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2133)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2133, N'LarviewlistcaperComponent', N'LARCaper', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2134)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2134, N'LarentrycaperComponent', N'LARCaper', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2135)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2135, N'PodListComponent', N'POD Entry', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2136)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2136, N'PodEntryComponent', N'POD Entry', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2137)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2137, N'OTCinwardviewlistComponent', N'OTC Inward', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2138)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2138, N'OTCinwardentryComponent', N'OTC Inward', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2139)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2139, N'CTS_JwfLrEntry_C', N'LR Entery', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2140)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2140, N'CTS_JwfLrEntry_NonGST', N'LR Entery NonGST', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2141)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2141, N'LoadingSheetViewListComponent', N'Loading Sheet', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2142)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2142, N'LoadingSheetEntryComponent', N'Loading Sheet', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2143)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2143, N'CashMemoListComponent', N'CashMemo', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2144)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2144, N'CashMemoEntryComponent', N'CashMemo', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2145)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2145, N'MathadiEntryListComponent', N'Mathadi Entry', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2146)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2146, N'MathadiEntryComponent', N'Mathadi Entry', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2147)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2147, N'CTS_New_TripClosing_Head_OKARAPRCEL', N'Trip Closing', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2148)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2148, N'CTS_Short_expence', N'Short_expence', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2149)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2149, N'CTS_Bank_RECONCILIATION', N'Bank_RECONCILIATION', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2150)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2150, N'CTS_EwayBill_UpdateVehicle', N'EwayBill_UpdateVehicle', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2151)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2151, N'CTS_EwayBillDateWise_Report', N'EwayBillDateWise_Report', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2152)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2152, N'CTS_EwayBillExtension_log', N'EwayBillExtension_log', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2153)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2153, N'CTS_DashBoard', N'DashBoard', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2154)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2154, N'CTS_AuditLog', N'AuditLog', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2155)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2155, N'CTS_New_ExemptedPartBLR', N'New_ExemptedPartBLR', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2156)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2156, N'CTS_Lr_Branch_update', N'Lr_Branch_update', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2157)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2157, N'CTS_FrmExport', N'FrmExport', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2158)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2158, N'CTS_Sticker_Printing', N'Sticker_Printing', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2159)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2159, N'CTS_New_Regular_Report', N'New_Regular_Report', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2160)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2160, N'CTS_frmveh_profit', N'frmveh_profit', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2161)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2161, N'CTS_LR_WISE_LAR_DETAILS', N'LR_WISE_LAR_DETAILS', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2162)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2162, N'CTS_Tally_Sales_Report', N'Tally_Sales_Report', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2163)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2163, N'CTS_GST_REPORT_NEW', N'GST_REPORT_NEW', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2164)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2164, N'CTS_FrmTallyREPORTS', N'FrmTallyREPORTS', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2165)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2165, N'CTS_ALL_PRINT_EXPORT_REPORTS', N'ALL_PRINT_EXPORT_REPORTS', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2166)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2166, N'CTS_DataCorrection', N'DataCorrection', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2167)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2167, N'CTS_partrequisitionentry', N'partrequisitionentry', 2001, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2168)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2168, N'BillforwardinglistComponent', N'Bill Forwarding', 2002, 7, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2169)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2169, N'BillforwardingentryComponent', N'Bill Forwarding', 3, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2170)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2170, N'CTS_New_credit_challen_head_arco', N'Bulk Billing', 3, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2171)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2171, N'BillreceivinglistComponent', N'Bill Receiving', 2002, 8, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2172)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2172, N'BillreceivingentryComponent', N'Bill Receiving', 3, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2173)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2173, N'SubmissionListComponent', N'Submission', 2002, 5, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2174)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2174, N'SubmissionEntryComponent', N'Submission', 3, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2175)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2175, N'CsapprovalscreenComponent', N'Csapprovalscreen', 3, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2176)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2176, N'PendingForBillEntryComponent', N'PendingForBill', 2002, 10, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2177)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2177, N'CreditInvoiceListComponent', N'CreditInvoice', 2002, 1, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2178)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2178, N'CreditInvoiceEntryComponent', N'CreditInvoice', 3, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2179)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2179, N'ReceiptviewlistComponent', N'Receipt', 2002, 2, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2180)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2180, N'ReceiptentryComponent', N'Receipt', 2002, 2, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2181)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2181, N'PaymentreceiptviewlistComponent', N'Payment', 2002, 3, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2182)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2182, N'PaymentreceiptentryComponent', N'Payment', 2002, 3, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2183)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2183, N'CreditrecoverylistComponent', N'CreditRecovery', 3, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2184)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2184, N'CreditrecoveryentryComponent', N'CreditRecovery', 3, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2185)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2185, N'CTS_New_vmaster_Migration', N'Voucher Entry', 2002, 4, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2186)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2186, N'AuxiliaryBillListComponent', N'AuxiliaryBill', 2002, 11, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2187)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2187, N'AuxiliaryBillEntryComponent', N'AuxiliaryBill', 2002, 11, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2188)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2188, N'WalletrechargelistComponent', N'Wallet Recharge', 3, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2189)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2189, N'WalletrechargeComponent', N'Wallet Recharge', 3, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2190)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2190, N'CTS_New_DieselImport_challen_head', N'Diesel Import', 3, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2191)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2191, N'CTS_frmLedger_data_prevent', N'Ledger Prevent', 3, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2192)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2192, N'AdditionalChargesListComponent', N'AdditionalCharges', 4, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2193)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2193, N'AdditionalChargesEntryComponent', N'AdditionalCharges', 4, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2194)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2194, N'TolltaxdetaillistComponent', N'Tolltaxdetail', 4, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2195)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2195, N'TolltaxdetailentryComponent', N'Tolltaxdetail', 4, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2196)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2196, N'TripClosinglistComponent', N'TripClosing', 4, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2197)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2197, N'TripClosingentryComponent', N'TripClosing', 4, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2198)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2198, N'ServiceEntryListComponent', N'Service', 4, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2199)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2199, N'ServiceEntryComponent', N'Service', 4, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2200)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2200, N'WorkOrderListComponent', N'WorkOrder', 4, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2201)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2201, N'WorkOrderEntryComponent', N'WorkOrder', 4, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2202)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2202, N'ExpenseListComponent', N'Expense', 4, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2203)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2203, N'ExpenseEntryComponent', N'Expense', 4, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2204)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2204, N'LhsTransferListComponent', N'LhsTransfer', 4, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2205)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2205, N'LhsTransferEntryComponent', N'LhsTransfer', 4, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2206)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2206, N'OTCListComponent', N'OTC Outword', 4, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2207)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2207, N'OTCEntryComponent', N'OTC Outword', 4, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2208)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2208, N'BookingregisterComponent', N'BookingregisterReport', 5, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2209)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2209, N'LedgerbookComponent', N'Ledgerbook', 5, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2210)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2210, N'PendingtripComponent', N'Pendingtrip', 5, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2211)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2211, N'GdmsummaryComponent', N'Gdmsummary', 5, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2212)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2212, N'LhssummaryComponent', N'Lhssummary', 5, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2213)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2213, N'StocksummaryComponent', N'Stocksummary', 5, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2214)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2214, N'GeneralLedgerReportComponentComponent', N'GeneralLedgerReport', 5, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2215)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2215, N'DockateCostingReportComponent', N'DockateCostingReport', 5, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2216)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2216, N'TrialBalanceComponent', N'TrialBalance', 5, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2217)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2217, N'BalanceSheetComponent', N'BalanceSheet', 5, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2218)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2218, N'InventoryReportComponent', N'inventoryReport', 5, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2219)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2219, N'ProfitandlossreportComponent', N'ProfitandlossReport', 5, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2220)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2220, N'ReceivableoutstandingReportComponent', N'Receivablereport', 5, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2221)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2221, N'PayableoutstandingComponent', N'Payablereport', 5, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2222)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2222, N'TopaypaidpendingComponent', N'topaypending', 5, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2223)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2223, N'GodownstockComponent', N'godownstock', 5, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2224)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2224, N'LrdashboardreportComponent', N'LrDashboardReport', 5, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2225)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2225, N'GeneralLedgerComponent', N'General ledger', 5, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2226)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2226, N'GdmpendingforlhcComponent', N'Gdm Pending For Lhs', 5, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2227)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2227, N'GcPendingForlcmComponent', N'Gc Pending For Lcm', 5, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2228)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2228, N'PendingGcforBillingComponent', N'Pending Gc For Billing', 5, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2229)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2229, N'PendingdrsforsettlementComponent', N'Pending Drs For Settlement', 5, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2230)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2230, N'LrtransactionhistoryComponent', N'Lr transaction history', 5, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2231)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2231, N'DRSRegisterComponent', N'DRS Register', 5, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2232)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2232, N'ReceivableoutstandingComponent', N'Receivable outstanding', 5, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2233)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2233, N'CashStatementComponent', N'Cash Statement', 5, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2234)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2234, N'DCSRegisterComponent', N'DCS Register', 5, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2235)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2235, N'LCMRegisterComponent', N'LCM Register', 5, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2236)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2236, N'ProfitLossComponent', N'Profit Loss', 5, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2237)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2237, N'TrackingComponent', N'Tracking', 5, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2238)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2238, N'BillsummaryreportComponent', N'Bill Summary', 5, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2239)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2239, N'BookingregistercustomComponent', N'Booking Register Custom', 5, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2240)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2240, N'GodownstockcustomComponent', N'Godown Stock Custom', 5, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2241)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2241, N'PayableoutstandingcustomComponent', N'Payable OutStanding Custom', 5, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2242)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2242, N'ReceivableoutstandingcustomComponent', N'Receivival Outstanding Custom', 5, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2243)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2243, N'ServicedashboardComponent', N'Service Dashboard', 5, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2244)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2244, N'TopaypaidpendingcustomComponent', N'To Pay-Paid-pending Cstom', 5, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2245)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2245, N'TripreportComponent', N'Trip Report', 5, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2246)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2246, N'PoduploadComponent', N'Podupload', 6, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2247)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2247, N'StockuploadComponent', N'Stockupload', 6, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2248)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2248, N'VehicleuploadComponent', N'Vehicleupload', 6, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2249)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2249, N'BranchuploadComponent', N'Branchupload', 6, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2250)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2250, N'PartyuploadComponent', N'Partyupload', 6, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2251)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2251, N'CaperdashboardComponent', N'CaperdashboardComponent', 7, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2252)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2252, N'NewdashboardComponent', N'Newdashboard-RightWay', 7, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2253)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2253, N'OperationaldashboardComponent', N'Operational Dashboard', 7, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2254)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2254, N'CustdashboardComponent', N'Customer Dashboard', 7, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2255)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2255, N'DashboardComponent', N'Dashboard', 7, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2256)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2256, N'TyreInventoryListComponent', N'TyreInventory', 8, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2257)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2257, N'TyreInventoryEntryComponent', N'TyreInventory', 8, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2258)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2258, N'BatteryListComponent', N'Battery', 8, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2259)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2259, N'BatteryEntryComponent', N'Battery', 8, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2260)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2260, N'FleetlhsviewlistComponent', N'FleetLhs', 8, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2261)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2261, N'FleetLhsentryComponent', N'FleetLhs', 8, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2262)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2262, N'PartRequisitionEntryComponent', N'Requisition', 8, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2263)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2263, N'PartRequisitionListComponent', N'Requisition', 8, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2264)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2264, N'JobCardListComponent', N'JobCard', 8, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2265)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2265, N'JobCardComponent', N'JobCard', 8, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2266)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2266, N'PurchaseOrderViewListComponent', N'PurchaseOrder', 8, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2267)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2267, N'PurchaseOrderComponent', N'PurchaseOrder', 8, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2268)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2268, N'GRNviewlistComponent', N'GRN', 8, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2269)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2269, N'GRNentryComponent', N'GRN', 8, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2270)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2270, N'AssetAllocationViewlistComponent', N'AssetAllocation', 209, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2271)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2271, N'AssetAllocationEntryComponent', N'AssetAllocation', 209, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2272)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2272, N'AssetTransferViewlistComponent', N'AssetTransfer', 209, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2273)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2273, N'AssetTransferEntryComponent', N'AssetTransfer', 209, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2274)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2274, N'AssetRepairViewListComponent', N'AssetRepair', 209, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2275)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2275, N'AssetRepairEntryComponent', N'AssetRepair', 209, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2276)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2276, N'RepairReceiveEntryComponent', N'RepairReceiveE', 209, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2277)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2277, N'RepairReceiveViewListComponent', N'RepairReceive', 209, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2278)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2278, N'ManageAssetComponent', N'Manage Asset', 209, null, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2279)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2279, N'SME_JwfLrEntry', N'SME_JwfLrEntry', 2001, 1, 1);
if not exists (select 1 from TBL_COMPONENT_MASTER where [row_id] = 2280)
    insert into TBL_COMPONENT_MASTER ([row_id], [name], [description], [NavManuHead], [position], [IsActive])
    values (2280, N'JwfLrEntry_BD', N'GC ENTRY', 2001, 1, 1);

-- Admin component mapping (82)
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2000)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2000, 268435456, 2098);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2001)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2001, 268435456, 2099);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2002)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2002, 268435456, 2040);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2003)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2003, 268435456, 2041);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2008)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2008, 268435456, 2109);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2009)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2009, 268435456, 2110);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2010)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2010, 268435456, 2111);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2011)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2011, 268435456, 2112);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2012)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2012, 268435456, 2085);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2013)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2013, 268435456, 2086);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2014)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2014, 268435456, 2119);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2015)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2015, 268435456, 2120);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2016)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2016, 268435456, 2121);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2017)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2017, 268435456, 2143);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2018)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2018, 268435456, 2144);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2019)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2019, 268435456, 2233);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2020)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2020, 268435456, 2115);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2021)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2021, 268435456, 2116);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2023)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2023, 268435456, 2280);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2024)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2024, 268435456, 2019);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2025)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2025, 268435456, 2020);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2026)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2026, 268435456, 2027);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2027)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2027, 268435456, 2028);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2028)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2028, 268435456, 2035);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2029)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2029, 268435456, 2038);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2030)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2030, 268435456, 2039);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2031)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2031, 268435456, 2056);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2032)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2032, 268435456, 2057);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2033)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2033, 268435456, 2072);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2034)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2034, 268435456, 2073);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2035)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2035, 268435456, 2078);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2036)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2036, 268435456, 2079);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2037)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2037, 268435456, 2080);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2038)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2038, 268435456, 2081);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2039)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2039, 268435456, 2094);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2040)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2040, 268435456, 2095);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2041)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2041, 268435456, 2122);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2042)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2042, 268435456, 2123);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2043)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2043, 268435456, 2101);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2044)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2044, 268435456, 2000);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2045)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2045, 268435456, 2013);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2046)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2046, 268435456, 2029);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2047)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2047, 268435456, 2030);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2048)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2048, 268435456, 2064);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2049)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2049, 268435456, 2065);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2050)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2050, 268435456, 2074);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2051)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2051, 268435456, 2075);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2052)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2052, 268435456, 2084);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2053)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2053, 268435456, 2087);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2054)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2054, 268435456, 2088);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2055)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2055, 268435456, 2089);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2056)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2056, 268435456, 2090);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2057)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2057, 268435456, 2091);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2058)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2058, 268435456, 2185);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2059)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2059, 268435456, 2002);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2060)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2060, 268435456, 2050);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2061)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2061, 268435456, 2051);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2062)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2062, 268435456, 2128);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2063)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2063, 268435456, 2129);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2064)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2064, 268435456, 2132);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2065)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2065, 268435456, 2171);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2066)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2066, 268435456, 2172);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2067)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2067, 268435456, 2179);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2068)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2068, 268435456, 2180);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2069)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2069, 268435456, 2181);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2070)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2070, 268435456, 2182);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2071)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2071, 268435456, 2220);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2072)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2072, 268435456, 2232);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2073)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2073, 268435456, 2242);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2074)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2074, 268435456, 2276);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2075)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2075, 268435456, 2277);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2076)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2076, 268435456, 2177);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2077)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2077, 268435456, 2178);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2078)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2078, 268435456, 2228);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2079)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2079, 268435456, 2168);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2080)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2080, 268435456, 2169);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2081)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2081, 268435456, 2186);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2082)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2082, 268435456, 2187);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2083)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2083, 268435456, 2124);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2084)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2084, 268435456, 2125);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2085)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2085, 268435456, 2107);
if not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING where [row_id] = 2086)
    insert into TBL_COMPONENT_ROLE_MAPPING ([row_id], [comp_rol_map2user_role], [comp_rol_map2component_master])
    values (2086, 268435456, 2108);

-- RCPL -> Admin
if not exists (select 1 from TBL_USER_ROLE_MAPPING where user_role_map2user = 268435552)
    insert into TBL_USER_ROLE_MAPPING (row_id, user_role_map2user, user_role_map2user_role)
    select isnull(max(row_id), 1999) + 1, 268435552, 268435456 from TBL_USER_ROLE_MAPPING;

-- RCPL -> every active operating branch (the same filter rwf_sp_getLoginSessionData applies)
insert into tbl_user_branch (row_id, branch2user, usr_branch2branch)
select isnull((select max(row_id) from tbl_user_branch), 1999) + row_number() over (order by br.branch_name),
       268435552, br.row_id
from TBL_BRANCH br
where br.branch_status2app_elm = 268435547
  and br.branch_type2app_elm in (268435524, 268435525)
  and not exists (select 1 from tbl_user_branch ub where ub.branch2user = 268435552 and ub.usr_branch2branch = br.row_id);
go
