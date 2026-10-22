
IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'tbl_city_zone_head'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
create table tbl_city_zone_head (
row_id int,
Title varchar(200),
customer2bus_cust int,
create_date datetime,
modify_date datetime,
create_user varchar(50),
modify_user varchar(50)

)
  PRINT 'Table tbl_city_zone_head created successfully.';
end
begin 
PRINT 'Table tbl_city_zone_head already exists.';
end
go

EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_city_zone_head', @ColumnName = 'Title', @DataType = 'VARCHAR(200)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_city_zone_head', @ColumnName = 'customer2bus_cust', @DataType = 'INT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_city_zone_head', @ColumnName = 'create_date', @DataType = 'DATETIME', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_city_zone_head', @ColumnName = 'modify_date', @DataType = 'DATETIME', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_city_zone_head', @ColumnName = 'create_user', @DataType = 'VARCHAR(50)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_city_zone_head', @ColumnName = 'modify_user', @DataType = 'VARCHAR(50)', @IsNullable = 1;

IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'tbl_city_zone_details'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
create table tbl_city_zone_details (
row_id int,
city_zone2city_zone_head int,
city2city int
)
  PRINT 'Table tbl_city_zone_details created successfully.';
end
begin 
PRINT 'Table tbl_city_zone_details already exists.';
end
GO
-- tbl_city_zone_head columns


-- tbl_city_zone_details columns

EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_city_zone_details', @ColumnName = 'city_zone2city_zone_head', @DataType = 'INT', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_city_zone_details', @ColumnName = 'city2city', @DataType = 'INT', @IsNullable = 1;

go