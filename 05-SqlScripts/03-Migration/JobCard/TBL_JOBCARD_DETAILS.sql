IF NOT EXISTS (
    SELECT 1
    FROM sys.tables t
    INNER JOIN sys.schemas s ON t.schema_id = s.schema_id
    WHERE t.name = 'TBL_JOBCARD_DETAILS'
)
BEGIN
    CREATE TABLE TBL_JOBCARD_DETAILS
    (
        [row_id] INT NOT NULL,
        [jobcard2head] INT NOT NULL,
        [service_job_type] BIGINT NOT NULL,
        [service_subjobs] NVARCHAR(MAX) NULL,
        [remarks] NVARCHAR(MAX) NULL,
        [Hours] DECIMAL(10,2) NULL,
        [LabourCharge] DECIMAL(18,2) NULL,
        [IsBillable] BIT NULL
    );
END
ELSE
BEGIN
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_DETAILS', @ColumnName='row_id', @DataType='int', @isnullable=0;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_DETAILS', @ColumnName='jobcard2head', @DataType='int', @isnullable=0;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_DETAILS', @ColumnName='service_job_type', @DataType='bigint', @isnullable=0;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_DETAILS', @ColumnName='service_subjobs', @DataType='nvarchar(max)', @isnullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_DETAILS', @ColumnName='remarks', @DataType='nvarchar(max)', @isnullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_DETAILS', @ColumnName='Hours', @DataType='decimal(10,2)', @isnullable=1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_DETAILS', @ColumnName='LabourCharge', @DataType='decimal(18,2)', @isnullable=1;

    EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_JOBCARD_DETAILS', @ColumnName='IsBillable', @DataType='bit', @isnullable=1;
END
GO

-- ===============================
-- SEQUENCE FOR JOBCARD DETAILS
-- ===============================
IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'JobCard_details'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'tbl_JobCard_details', 
        @sSeqName   = 'JobCard_details';

    GRANT UPDATE ON OBJECT::JobCard_details TO PUBLIC;
END
GO

-- ===============================
-- DEFAULT CONSTRAINT FOR ROW_ID
-- ===============================
IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.tbl_JobCard_details')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.tbl_JobCard_details
    ADD CONSTRAINT DF_tbl_JobCard_details_ROWID
    DEFAULT (NEXT VALUE FOR JobCard_details) FOR row_id;
END
GO

-- ===============================
-- RESET SEQUENCE BASED ON DATA
-- ===============================
IF EXISTS (SELECT 1 FROM dbo.tbl_JobCard_details)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.tbl_JobCard_details;

    SET @sql = 'ALTER SEQUENCE JobCard_details RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO