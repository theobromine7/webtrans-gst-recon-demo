IF NOT EXISTS 
(
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'tbl_route_file_gdm_master'
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

    CREATE TABLE [dbo].[tbl_route_file_gdm_master](
	    [row_id] INT NOT NULL,
	    [route_file_master_id] INT NULL,
	    [gdm_from_branch_id] INT NULL,
	    [gdm_to_branch_id] INT NULL
    ) ON [PRIMARY]

    PRINT 'tbl_route_file_gdm_master table created successfully.'

END
ELSE
BEGIN

    EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_route_file_gdm_master', @ColumnName='route_file_master_id', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_route_file_gdm_master', @ColumnName='gdm_from_branch_id', @DataType='INT', @IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_route_file_gdm_master', @ColumnName='gdm_to_branch_id', @DataType='INT', @IsNullable=1;

    PRINT 'tbl_route_file_gdm_master table already exists. Missing columns checked.'

END