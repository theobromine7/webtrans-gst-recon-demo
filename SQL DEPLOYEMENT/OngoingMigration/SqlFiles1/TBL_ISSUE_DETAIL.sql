IF NOT EXISTS 
(
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_ISSUE_DETAIL'
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

    CREATE TABLE [dbo].[TBL_ISSUE_DETAIL](
	    [row_id] INT NOT NULL,
	    [category] VARCHAR(500) NULL,
	    [item_name] VARCHAR(500) NULL,
	    [unit] FLOAT NULL,
	    [qty] FLOAT NULL,
	    [issue_det2issue_head] INT NULL,
	    [issue_det2item_master] INT NULL,
	    [iisue_det2challen_head] INT NULL,
	    [iissue_det2category_head] INT NULL,
	    [issue_start] FLOAT NULL,
	    [issu_end] FLOAT NULL,
	    [km] FLOAT NULL,
	    [amount] FLOAT NULL,
	    [issue_det2issue_vehiclemaster] INT NULL,
	    [issue_det2issue_contact] INT NULL,
	    [issue_det2issue_branch] INT NULL,
	    [issue_det2stock_detail] INT NULL,
	    [issue_det2cost_centers] INT NULL,
	    [assigneeType] INT NULL,
	    [assignee] INT NULL,
	    [serialNo] VARCHAR(50) NULL,
	    [assignTo] INT NULL,

     CONSTRAINT [PK_tbl_issue_detail] PRIMARY KEY CLUSTERED 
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

    PRINT 'TBL_ISSUE_DETAIL table created successfully.'

END
ELSE
BEGIN

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_ISSUE_DETAIL', @ColumnName='category', @DataType='VARCHAR(500)', @IsNullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_ISSUE_DETAIL', @ColumnName='item_name', @DataType='VARCHAR(500)', @IsNullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_ISSUE_DETAIL', @ColumnName='unit', @DataType='FLOAT', @IsNullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_ISSUE_DETAIL', @ColumnName='qty', @DataType='FLOAT', @IsNullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_ISSUE_DETAIL', @ColumnName='issue_det2issue_head', @DataType='INT', @IsNullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_ISSUE_DETAIL', @ColumnName='issue_det2item_master', @DataType='INT', @IsNullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_ISSUE_DETAIL', @ColumnName='iisue_det2challen_head', @DataType='INT', @IsNullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_ISSUE_DETAIL', @ColumnName='iissue_det2category_head', @DataType='INT', @IsNullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_ISSUE_DETAIL', @ColumnName='issue_start', @DataType='FLOAT', @IsNullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_ISSUE_DETAIL', @ColumnName='issu_end', @DataType='FLOAT', @IsNullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_ISSUE_DETAIL', @ColumnName='km', @DataType='FLOAT', @IsNullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_ISSUE_DETAIL', @ColumnName='amount', @DataType='FLOAT', @IsNullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_ISSUE_DETAIL', @ColumnName='issue_det2issue_vehiclemaster', @DataType='INT', @IsNullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_ISSUE_DETAIL', @ColumnName='issue_det2issue_contact', @DataType='INT', @IsNullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_ISSUE_DETAIL', @ColumnName='issue_det2issue_branch', @DataType='INT', @IsNullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_ISSUE_DETAIL', @ColumnName='issue_det2stock_detail', @DataType='INT', @IsNullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_ISSUE_DETAIL', @ColumnName='issue_det2cost_centers', @DataType='INT', @IsNullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_ISSUE_DETAIL', @ColumnName='assigneeType', @DataType='INT', @IsNullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_ISSUE_DETAIL', @ColumnName='assignee', @DataType='INT', @IsNullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_ISSUE_DETAIL', @ColumnName='serialNo', @DataType='VARCHAR(50)', @IsNullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_ISSUE_DETAIL', @ColumnName='assignTo', @DataType='INT', @IsNullable=1;

    PRINT 'TBL_ISSUE_DETAIL table already exists. Missing columns checked.'

END