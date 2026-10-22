IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_APP_CONFIG_VAR' 
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
   
CREATE TABLE [dbo].[TBL_APP_CONFIG_VAR](
	[row_id] [int] NOT NULL,
	[var_name] [varchar](max) NULL,
	[datatype] [int] NULL,
	[scope] [int] NULL,
	[var_type] [int] NULL,
	[def_value] [varchar](max) NULL,
	[datatypes2app_elm] [int] NULL,
	[scope2app_elm] [int] NULL,
	[var_type2app_elm] [int] NULL,
	[remark] [varchar](max) NULL,
	[createdate] [datetime2](7) NULL,
	[updatedate] [datetime2](7) NULL,
	[used_in_pgname] [varchar](max) NULL,
 CONSTRAINT [PK_tbl_app_config_var] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]


END
ELSE
BEGIN
    -- Column handling via your SP
    EXEC lgt_sp_AddColumnIfNotExists 'TBL_APP_CONFIG_VAR','row_id','INT',0;
    EXEC lgt_sp_AddColumnIfNotExists 'TBL_APP_CONFIG_VAR','var_name','VARCHAR(MAX)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'TBL_APP_CONFIG_VAR','datatype','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'TBL_APP_CONFIG_VAR','scope','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'TBL_APP_CONFIG_VAR','var_type','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'TBL_APP_CONFIG_VAR','def_value','VARCHAR(MAX)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'TBL_APP_CONFIG_VAR','datatypes2app_elm','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'TBL_APP_CONFIG_VAR','scope2app_elm','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'TBL_APP_CONFIG_VAR','var_type2app_elm','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'TBL_APP_CONFIG_VAR','remark','VARCHAR(MAX)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'TBL_APP_CONFIG_VAR','createdate','DATETIME2(7)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'TBL_APP_CONFIG_VAR','updatedate','DATETIME2(7)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'TBL_APP_CONFIG_VAR','used_in_pgname','VARCHAR(MAX)',1;

    
END
GO

---------------------------------------------------------
-- STEP 1: CREATE SEQUENCE (IF NOT EXISTS)
---------------------------------------------------------
IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_APP_CONFIG_VAR'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_APP_CONFIG_VAR', 
        @sSeqName   = 'seq_APP_CONFIG_VAR';

    -- Permission (as per your convention)
    GRANT UPDATE ON OBJECT::seq_APP_CONFIG_VAR TO PUBLIC;
END
GO


---------------------------------------------------------
-- STEP 2: ATTACH DEFAULT TO row_id (IF NOT EXISTS)
---------------------------------------------------------
IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('TBL_APP_CONFIG_VAR')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE TBL_APP_CONFIG_VAR
    ADD CONSTRAINT DF_TBL_APP_CONFIG_VAR_ROWID
    DEFAULT (NEXT VALUE FOR seq_APP_CONFIG_VAR) FOR row_id;
END
GO


---------------------------------------------------------
-- STEP 3: RESEED SEQUENCE (SYNC WITH TABLE DATA)
---------------------------------------------------------
IF EXISTS (SELECT 1 FROM TBL_APP_CONFIG_VAR)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM TBL_APP_CONFIG_VAR;

    SET @sql = 'ALTER SEQUENCE seq_APP_CONFIG_VAR RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO