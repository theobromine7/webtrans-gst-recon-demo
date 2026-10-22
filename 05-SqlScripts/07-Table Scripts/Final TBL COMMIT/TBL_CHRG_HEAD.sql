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

GO 

---------------------------------------------------------
-- STEP 3: CREATE SEQUENCE (USED FOR AUTO-GENERATING ROW_ID VALUES)
---------------------------------------------------------

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_CHRG_HEAD'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_CHRG_HEAD', 
        @sSeqName   = 'seq_CHRG_HEAD';

    GRANT UPDATE ON OBJECT::seq_CHRG_HEAD TO PUBLIC;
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
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_CHRG_HEAD')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_CHRG_HEAD
    ADD CONSTRAINT DF_TBL_CHRG_HEAD_ROWID
    DEFAULT (NEXT VALUE FOR seq_CHRG_HEAD) FOR row_id;
END
GO


---------------------------------------------------------
-- STEP 5: RESEED SEQUENCE (SYNC SEQUENCE WITH MAX ROW_ID)
---------------------------------------------------------

IF EXISTS (SELECT 1 FROM dbo.TBL_CHRG_HEAD)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_CHRG_HEAD;

    SET @sql = 'ALTER SEQUENCE seq_CHRG_HEAD RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO