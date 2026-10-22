IF NOT EXISTS (
    select 1 
    from sys.tables 
    WHERE name = 'TBL_MULTI_ADDRESS'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    CREATE TABLE tbl_bus_cust
(
row_id int Not Null,
line1 varchar(500) Null,
line2 varchar(500) Null,
pincode varchar(30),
address2state int Null,
address2country int Null, 
address2area int Null,
address2district int Null,
updatedate datetime2 Null,
active varchar(100) Null,
address2bus_cust int Null,
createdate datetime2 Null,
UserRowid int Null,
loginBranchRowid int Null,
AddrBranchRowid int Null,
new_master_row_id bigint Null,
IS_SEZ_ALLOWED bit Null,
CUST_DIVISION varchar(500) Null,
GST_NO varchar(50)
);
END
Else
begin
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_MULTI_ADDRESS',@ColumnName='line1',@DataType = 'varchar(500)',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_MULTI_ADDRESS',@ColumnName='line2',@DataType = 'varchar(500)',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_MULTI_ADDRESS',@ColumnName='pincode',@DataType = 'varchar(30)',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_MULTI_ADDRESS',@ColumnName='address2state',@DataType = 'int',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_MULTI_ADDRESS',@ColumnName='address2country',@DataType = 'int',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_MULTI_ADDRESS',@ColumnName='address2area',@DataType = 'int',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_MULTI_ADDRESS',@ColumnName='address2district',@DataType = 'int',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_MULTI_ADDRESS',@ColumnName='updatedate',@DataType = 'datetime2',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_MULTI_ADDRESS',@ColumnName='active',@DataType = 'varchar(30)',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_MULTI_ADDRESS',@ColumnName='address2bus_cust',@DataType = 'int',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_MULTI_ADDRESS',@ColumnName='createdate',@DataType = 'datetime2',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_MULTI_ADDRESS',@ColumnName='UserRowid',@DataType = 'int',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_MULTI_ADDRESS',@ColumnName='loginBranchRowid',@DataType = 'int',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_MULTI_ADDRESS',@ColumnName='AddrBranchRowid',@DataType = 'int',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_MULTI_ADDRESS',@ColumnName='new_master_row_id',@DataType = 'bigint',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_MULTI_ADDRESS',@ColumnName='IS_SEZ_ALLOWED',@DataType = 'bit',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_MULTI_ADDRESS',@ColumnName='CUST_DIVISION',@DataType = 'varchar(500)',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_MULTI_ADDRESS',@ColumnName='GST_NO',@DataType = 'varchar(50)',@isnullable = 1;
End
GO

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_MULTI_ADDRESS'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_MULTI_ADDRESS', 
        @sSeqName   = 'seq_MULTI_ADDRESS';

    GRANT UPDATE ON OBJECT::seq_MULTI_ADDRESS TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_MULTI_ADDRESS')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_MULTI_ADDRESS
    ADD CONSTRAINT DF_TBL_MULTI_ADDRESS_ROWID
    DEFAULT (NEXT VALUE FOR seq_MULTI_ADDRESS) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.TBL_MULTI_ADDRESS)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_MULTI_ADDRESS;

    SET @sql = 'ALTER SEQUENCE seq_bus_cust RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO