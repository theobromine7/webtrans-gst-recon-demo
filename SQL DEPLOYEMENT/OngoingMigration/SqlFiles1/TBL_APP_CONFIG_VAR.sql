IF NOT EXISTS
(
    SELECT 1
    FROM sys.tables
    WHERE name = 'TBL_APP_CONFIG_VAR'
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

    CREATE TABLE [dbo].[TBL_APP_CONFIG_VAR](
	    [row_id] INT NOT NULL,
	    [var_name] VARCHAR(MAX) NULL,
	    [datatype] INT NULL,
	    [scope] INT NULL,
	    [var_type] INT NULL,
	    [def_value] VARCHAR(MAX) NULL,
	    [datatypes2app_elm] INT NULL,
	    [scope2app_elm] INT NULL,
	    [var_type2app_elm] INT NULL,
	    [remark] VARCHAR(MAX) NULL,
	    [createdate] DATETIME2(7) NULL,
	    [updatedate] DATETIME2(7) NULL,
	    [used_in_pgname] VARCHAR(MAX) NULL,

    CONSTRAINT [PK_tbl_app_config_var] PRIMARY KEY CLUSTERED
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

    ) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

    PRINT 'TBL_APP_CONFIG_VAR table created successfully.'

END
ELSE
BEGIN

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_APP_CONFIG_VAR',@ColumnName='var_name',@DataType='VARCHAR(MAX)',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_APP_CONFIG_VAR',@ColumnName='datatype',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_APP_CONFIG_VAR',@ColumnName='scope',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_APP_CONFIG_VAR',@ColumnName='var_type',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_APP_CONFIG_VAR',@ColumnName='def_value',@DataType='VARCHAR(MAX)',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_APP_CONFIG_VAR',@ColumnName='datatypes2app_elm',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_APP_CONFIG_VAR',@ColumnName='scope2app_elm',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_APP_CONFIG_VAR',@ColumnName='var_type2app_elm',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_APP_CONFIG_VAR',@ColumnName='remark',@DataType='VARCHAR(MAX)',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_APP_CONFIG_VAR',@ColumnName='createdate',@DataType='DATETIME2(7)',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_APP_CONFIG_VAR',@ColumnName='updatedate',@DataType='DATETIME2(7)',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_APP_CONFIG_VAR',@ColumnName='used_in_pgname',@DataType='VARCHAR(MAX)',@IsNullable=1;

    PRINT 'TBL_APP_CONFIG_VAR table already exists. Missing columns checked.'

END