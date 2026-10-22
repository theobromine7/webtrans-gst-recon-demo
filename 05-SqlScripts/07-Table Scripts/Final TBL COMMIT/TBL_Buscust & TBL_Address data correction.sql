
------- update cust rowid in address table ------
UPDATE A
SET A.address2bus_cust = B.row_id
FROM TBL_ADDRESS A
INNER JOIN TBL_BUS_CUST B
    ON B.bc_billing2address = A.row_id;

--- verify the data before updating using----

--SELECT 
--    A.row_id AS AddressRowId,
--    A.address2bus_cust,
--    B.row_id AS BusCustRowId,
--    B.bc_billing2address
--FROM TBL_ADDRESS A
--INNER JOIN TBL_BUS_CUST B
--    ON B.bc_billing2address = A.row_id;

------------ update gst in address table from  tbl_bus_cust_gst_status -----
UPDATE A
SET A.gst_no = G.gstcust_no
FROM TBL_ADDRESS A
INNER JOIN tbl_bus_cust_gst_status G
    ON A.address2bus_cust = G.gst_no2buscust;

--- verify the data before updating using----

--	SELECT 
--    A.row_id AS AddressRowId,
--    A.address2bus_cust,
--    A.gst_no AS ExistingGSTNo,
--    G.gst_no2buscust,
--    G.gstcust_no AS NewGSTNo
--FROM TBL_ADDRESS A
--INNER JOIN tbl_bus_cust_gst_status G
--    ON A.address2bus_cust = G.gst_no2buscust;