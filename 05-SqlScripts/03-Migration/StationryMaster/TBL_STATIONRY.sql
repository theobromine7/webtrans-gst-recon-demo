IF NOT EXISTS 
(
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_STATIONRY'
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

    CREATE TABLE [dbo].[TBL_STATIONRY](
	    [row_id] INT NOT NULL,
	    [statnry2branch] INT NULL,
	    [numbering_scheme2app_elm] INT NULL,
	    [statnry2doc_type] INT NULL,
	    [statnry_alfa_code] NVARCHAR(50) NULL,
	    [start_number] INT NULL,
	    [end_number] INT NULL,
	    [current_number] INT NULL,
	    [effective_date] DATETIME NULL,
	    [statnry2bus_cust] INT NULL,

    CONSTRAINT [PK_tbl_stationry] PRIMARY KEY CLUSTERED 
    (
	    row_id ASC
    )
    WITH 
    (
	    PAD_INDEX = OFF,
	    STATISTICS_NORECOMPUTE = OFF,
	    IGNORE_DUP_KEY = OFF,
	    ALLOW_ROW_LOCKS = ON,
	    ALLOW_PAGE_LOCKS = ON
    )

    ) ON [PRIMARY]

    PRINT 'TBL_STATIONRY table created successfully.'

END
ELSE
BEGIN

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_STATIONRY', @ColumnName='statnry2branch', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_STATIONRY', @ColumnName='numbering_scheme2app_elm', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_STATIONRY', @ColumnName='statnry2doc_type', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_STATIONRY', @ColumnName='statnry_alfa_code', @DataType='NVARCHAR(50)', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_STATIONRY', @ColumnName='start_number', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_STATIONRY', @ColumnName='end_number', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_STATIONRY', @ColumnName='current_number', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_STATIONRY', @ColumnName='effective_date', @DataType='DATETIME', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_STATIONRY', @ColumnName='statnry2bus_cust', @DataType='INT', @IsNullable=1;

    PRINT 'TBL_STATIONRY table already exists. Missing columns checked.'

END

GO

---------------------------------------------------------
-- STEP 3: CREATE SEQUENCE (USED FOR AUTO-GENERATING ROW_ID VALUES)
---------------------------------------------------------

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_STATIONRY'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_STATIONRY', 
        @sSeqName   = 'seq_STATIONRY';

    GRANT UPDATE ON OBJECT::seq_STATIONRY TO PUBLIC;
END
GO


---------------------------------------------------------
-- STEP 4: ATTACH DEFAULT (LINK SEQUENCE TO ROW_ID COLUMN)
---------------------------------------------------------

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_STATIONRY')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_STATIONRY
    ADD CONSTRAINT DF_TBL_STATIONRY_ROWID
    DEFAULT (NEXT VALUE FOR seq_STATIONRY) FOR row_id;
END
GO


---------------------------------------------------------
-- STEP 5: RESEED SEQUENCE (SYNC SEQUENCE WITH MAX ROW_ID)
---------------------------------------------------------

IF EXISTS (SELECT 1 FROM dbo.TBL_STATIONRY)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_STATIONRY;

    SET @sql = 'ALTER SEQUENCE seq_STATIONRY RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO