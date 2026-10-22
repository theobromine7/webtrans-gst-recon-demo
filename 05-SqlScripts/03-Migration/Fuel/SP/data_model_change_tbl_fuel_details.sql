IF NOT EXISTS (SELECT 1 FROM tbl_app_list WHERE name = 'VEHICLE_FUEL_TYPE')
BEGIN
    INSERT INTO tbl_app_list (row_id, name, list_ref, createdate, updatedate)
    SELECT ISNULL(MAX(row_id), 0) + 1, 'VEHICLE_FUEL_TYPE', 'VEHICLE_FUEL_TYPE', NULL, NULL
    FROM tbl_app_list;
END


-- Insert RC
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'DISEL')
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
    SELECT ISNULL(MAX(row_id), 0) + 1, 'Diesel', 1, 'DIESEL', 1, 1,
           (SELECT row_id FROM tbl_app_list WHERE name = 'VEHICLE_FUEL_TYPE'),
           '', NULL, NULL, 0
    FROM TBL_APP_LIST_ELM;
END

-- Insert PETROL
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'PETROL')
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
    SELECT ISNULL(MAX(row_id), 0) + 1, 'Petrol', 2, 'PETROL', 1, 1,
           (SELECT row_id FROM tbl_app_list WHERE name = 'VEHICLE_FUEL_TYPE'),
           '', NULL, NULL, 0
    FROM TBL_APP_LIST_ELM;
END

-- Insert FITNESS
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'CNG')
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
    SELECT ISNULL(MAX(row_id), 0) + 1, 'CNG', 3, 'CNG', 1, 1,
           (SELECT row_id FROM tbl_app_list WHERE name = 'VEHICLE_FUEL_TYPE'),
           '', NULL, NULL, 0
    FROM TBL_APP_LIST_ELM;
END

-- Insert PUC
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'EV')
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
    SELECT ISNULL(MAX(row_id), 0) + 1, 'EV', 4, 'EV', 1, 1,
           (SELECT row_id FROM tbl_app_list WHERE name = 'VEHICLE_FUEL_TYPE'),
           '', NULL, NULL, 0
    FROM TBL_APP_LIST_ELM;
END

-- Insert PUC
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'LPG')
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
    SELECT ISNULL(MAX(row_id), 0) + 1, 'LPG', 4, 'LPG', 1, 1,
           (SELECT row_id FROM tbl_app_list WHERE name = 'VEHICLE_FUEL_TYPE'),
           '', NULL, NULL, 0
    FROM TBL_APP_LIST_ELM;
END





EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_fuel_details', @ColumnName = 'ledger',   @DataType = 'int',  @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_fuel_details', @ColumnName = 'cash_trans_no',   @DataType = 'varchar(500)',  @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_fuel_details', @ColumnName = 'cash_trans_date',   @DataType = 'DATE',  @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_fuel_details', @ColumnName = 'doc_type2app_elm',   @DataType = 'int',  @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_fuel_details', @ColumnName = 'doc_no',   @DataType = 'int',  @IsNullable = 1;
