
IF NOT EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE object_id = OBJECT_ID(N'[dbo].[TBL_PURCHASE_ORDER_HEAD]') 
    AND type = N'U'
)
BEGIN

CREATE TABLE [dbo].[TBL_PURCHASE_ORDER_HEAD](   
	[row_id] [int]  NOT NULL,
    po_number VARCHAR(50),
    row_id2supplier INT,
    supplier_contact2partyContact INT,
    ship_from_address VARCHAR(500),
    ref_quot_no VARCHAR(50),
    req_no VARCHAR(50),
    po2created_branch INT,
    total_amount FLOAT,
    total_discount FLOAT,
    total_cgst FLOAT,
    total_sgst FLOAT,
    total_igst FLOAT,
    total_ugst FLOAT,
    grand_amount FLOAT,
    po_status2app_list_elm INT,
    supply_type VARCHAR(50),
    item_type VARCHAR(50),
    tds_per_row_id INT,
    total_tds FLOAT,
    row_id2challen_head INT,
    tds_per FLOAT,
    rounding_amount FLOAT,
    final_grand_amount FLOAT,
    IsFinal BIT,
    create_date DATETIME2,
    update_date DATETIME2,
    createdby_user INT,
    updatedby_user INT,
    createdIP NVARCHAR(100),
    updatedIP NVARCHAR(100),
    createdby_branch NVARCHAR(100),
    updatedby_branch NVARCHAR(100),
    po_date DATETIME2,
    tdsnature2tds_detail INT,
    state_2state INT,
    gst_type2app_elm INT,
    sup_bill_no VARCHAR(50),
    remarks VARCHAR(500),
    termsandcon VARCHAR(1000),
    Sup_bill_date DATETIME2,
    item_nature2app_elm INT,
    uploadimg_cnt INT,
    attachment_id VARCHAR(100)
 CONSTRAINT [PK_Tbl_Purchase_Order_Head] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY]
END
ELSE
BEGIN
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','row_id','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','po_number','VARCHAR(50)',50;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','row_id2supplier','INT',0;
--EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','supplier_contact2partyContact','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','ship_from_address','VARCHAR(500)',500;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','ref_quot_no','VARCHAR(50)',50;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','req_no','VARCHAR(50)',50;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','po2created_branch','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','total_amount','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','total_discount','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','total_cgst','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','total_sgst','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','total_igst','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','total_ugst','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','grand_amount','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','po_status2app_list_elm','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','supply_type','VARCHAR(50)',50;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','item_type','VARCHAR(50)',50;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','tds_per_row_id','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','total_tds','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','row_id2challen_head','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','tds_per','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','rounding_amount','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','final_grand_amount','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','IsFinal','BIT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','create_date','DATETIME2',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','update_date','DATETIME2',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','createdby_user','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','updatedby_user','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','createdIP','NVARCHAR(100)',100;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','updatedIP','NVARCHAR(100)',100;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','createdby_branch','NVARCHAR(100)',100;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','updatedby_branch','NVARCHAR(100)',100;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','po_date','DATETIME2',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','tdsnature2tds_detail','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','state_2state','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','gst_type2app_elm','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','sup_bill_no','VARCHAR(50)',50;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','remarks','VARCHAR(500)',500;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','termsandcon','VARCHAR(1000)',1000;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','Sup_bill_date','DATETIME2',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','item_nature2app_elm','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','uploadimg_cnt','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','attachment_id','VARCHAR(100)',100;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_HEAD','tdspercent','FLOAT',0;

End
Go

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_purchase_Order_Head'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_PURCHASE_ORDER_HEAD', 
        @sSeqName   = 'seq_purchase_Order_Head';

    GRANT UPDATE ON OBJECT::seq_purchase_Order_Head TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_PURCHASE_ORDER_HEAD')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_PURCHASE_ORDER_HEAD
    ADD CONSTRAINT DF_TBL_PURCHASE_ORDER_HEAD_ROWID
    DEFAULT (NEXT VALUE FOR seq_purchase_Order_Head) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.TBL_PURCHASE_ORDER_HEAD)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);


    SELECT @maxId = MAX(row_id) FROM dbo.TBL_PURCHASE_ORDER_HEAD;

    SET @sql = 'ALTER SEQUENCE seq_purchase_Order_Head RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO


ALTER TABLE TBL_PURCHASE_ORDER_HEAD
ALTER COLUMN supplier_contact2partyContact INT NULL;

ALTER TABLE TBL_PURCHASE_ORDER_HEAD
ALTER COLUMN po2created_branch INT NULL;



ALTER TABLE TBL_PURCHASE_ORDER_HEAD
ALTER COLUMN tds_per_row_id INT NULL;


ALTER TABLE TBL_PURCHASE_ORDER_HEAD
ALTER COLUMN row_id2challen_head INT NULL;



ALTER TABLE TBL_PURCHASE_ORDER_HEAD
ALTER COLUMN updatedby_user INT NULL;


ALTER TABLE TBL_PURCHASE_ORDER_HEAD
ALTER COLUMN tdspercent FLOAT NULL;
