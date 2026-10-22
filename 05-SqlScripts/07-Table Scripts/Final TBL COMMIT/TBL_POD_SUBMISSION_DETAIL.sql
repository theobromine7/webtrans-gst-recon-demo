---------------------------------------------------------
-- STEP 1: CREATE TABLE (IF NOT EXISTS)
---------------------------------------------------------
IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_POD_SUBMISSION_DETAIL' 
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
   CREATE TABLE [dbo].[TBL_POD_SUBMISSION_DETAIL](
	    [row_id] INT NOT NULL,
        [submissiondet2_submissionhd] INT  NULL,
        [pod2lr_head] INT NULL,
        [received_date] DATETIME NULL,
        [remarks] VARCHAR(max) NULL
) 
END
ELSE
BEGIN
    ---------------------------------------------------------
    -- STEP 2: SYNC COLUMNS USING YOUR SP
    ---------------------------------------------------------
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_SUBMISSION_DETAIL',@ColumnName='submissiondet2_submissionhd',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_SUBMISSION_DETAIL',@ColumnName='pod2lr_head',@DataType='INT',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_SUBMISSION_DETAIL',@ColumnName='received_date',@DataType='DATETIME',@IsNullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_POD_SUBMISSION_DETAIL',@ColumnName='remarks',@DataType='VARCHAR(max)',@IsNullable=1;

   
END
GO


---------------------------------------------------------
-- STEP 3: CREATE SEQUENCE (IF NOT EXISTS)
---------------------------------------------------------
IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_POD_SUBMISSION_DETAIL'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_POD_SUBMISSION_DETAIL', 
        @sSeqName   = 'seq_POD_SUBMISSION_DETAIL';

    GRANT UPDATE ON OBJECT::seq_POD_SUBMISSION_DETAIL TO PUBLIC;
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
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_POD_SUBMISSION_DETAIL')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_POD_SUBMISSION_DETAIL
    ADD CONSTRAINT DF_TBL_POD_SUBMISSION_DETAIL_ROWID
    DEFAULT (NEXT VALUE FOR seq_POD_SUBMISSION_DETAIL) FOR row_id;
END
GO


---------------------------------------------------------
-- STEP 5: RESEED SEQUENCE (SYNC WITH DATA)
---------------------------------------------------------
IF EXISTS (SELECT 1 FROM dbo.TBL_POD_SUBMISSION_DETAIL)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_POD_SUBMISSION_DETAIL;

    SET @sql = 'ALTER SEQUENCE seq_POD_SUBMISSION_DETAIL RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO