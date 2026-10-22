IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'tbl_tds_master' 
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    CREATE TABLE dbo.tbl_tds_master
    (
        row_id INT Not Null,
        effectivedate DATETIME2(7),
        tds FLOAT,
        schrg FLOAT,
        edu_cess FLOAT,
        hedu_cess FLOAT,
        totalpercentage FLOAT,
        tds_master2tds_nature INT,
        tdsmaster2app_elm INT,
        title VARCHAR(100),
        taxrate FLOAT,
        single_threshold FLOAT,
        cumulative_threshold FLOAT,
        tds2ledger INT,
        create_date DATETIME,
        modify_date DATETIME,
        create_user INT,
        modify_user INT,
        createdIP VARCHAR(50),
        UpdatedIP VARCHAR(50),
        createdby_branch VARCHAR(50),
        updatedby_branch VARCHAR(50),
        category_id BIGINT
    );
END
ELSE
BEGIN
EXEC lgt_sp_AddColumnIfNotExists 'tbl_tds_master','effectivedate','DATETIME2(7)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_tds_master','tds','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_tds_master','schrg','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_tds_master','edu_cess','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_tds_master','hedu_cess','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_tds_master','totalpercentage','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_tds_master','tds_master2tds_nature','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_tds_master','tdsmaster2app_elm','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_tds_master','title','VARCHAR(100)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_tds_master','taxrate','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_tds_master','single_threshold','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_tds_master','cumulative_threshold','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_tds_master','tds2ledger','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_tds_master','create_date','DATETIME',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_tds_master','modify_date','DATETIME',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_tds_master','create_user','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_tds_master','modify_user','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_tds_master','createdIP','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_tds_master','UpdatedIP','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_tds_master','createdby_branch','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_tds_master','updatedby_branch','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_tds_master','category_id','BIGINT',1;
End
Go

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_TDS_MASTER'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_TDS_MASTER', 
        @sSeqName   = 'seq_TDS_MASTER';

    GRANT UPDATE ON OBJECT::seq_TDS_MASTER TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_TDS_MASTER')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_TDS_MASTER
    ADD CONSTRAINT DF_TBL_TDS_MASTER_ROWID
    DEFAULT (NEXT VALUE FOR seq_TDS_MASTER) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.TBL_TDS_MASTER)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_TDS_MASTER;

    SET @sql = 'ALTER SEQUENCE seq_TDS_MASTER RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO