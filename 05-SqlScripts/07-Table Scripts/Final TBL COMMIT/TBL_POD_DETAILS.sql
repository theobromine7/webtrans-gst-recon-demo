 
IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_POD_DETAILS' 
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
  
    CREATE TABLE [dbo].[TBL_POD_DETAILS](
    [row_id] INT NOT NULL,
    pod_link VARCHAR(MAX) NULL,
    pod_lr2lr_head INT NULL,
    pod_status2app_elm INT NULL,
    del_date DATETIME2 NULL,
    rcpt_type2app_elm INT NULL,
    lr_deltype2app_elm INT NULL,
    pay_type2app_elm INT NULL,
    cheque VARCHAR(20) NULL,
    cheque_date DATETIME2 NULL,
    chq_bank VARCHAR(100) NULL,
    remarks VARCHAR(MAX) NULL,
    pod_sender2contact INT NULL,
    pod_receiver2contact INT NULL,
    pod_date DATETIME2 NULL,
    is_settled INT NULL,
    pod_details2ds_head INT NULL,
    is_clean INT NULL,
    pod_details2user INT NULL,
    pod_details2reason_master INT NULL,
    stamp VARCHAR(2) NULL,
    signature VARCHAR(2) NULL,
    arr_date DATETIME NULL,
    acknoldged_date DATETIME NULL,
    is_pod_upload INT NULL
        CONSTRAINT PK_TBL_POD_DETAILS PRIMARY KEY CLUSTERED (row_id)
    );
END
ELSE
BEGIN
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_DETAILS', @ColumnName='pod_link', @DataType='VARCHAR(MAX)', @IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_DETAILS', @ColumnName='pod_lr2lr_head', @DataType='INT', @IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_DETAILS', @ColumnName='pod_status2app_elm', @DataType='INT', @IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_DETAILS', @ColumnName='del_date', @DataType='DATETIME2', @IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_DETAILS', @ColumnName='rcpt_type2app_elm', @DataType='INT', @IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_DETAILS', @ColumnName='lr_deltype2app_elm', @DataType='INT', @IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_DETAILS', @ColumnName='pay_type2app_elm', @DataType='INT', @IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_DETAILS', @ColumnName='cheque', @DataType='VARCHAR(20)', @IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_DETAILS', @ColumnName='cheque_date', @DataType='DATETIME2', @IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_DETAILS', @ColumnName='chq_bank', @DataType='VARCHAR(100)', @IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_DETAILS', @ColumnName='remarks', @DataType='VARCHAR(MAX)', @IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_DETAILS', @ColumnName='pod_sender2contact', @DataType='INT', @IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_DETAILS', @ColumnName='pod_receiver2contact', @DataType='INT', @IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_DETAILS', @ColumnName='pod_date', @DataType='DATETIME2', @IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_DETAILS', @ColumnName='is_settled', @DataType='INT', @IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_DETAILS', @ColumnName='pod_details2ds_head', @DataType='INT', @IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_DETAILS', @ColumnName='is_clean', @DataType='INT', @IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_DETAILS', @ColumnName='pod_details2user', @DataType='INT', @IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_DETAILS', @ColumnName='pod_details2reason_master', @DataType='INT', @IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_DETAILS', @ColumnName='stamp', @DataType='VARCHAR(2)', @IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_DETAILS', @ColumnName='signature', @DataType='VARCHAR(2)', @IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_DETAILS', @ColumnName='arr_date', @DataType='DATETIME', @IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_DETAILS', @ColumnName='acknoldged_date', @DataType='DATETIME', @IsNullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_DETAILS', @ColumnName='is_pod_upload', @DataType='INT', @IsNullable=1;
END
GO

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_POD_DETAILS'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_POD_DETAILS', 
        @sSeqName   = 'seq_POD_DETAILS';

    GRANT UPDATE ON OBJECT::seq_POD_DETAILS TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_POD_DETAILS')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_POD_DETAILS
    ADD CONSTRAINT DF_TBL_POD_DETAILS_ROWID
    DEFAULT (NEXT VALUE FOR seq_POD_DETAILS) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.TBL_POD_DETAILS)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_POD_DETAILS;

    SET @sql = 'ALTER SEQUENCE seq_POD_DETAILS RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO


ALTER TABLE TBL_POD_DETAILS
ALTER COLUMN chq_bank INT NULL;