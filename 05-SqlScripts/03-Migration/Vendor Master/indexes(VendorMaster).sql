CREATE NONCLUSTERED INDEX IDX_BUS_CUST_MAIN
ON TBL_BUS_CUST (bc_type2app_elm, cust_name)
INCLUDE (row_id, bc_status2app_elm);

CREATE NONCLUSTERED INDEX IDX_ADDRESS_PARTY
ON TBL_ADDRESS (party2bus_cust);

CREATE NONCLUSTERED INDEX IDX_BUS_CUST_DEPT
ON tbl_bus_cust_dept (party2bus_cust, dept2bus_dept);

CREATE NONCLUSTERED INDEX IDX_BUS_CUST_FILTER
ON TBL_BUS_CUST (bc_type2app_elm, row_id DESC)
INCLUDE (cust_name, bc_status2app_elm);

CREATE NONCLUSTERED INDEX IDX_BUS_CUST_FINAL
ON TBL_BUS_CUST (bc_type2app_elm, row_id DESC)
INCLUDE (cust_name, bc_status2app_elm, bus_cust_ledger2ledgers);