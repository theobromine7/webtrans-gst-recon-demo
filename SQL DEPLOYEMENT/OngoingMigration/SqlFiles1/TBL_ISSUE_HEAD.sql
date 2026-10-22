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

    PRINT 'TBL_ISSUE_HEAD table already exists. Missing columns checked.'

END