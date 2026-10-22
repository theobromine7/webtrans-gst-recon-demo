IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'tbl_holiday'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    CREATE TABLE [dbo].[tbl_holiday]
    (
        ROW_ID INT NOT NULL,
        LOCATION REAL NULL,
        HOLIDAY NVARCHAR(200) NULL,
        DATE DATETIME NULL,    
        DAY NVARCHAR(50) NULL,  
        Name VARCHAR(200) NULL, 
        branch2branch INT NULL,
        party2bus_cust INT NULL,
    );
END
ELSE
BEGIN
EXEC lgt_sp_AddColumnIfNotExists 'tbl_holiday','LOCATION','REAL',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_holiday','HOLIDAY','NVARCHAR(200)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_holiday','DATE','DATETIME',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_holiday','DAY','NVARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_holiday','Name','varchar(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_holiday','branch2branch','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_holiday','party2bus_cust','int',1;
End
Go

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_holiday'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'tbl_holiday', 
        @sSeqName   = 'seq_holiday';

    GRANT UPDATE ON OBJECT::seq_holiday TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.tbl_holiday')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.tbl_holiday
    ADD CONSTRAINT DF_tbl_holiday_ROWID
    DEFAULT (NEXT VALUE FOR seq_holiday) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.tbl_holiday)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.tbl_holiday;

    SET @sql = 'ALTER SEQUENCE seq_holiday RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO