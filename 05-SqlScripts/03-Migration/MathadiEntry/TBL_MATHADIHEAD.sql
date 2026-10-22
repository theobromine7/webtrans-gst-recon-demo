DECLARE @TableName VARCHAR(200) = 'TBL_MATHADIHEAD'

IF NOT EXISTS
(
    SELECT 1
    FROM sys.tables
    WHERE name = @TableName
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

    PRINT @TableName + ' table does not exist. Creating table...'

    CREATE TABLE dbo.TBL_MATHADIHEAD
    (
        row_id INT NOT NULL PRIMARY KEY,
        mathadi_id VARCHAR(20) NULL,
        remarks VARCHAR(MAX) NULL,
        create_date DATETIME2(7) NULL,
        extraweight FLOAT NULL,
        extrabookamount FLOAT NULL,
        extradelamount FLOAT NULL,
        mathadihead2bus_cust INT NULL,
        mathadihead2branch INT NULL,
        fromdate DATETIME2(7) NULL,
        todate DATETIME2(7) NULL,
        IsFinal BIT NULL
    )

    PRINT @TableName + ' table created successfully.'

END
ELSE
BEGIN

    PRINT @TableName + ' table already exists. Checking columns...'

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='mathadi_id',@DataType='VARCHAR(20)',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='remarks',@DataType='VARCHAR(MAX)',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='create_date',@DataType='DATETIME2(7)',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='extraweight',@DataType='FLOAT',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='extrabookamount',@DataType='FLOAT',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='extradelamount',@DataType='FLOAT',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='mathadihead2bus_cust',@DataType='INT',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='mathadihead2branch',@DataType='INT',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='fromdate',@DataType='DATETIME2(7)',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='todate',@DataType='DATETIME2(7)',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='IsFinal',@DataType='BIT',@IsNullable=1

    PRINT 'Column validation completed.'

END

GO 

---------------------------------------------------------
-- STEP 3: CREATE SEQUENCE (USED FOR AUTO-GENERATING ROW_ID VALUES)
---------------------------------------------------------

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_MATHADIHEAD'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_MATHADIHEAD', 
        @sSeqName   = 'seq_MATHADIHEAD';

    GRANT UPDATE ON OBJECT::seq_MATHADIHEAD TO PUBLIC;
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
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_MATHADIHEAD')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_MATHADIHEAD
    ADD CONSTRAINT DF_TBL_MATHADIHEAD_ROWID
    DEFAULT (NEXT VALUE FOR seq_MATHADIHEAD) FOR row_id;
END
GO


---------------------------------------------------------
-- STEP 5: RESEED SEQUENCE (SYNC SEQUENCE WITH MAX ROW_ID)
---------------------------------------------------------

IF EXISTS (SELECT 1 FROM dbo.TBL_MATHADIHEAD)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_MATHADIHEAD;

    SET @sql = 'ALTER SEQUENCE seq_MATHADIHEAD RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO