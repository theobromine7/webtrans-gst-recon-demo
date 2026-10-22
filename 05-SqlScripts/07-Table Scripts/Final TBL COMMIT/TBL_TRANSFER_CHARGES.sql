IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_TRANSFER_CHARGES'
)
BEGIN
CREATE TABLE [dbo].[TBL_TRANSFER_CHARGES](
	[row_id] [int] NOT NULL,
    amount FLOAT,
    paid_dt DATETIME2,
    billedas_type_id INT,
    paid_status INT,
    foc_row_id INT,
    foc_obj_id INT,
    trans_chrg2challen_head INT,
    trans_chrg_hd2chrg_hd INT,
    trans_chrg_det2trans_head INT,
    trans_chrg_to_be_paidby2bus_cust INT,
    trans_chrg_owner2branch INT,
    trans_chrg_bp2app_elm INT,
    trans_chrg_bill_rec2bil_receipt INT,
    trans_against_bp2app_elm INT,
    trans_charges2reason INT
 CONSTRAINT [PK_tbl_transfer_charges] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
END
ELSE
BEGIN
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_CHARGES','amount','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_CHARGES','paid_dt','DATETIME2',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_CHARGES','billedas_type_id','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_CHARGES','paid_status','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_CHARGES','foc_row_id','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_CHARGES','foc_obj_id','INT',0;
--EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_CHARGES','trans_chrg2challen_head','INT',0;
--EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_CHARGES','trans_chrg_hd2chrg_hd','INT',0;
--EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_CHARGES','trans_chrg_det2trans_head','INT',0;
--EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_CHARGES','trans_chrg_to_be_paidby2bus_cust','INT',0;
--EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_CHARGES','trans_chrg_owner2branch','INT',0;
--EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_CHARGES','trans_chrg_bp2app_elm','INT',0;
--EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_CHARGES','trans_chrg_bill_rec2bil_receipt','INT',0;
--EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_CHARGES','trans_against_bp2app_elm','INT',0;
--EXEC lgt_sp_AddColumnIfNotExists 'TBL_TRANSFER_CHARGES','trans_charges2reason','INT',0;


    ALTER TABLE dbo.TBL_TRANSFER_CHARGES
    ALTER COLUMN amount FLOAT NULL;

    ALTER TABLE dbo.TBL_TRANSFER_CHARGES
    ALTER COLUMN paid_dt DATETIME2 NULL;

    ALTER TABLE dbo.TBL_TRANSFER_CHARGES
    ALTER COLUMN billedas_type_id INT NULL;

    ALTER TABLE dbo.TBL_TRANSFER_CHARGES
    ALTER COLUMN paid_status INT NULL;

    ALTER TABLE dbo.TBL_TRANSFER_CHARGES
    ALTER COLUMN foc_row_id INT NULL;

    ALTER TABLE dbo.TBL_TRANSFER_CHARGES
    ALTER COLUMN foc_obj_id INT NULL;
End
Go

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_TRANSFER_CHARGES'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_TRANSFER_CHARGES', 
        @sSeqName   = 'seq_TRANSFER_CHARGES';

    GRANT UPDATE ON OBJECT::seq_TRANSFER_CHARGES TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_TRANSFER_CHARGES')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_TRANSFER_CHARGES
    ADD CONSTRAINT DF_TBL_TRANSFER_CHARGES_ROWID
    DEFAULT (NEXT VALUE FOR seq_TRANSFER_CHARGES) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.TBL_TRANSFER_CHARGES)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_TRANSFER_CHARGES;

    SET @sql = 'ALTER SEQUENCE seq_TRANSFER_CHARGES RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO


