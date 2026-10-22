-- Bus Customer Billing Cycle -- 
IF NOT EXISTS (
    select 1 
    from sys.tables 
    WHERE name = 'tbl_bus_cust_billing_cycle'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    CREATE TABLE tbl_bus_cust_billing_cycle (
        row_id INT NOT NULL,
		party2bus_cust Int Null,
        day_of_the_month INT NULL,
        remark varchar(50) NULL
    );
END
Else
Begin
EXEC lgt_sp_AddColumnIfNotExists 'tbl_bus_cust_billing_cycle','party2bus_cust','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_bus_cust_billing_cycle','day_of_the_month','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_bus_cust_billing_cycle','remark','varchar(50)',1;
End
GO

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_billing_cycle'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'tbl_bus_cust_billing_cycle', 
        @sSeqName   = 'seq_billing_cycle';

    GRANT UPDATE ON OBJECT::seq_billing_cycle TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.tbl_bus_cust_billing_cycle')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.tbl_bus_cust_billing_cycle
    ADD CONSTRAINT DF_tbl_bus_cust_billing_cycle_ROWID
    DEFAULT (NEXT VALUE FOR seq_billing_cycle) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.tbl_bus_cust_billing_cycle)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.tbl_bus_cust_billing_cycle;

    SET @sql = 'ALTER SEQUENCE seq_billing_cycle RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO