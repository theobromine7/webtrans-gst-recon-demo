IF NOT EXISTS
(
    SELECT 1
    FROM sys.tables
    WHERE name = 'TBL_CHRG_TMPL_DET'
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

    CREATE TABLE dbo.TBL_CHRG_TMPL_DET
    (
        row_id INT NOT NULL,
        entry_type VARCHAR(10) NULL,
        formula VARCHAR(MAX) NULL,
        rounding INT NULL,
        rank INT NULL,
        chrg_tmpl_det2chrg_tmpl_def INT NULL,
        chrg_tmpl_det2chrg_head INT NULL,
        need_to_settle INT NULL,
        applychrge_unit2app_elm INT NULL,

        CONSTRAINT PK_tbl_chrg_tmpl_det 
        PRIMARY KEY CLUSTERED (row_id ASC)
        WITH
        (
            PAD_INDEX = OFF,
            STATISTICS_NORECOMPUTE = OFF,
            IGNORE_DUP_KEY = OFF,
            ALLOW_ROW_LOCKS = ON,
            ALLOW_PAGE_LOCKS = ON,
            FILLFACTOR = 90
        )
    ) 
    ON [PRIMARY] TEXTIMAGE_ON [PRIMARY];

    PRINT 'TBL_CHRG_TMPL_DET table created successfully.';

END
ELSE
BEGIN

    EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHRG_TMPL_DET','entry_type','VARCHAR(10)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHRG_TMPL_DET','formula','VARCHAR(MAX)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHRG_TMPL_DET','rounding','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHRG_TMPL_DET','rank','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHRG_TMPL_DET','chrg_tmpl_det2chrg_tmpl_def','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHRG_TMPL_DET','chrg_tmpl_det2chrg_head','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHRG_TMPL_DET','need_to_settle','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHRG_TMPL_DET','applychrge_unit2app_elm','INT',1;

    PRINT 'TBL_CHRG_TMPL_DET table already exists. Missing columns checked.';

END

GO 

---------------------------------------------------------
-- STEP 3: CREATE SEQUENCE (USED FOR AUTO-GENERATING ROW_ID VALUES)
---------------------------------------------------------

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_CHRG_TMPL_DET'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_CHRG_TMPL_DET', 
        @sSeqName   = 'seq_CHRG_TMPL_DET';

    GRANT UPDATE ON OBJECT::seq_CHRG_TMPL_DET TO PUBLIC;
END
GO


---------------------------------------------------------
-- STEP 4: ATTACH DEFAULT (LINK SEQUENCE TO ROW_ID COLUMN)
---------------------------------------------------------

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_CHRG_TMPL_DET')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_CHRG_TMPL_DET
    ADD CONSTRAINT DF_TBL_CHRG_TMPL_DET_ROWID
    DEFAULT (NEXT VALUE FOR seq_CHRG_TMPL_DET) FOR row_id;
END
GO


---------------------------------------------------------
-- STEP 5: RESEED SEQUENCE (SYNC SEQUENCE WITH MAX ROW_ID)
---------------------------------------------------------

IF EXISTS (SELECT 1 FROM dbo.TBL_CHRG_TMPL_DET)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_CHRG_TMPL_DET;

    SET @sql = 'ALTER SEQUENCE seq_CHRG_TMPL_DET RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO