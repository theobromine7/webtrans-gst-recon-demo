---------------------------------------------------------
-- STEP 1: CREATE TABLE IF NOT EXISTS
---------------------------------------------------------

IF NOT EXISTS
(
    SELECT 1
    FROM sys.tables
    WHERE name = 's_report_config'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

    CREATE TABLE [dbo].[s_report_config]
    (
        [row_id] INT NOT NULL,
        [report_id] VARCHAR(200) NOT NULL,
        [report_type] INT NOT NULL,
        [active] BIT NOT NULL,
        [title] VARCHAR(255) NOT NULL,
        [logical_sql_id] VARCHAR(200) NOT NULL,
        [pageload_method_name] VARCHAR(200) NOT NULL,
        [comments] VARCHAR(8000) NULL,
        [create_date] DATETIME2(7) NOT NULL,
        [modify_date] DATETIME2(7) NOT NULL,

        CONSTRAINT [PK_s_report_config] PRIMARY KEY CLUSTERED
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

    PRINT 's_report_config table created successfully.'

END
ELSE
BEGIN

    EXEC lgt_sp_AddColumnIfNotExists @TableName='s_report_config', @ColumnName='report_id', @DataType='VARCHAR(200)', @IsNullable=0;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='s_report_config', @ColumnName='report_type', @DataType='INT', @IsNullable=0;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='s_report_config', @ColumnName='active', @DataType='BIT', @IsNullable=0;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='s_report_config', @ColumnName='title', @DataType='VARCHAR(255)', @IsNullable=0;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='s_report_config', @ColumnName='logical_sql_id', @DataType='VARCHAR(200)', @IsNullable=0;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='s_report_config', @ColumnName='pageload_method_name', @DataType='VARCHAR(200)', @IsNullable=0;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='s_report_config', @ColumnName='comments', @DataType='VARCHAR(8000)', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='s_report_config', @ColumnName='create_date', @DataType='DATETIME2(7)', @IsNullable=0;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='s_report_config', @ColumnName='modify_date', @DataType='DATETIME2(7)', @IsNullable=0;

    PRINT 's_report_config table already exists. Missing columns checked.'

END
GO

---------------------------------------------------------
-- STEP 2: CREATE SEQUENCE
---------------------------------------------------------

IF NOT EXISTS
(
    SELECT 1
    FROM sys.sequences
    WHERE name = 'seq_report_config'
)
BEGIN

    EXEC rwf_sp_create_seq_for_table
        @sTableName = 's_report_config',
        @sSeqName   = 'seq_report_config';

    GRANT UPDATE ON OBJECT::seq_report_config TO PUBLIC;

END
GO

---------------------------------------------------------
-- STEP 3: ATTACH DEFAULT TO ROW_ID
---------------------------------------------------------

IF NOT EXISTS
(
    SELECT 1
    FROM sys.default_constraints dc
    INNER JOIN sys.columns c
        ON dc.parent_object_id = c.object_id
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.s_report_config')
      AND c.name = 'row_id'
)
BEGIN

    ALTER TABLE dbo.s_report_config
    ADD CONSTRAINT DF_s_report_config_rowid
    DEFAULT (NEXT VALUE FOR seq_report_config) FOR row_id;

END
GO

---------------------------------------------------------
-- STEP 4: RESEED SEQUENCE
---------------------------------------------------------

IF EXISTS (SELECT 1 FROM dbo.s_report_config)
BEGIN

    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id)
    FROM dbo.s_report_config;

    SET @sql =
        'ALTER SEQUENCE seq_report_config RESTART WITH '
        + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);

END
GO