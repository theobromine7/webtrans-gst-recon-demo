IF NOT EXISTS (
    SELECT 1 
    FROM sys.objects 
    WHERE object_id = OBJECT_ID(N'[dbo].[TBL_PURCHASE_ORDER_DETAILS]') 
    AND type = N'U'
)
BEGIN
CREATE TABLE TBL_PURCHASE_ORDER_DETAILS(  
	[row_id] [int] NOT NULL,
    row_id2purchase_order_head INT,
    row_id2item_master INT,
    unit2app_list_elm INT,
    quantity INT,
    rate FLOAT,
    amount FLOAT,
    discount FLOAT,
    cgst FLOAT,
    sgst FLOAT,
    igst FLOAT,
    ugst FLOAT,
    grand_amount FLOAT,
    PerSGST FLOAT,
    PerIGST FLOAT,
    PerCGST FLOAT,
    PerUGST FLOAT,
    hsn VARCHAR(30),
    cost_center INT,
    taxable_Amount FLOAT,
    net_Amount FLOAT,
    req_detailrow_id2purchase_det INT
    
 CONSTRAINT [PK_Tbl_Purchase_Order_Details] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY]
END
ELSE
BEGIN
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_DETAILS','row_id','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_DETAILS','row_id2purchase_order_head','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_DETAILS','row_id2item_master','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_DETAILS','unit2app_list_elm','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_DETAILS','quantity','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_DETAILS','rate','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_DETAILS','amount','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_DETAILS','discount','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_DETAILS','cgst','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_DETAILS','sgst','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_DETAILS','igst','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_DETAILS','ugst','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_DETAILS','grand_amount','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_DETAILS','PerSGST','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_DETAILS','PerIGST','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_DETAILS','PerCGST','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_DETAILS','PerUGST','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_DETAILS','hsn','VARCHAR(30)',30;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_DETAILS','cost_center','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_DETAILS','taxable_Amount','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_DETAILS','net_Amount','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PURCHASE_ORDER_DETAILS','req_detailrow_id2purchase_det','INT',0;
End
Go

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_purchase_Order_Det'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_PURCHASE_ORDER_DETAILS', 
        @sSeqName   = 'seq_purchase_Order_Det';

    GRANT UPDATE ON OBJECT::seq_purchase_Order_Det TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_PURCHASE_ORDER_DETAILS')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_PURCHASE_ORDER_DETAILS
    ADD CONSTRAINT DF_TBL_PURCHASE_ORDER_DETAILS_ROWID
    DEFAULT (NEXT VALUE FOR seq_purchase_Order_Det) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.TBL_PURCHASE_ORDER_DETAILS)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_PURCHASE_ORDER_DETAILS;

    SET @sql = 'ALTER SEQUENCE seq_purchase_Order_Det RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO



ALTER TABLE TBL_PURCHASE_ORDER_DETAILS
ALTER COLUMN cost_center INT NULL;

ALTER TABLE TBL_PURCHASE_ORDER_DETAILS
ALTER COLUMN req_detailrow_id2purchase_det INT NULL;




