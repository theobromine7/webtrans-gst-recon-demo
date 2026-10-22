
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_Battery_Head', @ColumnName = 'battery2ledgers', @DataType   = 'INT', @IsNullable = 1;

------------------------------------------------------
-- Status (int)
------------------------------------------------------
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    INNER JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'TBL_Battery_Detail'
    AND LOWER(a.name) = 'status'
)
BEGIN
    ALTER TABLE TBL_Battery_Detail ADD status INT NULL;
    PRINT 'New column ''Status'' added in table TBL_Battery_Detail';
END
ELSE
    PRINT 'Column ''Status'' already exists in table TBL_Battery_Detail';

	EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_Battery_Head', @ColumnName = 'IsFinal', @DataType   = 'bit', @IsNullable = 1;
	

	EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_Battery_Head', @ColumnName = 'currency2app_list', @DataType   = 'int', @IsNullable = 1;
-----------------------------------------------------------------------------------------------------

	EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_Battery_Head', @ColumnName = 'created2bus_dept', @DataType   = 'int', @IsNullable = 1;
	EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_Battery_Head', @ColumnName = 'battery2ledgers', @DataType   = 'int', @IsNullable = 1;

