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

    PRINT @TableName + ' table already exists. Checking columns...'

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='tml_id',@DataType='VARCHAR(50)',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='creation_dt',@DataType='DATETIME2(7)',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='chg_total_rnd',@DataType='VARCHAR(5)',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='gt_formula',@DataType='VARCHAR(MAX)',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='chrg_tmpl_def_round_type2app_list',@DataType='INT',@IsNullable=1

    PRINT 'Column validation completed.'

END