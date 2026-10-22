IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_CHALLEN_DETAILS_SALES'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_CHALLEN_DETAILS_SALES](
	[row_id] [int] NOT NULL,
    chal_for2chal_head INT NULL,
    chal_for2challr_head INT NULL,
    TDS FLOAT NULL,
    Deduction FLOAT NULL,
    BookingAmount FLOAT NULL,
    AdditionalCharges FLOAT NULL,
    CSAmount FLOAT NULL,
    RecievedAmount FLOAT NULL,
    Receiver VARCHAR(250) NULL,
    createdate DATETIME NULL,
    updatedate DATETIME NULL,
    CGST FLOAT NULL,
    SGST FLOAT NULL,
    IGST FLOAT NULL,
    last_lr_ops_status2app_elm INT NULL,
    grand_Total FLOAT NULL,
    Discount FLOAT NULL,
    _f_obj_id INT NULL,
    phn_no NVARCHAR(30) NULL,
    Unit NVARCHAR(100) NULL,
    Rate FLOAT NULL,
    Description NVARCHAR(510) NULL,
    IsGstApplicable BIT NULL,
    ReportingDate DATETIME NULL,
    UnloadDate DATETIME NULL,
    TruckNo NVARCHAR(100) NULL,
    Days INT NULL,
    cha_det2chrg_hd INT NULL,
    Quantity FLOAT NULL,
    Lr_Id NVARCHAR(100) NULL,
    UGST FLOAT NULL,
 CONSTRAINT [PK_TBL_CHALLEN_DETAILS_SALES_1] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY]
END
ELSE
BEGIN
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_DETAILS_SALES','chal_for2chal_head','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_DETAILS_SALES','chal_for2challr_head','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_DETAILS_SALES','TDS','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_DETAILS_SALES','Deduction','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_DETAILS_SALES','BookingAmount','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_DETAILS_SALES','AdditionalCharges','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_DETAILS_SALES','CSAmount','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_DETAILS_SALES','RecievedAmount','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_DETAILS_SALES','Receiver','VARCHAR(250)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_DETAILS_SALES','createdate','DATETIME',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_DETAILS_SALES','updatedate','DATETIME',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_DETAILS_SALES','CGST','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_DETAILS_SALES','SGST','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_DETAILS_SALES','IGST','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_DETAILS_SALES','last_lr_ops_status2app_elm','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_DETAILS_SALES','grand_Total','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_DETAILS_SALES','Discount','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_DETAILS_SALES','_f_obj_id','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_DETAILS_SALES','phn_no','NVARCHAR(30)',1;
--EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_DETAILS_SALES','Unit','NVARCHAR(100)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_DETAILS_SALES','Rate','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_DETAILS_SALES','Description','NVARCHAR(510)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_DETAILS_SALES','IsGstApplicable','BIT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_DETAILS_SALES','ReportingDate','DATETIME',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_DETAILS_SALES','UnloadDate','DATETIME',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_DETAILS_SALES','TruckNo','NVARCHAR(100)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_DETAILS_SALES','Days','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_DETAILS_SALES','cha_det2chrg_hd','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_DETAILS_SALES','Quantity','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_DETAILS_SALES','Lr_Id','NVARCHAR(100)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_DETAILS_SALES','UGST','FLOAT',1;
End
Go

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_CHALLEN_DETAILS_SALES'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_CHALLEN_DETAILS_SALES', 
        @sSeqName   = 'seq_CHALLEN_DETAILS_SALES';

    GRANT UPDATE ON OBJECT::seq_CHALLEN_DETAILS_SALES TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_CHALLEN_DETAILS_SALES')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_CHALLEN_DETAILS_SALES
    ADD CONSTRAINT DF_TBL_CHALLEN_DETAILS_SALES_ROWID
    DEFAULT (NEXT VALUE FOR seq_CHALLEN_DETAILS_SALES) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.TBL_CHALLEN_DETAILS_SALES)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_CHALLEN_DETAILS_SALES;

    SET @sql = 'ALTER SEQUENCE seq_CHALLEN_DETAILS_SALES RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO


ALTER TABLE dbo.TBL_CHALLEN_DETAILS_SALES
ALTER COLUMN Unit INT NULL;
GO

