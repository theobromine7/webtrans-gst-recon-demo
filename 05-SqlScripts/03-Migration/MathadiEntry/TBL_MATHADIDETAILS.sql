DECLARE @TableName VARCHAR(200) = 'TBL_MATHADIDETAILS'

IF NOT EXISTS
(
    SELECT 1
    FROM sys.tables
    WHERE name = @TableName
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

    PRINT @TableName + ' table does not exist. Creating table...'

    CREATE TABLE dbo.TBL_MATHADIDETAILS
    (
        row_id INT NOT NULL PRIMARY KEY,
        amount FLOAT NOT NULL,
        type VARCHAR(50) NOT NULL,
        mathadidetail2mathadihead INT NULL,
        mathadidetail2lr_head INT NULL,
        mathadidetail2charge_head INT NULL,
        mathadidetailproc2app_elm INT NULL,
        mweight INT NOT NULL,
        _f_row_id INT NULL,
        _f_obj_id INT NULL,
        old_data_flag INT NULL,
        doc_row_id INT NULL,
        vehicle_no VARCHAR(200) NULL,
        vehicle_no_row_id INT NULL,
        lr_id VARCHAR(200) NULL,
        doc_no VARCHAR(200) NULL,
        doc_date DATETIME NULL,
		rate float NULL
    )

    PRINT @TableName + ' table created successfully.'

END
ELSE
BEGIN

    PRINT @TableName + ' table already exists. Checking columns...'

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='amount',@DataType='FLOAT',@IsNullable=0

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='type',@DataType='VARCHAR(50)',@IsNullable=0

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='mathadidetail2mathadihead',@DataType='INT',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='mathadidetail2lr_head',@DataType='INT',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='mathadidetail2charge_head',@DataType='INT',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='mathadidetailproc2app_elm',@DataType='INT',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='mweight',@DataType='INT',@IsNullable=0

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='_f_row_id',@DataType='INT',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='_f_obj_id',@DataType='INT',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='old_data_flag',@DataType='INT',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='doc_row_id',@DataType='INT',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='vehicle_no',@DataType='VARCHAR(200)',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='vehicle_no_row_id',@DataType='INT',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='lr_id',@DataType='VARCHAR(200)',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='doc_no',@DataType='VARCHAR(200)',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='doc_date',@DataType='DATETIME',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='rate',@DataType='float',@IsNullable=1

    PRINT 'Column validation completed.'

END

GO

---------------------------------------------------------
-- STEP 3: CREATE SEQUENCE (USED FOR AUTO-GENERATING ROW_ID VALUES)
---------------------------------------------------------

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_MATHADIDETAILS'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_MATHADIDETAILS', 
        @sSeqName   = 'seq_MATHADIDETAILS';

    GRANT UPDATE ON OBJECT::seq_MATHADIDETAILS TO PUBLIC;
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
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_MATHADIDETAILS')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_MATHADIDETAILS
    ADD CONSTRAINT DF_TBL_MATHADIDETAILS_ROWID
    DEFAULT (NEXT VALUE FOR seq_MATHADIDETAILS) FOR row_id;
END
GO


---------------------------------------------------------
-- STEP 5: RESEED SEQUENCE (SYNC SEQUENCE WITH MAX ROW_ID)
---------------------------------------------------------

IF EXISTS (SELECT 1 FROM dbo.TBL_MATHADIDETAILS)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_MATHADIDETAILS;

    SET @sql = 'ALTER SEQUENCE seq_MATHADIDETAILS RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO