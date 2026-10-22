IF NOT EXISTS
(
    SELECT 1
    FROM sys.tables
    WHERE name = 'TBL_REPAIR_RECEIVE_HEAD'
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

    CREATE TABLE [dbo].[TBL_REPAIR_RECEIVE_HEAD](
    row_id INT NOT NULL,
    reprec_id VARCHAR(50) NULL,
    reprec_date DATETIME2 NULL,
    repair_rec_head2bus_cust INT NULL,
    reprcv_2state INT NULL,
    total_amount FLOAT NULL,
    total_discount FLOAT NULL,
    net_amount FLOAT NULL,
    remarks VARCHAR(500) NULL,
    cgst FLOAT NULL,
    sgst FLOAT NULL,
    igst FLOAT NULL,
    ugst FLOAT NULL,
    extra_amount FLOAT NULL,
    item_type VARCHAR(100) NULL,
    tds_per_row_id INT NULL,
    total_tds FLOAT NULL,
    tds_per FLOAT NULL,
    tdsnature2tds_detail INT NULL,
    final_grand_amount FLOAT NULL,
    created_date DATETIME2 NULL,
    updated_date DATETIME2 NULL,
    createdByUser INT NULL,
    updatedByUser INT NULL,
    createdIP NVARCHAR(100) NULL,
    updatedIP NVARCHAR(100) NULL,
    createdByBranch NVARCHAR(100) NULL,
    updatedByBranch NVARCHAR(100) NULL
        CONSTRAINT [PK_tbl_repair_receive_head] PRIMARY KEY CLUSTERED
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
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','row_id','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','reprec_id','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','reprec_date','DATETIME2',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','repair_rec_head2bus_cust','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','reprcv_2state','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','total_amount','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','total_discount','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','net_amount','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','remarks','VARCHAR(500)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','cgst','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','sgst','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','igst','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','ugst','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','extra_amount','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','item_type','VARCHAR(100)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','tds_per_row_id','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','total_tds','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','tds_per','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','tdsnature2tds_detail','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','final_grand_amount','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','created_date','DATETIME2',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','updated_date','DATETIME2',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','createdByUser','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','updatedByUser','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','createdIP','NVARCHAR(100)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','updatedIP','NVARCHAR(100)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','createdByBranch','NVARCHAR(100)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','updatedByBranch','NVARCHAR(100)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','row_id2repair_issue_head','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','payment_mode2app_elm','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','status2_app_list','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','IsFinal','bit',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','currency2cur','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','chq_dt','DATETIME2',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','trans_no','NVARCHAR(100)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','chq_bank2ledgers','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','uploadimg_cnt','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','attachment_id','NVARCHAR(100)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','total_taxable','FLOAT',1;
--EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','inventory2inventory','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','row_id2repair_issue_head','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','createdFinyr','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','createdAccount','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_REPAIR_RECEIVE_HEAD','createdDept','INT',0;



End
Go

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_REPAIR_RECEIVE_HEAD'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_REPAIR_RECEIVE_HEAD', 
        @sSeqName   = 'seq_REPAIR_RECEIVE_HEAD';

    GRANT UPDATE ON OBJECT::seq_REPAIR_RECEIVE_HEAD TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_REPAIR_RECEIVE_HEAD')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_REPAIR_RECEIVE_HEAD
    ADD CONSTRAINT DF_TBL_REPAIR_RECEIVE_HEAD_ROWID
    DEFAULT (NEXT VALUE FOR seq_REPAIR_RECEIVE_HEAD) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.TBL_REPAIR_RECEIVE_HEAD)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_REPAIR_RECEIVE_HEAD;

    SET @sql = 'ALTER SEQUENCE seq_REPAIR_RECEIVE_HEAD RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO