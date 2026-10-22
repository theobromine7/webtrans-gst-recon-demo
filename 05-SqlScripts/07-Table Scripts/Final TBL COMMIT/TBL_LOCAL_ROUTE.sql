IF NOT EXISTS
(
    SELECT 1
    FROM sys.tables
    WHERE name = 'TBL_LOCAL_ROUTE'
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

    CREATE TABLE [dbo].[TBL_LOCAL_ROUTE]
    (
        [row_id] INT NOT NULL,
		[local_route_name] VARCHAR(500) NULL,
        [branch2branch] INT NULL,
       

        CONSTRAINT [PK_tbl_local_route] PRIMARY KEY CLUSTERED
        (
            row_id ASC
        )
        WITH
        (
            PAD_INDEX = OFF,
            STATISTICS_NORECOMPUTE = OFF,
            IGNORE_DUP_KEY = OFF,
            ALLOW_ROW_LOCKS = ON,
            ALLOW_PAGE_LOCKS = ON,
            FILLFACTOR = 90
        )
    ) ON [PRIMARY]

    PRINT 'TBL_LOCAL_ROUTE table created successfully.'

END
ELSE
BEGIN

    EXEC lgt_sp_AddColumnIfNotExists
        @TableName='TBL_LOCAL_ROUTE',
        @ColumnName='branch2branch',
        @DataType='INT',
        @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists
        @TableName='TBL_LOCAL_ROUTE',
        @ColumnName='local_route',
        @DataType='VARCHAR(500)',
        @IsNullable=1;

    PRINT 'TBL_LOCAL_ROUTE table already exists. Missing columns checked.'

END
GO

---------------------------------------------------------
-- STEP 3: CREATE SEQUENCE
---------------------------------------------------------

IF NOT EXISTS
(
    SELECT 1
    FROM sys.sequences
    WHERE name = 'seq_LOCAL_ROUTE'
)
BEGIN

    EXEC rwf_sp_create_seq_for_table
        @sTableName = 'TBL_LOCAL_ROUTE',
        @sSeqName   = 'seq_LOCAL_ROUTE';

    GRANT UPDATE ON OBJECT::seq_LOCAL_ROUTE TO PUBLIC;

END
GO

---------------------------------------------------------
-- STEP 4: ATTACH DEFAULT
---------------------------------------------------------

IF NOT EXISTS
(
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c
        ON dc.parent_object_id = c.object_id
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_LOCAL_ROUTE')
      AND c.name = 'row_id'
)
BEGIN

    ALTER TABLE dbo.TBL_LOCAL_ROUTE
    ADD CONSTRAINT DF_TBL_LOCAL_ROUTE_ROWID
    DEFAULT (NEXT VALUE FOR seq_LOCAL_ROUTE) FOR row_id;

END
GO

---------------------------------------------------------
-- STEP 5: RESEED SEQUENCE
---------------------------------------------------------

IF EXISTS (SELECT 1 FROM dbo.TBL_LOCAL_ROUTE)
BEGIN

    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id)
    FROM dbo.TBL_LOCAL_ROUTE;

    SET @sql =
        'ALTER SEQUENCE seq_LOCAL_ROUTE RESTART WITH '
        + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);

END
GO