IF NOT EXISTS 
(
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_ISSUE_HEAD'
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

    CREATE TABLE [dbo].[TBL_ISSUE_HEAD](
	    [row_id] INT NOT NULL,
	    [issue_no] VARCHAR(50) NULL,
	    [issue_dt] DATETIME2(7) NULL,
	    [issue_2branch] INT NULL,
	    [issue_2contact] INT NULL,
	    [issue_created2branch] INT NULL,
	    [CreatedBy] INT NULL,
	    [assigneeType] INT NULL,
	    [assignTo] INT NULL,
	    [assignee] INT NULL,

     CONSTRAINT [PK_tbl_issue_head] PRIMARY KEY CLUSTERED 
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

    PRINT 'TBL_ISSUE_HEAD table created successfully.'

END
ELSE
BEGIN

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_ISSUE_HEAD', @ColumnName='issue_no', @DataType='VARCHAR(50)', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_ISSUE_HEAD', @ColumnName='issue_dt', @DataType='DATETIME2(7)', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_ISSUE_HEAD', @ColumnName='issue_2branch', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_ISSUE_HEAD', @ColumnName='issue_2contact', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_ISSUE_HEAD', @ColumnName='issue_created2branch', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_ISSUE_HEAD', @ColumnName='CreatedBy', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_ISSUE_HEAD', @ColumnName='assigneeType', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_ISSUE_HEAD', @ColumnName='assignTo', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_ISSUE_HEAD', @ColumnName='assignee', @DataType='INT', @IsNullable=1;

	EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_ISSUE_HEAD', @ColumnName='remark', @DataType='varchar(50)', @IsNullable=1;




    PRINT 'TBL_ISSUE_HEAD table already exists. Missing columns checked.'

END

GO  

---------------------------------------------------------
-- STEP 3: CREATE SEQUENCE (USED FOR AUTO-GENERATING ROW_ID VALUES)
---------------------------------------------------------

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_ISSUE_HEAD'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'tbl_ISSUE_HEAD', 
        @sSeqName   = 'seq_ISSUE_HEAD';

    GRANT UPDATE ON OBJECT::seq_ISSUE_HEAD TO PUBLIC;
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
    WHERE dc.parent_object_id = OBJECT_ID('dbo.tbl_ISSUE_HEAD')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.tbl_ISSUE_HEAD
    ADD CONSTRAINT DF_tbl_ISSUE_HEAD_ROWID
    DEFAULT (NEXT VALUE FOR seq_ISSUE_HEAD) FOR row_id;
END
GO


---------------------------------------------------------
-- STEP 5: RESEED SEQUENCE (SYNC SEQUENCE WITH MAX ROW_ID)
---------------------------------------------------------

IF EXISTS (SELECT 1 FROM dbo.tbl_ISSUE_HEAD)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.tbl_ISSUE_HEAD;

    SET @sql = 'ALTER SEQUENCE seq_ISSUE_HEAD RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO