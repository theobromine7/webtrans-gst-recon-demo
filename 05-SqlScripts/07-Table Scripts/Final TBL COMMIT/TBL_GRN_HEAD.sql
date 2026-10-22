IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_GRN_HEAD'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_GRN_HEAD](
	[row_id] [int] NOT NULL,
    grn_no VARCHAR(20),
    bill_no VARCHAR(20),
    bill_date DATETIME,
    grn_date DATETIME,
    remark VARCHAR(500),
    isopening BIT,
    stock2bus_cust INT,
    Rounding_amount FLOAT,
    tyre_no VARCHAR(100),
    supplier_contact2partyContact VARCHAR(100),
    ship_from_address VARCHAR(100),
    po_number VARCHAR(100),
    row_id2po_head INT,
    stock_status2app_list_elm INT,
    IsFinal BIT,
    tdsnature2party_tdscat INT,
    total_amount FLOAT,
    createdDate DATETIME,
    updatedDate DATETIME,
    createdBy INT,
    updatedBy INT,
    createdIp VARCHAR(20),
    updatedIp VARCHAR(20),
    createdBranch INT,
    updatedBranch INT,
    stock2createdbranch INT,
    state2state INT,
    total_discount FLOAT,
    total_cgst FLOAT,
    total_sgst FLOAT,
    total_igst FLOAT,
    total_ugst FLOAT,
    grand_amount FLOAT,
    total_tds FLOAT,
    item_nature2app_elm INT,
    gst_type2app_elm INT,
    total_tcs FLOAT,
    currency2cur INT,
    payment_mode2app_elm INT,
    chq_dt DATETIME2,
    trans_no VARCHAR(50),
    chq_bank2ledgers INT
CONSTRAINT [PK_TBL_GRN_HEAD] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY]
END
ELSE
BEGIN
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','grn_no','VARCHAR(20)',20;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','bill_no','VARCHAR(20)',20;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','bill_date','DATETIME',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','grn_date','DATETIME',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','remark','VARCHAR(500)',500;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','isopening','BIT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','stock2bus_cust','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','Rounding_amount','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','tyre_no','VARCHAR(100)',100;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','supplier_contact2partyContact','VARCHAR(100)',100;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','ship_from_address','VARCHAR(100)',100;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','po_number','VARCHAR(100)',100;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','row_id2po_head','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','stock_status2app_list_elm','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','IsFinal','BIT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','tdsnature2party_tdscat','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','total_amount','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','createdDate','DATETIME',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','updatedDate','DATETIME',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','createdBy','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','updatedBy','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','createdIp','VARCHAR(20)',20;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','updatedIp','VARCHAR(20)',20;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','createdBranch','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','updatedBranch','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','stock2createdbranch','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','state2state','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','total_discount','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','total_cgst','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','total_sgst','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','total_igst','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','total_ugst','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','grand_amount','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','total_tds','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','item_nature2app_elm','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','gst_type2app_elm','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','total_tcs','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','currency2cur','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','payment_mode2app_elm','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','chq_dt','DATETIME2',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','trans_no','VARCHAR(50)',50;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','chq_bank2ledgers','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','tdspercent','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','createdFinyr','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','createdAccount','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_GRN_HEAD','createdDept','INT',0;




End
Go

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_Grn_Head'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_GRN_HEAD', 
        @sSeqName   = 'seq_Grn_Head';

    GRANT UPDATE ON OBJECT::seq_Grn_Head TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_GRN_HEAD')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_GRN_HEAD
    ADD CONSTRAINT DF_TBL_GRN_HEAD_ROWID
    DEFAULT (NEXT VALUE FOR seq_Grn_Head) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.TBL_GRN_HEAD)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_GRN_HEAD;

    SET @sql = 'ALTER SEQUENCE seq_Grn_Head RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO


ALTER TABLE TBL_GRN_HEAD
ALTER COLUMN row_id2po_head INT NULL;

ALTER TABLE TBL_GRN_HEAD
ALTER COLUMN item_nature2app_elm INT NULL;

ALTER TABLE TBL_GRN_HEAD
ALTER COLUMN currency2cur INT NULL;

ALTER TABLE TBL_GRN_HEAD
ALTER COLUMN chq_bank2ledgers INT NULL;

 ALTER TABLE TBL_GRN_HEAD
ALTER COLUMN chq_dt  DATETIME2 NULL;

ALTER TABLE TBL_GRN_HEAD
ALTER COLUMN tdspercent FLOAT NULL;