IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_GRN_DETAIL'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
Create TABLE [dbo].[TBL_GRN_DETAIL](
	[row_id] [int] NOT NULL,
    quantity INT,
    amount FLOAT,
    rate FLOAT,
    cgst FLOAT,
    sgst FLOAT,
    igst FLOAT,
    ugst FLOAT,
    discount FLOAT,
    stock_det2item_master INT,
    stock_det2stock_head INT,
    stock_det2unitapp_list INT,
    tyre_no VARCHAR(100),
    tcs FLOAT,
    cost_center2cost_centres VARCHAR(100),
    serial_no INT,
    perSGST FLOAT,
    perIGST FLOAT,
    perCGST FLOAT,
    perUGST FLOAT,
    hsn VARCHAR(50),
    taxable_Amount FLOAT,
    net_Amount FLOAT,
    row_id2po_details INT,
	grn2itm_purchase Int Null
 CONSTRAINT [PK_TBL_GRN_DETAIL] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY]
END
ELSE
BEGIN
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_DETAIL','quantity','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_DETAIL','amount','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_DETAIL','rate','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_DETAIL','cgst','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_DETAIL','sgst','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_DETAIL','igst','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_DETAIL','ugst','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_DETAIL','discount','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_DETAIL','stock_det2item_master','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_DETAIL','stock_det2stock_head','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_DETAIL','stock_det2unitapp_list','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_DETAIL','tyre_no','VARCHAR(100)',100;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_DETAIL','tcs','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_DETAIL','cost_center2cost_centres','VARCHAR(100)',100;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_DETAIL','serial_no','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_DETAIL','perSGST','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_DETAIL','perIGST','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_DETAIL','perCGST','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_DETAIL','perUGST','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_DETAIL','hsn','VARCHAR(50)',50;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_DETAIL','taxable_Amount','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_DETAIL','net_Amount','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_DETAIL','row_id2po_details','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'Tbl_GRN_DETAIL','grn2itm_purchase','INT',1;
End
Go

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_Grn_Detail'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_GRN_DETAIL', 
        @sSeqName   = 'seq_Grn_Detail';

    GRANT UPDATE ON OBJECT::seq_Grn_Detail TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_GRN_DETAIL')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_GRN_DETAIL
    ADD CONSTRAINT DF_TBL_GRN_DETAIL_ROWID
    DEFAULT (NEXT VALUE FOR seq_Grn_Detail) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.TBL_GRN_DETAIL)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_GRN_DETAIL;

    SET @sql = 'ALTER SEQUENCE seq_Grn_Detail RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO



