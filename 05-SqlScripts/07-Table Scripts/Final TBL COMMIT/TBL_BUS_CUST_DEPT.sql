-- Bus Cust --
IF NOT EXISTS (
    select 1 
    from sys.tables 
    WHERE name = 'tbl_bus_cust_dept'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    CREATE TABLE [dbo].[tbl_bus_cust_dept] (
        [row_id] INT NOT NULL,
        [party2bus_cust] INT NULL,
        [dept2bus_dept] INT NULL
    );
END
Else
begin
EXEC lgt_sp_AddColumnIfNotExists 'tbl_bus_cust_dept','party2bus_cust','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_bus_cust_dept','dept2bus_dept','int',1;
End
GO

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_bus_cust_dept'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'tbl_bus_cust_dept', 
        @sSeqName   = 'seq_bus_cust_dept';

    GRANT UPDATE ON OBJECT::seq_bus_cust_dept TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.tbl_bus_cust_dept')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.tbl_bus_cust_dept
    ADD CONSTRAINT DF_tbl_bus_cust_dept_ROWID
    DEFAULT (NEXT VALUE FOR seq_bus_cust_dept) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.tbl_bus_cust_dept)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.tbl_bus_cust_dept;

    SET @sql = 'ALTER SEQUENCE seq_bus_cust_dept RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO