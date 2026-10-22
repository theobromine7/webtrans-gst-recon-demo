IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_PAYMENT_RECEIPTS'
)
BEGIN
CREATE TABLE [dbo].[TBL_PAYMENT_RECEIPTS](
	[row_id] [int] NOT NULL,
    billdate DATETIME2 NULL,
    receipt_type VARCHAR(50) NULL,
    chq_dt DATETIME2 NULL,
    chq_no VARCHAR(50) NULL,
    chq_bank VARCHAR(100) NULL,
    bill_number VARCHAR(50) NULL,
    status INT NULL,
    reserv1 VARCHAR(50) NULL,
    reserv3 INT NULL,
    reserv4 FLOAT NULL,
    receipt_type2app_elm INT NULL,
    bill_for2bus_cust INT NULL,
    bill_type2app_elm INT NULL,
    bill_createdfor2bus_acc INT NULL,
    bill_createdfor2bus_dept INT NULL,
    bill_createdby2user INT NULL,
    trans_against INT NULL,
    trans_nature INT NULL,
    total_inv_rec_amt FLOAT NULL,
    total_inv_est_amt FLOAT NULL,
    note TEXT NULL,
    chq_bank2ledgers INT NULL,
    is_edit INT NULL,
    bill_recfor2branch INT NULL,
    _f_row_id INT NULL,
    _f_obj_id INT NULL,
    deposit_slip TEXT NULL,
    slip_date DATETIME2 NULL,
    payment_advise TEXT NULL,
    payment_date DATETIME2 NULL,
    trans_no VARCHAR(150) NULL,
    pos_id VARCHAR(150) NULL,
    chqamount FLOAT NULL,
    bill_remarks TEXT NULL,
    bankchrgamt FLOAT NULL,
    createdDate DATETIME NULL,
    updatedDate DATETIME NULL,
    createdBy INT NULL,
    updatedBy INT NULL,
    createdIp VARCHAR(50) NULL,
    updatedIp VARCHAR(50) NULL,
    createdBranch INT NULL,
    updatedBranch INT NULL,
    entry_date DATETIME NULL,
    isFinal BIT NULL,
    OnAccount BIT NULL,
    OnAccountAmt FLOAT NULL,
    on_account_settled_amount FLOAT NULL,
    uploadimg_cnt INT NULL,
    attachment_id VARCHAR(50) NULL,
    not_allow INT NULL,
    net_pay FLOAT NULL
 CONSTRAINT [PK_tbl_payment_receipts] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY],
 CONSTRAINT [uniquePayRec_id] UNIQUE NONCLUSTERED 
(
	[bill_number] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
END
ELSE
BEGIN
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','row_id','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','billdate','DATETIME2',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','receipt_type','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','chq_dt','DATETIME2',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','chq_no','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','chq_bank','VARCHAR(100)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','bill_number','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','status','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','reserv1','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','reserv3','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','reserv4','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','receipt_type2app_elm','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','bill_for2bus_cust','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','bill_type2app_elm','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','bill_createdfor2bus_acc','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','bill_createdfor2bus_dept','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','bill_createdby2user','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','trans_against','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','trans_nature','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','total_inv_rec_amt','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','total_inv_est_amt','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','note','TEXT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','chq_bank2ledgers','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','is_edit','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','bill_recfor2branch','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','_f_row_id','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','_f_obj_id','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','deposit_slip','TEXT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','slip_date','DATETIME2',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','payment_advise','TEXT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','payment_date','DATETIME2',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','trans_no','VARCHAR(150)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','pos_id','VARCHAR(150)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','chqamount','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','bill_remarks','TEXT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','bankchrgamt','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','createdDate','DATETIME',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','updatedDate','DATETIME',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','createdBy','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','updatedBy','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','createdIp','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','updatedIp','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','createdBranch','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','updatedBranch','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','entry_date','DATETIME',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','isFinal','BIT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','OnAccount','BIT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','OnAccountAmt','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','on_account_settled_amount','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','uploadimg_cnt','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','attachment_id','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','not_allow','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_RECEIPTS','net_pay','FLOAT',1;
End
Go

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_Payment_receipts'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_PAYMENT_RECEIPTS', 
        @sSeqName   = 'seq_Payment_receipts';

    GRANT UPDATE ON OBJECT::seq_Payment_receipts TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_PAYMENT_RECEIPTS')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_PAYMENT_RECEIPTS
    ADD CONSTRAINT DF_TBL_PAYMENT_RECEIPTS_ROWID
    DEFAULT (NEXT VALUE FOR seq_Payment_receipts) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.TBL_PAYMENT_RECEIPTS)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_PAYMENT_RECEIPTS;

    SET @sql = 'ALTER SEQUENCE seq_Payment_receipts RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO
