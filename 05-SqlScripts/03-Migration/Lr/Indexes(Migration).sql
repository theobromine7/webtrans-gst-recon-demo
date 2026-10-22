
CREATE NONCLUSTERED INDEX IX_tbl_bus_cust_cust_name
ON tbl_bus_cust (cust_name);
CREATE NONCLUSTERED INDEX IX_tbl_bus_cust_bc_status2app_elm
ON tbl_bus_cust (bc_status2app_elm);
CREATE NONCLUSTERED INDEX IX_tbl_bus_cust_bc_type2app_elm
ON tbl_bus_cust (bc_type2app_elm);
CREATE NONCLUSTERED INDEX IX_tbl_bus_cust_party_belongsto_customer
ON tbl_bus_cust (party_belongsto_customer);
CREATE NONCLUSTERED INDEX IX_tbl_bus_cust_cust_belongs2bus_ac
ON tbl_bus_cust (cust_belongs2bus_ac);
CREATE NONCLUSTERED INDEX IX_TBL_AREA_row_id
ON TBL_AREA (row_id);
CREATE NONCLUSTERED INDEX IX_TBL_CITY_row_id
ON TBL_CITY (row_id);

CREATE NONCLUSTERED INDEX IX_tbl_bus_cust_cust_name_search
ON tbl_bus_cust (cust_name)
INCLUDE (bc_status2app_elm, bc_type2app_elm, party_belongsto_customer, cust_belongs2bus_ac, buss_type2app_list_elm, billing_station2branch, iscreditallowed, stax_app_to2app_elm, billing_party_gst_no, bus_cust_belongs2branch);
CREATE NONCLUSTERED INDEX IX_TBL_ADDRESS_address2bus_cust_include
ON TBL_ADDRESS(address2bus_cust)
INCLUDE(line1, line2, address2area, address2city);
CREATE NONCLUSTERED INDEX IX_tbl_bus_cust_multiFilter
ON tbl_bus_cust (bc_status2app_elm, party_belongsto_customer, cust_belongs2bus_ac, bc_type2app_elm)
INCLUDE (cust_name, buss_type2app_list_elm, billing_station2branch, iscreditallowed, stax_app_to2app_elm, billing_party_gst_no, bus_cust_belongs2branch);


DROP INDEX IX_TBL_ADDRESS_address2bus_cust ON TBL_ADDRESS;