IF NOT EXISTS 
(
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'tbl_route_file_detail'
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

    CREATE TABLE [dbo].[tbl_route_file_detail](
	    [row_id] INT NOT NULL,
	    [route_file_master_id] INT NULL,
	    [route_file_gdm_master_id] INT NULL,
	    [to_allowed_station_branch_id] INT NULL,
	    [create_date] DATETIME NULL,
	    [created_by] INT NULL,

     CONSTRAINT [PK_tbl_route_file_detail] PRIMARY KEY CLUSTERED 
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

    PRINT 'tbl_route_file_detail table created successfully.'

END
ELSE
BEGIN

    EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_route_file_detail', @ColumnName='route_file_master_id', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_route_file_detail', @ColumnName='route_file_gdm_master_id', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_route_file_detail', @ColumnName='to_allowed_station_branch_id', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_route_file_detail', @ColumnName='create_date', @DataType='DATETIME', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_route_file_detail', @ColumnName='created_by', @DataType='INT', @IsNullable=1;

    PRINT 'tbl_route_file_detail table already exists. Missing columns checked.'

END