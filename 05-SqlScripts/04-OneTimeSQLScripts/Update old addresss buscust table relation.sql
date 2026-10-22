
UPDATE addr
SET addr.address2bus_cust = cust.row_id
FROM TBL_ADDRESS addr
INNER JOIN TBL_BUS_CUST cust 
    ON addr.row_id = cust.bc_billing2address
WHERE addr.address2bus_cust IS NULL OR addr.address2bus_cust <> cust.row_id;


 SELECT 
    cust.row_id AS CustomerID, 
    addr.row_id AS AddressID,
    addr.address2bus_cust AS CurrentValue,
    cust.row_id AS NewValue
FROM TBL_ADDRESS addr
INNER JOIN TBL_BUS_CUST cust ON addr.row_id = cust.bc_billing2address;