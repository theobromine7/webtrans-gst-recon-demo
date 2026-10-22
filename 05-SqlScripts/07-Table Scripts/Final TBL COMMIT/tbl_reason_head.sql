IF NOT EXISTS 
(
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'tbl_reason_head'
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

    CREATE TABLE [dbo].[tbl_reason_head](
	    [row_id] INT NOT NULL,
	    [title] NVARCHAR(200) NULL,
	    [description] NVARCHAR(500) NULL,
	    [status] BIT NULL,

     CONSTRAINT [PK_tbl_reason_head] PRIMARY KEY CLUSTERED 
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

    PRINT 'tbl_reason_head table created successfully.'

END
ELSE
BEGIN

    EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_reason_head', @ColumnName='title', @DataType='NVARCHAR(200)', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_reason_head', @ColumnName='description', @DataType='NVARCHAR(500)', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_reason_head', @ColumnName='status', @DataType='BIT', @IsNullable=1;

    PRINT 'tbl_reason_head table already exists. Missing columns checked.'

END

GO

---------------------------------------------------------
-- STEP 3: CREATE SEQUENCE (USED FOR AUTO-GENERATING ROW_ID VALUES)
---------------------------------------------------------

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_reason_head'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'tbl_reason_head', 
        @sSeqName   = 'seq_reason_head';

    GRANT UPDATE ON OBJECT::seq_reason_head TO PUBLIC;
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
    WHERE dc.parent_object_id = OBJECT_ID('dbo.tbl_reason_head')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.tbl_reason_head
    ADD CONSTRAINT DF_tbl_reason_head_rowid
    DEFAULT (NEXT VALUE FOR seq_reason_head) FOR row_id;
END
GO


---------------------------------------------------------
-- STEP 5: RESEED SEQUENCE (SYNC SEQUENCE WITH MAX ROW_ID)
---------------------------------------------------------

IF EXISTS (SELECT 1 FROM dbo.tbl_reason_head)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.tbl_reason_head;

    SET @sql = 'ALTER SEQUENCE seq_reason_head RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO