IF NOT EXISTS 
(
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_STATIONRY'
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

    CREATE TABLE [dbo].[TBL_STATIONRY](
	    [row_id] INT NOT NULL,
	    [statnry2branch] INT NULL,
	    [numbering_scheme2app_elm] INT NULL,
	    [statnry2doc_type] INT NULL,
	    [statnry_alfa_code] NVARCHAR(50) NULL,
	    [start_number] INT NULL,
	    [end_number] INT NULL,
	    [current_number] INT NULL,
	    [effective_date] DATETIME NULL,
	    [statnry2bus_cust] INT NULL,

    CONSTRAINT [PK_tbl_stationry] PRIMARY KEY CLUSTERED 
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

    PRINT 'TBL_STATIONRY table created successfully.'

END
ELSE
BEGIN

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_STATIONRY', @ColumnName='statnry2branch', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_STATIONRY', @ColumnName='numbering_scheme2app_elm', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_STATIONRY', @ColumnName='statnry2doc_type', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_STATIONRY', @ColumnName='statnry_alfa_code', @DataType='NVARCHAR(50)', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_STATIONRY', @ColumnName='start_number', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_STATIONRY', @ColumnName='end_number', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_STATIONRY', @ColumnName='current_number', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_STATIONRY', @ColumnName='effective_date', @DataType='DATETIME', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_STATIONRY', @ColumnName='statnry2bus_cust', @DataType='INT', @IsNullable=1;

    PRINT 'TBL_STATIONRY table already exists. Missing columns checked.'

END