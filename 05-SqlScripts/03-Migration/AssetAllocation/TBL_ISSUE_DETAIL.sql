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

GO  

---------------------------------------------------------
-- STEP 3: CREATE SEQUENCE (USED FOR AUTO-GENERATING ROW_ID VALUES)
---------------------------------------------------------

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_ISSUE_DETAIL'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_ISSUE_DETAIL', 
        @sSeqName   = 'seq_ISSUE_DETAIL';

    GRANT UPDATE ON OBJECT::seq_ISSUE_DETAIL TO PUBLIC;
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
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_ISSUE_DETAIL')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_ISSUE_DETAIL
    ADD CONSTRAINT DF_TBL_ISSUE_DETAIL_ROWID
    DEFAULT (NEXT VALUE FOR seq_ISSUE_DETAIL) FOR row_id;
END
GO


---------------------------------------------------------
-- STEP 5: RESEED SEQUENCE (SYNC SEQUENCE WITH MAX ROW_ID)
---------------------------------------------------------

IF EXISTS (SELECT 1 FROM dbo.TBL_ISSUE_DETAIL)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_ISSUE_DETAIL;

    SET @sql = 'ALTER SEQUENCE seq_ISSUE_DETAIL RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO