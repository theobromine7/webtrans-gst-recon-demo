
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_POD_FORWARDED_DETAIL', @ColumnName = 'received', @DataType   = 'INT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_POD_FORWARDED_DETAIL', @ColumnName = 'received_date', @DataType   = 'datetime', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_lr_head', @ColumnName = 'pod_fwd_status2app_list_elm', @DataType   = 'INT', @IsNullable = 1;


IF EXISTS (
    SELECT 1
    FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_NAME = 'TBL_POD_FORWARDED_DETAIL'
    AND COLUMN_NAME = 'received'
)
BEGIN
    ALTER TABLE TBL_POD_FORWARDED_DETAIL
    ALTER COLUMN received BIT;
END