IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'tbl_city' 
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE dbo.tbl_city
(
    row_id INT NOT NULL,
    city_name VARCHAR(50) NULL,
    reserv1 VARCHAR(50) NULL,
    reserv2 VARCHAR(50) NULL,
    reserv3 VARCHAR(50) NULL,
    city2district INT NULL,
    city2region INT NULL,
    city2state INT NULL,
    city2country INT NULL
)
END
ELSE
BEGIN
EXEC lgt_sp_AddColumnIfNotExists 'dbo.tbl_city','city_name','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'dbo.tbl_city','reserv1','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'dbo.tbl_city','reserv2','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'dbo.tbl_city','reserv3','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'dbo.tbl_city','city2district','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'dbo.tbl_city','city2region','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'dbo.tbl_city','city2state','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'dbo.tbl_city','city2country','INT',1;
End
Go

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_TBL_CITY'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_CITY', 
        @sSeqName   = 'seq_TBL_CITY';

    GRANT UPDATE ON OBJECT::seq_TBL_CITY TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_CITY')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_CITY
    ADD CONSTRAINT DF_TBL_CITY_ROWID
    DEFAULT (NEXT VALUE FOR seq_TBL_CITY) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.TBL_CITY)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_CITY;

    SET @sql = 'ALTER SEQUENCE seq_TBL_CITY RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO