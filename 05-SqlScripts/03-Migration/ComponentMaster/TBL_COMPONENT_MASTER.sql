DECLARE @TableName VARCHAR(200) = 'TBL_COMPONENT_MASTER'

IF NOT EXISTS
(
    SELECT 1
    FROM sys.tables
    WHERE name = @TableName
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

    PRINT @TableName + ' table does not exist. Creating table...'

    CREATE TABLE dbo.TBL_COMPONENT_MASTER
    (
        row_id INT NOT NULL PRIMARY KEY,
        name VARCHAR(100) NULL,
        description VARCHAR(255) NULL,
        NavManuHead INT NULL,
        IsActive BIT NOT NULL
    )

    PRINT @TableName + ' table created successfully.'

END
ELSE
BEGIN

    PRINT @TableName + ' table already exists. Checking columns...'

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='name',@DataType='VARCHAR(100)',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='description',@DataType='VARCHAR(255)',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='NavManuHead',@DataType='INT',@IsNullable=1

    EXEC lgt_sp_AddColumnIfNotExists @TableName=@TableName,@ColumnName='IsActive',@DataType='BIT',@IsNullable=0

    PRINT 'Column validation completed.'

END


-- Default Constraint for row_id
IF NOT EXISTS
(
    SELECT 1
    FROM sys.default_constraints
    WHERE name = 'DF_TBL_COMPONENT_MASTER_ROWID'
)
BEGIN

    ALTER TABLE dbo.TBL_COMPONENT_MASTER
    ADD CONSTRAINT DF_TBL_COMPONENT_MASTER_ROWID
    DEFAULT (NEXT VALUE FOR seq_COMPONENT_MASTER) FOR row_id

    PRINT 'Default constraint DF_TBL_COMPONENT_MASTER_ROWID created.'

END


-- Default Constraint for IsActive
IF NOT EXISTS
(
    SELECT 1
    FROM sys.default_constraints
    WHERE parent_object_id = OBJECT_ID('dbo.TBL_COMPONENT_MASTER')
    AND COL_NAME(parent_object_id, parent_column_id) = 'IsActive'
)
BEGIN

    ALTER TABLE dbo.TBL_COMPONENT_MASTER
    ADD DEFAULT ((1)) FOR IsActive

    PRINT 'Default constraint added for IsActive.'

END

GO

---------------------------------------------------------
-- STEP 3: CREATE SEQUENCE (USED FOR AUTO-GENERATING ROW_ID VALUES)
---------------------------------------------------------

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_COMPONENT_MASTER'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_COMPONENT_MASTER', 
        @sSeqName   = 'seq_COMPONENT_MASTER';

    GRANT UPDATE ON OBJECT::seq_COMPONENT_MASTER TO PUBLIC;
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
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_COMPONENT_MASTER')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_COMPONENT_MASTER
    ADD CONSTRAINT DF_TBL_COMPONENT_MASTER_ROWID
    DEFAULT (NEXT VALUE FOR seq_COMPONENT_MASTER) FOR row_id;
END
GO


---------------------------------------------------------
-- STEP 5: RESEED SEQUENCE (SYNC SEQUENCE WITH MAX ROW_ID)
---------------------------------------------------------

IF EXISTS (SELECT 1 FROM dbo.TBL_COMPONENT_MASTER)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_COMPONENT_MASTER;

    SET @sql = 'ALTER SEQUENCE seq_COMPONENT_MASTER RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO