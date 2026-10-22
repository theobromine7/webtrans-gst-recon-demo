


IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'tbl_region_details'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
create table tbl_region_details (
row_id int,
region_id2region_head int,
state2State int,

)
   PRINT 'Table tbl_region_details created successfully.';
END
ELSE
BEGIN
    PRINT 'Table tbl_region_details already exists.';
END
GO

-- Add columns if they do not exist
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_region_details', @ColumnName = 'region_id2region_head', @DataType = 'INT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_region_details', @ColumnName = 'state2State', @DataType = 'INT', @IsNullable = 1;
GO
