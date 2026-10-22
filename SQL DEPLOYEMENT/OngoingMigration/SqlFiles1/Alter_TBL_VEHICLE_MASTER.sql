
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_VEHICLE_MASTER', @ColumnName = 'uploadimg_cnt', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_VEHICLE_MASTER', @ColumnName = 'attachment_id', @DataType   = 'varchar(max)', @IsNullable = 1;

