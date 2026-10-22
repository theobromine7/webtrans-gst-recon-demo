IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_FIRSTMILE_DET'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN  
CREATE TABLE [dbo].[TBL_FIRSTMILE_DET](
	[row_id] [int] NOT NULL,
    linked_dt DATETIME2 NULL,
    fm_det2fm_head INT NULL,
    fm_det2lr_head INT NULL,
    walkin_partyname VARCHAR(MAX) NULL,
    fm_walkinparty2lr_head INT NULL,
    fm_challen2challen_head INT NULL,
    LR_OPS_STATUS2APP_ELM INT NULL,
    ret_reason2reason_Master INT NULL
 CONSTRAINT [PK_tbl_firstmile_det] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
END
ELSE
BEGIN
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_DET','linked_dt','DATETIME2',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_DET','fm_det2fm_head','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_DET','fm_det2lr_head','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_DET','walkin_partyname','VARCHAR(MAX)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_DET','fm_walkinparty2lr_head','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_DET','fm_challen2challen_head','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_DET','LR_OPS_STATUS2APP_ELM','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_FIRSTMILE_DET','ret_reason2reason_Master','INT',1;
End
Go

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_FIRSTMILE_DET'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_FIRSTMILE_DET', 
        @sSeqName   = 'seq_FIRSTMILE_DET';

    GRANT UPDATE ON OBJECT::seq_FIRSTMILE_DET TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_FIRSTMILE_DET')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_FIRSTMILE_DET
    ADD CONSTRAINT DF_TBL_FIRSTMILE_DET_ROWID
    DEFAULT (NEXT VALUE FOR seq_FIRSTMILE_DET) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.TBL_FIRSTMILE_DET)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_FIRSTMILE_DET;

    SET @sql = 'ALTER SEQUENCE seq_FIRSTMILE_DET RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO
