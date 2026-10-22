IF NOT EXISTS
(
    SELECT 1
    FROM sys.tables
    WHERE name = 'TBL_REPAIR_RECEIVE_DETAIL'
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

    CREATE TABLE [dbo].[TBL_REPAIR_RECEIVE_DETAIL](
    row_id INT NOT NULL,
    row_id2rpr_rcv_head INT NULL,
    row_id2item_master INT NULL,
    hsn VARCHAR(30) NULL,
    unit2app_list_elm INT NULL,
    quantity FLOAT NULL,
    rate FLOAT NULL,
    amount FLOAT NULL,
    discount FLOAT NULL,
    taxable_Amount FLOAT NULL,
    cgst FLOAT NULL,
    sgst FLOAT NULL,
    igst FLOAT NULL,
    ugst FLOAT NULL,
    PerSGST FLOAT NULL,
    PerIGST FLOAT NULL,
    PerCGST FLOAT NULL,
    PerUGST FLOAT NULL,
    cost_center INT NULL,
    extra_Amount FLOAT NULL,
    grand_amount FLOAT NULL
        CONSTRAINT [PK_TBL_REPAIR_RECEIVE_Detail] PRIMARY KEY CLUSTERED
        (
            row_id ASC
        )
        WITH
        (
            PAD_INDEX = OFF,
            STATISTICS_NORECOMPUTE = OFF,
            IGNORE_DUP_KEY = OFF,
            ALLOW_ROW_LOCKS = ON,
            ALLOW_PAGE_LOCKS = ON,
            FILLFACTOR = 90
        )
    ) ON [PRIMARY]
END
ELSE
BEGIN
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_DETAIL','row_id','INT',0
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_DETAIL','row_id2rpr_rcv_head','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_DETAIL','row_id2item_master','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_DETAIL','hsn','VARCHAR(30)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_DETAIL','unit2app_list_elm','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_DETAIL','quantity','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_DETAIL','rate','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_DETAIL','amount','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_DETAIL','discount','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_DETAIL','taxable_Amount','FLOAT',1
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_DETAIL','cgst','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_DETAIL','sgst','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_DETAIL','igst','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_DETAIL','ugst','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_DETAIL','PerSGST','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_DETAIL','PerIGST','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_DETAIL','PerCGST','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_DETAIL','PerUGST','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_DETAIL','cost_center','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_DETAIL','extra_Amount','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_DETAIL','grand_amount','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_DETAIL','inventory2inventory','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_DETAIL','row_id2repair_issue_details','INT',1;



END

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_REPAIR_RECEIVE_Detail'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_REPAIR_RECEIVE_DETAIL', 
        @sSeqName   = 'seq_REPAIR_RECEIVE_Detail';

    GRANT UPDATE ON OBJECT::seq_REPAIR_RECEIVE_Detail TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_REPAIR_RECEIVE_DETAIL')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_REPAIR_RECEIVE_DETAIL
    ADD CONSTRAINT DF_TBL_REPAIR_RECEIVE_DETAIL_ROWID
    DEFAULT (NEXT VALUE FOR seq_REPAIR_RECEIVE_Detail) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.TBL_REPAIR_RECEIVE_DETAIL)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_REPAIR_RECEIVE_DETAIL;

    SET @sql = 'ALTER SEQUENCE seq_REPAIR_RECEIVE_Detail RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO