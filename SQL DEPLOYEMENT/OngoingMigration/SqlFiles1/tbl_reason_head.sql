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