IF NOT EXISTS
(
    SELECT 1
    FROM sys.tables
    WHERE name = 'TBL_REPAIR_ISSUE_HEAD'
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    CREATE TABLE [dbo].[TBL_REPAIR_ISSUE_HEAD](
    row_id INT NOT NULL,
    repair_issue_no VARCHAR(50) NULL,
    repair_issue_dt DATETIME2 NULL,
    repair_iss_vendor2bus_cust INT NULL,
    remarks VARCHAR(500) NULL,
    create_date DATETIME2 NULL,
    update_date DATETIME2 NULL,
    createdBy INT NULL,
    updatedBy INT NULL,
    createdIP NVARCHAR(100) NULL,
    updatedIP NVARCHAR(100) NULL,
    createdByBranch NVARCHAR(100) NULL,
    updatedByBranch NVARCHAR(100) NULL
	);
END
ELSE
BEGIN
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_ISSUE_HEAD','repair_issue_no','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_ISSUE_HEAD','repair_issue_dt','DATETIME2',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_ISSUE_HEAD','repair_iss_vendor2bus_cust','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_ISSUE_HEAD','remarks','VARCHAR(500)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_ISSUE_HEAD','create_date','DATETIME2',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_ISSUE_HEAD','update_date','DATETIME2',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_ISSUE_HEAD','createdBy','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_ISSUE_HEAD','updatedBy','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_ISSUE_HEAD','createdIP','NVARCHAR(100)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_ISSUE_HEAD','updatedIP','NVARCHAR(100)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_ISSUE_HEAD','createdByBranch','NVARCHAR(100)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_ISSUE_HEAD','updatedByBranch','NVARCHAR(100)',1;
EXEC lgt_sp_AddColumnIfNotExists  'TBL_REPAIR_ISSUE_HEAD','status2_app_list','int',1;
EXEC lgt_sp_AddColumnIfNotExists  'TBL_REPAIR_ISSUE_HEAD','IsFinal','bit',1;
EXEC lgt_sp_AddColumnIfNotExists  'TBL_REPAIR_ISSUE_HEAD','asseterepair2jobcard','int', 1;

END
Go

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_REPAIR_ISSUE_HEAD'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_REPAIR_ISSUE_HEAD', 
        @sSeqName   = 'seq_REPAIR_ISSUE_HEAD';

    GRANT UPDATE ON OBJECT::seq_REPAIR_ISSUE_HEAD TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_REPAIR_ISSUE_HEAD')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_REPAIR_ISSUE_HEAD
    ADD CONSTRAINT DF_TBL_REPAIR_ISSUE_HEAD_ROWID
    DEFAULT (NEXT VALUE FOR seq_REPAIR_ISSUE_HEAD) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.TBL_REPAIR_ISSUE_HEAD)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_REPAIR_ISSUE_HEAD;

    SET @sql = 'ALTER SEQUENCE seq_REPAIR_ISSUE_HEAD RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO