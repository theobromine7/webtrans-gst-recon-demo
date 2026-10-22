 
IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_DS_HEAD' 
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
  
    CREATE TABLE [dbo].[TBL_DS_HEAD](
        [row_id] INT NOT NULL,
    ds_date DATETIME2 NULL,
    ds_ref VARCHAR(500) NULL,
    ds_id VARCHAR(100) NULL,
    ds_head2branch INT NULL,
    ds_head2bus_acc INT NULL,
    ds_head2bus_dept INT NULL,
    ds_entry_type2app_elm INT NULL,
    ds_head2challan_head INT NULL,
    _f_row_id INT NULL,
    _f_obj_id INT NULL
        CONSTRAINT PK_TBL_DS_HEAD PRIMARY KEY CLUSTERED (row_id)
    );
END
ELSE
BEGIN
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_DS_HEAD', @ColumnName='ds_date', @DataType='DATETIME2', @IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_DS_HEAD', @ColumnName='ds_ref', @DataType='VARCHAR(500)', @IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_DS_HEAD', @ColumnName='ds_id', @DataType='VARCHAR(100)', @IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_DS_HEAD', @ColumnName='ds_head2branch', @DataType='INT', @IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_DS_HEAD', @ColumnName='ds_head2bus_acc', @DataType='INT', @IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_DS_HEAD', @ColumnName='ds_head2bus_dept', @DataType='INT', @IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_DS_HEAD', @ColumnName='ds_entry_type2app_elm', @DataType='INT', @IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_DS_HEAD', @ColumnName='ds_head2challan_head', @DataType='INT', @IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_DS_HEAD', @ColumnName='_f_row_id', @DataType='INT', @IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_DS_HEAD', @ColumnName='_f_obj_id', @DataType='INT', @IsNullable=1;
END
GO

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_DS_HEAD'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_DS_HEAD', 
        @sSeqName   = 'seq_DS_HEAD';

    GRANT UPDATE ON OBJECT::seq_DS_HEAD TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_DS_HEAD')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_DS_HEAD
    ADD CONSTRAINT DF_TBL_DS_HEAD_ROWID
    DEFAULT (NEXT VALUE FOR seq_DS_HEAD) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.TBL_DS_HEAD)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_DS_HEAD;

    SET @sql = 'ALTER SEQUENCE seq_DS_HEAD RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO