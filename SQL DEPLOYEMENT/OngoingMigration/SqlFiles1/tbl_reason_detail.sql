IF NOT EXISTS 
(
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'tbl_reason_detail'
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

    CREATE TABLE [dbo].[tbl_reason_detail](
	    [row_id] INT NOT NULL,
	    [reason] NVARCHAR(500) NULL,
	    [reason2reason_head] INT NULL,
	    [status] BIT NULL,

     CONSTRAINT [PK_tbl_reason_detail] PRIMARY KEY CLUSTERED 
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

    PRINT 'tbl_reason_detail table created successfully.'

END
ELSE
BEGIN

    EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_reason_detail', @ColumnName='reason', @DataType='NVARCHAR(500)', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_reason_detail', @ColumnName='reason2reason_head', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_reason_detail', @ColumnName='status', @DataType='BIT', @IsNullable=1;

    PRINT 'tbl_reason_detail table already exists. Missing columns checked.'

END