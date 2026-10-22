IF NOT EXISTS
(
    SELECT 1
    FROM sys.tables
    WHERE name = 'TBL_HSN_HEAD'
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

    CREATE TABLE [dbo].[TBL_HSN_HEAD](
	    [row_id] INT NOT NULL,
	    [hsn_no] VARCHAR(50) NULL,
	    [creat_date] DATETIME2(7) NULL,
	    [remarks] VARCHAR(200) NULL,
	    [cgst] FLOAT NULL,
	    [sgst] FLOAT NULL,
	    [igst] FLOAT NULL,
	    [ugst] FLOAT NULL,
	    [hsn_head2app_elm] INT NULL,
	    [isactive] BIT NULL,

    CONSTRAINT [PK_tbl_hsn_head] PRIMARY KEY CLUSTERED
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

    PRINT 'TBL_HSN_HEAD table created successfully.'

END
ELSE
BEGIN

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_HSN_HEAD',@ColumnName='hsn_no',@DataType='VARCHAR(50)',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_HSN_HEAD',@ColumnName='creat_date',@DataType='DATETIME2(7)',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_HSN_HEAD',@ColumnName='remarks',@DataType='VARCHAR(200)',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_HSN_HEAD',@ColumnName='cgst',@DataType='FLOAT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_HSN_HEAD',@ColumnName='sgst',@DataType='FLOAT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_HSN_HEAD',@ColumnName='igst',@DataType='FLOAT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_HSN_HEAD',@ColumnName='ugst',@DataType='FLOAT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_HSN_HEAD',@ColumnName='hsn_head2app_elm',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_HSN_HEAD',@ColumnName='isactive',@DataType='BIT',@IsNullable=1;

    PRINT 'TBL_HSN_HEAD table already exists. Missing columns checked.'

END








