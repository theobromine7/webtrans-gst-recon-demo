---------------------------------------------------------
-- STEP 1: CREATE TABLE (IF NOT EXISTS)
---------------------------------------------------------

DECLARE @TableName VARCHAR(200) = 'TBL_CHRG_TMPL_DEF'

IF NOT EXISTS
(
    SELECT 1
    FROM sys.tables
    WHERE name = @TableName
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

    PRINT @TableName + ' table does not exist. Creating table...'

    CREATE TABLE dbo.TBL_CHRG_TMPL_DEF
    (
        row_id INT NOT NULL PRIMARY KEY,
        tml_id VARCHAR(50) NULL,
        creation_dt DATETIME2(7) NULL,
        chg_total_rnd VARCHAR(5) NULL,
        gt_formula VARCHAR(MAX) NULL,
        chrg_tmpl_def_round_type2app_list INT NULL
    )

    PRINT @TableName + ' table created successfully.'

END
ELSE
BEGIN

    ---------------------------------------------------------
    -- STEP 2: SYNC COLUMNS (EXACT DATATYPES)
    ---------------------------------------------------------

    PRINT @TableName + ' table already exists. Checking columns...'

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='tml_id',@DataType='VARCHAR(50)',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='creation_dt',@DataType='DATETIME2(7)',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='chg_total_rnd',@DataType='VARCHAR(5)',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='gt_formula',@DataType='VARCHAR(MAX)',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='chrg_tmpl_def_round_type2app_list',@DataType='INT',@IsNullable=1

    PRINT 'Column validation completed.'

END

GO

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_CHRG_TMPL_DEF'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_CHRG_TMPL_DEF', 
        @sSeqName   = 'seq_CHRG_TMPL_DEF';

    GRANT UPDATE ON OBJECT::seq_CHRG_TMPL_DEF TO PUBLIC;
END
GO


---------------------------------------------------------
-- STEP 4: ATTACH DEFAULT (IF NOT EXISTS)
---------------------------------------------------------

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_CHRG_TMPL_DEF')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_CHRG_TMPL_DEF
    ADD CONSTRAINT DF_TBL_CHRG_TMPL_DEF_ROWID
    DEFAULT (NEXT VALUE FOR seq_CHRG_TMPL_DEF) FOR row_id;
END
GO


---------------------------------------------------------
-- STEP 5: RESEED SEQUENCE
---------------------------------------------------------

IF EXISTS (SELECT 1 FROM dbo.TBL_CHRG_TMPL_DEF)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_CHRG_TMPL_DEF;

    SET @sql = 'ALTER SEQUENCE seq_CHRG_TMPL_DEF RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO