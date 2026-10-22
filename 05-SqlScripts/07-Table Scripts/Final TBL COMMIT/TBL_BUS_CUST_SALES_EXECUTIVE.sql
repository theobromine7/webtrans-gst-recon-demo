-- Sales Executive -- 
IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'tbl_bus_cust_sales_executive'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    CREATE TABLE [dbo].[tbl_bus_cust_sales_executive]
    (
        row_id INT  NOT NULL,
        employee_name VARCHAR(200) NULL,
        from_date DATETIME NULL,
        to_date DATETIME NULL,
        incentive float(53) NULL,
        createdate DATETIME DEFAULT GETDATE(),
        updateDate DATETIME NULL,
        createdBy INT NULL,
        updatedBy INT NULL,
        createdIP VARCHAR(50) NULL,
        updatedIP VARCHAR(50) NULL,
        salesexecutive2bus_cust INT NULL,
        party2employee_master INT NULL,
    );
END
Else
begin
EXEC lgt_sp_AddColumnIfNotExists 'tbl_bus_cust_sales_executive','employee_name','VARCHAR(200)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_bus_cust_sales_executive','from_date','datetime',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_bus_cust_sales_executive','to_date','datetime',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_bus_cust_sales_executive','incentive','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_bus_cust_sales_executive','createdate','datetime',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_bus_cust_sales_executive','updateDate','datetime',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_bus_cust_sales_executive','createdBy','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_bus_cust_sales_executive','updatedBy','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_bus_cust_sales_executive','salesexecutive2bus_cust','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_bus_cust_sales_executive','party2employee_master','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_bus_cust_sales_executive','createdIP','varchar(20)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_bus_cust_sales_executive','updatedIP','varchar(20)',1;
End
Go

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_salesexecutive'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'tbl_bus_cust_sales_executive', 
        @sSeqName   = 'seq_salesexecutive';

    GRANT UPDATE ON OBJECT::seq_salesexecutive TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.tbl_bus_cust_sales_executive')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.tbl_bus_cust_sales_executive
    ADD CONSTRAINT DF_tbl_bus_cust_sales_executive_ROWID
    DEFAULT (NEXT VALUE FOR seq_salesexecutive) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.tbl_bus_cust_sales_executive)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.tbl_bus_cust_sales_executive;

    SET @sql = 'ALTER SEQUENCE seq_salesexecutive RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO