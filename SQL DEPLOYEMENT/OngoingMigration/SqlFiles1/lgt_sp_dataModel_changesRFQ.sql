EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_RFQ_HEAD', @ColumnName = 'transporter2bus_cust', @DataType   = 'int', @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_RFQ_HEAD', @ColumnName = 'row_id2rfq_entry', @DataType   = 'int', @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_RFQ_HEAD', @ColumnName = 'TotalPlanned_CBM', @DataType   = 'double', @IsNullable = 1;

