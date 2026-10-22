IF NOT EXISTS 
(
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_MATHADICNTRHEAD'
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

    CREATE TABLE [dbo].[TBL_MATHADICNTRHEAD](
	    [row_id] INT NOT NULL,
	    [create_date] DATETIME2(7) NULL,
	    [mathadidelbranch2branch] INT NULL,

     CONSTRAINT [PK_tbl_mathadicntrhead] PRIMARY KEY CLUSTERED 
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

    PRINT 'TBL_MATHADICNTRHEAD table created successfully.'

END
ELSE
BEGIN

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_MATHADICNTRHEAD',@ColumnName='create_date',@DataType='DATETIME2(7)',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_MATHADICNTRHEAD',@ColumnName='mathadidelbranch2branch',@DataType='INT',@IsNullable=1;

    PRINT 'TBL_MATHADICNTRHEAD table already exists. Missing columns checked.'

END

GO 

---------------------------------------------------------
-- STEP 3: CREATE SEQUENCE (USED FOR AUTO-GENERATING ROW_ID VALUES)
---------------------------------------------------------

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_MATHADICNTRHEAD'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_MATHADICNTRHEAD', 
        @sSeqName   = 'seq_MATHADICNTRHEAD';

    GRANT UPDATE ON OBJECT::seq_MATHADICNTRHEAD TO PUBLIC;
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
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_MATHADICNTRHEAD')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_MATHADICNTRHEAD
    ADD CONSTRAINT DF_TBL_MATHADICNTRHEAD_ROWID
    DEFAULT (NEXT VALUE FOR seq_MATHADICNTRHEAD) FOR row_id;
END
GO


---------------------------------------------------------
-- STEP 5: RESEED SEQUENCE (SYNC SEQUENCE WITH MAX ROW_ID)
---------------------------------------------------------

IF EXISTS (SELECT 1 FROM dbo.TBL_MATHADICNTRHEAD)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_MATHADICNTRHEAD;

    SET @sql = 'ALTER SEQUENCE seq_MATHADICNTRHEAD RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO




