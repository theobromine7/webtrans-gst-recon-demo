---------------------------------------------------------
-- STEP 1: CREATE TABLE (IF NOT EXISTS)
---------------------------------------------------------
IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_POD_SUBMISSION_HEAD' 
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
   CREATE TABLE [dbo].[TBL_POD_SUBMISSION_HEAD](
	    [row_id] INT NOT NULL,
        [pod_submission_no] VARCHAR(max) NULL,
        [pod_submission_date] DATETIME  NULL,
        [party] INT NULL,
        [pod_submitted_sender] INT NULL,
        [pod_submitted_receiver] INT NULL,
        [remarks] VARCHAR(255) NULL,
        [created_on] DATETIME NULL,
        [is_submitted] BIT NULL,
        [pod_status2appelm_list] INT NULL,
        [tracking_no] INT NULL
) 
END
ELSE
BEGIN
    ---------------------------------------------------------
    -- STEP 2: SYNC COLUMNS USING YOUR SP
    ---------------------------------------------------------
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_SUBMISSION_HEAD',@ColumnName='pod_submission_no',@DataType='VARCHAR(max)',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_SUBMISSION_HEAD',@ColumnName='pod_submission_date',@DataType='DATETIME',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_SUBMISSION_HEAD',@ColumnName='party',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_SUBMISSION_HEAD',@ColumnName='pod_submitted_sender',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_SUBMISSION_HEAD',@ColumnName='pod_submitted_receiver',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_SUBMISSION_HEAD',@ColumnName='remarks',@DataType='VARCHAR(255)',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_SUBMISSION_HEAD',@ColumnName='created_on',@DataType='DATETIME',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_SUBMISSION_HEAD',@ColumnName='is_submitted',@DataType='BIT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_SUBMISSION_HEAD',@ColumnName='pod_status2appelm_list',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_SUBMISSION_HEAD',@ColumnName='tracking_no',@DataType='INT',@IsNullable=1;

END
GO


---------------------------------------------------------
-- STEP 3: CREATE SEQUENCE (IF NOT EXISTS)
---------------------------------------------------------
IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_POD_SUBMISSION_HEAD'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_POD_SUBMISSION_HEAD', 
        @sSeqName   = 'seq_POD_SUBMISSION_HEAD';

    GRANT UPDATE ON OBJECT::seq_POD_SUBMISSION_HEAD TO PUBLIC;
END
GO


---------------------------------------------------------
-- STEP 4: ATTACH DEFAULT TO row_id (IF NOT EXISTS)
---------------------------------------------------------
IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_POD_SUBMISSION_HEAD')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_POD_SUBMISSION_HEAD
    ADD CONSTRAINT DF_TBL_POD_SUBMISSION_HEAD_ROWID
    DEFAULT (NEXT VALUE FOR seq_POD_SUBMISSION_HEAD) FOR row_id;
END
GO


---------------------------------------------------------
-- STEP 5: RESEED SEQUENCE (SYNC WITH DATA)
---------------------------------------------------------
IF EXISTS (SELECT 1 FROM dbo.TBL_POD_SUBMISSION_HEAD)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_POD_SUBMISSION_HEAD;

    SET @sql = 'ALTER SEQUENCE seq_POD_SUBMISSION_HEAD RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO