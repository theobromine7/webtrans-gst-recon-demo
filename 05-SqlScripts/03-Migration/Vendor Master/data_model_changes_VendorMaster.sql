
IF NOT EXISTS ( SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'tbl_bus_cust'
AND COLUMN_NAME = 'bank2app_list_elm'
)
BEGIN
    ALTER TABLE tbl_bus_cust
    ADD bank2app_list_elm int;
END



IF NOT EXISTS ( SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'tbl_bus_cust'
AND COLUMN_NAME = 'account_no'
)
BEGIN
    ALTER TABLE tbl_bus_cust
    ADD account_no varchar(50);
END



IF NOT EXISTS ( SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'tbl_bus_cust'
AND COLUMN_NAME = 'ifsc_code'
)
BEGIN
    ALTER TABLE tbl_bus_cust
    ADD ifsc_code varchar(100);
END


IF NOT EXISTS ( SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'tbl_bus_cust'
AND COLUMN_NAME = 'tds2tds_mastr'
)
BEGIN
    ALTER TABLE tbl_bus_cust
    ADD tds2tds_mastr int;
END

