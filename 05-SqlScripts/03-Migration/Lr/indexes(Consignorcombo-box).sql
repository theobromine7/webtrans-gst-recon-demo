CREATE NONCLUSTERED INDEX IX_bus_cust_filters
ON tbl_bus_cust (
    cust_belongs2bus_ac,
    party_belongsto_customer,
    bc_status2app_elm,
    bc_type2app_elm,
    is_sbp
)
INCLUDE (
    cust_name,
    billing_station2branch,
    iscreditallowed,
    stax_app_to2app_elm,
    billing_party_gst_no,
    buss_type2app_list_elm,
    bus_cust_belongs2branch
);
CREATE NONCLUSTERED INDEX IX_address_bus_cust
ON TBL_ADDRESS (address2bus_cust)
INCLUDE (line1, line2, address2area, address2city);
CREATE NONCLUSTERED INDEX IX_area_rowid
ON TBL_AREA (row_id) INCLUDE (name);
CREATE NONCLUSTERED INDEX IX_city_rowid
ON TBL_CITY (row_id) INCLUDE (city_name);
CREATE NONCLUSTERED INDEX IX_branch_rowid
ON TBL_BRANCH (row_id) INCLUDE (branch_name);
CREATE NONCLUSTERED INDEX IX_app_list_elm_rowid
ON tbl_app_list_elm (row_id)
INCLUDE (name, elm_ref);
