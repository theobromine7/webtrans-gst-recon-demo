
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_VEHICLE_MASTER', @ColumnName = 'uploadimg_cnt', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_VEHICLE_MASTER', @ColumnName = 'attachment_id', @DataType   = 'varchar(max)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_VEHICLE_MASTER', @ColumnName = 'next_service_due', @DataType   = 'INT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_VEHICLE_MASTER', @ColumnName = 'docexpire', @DataType   = 'bit', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_VEHICLE_MASTER', @ColumnName = 'doc_expire_info', @DataType   = 'varchar(max)', @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists 'TBL_VEHICLE_MASTER','createdBy','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_VEHICLE_MASTER','updatedBy','int',1;
