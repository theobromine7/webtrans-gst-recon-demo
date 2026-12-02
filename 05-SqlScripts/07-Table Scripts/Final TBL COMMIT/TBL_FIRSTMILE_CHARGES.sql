IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_FIRSTMILE_CHARGES'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN  
CREATE TABLE [dbo].[TBL_FIRSTMILE_CHARGES](
	[row_id] [int] NOT NULL,
	[amount] [float] NULL,
    remark TEXT NULL,
    fm_purchase_chrg2fm_head INT NULL,
    fm_purchase_chrg2chrg_head INT NULL,
    fm_purchase_chrg2challen_head INT NULL,
    fm_chrg_bill_rec2bil_receipt INT NULL,
    fm_against_bp2app_elm INT NULL,
    fm_charges2reason INT NULL
 CONSTRAINT [PK_tbl_FIRSTMILE_charges] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
END
ELSE
BEGIN
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_CHARGES','amount','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_CHARGES','remark','TEXT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_CHARGES','fm_purchase_chrg2fm_head','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_CHARGES','fm_purchase_chrg2chrg_head','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_CHARGES','fm_purchase_chrg2challen_head','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_CHARGES','fm_chrg_bill_rec2bil_receipt','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_CHARGES','fm_against_bp2app_elm','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_CHARGES','fm_charges2reason','INT',1;
End
Go

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_FIRSTMILE_CHARGES'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_FIRSTMILE_CHARGES', 
        @sSeqName   = 'seq_FIRSTMILE_CHARGES';

    GRANT UPDATE ON OBJECT::seq_FIRSTMILE_CHARGES TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_FIRSTMILE_CHARGES')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_FIRSTMILE_CHARGES
    ADD CONSTRAINT DF_TBL_FIRSTMILE_CHARGES_ROWID
    DEFAULT (NEXT VALUE FOR seq_FIRSTMILE_CHARGES) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.TBL_FIRSTMILE_CHARGES)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_FIRSTMILE_CHARGES;

    SET @sql = 'ALTER SEQUENCE seq_FIRSTMILE_CHARGES RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO
