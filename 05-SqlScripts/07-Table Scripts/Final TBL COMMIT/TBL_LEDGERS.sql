IF NOT EXISTS (
    select 1 
    from sys.tables 
    WHERE name = 'TBL_LEDGERS'
      AND schema_id = SCHEMA_ID('dbo')
)
Begin
CREATE TABLE TBL_LEDGERS
    (
        row_id INT NOT NULL ,
        sub_name VARCHAR(100) NULL,
        sub_openbal FLOAT NULL,
        billwisebalance INT NULL,
        ledgers2maingroup INT NULL,
        groupname VARCHAR(100) NULL,
        pnature VARCHAR(2) NULL,
        obj_status2app_elm INT NULL,
        ledger2address INT NULL,
        ledger2bus_acc INT NULL,
        cost_center_appl INT NULL,
        ledgers_obj_type2app_elm INT NULL,
        effective_dt DATE NULL,
        create_date DATETIME NULL,
        modify_date DATETIME NULL,
        create_user BIGINT NULL,
        modify_user BIGINT NULL,
        createdIP NVARCHAR(128) NULL,
        updatedIP NVARCHAR(128) NULL,
        createdBy_Branch BIGINT NULL,
        updatedBy_Branch BIGINT NULL,
        short_name VARCHAR(50) NULL
    );
END
Else
begin
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LEDGERS','sub_name','VARCHAR(100)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LEDGERS','sub_openbal','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LEDGERS','billwisebalance','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LEDGERS','ledgers2maingroup','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LEDGERS','groupname','VARCHAR(100)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LEDGERS','pnature','VARCHAR(2)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LEDGERS','obj_status2app_elm','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LEDGERS','ledger2address','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LEDGERS','ledger2bus_acc','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LEDGERS','cost_center_appl','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LEDGERS','ledgers_obj_type2app_elm','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LEDGERS','effective_dt','DATE',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LEDGERS','short_name','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LEDGERS','gstin','NVARCHAR(600)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LEDGERS','create_date','datetime', 1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LEDGERS','modify_date','datetime',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LEDGERS','create_user','bigint', 1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LEDGERS','modify_user','bigint',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LEDGERS','createdip','NVARCHAR(128)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LEDGERS','updatedip','NVARCHAR(128)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LEDGERS','createdby_branch','bigint',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LEDGERS','updatedby_branch','bigint',1;
End
Go

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_TBL_LEDGERS'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_LEDGERS', 
        @sSeqName   = 'seq_TBL_LEDGERS';

    GRANT UPDATE ON OBJECT::seq_TBL_LEDGERS TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_LEDGERS')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_LEDGERS
    ADD CONSTRAINT DF_TBL_LEDGERS_ROWID
    DEFAULT (NEXT VALUE FOR seq_TBL_LEDGERS) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.TBL_LEDGERS)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_LEDGERS;

    SET @sql = 'ALTER SEQUENCE seq_TBL_LEDGERS RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO



IF NOT EXISTS (
    select 1 
    from sys.tables 
    WHERE name = 'TBL_M2M_M2M_LEDGERS2COST_CATEGORY'
      AND schema_id = SCHEMA_ID('dbo')
)
Begin
CREATE TABLE [dbo].[TBL_M2M_M2M_LEDGERS2COST_CATEGORY] (
        [row_id_137] INT NULL,
        [row_id_179] INT NULL
    );
End
Go

--IF NOT EXISTS (
--    SELECT 1 
--    FROM sys.sequences 
--    WHERE name = 'seq_LEDGERS2COST_CATEGORY'
--)
--BEGIN
--    EXEC rwf_sp_create_seq_for_table 
--        @sTableName = 'TBL_M2M_M2M_LEDGERS2COST_CATEGORY', 
--        @sSeqName   = 'seq_LEDGERS2COST_CATEGORY';

--    GRANT UPDATE ON OBJECT::seq_LEDGERS2COST_CATEGORY TO PUBLIC;
--END
--GO

--IF NOT EXISTS (
--    SELECT 1
--    FROM sys.default_constraints dc
--    JOIN sys.columns c 
--        ON dc.parent_object_id = c.object_id 
--       AND dc.parent_column_id = c.column_id
--    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_M2M_M2M_LEDGERS2COST_CATEGORY')
--      AND c.name = 'row_id'
--)
--BEGIN
--    ALTER TABLE dbo.TBL_M2M_M2M_LEDGERS2COST_CATEGORY
--    ADD CONSTRAINT DF_TBL_M2M_M2M_LEDGERS2COST_CATEGORY_ROWID
--    DEFAULT (NEXT VALUE FOR seq_LEDGERS2COST_CATEGORY) FOR row_id;
--END
--GO

--IF EXISTS (SELECT 1 FROM dbo.TBL_M2M_M2M_LEDGERS2COST_CATEGORY)
--BEGIN
--    DECLARE @maxId BIGINT;
--    DECLARE @sql NVARCHAR(MAX);

--    SELECT @maxId = MAX(row_id) FROM dbo.TBL_M2M_M2M_LEDGERS2COST_CATEGORY;

--    SET @sql = 'ALTER SEQUENCE seq_LEDGERS2COST_CATEGORY RESTART WITH ' 
--               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

--    EXEC(@sql);
--END
--GO