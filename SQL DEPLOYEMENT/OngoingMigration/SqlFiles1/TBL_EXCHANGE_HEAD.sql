IF NOT EXISTS 
(
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_EXCHANGE_HEAD'
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

    CREATE TABLE [dbo].[TBL_EXCHANGE_HEAD](
	    [row_id] INT NOT NULL,
	    [exchange_no] VARCHAR(50) NULL,
	    [ex_created_date] DATETIME2(7) NULL,
	    [exchanged_qty] FLOAT NULL,
	    [frm_km] VARCHAR(10) NULL,
	    [to_km] VARCHAR(10) NULL,
	    [remarks] VARCHAR(200) NULL,
	    [exchange_head2item_master] INT NULL,
	    [exchange_headfrm2vehicle_master] INT NULL,
	    [exchange_headfrm2branch] INT NULL,
	    [exchange_headfrm2contact] INT NULL,
	    [exchange_headto2vehicle_master] INT NULL,
	    [exchange_headto2branch] INT NULL,
	    [exchange_headto2contact] INT NULL,
	    [exchange_head2issue_details] INT NULL,
	    [exchange_head2inventory] INT NULL,
	    [assigneeType] INT NULL,
	    [assignee] INT NULL,
	    [inventoryAssigneeType] INT NULL,
	    [inventoryAssignee] INT NULL,
	    [inventorySerial_no] INT NULL,
	    [createdBy] INT NULL,
	    [updatedBy] INT NULL,
	    [createdIp] VARCHAR(20) NULL,
	    [updatedIp] VARCHAR(20) NULL,
	    [updatedDate] DATETIME NULL,

     CONSTRAINT [PK_tbl_exchange_head] PRIMARY KEY CLUSTERED 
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

    PRINT 'TBL_EXCHANGE_HEAD table created successfully.'

END
ELSE
BEGIN

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_EXCHANGE_HEAD', @ColumnName='exchange_no', @DataType='VARCHAR(50)', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_EXCHANGE_HEAD', @ColumnName='ex_created_date', @DataType='DATETIME2(7)', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_EXCHANGE_HEAD', @ColumnName='exchanged_qty', @DataType='FLOAT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_EXCHANGE_HEAD', @ColumnName='frm_km', @DataType='VARCHAR(10)', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_EXCHANGE_HEAD', @ColumnName='to_km', @DataType='VARCHAR(10)', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_EXCHANGE_HEAD', @ColumnName='remarks', @DataType='VARCHAR(200)', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_EXCHANGE_HEAD', @ColumnName='exchange_head2item_master', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_EXCHANGE_HEAD', @ColumnName='exchange_headfrm2vehicle_master', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_EXCHANGE_HEAD', @ColumnName='exchange_headfrm2branch', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_EXCHANGE_HEAD', @ColumnName='exchange_headfrm2contact', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_EXCHANGE_HEAD', @ColumnName='exchange_headto2vehicle_master', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_EXCHANGE_HEAD', @ColumnName='exchange_headto2branch', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_EXCHANGE_HEAD', @ColumnName='exchange_headto2contact', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_EXCHANGE_HEAD', @ColumnName='exchange_head2issue_details', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_EXCHANGE_HEAD', @ColumnName='exchange_head2inventory', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_EXCHANGE_HEAD', @ColumnName='assigneeType', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_EXCHANGE_HEAD', @ColumnName='assignee', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_EXCHANGE_HEAD', @ColumnName='inventoryAssigneeType', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_EXCHANGE_HEAD', @ColumnName='inventoryAssignee', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_EXCHANGE_HEAD', @ColumnName='inventorySerial_no', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_EXCHANGE_HEAD', @ColumnName='createdBy', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_EXCHANGE_HEAD', @ColumnName='updatedBy', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_EXCHANGE_HEAD', @ColumnName='createdIp', @DataType='VARCHAR(20)', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_EXCHANGE_HEAD', @ColumnName='updatedIp', @DataType='VARCHAR(20)', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_EXCHANGE_HEAD', @ColumnName='updatedDate', @DataType='DATETIME', @IsNullable=1;

    PRINT 'TBL_EXCHANGE_HEAD table already exists. Missing columns checked.'

END