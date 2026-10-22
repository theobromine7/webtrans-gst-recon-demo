




 EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_ITEM_PURCHASE', @ColumnName = 'min_qty', @DataType   = 'int', @IsNullable = 1;

 EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_ITEM_PURCHASE', @ColumnName = 'ROW_ID', @DataType   = 'INT', @IsNullable = 0;

EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_ITEM_PURCHASE', @ColumnName = 'Part_no', @DataType   = 'VARCHAR(50)', @IsNullable = 1;


EXEC lgt_sp_AddColumnIfNotExists  @TableName  = 'TBL_ITEM_PURCHASE',  @ColumnName = 'Description',  @DataType   = 'VARCHAR(MAX)',  @IsNullable = 1;


EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_ITEM_PURCHASE', @ColumnName = 'rate', @DataType   = 'float', @IsNullable = 1;


EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_ITEM_PURCHASE', @ColumnName = 'brand_name', @DataType   = 'VARCHAR(MAX)',  @IsNullable = 1;


EXEC lgt_sp_AddColumnIfNotExists  @TableName  = 'TBL_ITEM_PURCHASE', @ColumnName = 'Bin_number',  @DataType   = 'VARCHAR(100)',  @IsNullable = 1;

	

EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_ITEM_PURCHASE',  @ColumnName = 'ITEM_CATEGORY_ID', @DataType   = 'INT', @IsNullable = 1;


EXEC lgt_sp_AddColumnIfNotExists  @TableName  = 'TBL_ITEM_PURCHASE', @ColumnName = 'HSN_CODE', @DataType   = 'INT',  @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_ITEM_PURCHASE', @ColumnName = 'UPDATED_BY', @DataType   = 'INT', @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists  @TableName  = 'TBL_ITEM_PURCHASE',  @ColumnName = 'CREATED_BY',  @DataType   = 'INT', @IsNullable = 1;


EXEC lgt_sp_AddColumnIfNotExists  @TableName  = 'TBL_ITEM_PURCHASE',  @ColumnName = 'ITEM_NATURE',  @DataType   = 'INT',  @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists  @TableName  = 'TBL_ITEM_PURCHASE',  @ColumnName = 'Unit2unit',  @DataType   = 'INT',  @IsNullable = 1;


EXEC lgt_sp_AddColumnIfNotExists  @TableName  = 'TBL_ITEM_PURCHASE',  @ColumnName = 'is_used',  @DataType   = 'bit',  @IsNullable = 1;


