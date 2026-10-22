

IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'tbl_region_head'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
create table tbl_region_head (
row_id int,
Title varchar(200),
customer2bus_cust int,
create_date datetime,
modify_date datetime,
create_user varchar(50),
modify_user varchar(50)

)
  PRINT 'Table tbl_region_head created successfully.';
end
begin 
PRINT 'Table tbl_region_head already exists.';
end
GO
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_region_head', @ColumnName = 'Title', @DataType = 'VARCHAR(200)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_region_head', @ColumnName = 'customer2bus_cust', @DataType = 'INT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_region_head', @ColumnName = 'create_date', @DataType = 'DATETIME', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_region_head', @ColumnName = 'modify_date', @DataType = 'DATETIME', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_region_head', @ColumnName = 'create_user', @DataType = 'VARCHAR(50)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_region_head', @ColumnName = 'modify_user', @DataType = 'VARCHAR(50)', @IsNullable = 1;
GO