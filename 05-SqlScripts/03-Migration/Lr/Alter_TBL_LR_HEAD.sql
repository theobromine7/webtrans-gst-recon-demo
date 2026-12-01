
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_LR_HEAD',@ColumnName='pod_upload_date',@DataType='datetime',@IsNullable=1;
 
 EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_LR_HEAD',@ColumnName='OPS_STATUS',@DataType='int',@IsNullable=1;
