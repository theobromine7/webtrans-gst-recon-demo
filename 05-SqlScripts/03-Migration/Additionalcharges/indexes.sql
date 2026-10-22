CREATE NONCLUSTERED INDEX IX_tbl_lhs_head_QuickSearch
ON tbl_lhs_head (lhs_org_br2branch, lhs_no);

CREATE NONCLUSTERED INDEX IX_tbl_lhs_head_vendor
ON tbl_lhs_head (lhs_veh_vendor2bus_cust);

CREATE NONCLUSTERED INDEX IX_tbl_lhs_head_vehicle
ON tbl_lhs_head (veh_no2vehicle_master);

CREATE NONCLUSTERED INDEX IX_TEMPOSHEET_HEAD_Search
ON TBL_TEMPOSHEET_HEAD (ts_from2branch, temposheet_no);

CREATE NONCLUSTERED INDEX IX_tbl_lr_head_Search
ON tbl_lr_head (lr_created_at2branch, lr_id)
INCLUDE (lr_billing_status2app_elm);

CREATE NONCLUSTERED INDEX IX_tbl_lr_head_vendor
ON tbl_lr_head (transport_vendor2bus_cust);

CREATE NONCLUSTERED INDEX IX_tbl_lr_head_vehicle
ON tbl_lr_head (lr_vehicle2vehicle);

---- New Index -----
CREATE NONCLUSTERED INDEX IX_tbl_bus_cust_rowid
ON tbl_bus_cust(row_id)
INCLUDE (cust_name, billing_party_gst_no, bc2primary_addr);

CREATE NONCLUSTERED INDEX IX_tbl_branch_rowid
ON tbl_branch(row_id)
INCLUDE (branch_name, br_primary_add2address);

CREATE NONCLUSTERED INDEX IX_tbl_address_rowid
ON tbl_address(row_id)
INCLUDE (line1, line2, address2state, address2area);

CREATE NONCLUSTERED INDEX IX_tbl_area_rowid
ON tbl_area(row_id)
INCLUDE (name);

CREATE NONCLUSTERED INDEX IX_tbl_city_rowid
ON tbl_city(row_id)
INCLUDE (city_name);

CREATE NONCLUSTERED INDEX IX_tbl_user_rowid
ON tbl_user(row_id)
INCLUDE (login_id);

CREATE NONCLUSTERED INDEX IX_tbl_challen_head_rowid
ON tbl_challen_head(row_id)
INCLUDE (challen_id);

CREATE NONCLUSTERED INDEX IX_tbl_vehicle_type_rowid
ON tbl_vehicle_type(row_id)
INCLUDE (type_id);

CREATE NONCLUSTERED INDEX IX_tbl_contact_rowid
ON tbl_contact(row_id)
INCLUDE (salutation, fname, lname);

CREATE NONCLUSTERED INDEX IX_tbl_reason_details_rowid
ON tbl_reason_details(row_id)
INCLUDE (reason_det2reasonhead, reason_det2doctype);

CREATE NONCLUSTERED INDEX IX_tbl_reason_master_rowid
ON tbl_reason_master(row_id)
INCLUDE (reason);

CREATE NONCLUSTERED INDEX IX_tbl_document_types_rowid
ON tbl_document_types(row_id)
INCLUDE (doc_type);

