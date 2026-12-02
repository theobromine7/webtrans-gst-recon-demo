EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_credit_recovery_details', @ColumnName = 'paystatus2applist', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_credit_recovery_details', @ColumnName = 'lrid2lr', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_credit_recovery_details', @ColumnName = 'rec_amt', @DataType   = 'float', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_credit_recovery_details', @ColumnName = 'balance_amt', @DataType   = 'float', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_credit_recovery_details', @ColumnName = 'discount', @DataType   = 'float', @IsNullable = 1;
