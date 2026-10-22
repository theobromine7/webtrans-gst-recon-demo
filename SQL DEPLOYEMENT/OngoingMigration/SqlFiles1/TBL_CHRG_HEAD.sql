IF NOT EXISTS
(
    SELECT 1
    FROM sys.tables
    WHERE name = 'TBL_CHRG_HEAD'
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

    CREATE TABLE [dbo].[TBL_CHRG_HEAD](
	    [row_id] INT NOT NULL,
	    [title] VARCHAR(50) NULL,
	    [chrg_code] VARCHAR(51) NULL,
	    [income_ledger] VARCHAR(50) NULL,
	    [expens_ledger] VARCHAR(50) NULL,
	    [chrg_income2ledger] INT NULL,
	    [chrg_expenses2ledger] INT NULL,
	    [chrg_diff_active] INT NULL,
	    [IsDedChrg] BIT NULL,

    CONSTRAINT [PK_tbl_chrg_head] PRIMARY KEY CLUSTERED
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

    PRINT 'TBL_CHRG_HEAD table created successfully.'

END
ELSE
BEGIN

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_CHRG_HEAD',@ColumnName='title',@DataType='VARCHAR(50)',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_CHRG_HEAD',@ColumnName='chrg_code',@DataType='VARCHAR(51)',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_CHRG_HEAD',@ColumnName='income_ledger',@DataType='VARCHAR(50)',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_CHRG_HEAD',@ColumnName='expens_ledger',@DataType='VARCHAR(50)',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_CHRG_HEAD',@ColumnName='chrg_income2ledger',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_CHRG_HEAD',@ColumnName='chrg_expenses2ledger',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_CHRG_HEAD',@ColumnName='chrg_diff_active',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_CHRG_HEAD',@ColumnName='IsDedChrg',@DataType='BIT',@IsNullable=1;

    PRINT 'TBL_CHRG_HEAD table already exists. Missing columns checked.'

END