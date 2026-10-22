
IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_PAYMENT_CHALLANS_DET'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_PAYMENT_CHALLANS_DET](
    row_id INT NOT NULL,
    amount FLOAT NULL,
    bill_chal_det2bill_receipt INT NULL,
    bill_chal2challan INT NULL,
    balance FLOAT NULL,
    tds FLOAT NULL,
    excess_amt FLOAT NULL,
    recd_amt FLOAT NULL,
    bill_rec2trip_head INT NULL,
    bill_rec2trip_close INT NULL,
    pay_type2app_elm INT NULL,
    deduction FLOAT NULL,
    _f_row_id INT NULL,
    f_obj_id INT NULL,
    _f_obj_id INT NULL
 CONSTRAINT [PK_tbl_payment_challans_det] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY]
END
ELSE
BEGIN
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_CHALLANS_DET','row_id','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_CHALLANS_DET','amount','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_CHALLANS_DET','bill_chal_det2bill_receipt','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_CHALLANS_DET','bill_chal2challan','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_CHALLANS_DET','balance','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_CHALLANS_DET','tds','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_CHALLANS_DET','excess_amt','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_CHALLANS_DET','recd_amt','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_CHALLANS_DET','bill_rec2trip_head','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_CHALLANS_DET','bill_rec2trip_close','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_CHALLANS_DET','pay_type2app_elm','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_CHALLANS_DET','deduction','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_CHALLANS_DET','_f_row_id','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_CHALLANS_DET','f_obj_id','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_PAYMENT_CHALLANS_DET','_f_obj_id','INT',1;
End
Go

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_Payment_challans_det'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_PAYMENT_CHALLANS_DET', 
        @sSeqName   = 'seq_Payment_challans_det';

    GRANT UPDATE ON OBJECT::seq_Payment_challans_det TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_PAYMENT_CHALLANS_DET')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_PAYMENT_CHALLANS_DET
    ADD CONSTRAINT DF_TBL_PAYMENT_CHALLANS_DET_ROWID
    DEFAULT (NEXT VALUE FOR seq_Payment_challans_det) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.TBL_PAYMENT_CHALLANS_DET)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_PAYMENT_CHALLANS_DET;

    SET @sql = 'ALTER SEQUENCE seq_Payment_challans_det RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO


