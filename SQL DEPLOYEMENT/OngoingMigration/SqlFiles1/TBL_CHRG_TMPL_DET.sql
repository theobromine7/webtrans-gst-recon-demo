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