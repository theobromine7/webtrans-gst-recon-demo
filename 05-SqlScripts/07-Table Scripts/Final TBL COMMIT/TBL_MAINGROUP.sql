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

GO 

---------------------------------------------------------
-- STEP 3: CREATE SEQUENCE (USED FOR AUTO-GENERATING ROW_ID VALUES)
---------------------------------------------------------

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_maingroup'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'tbl_maingroup', 
        @sSeqName   = 'seq_maingroup';

    GRANT UPDATE ON OBJECT::seq_maingroup TO PUBLIC;
END
GO


---------------------------------------------------------
-- STEP 4: ATTACH DEFAULT (LINK SEQUENCE TO ROW_ID COLUMN)
---------------------------------------------------------

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.tbl_maingroup')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.tbl_maingroup
    ADD CONSTRAINT DF_tbl_maingroup_row_id
    DEFAULT (NEXT VALUE FOR seq_maingroup) FOR row_id;
END
GO


---------------------------------------------------------
-- STEP 5: RESEED SEQUENCE (SYNC SEQUENCE WITH MAX ROW_ID)
---------------------------------------------------------

IF EXISTS (SELECT 1 FROM dbo.tbl_maingroup)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.tbl_maingroup;

    SET @sql = 'ALTER SEQUENCE seq_maingroup RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO