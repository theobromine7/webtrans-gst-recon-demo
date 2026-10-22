IF NOT EXISTS 
(
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_MAINGROUP'
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

    CREATE TABLE [dbo].[TBL_MAINGROUP](
	    [row_id] INT NOT NULL,
	    [groupname] VARCHAR(100) NULL,
	    [pnature] VARCHAR(2) NULL,
	    [posted] INT NULL,
	    [maingroup2maingrp] INT NULL,
	    [maingroup2bus_acc] INT NULL,
	    [isedit] INT NULL,
	    [grp_ref] VARCHAR(50) NULL,

     CONSTRAINT [PK_tbl_maingroup] PRIMARY KEY CLUSTERED 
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

    PRINT 'TBL_MAINGROUP table created successfully.'

END
ELSE
BEGIN

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_MAINGROUP',@ColumnName='groupname',@DataType='VARCHAR(100)',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_MAINGROUP',@ColumnName='pnature',@DataType='VARCHAR(2)',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_MAINGROUP',@ColumnName='posted',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_MAINGROUP',@ColumnName='maingroup2maingrp',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_MAINGROUP',@ColumnName='maingroup2bus_acc',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_MAINGROUP',@ColumnName='isedit',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_MAINGROUP',@ColumnName='grp_ref',@DataType='VARCHAR(50)',@IsNullable=1;

    PRINT 'TBL_MAINGROUP table already exists. Missing columns checked.'

END