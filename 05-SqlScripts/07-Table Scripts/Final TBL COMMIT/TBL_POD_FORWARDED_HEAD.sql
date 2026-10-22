 
IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_POD_FORWARDED_HEAD' 
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
  
   CREATE TABLE [dbo].[TBL_POD_FORWARDED_HEAD](
        [row_id] INT NOT NULL,
        [podfwd_no] VARCHAR(50) NULL,
        [st_date] DATETIME2(7) NULL,
        [forwarded] INT NULL,
        [received] INT NULL,
        [recvd_entrydate] DATETIME2(7) NULL,
        [remarks] VARCHAR(150) NULL,
        [pod_frm2branch] INT NULL,
        [pod_to2branch] INT NULL,
        [pod_fwd2user] INT NULL,
        [courier_name] VARCHAR(100) NULL,
        [courier_id] VARCHAR(50) NULL,
        [ut_date] DATE NULL,
        [sender2contact] INT NULL,
        [receiver2contact] INT NULL,
        [fwd_date] DATETIME NULL,
        [recvd_date] DATETIME NULL,
        [created_branch] INT NULL,
        [updated_branch] INT NULL,
		mode2app_list_elm INT,
		flight_no VARCHAR(100),

        CONSTRAINT PK_TBL_POD_FORWARDED_HEAD PRIMARY KEY CLUSTERED (row_id)
    );
END
ELSE
BEGIN
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_FORWARDED_HEAD',@ColumnName='podfwd_no',@DataType='VARCHAR(50)',@IsNullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_FORWARDED_HEAD',@ColumnName='st_date',@DataType='DATETIME2(7)',@IsNullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_FORWARDED_HEAD',@ColumnName='forwarded',@DataType='INT',@IsNullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_FORWARDED_HEAD',@ColumnName='received',@DataType='INT',@IsNullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_FORWARDED_HEAD',@ColumnName='recvd_entrydate',@DataType='DATETIME2(7)',@IsNullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_FORWARDED_HEAD',@ColumnName='remarks',@DataType='VARCHAR(150)',@IsNullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_FORWARDED_HEAD',@ColumnName='pod_frm2branch',@DataType='INT',@IsNullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_FORWARDED_HEAD',@ColumnName='pod_to2branch',@DataType='INT',@IsNullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_FORWARDED_HEAD',@ColumnName='pod_fwd2user',@DataType='INT',@IsNullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_FORWARDED_HEAD',@ColumnName='courier_name',@DataType='VARCHAR(100)',@IsNullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_FORWARDED_HEAD',@ColumnName='courier_id',@DataType='VARCHAR(50)',@IsNullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_FORWARDED_HEAD',@ColumnName='ut_date',@DataType='DATE',@IsNullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_FORWARDED_HEAD',@ColumnName='sender2contact',@DataType='INT',@IsNullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_FORWARDED_HEAD',@ColumnName='receiver2contact',@DataType='INT',@IsNullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_FORWARDED_HEAD',@ColumnName='fwd_date',@DataType='DATETIME',@IsNullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_FORWARDED_HEAD',@ColumnName='recvd_date',@DataType='DATETIME',@IsNullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_FORWARDED_HEAD',@ColumnName='created_branch',@DataType='INT',@IsNullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_FORWARDED_HEAD',@ColumnName='updated_branch',@DataType='INT',@IsNullable=1;
	EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_FORWARDED_HEAD',@ColumnName='mode2app_list_elm',@DataType='INT',@IsNullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_FORWARDED_HEAD',@ColumnName='flight_no',@DataType='VARCHAR(100)',@IsNullable=1;

END
GO

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_POD_FORWARDED_HEAD'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_POD_FORWARDED_HEAD', 
        @sSeqName   = 'seq_POD_FORWARDED_HEAD';

    GRANT UPDATE ON OBJECT::seq_POD_FORWARDED_HEAD TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_POD_FORWARDED_HEAD')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_POD_FORWARDED_HEAD
    ADD CONSTRAINT DF_TBL_POD_FORWARDED_HEAD_ROWID
    DEFAULT (NEXT VALUE FOR seq_POD_FORWARDED_HEAD) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.TBL_POD_FORWARDED_HEAD)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_POD_FORWARDED_HEAD;

    SET @sql = 'ALTER SEQUENCE seq_POD_FORWARDED_HEAD RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO