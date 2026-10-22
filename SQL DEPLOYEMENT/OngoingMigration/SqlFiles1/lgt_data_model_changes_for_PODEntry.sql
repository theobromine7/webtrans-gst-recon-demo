

EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_POD_DETAILS', @ColumnName = 'arr_date', @DataType   = 'datetime', @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_POD_DETAILS', @ColumnName = 'acknoldged_date', @DataType   = 'datetime', @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_POD_DETAILS', @ColumnName = 'remarks', @DataType   = 'varchar(50)', @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_POD_DETAILS', @ColumnName = 'is_pod_upload', @DataType   = 'int', @IsNullable = 1;
