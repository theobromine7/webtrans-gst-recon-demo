IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_CHALLEN_CHARGES_SALES'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE [dbo].[TBL_CHALLEN_CHARGES_SALES](
	[row_id] [int] NOT NULL,
    charges_amount FLOAT,
    reserv2 TEXT,
    reserv3 VARCHAR(100),
    reserv4 INT,
    chal_charges2charg_head INT,
    chal_for2chal_head INT,
    reserv5 FLOAT,
    reserv6 FLOAT,
    chal_chrg_bp2app_elm INT,
    chal_for2challr_head INT,
    createdate DATETIME2,
    updatedate DATETIME2,
    _f_row_id INT,
    _f_obj_id INT,
    is_aux INT,
    qty VARCHAR(25),
    unit VARCHAR(25),
    rate VARCHAR(25),
    description TEXT,
    start_km VARCHAR(25),
    end_km VARCHAR(25),
    is_allow INT
 CONSTRAINT [PK_tbl_challen_details_sales] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
END
ELSE
BEGIN
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_CHARGES_SALES','charges_amount','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_CHARGES_SALES','reserv2','TEXT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_CHARGES_SALES','reserv3','VARCHAR(100)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_CHARGES_SALES','reserv4','VARCHAR(100)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_CHARGES_SALES','chal_charges2charg_head','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_CHARGES_SALES','chal_for2chal_head','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_CHARGES_SALES','reserv5','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_CHARGES_SALES','reserv6','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_CHARGES_SALES','chal_chrg_bp2app_elm','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_CHARGES_SALES','chal_for2challr_head','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_CHARGES_SALES','createdate','DATETIME2',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_CHARGES_SALES','updatedate','DATETIME2',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_CHARGES_SALES','_f_row_id','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_CHARGES_SALES','is_aux','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_CHARGES_SALES','qty','VARCHAR(25)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_CHARGES_SALES','unit','VARCHAR(25)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_CHARGES_SALES','rate','VARCHAR(25)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_CHARGES_SALES','description','TEXT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_CHARGES_SALES','start_km','VARCHAR(25)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_CHARGES_SALES','end_km','VARCHAR(25)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CHALLEN_CHARGES_SALES','is_allow','INT',1;
End
Go

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_CHALLEN_CHARGES_SALES'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_CHALLEN_CHARGES_SALES', 
        @sSeqName   = 'seq_CHALLEN_CHARGES_SALES';

    GRANT UPDATE ON OBJECT::seq_CHALLEN_CHARGES_SALES TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_CHALLEN_CHARGES_SALES')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_CHALLEN_CHARGES_SALES
    ADD CONSTRAINT DF_TBL_CHALLEN_CHARGES_SALES_ROWID
    DEFAULT (NEXT VALUE FOR seq_CHALLEN_CHARGES_SALES) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.TBL_CHALLEN_CHARGES_SALES)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_CHALLEN_CHARGES_SALES;

    SET @sql = 'ALTER SEQUENCE seq_CHALLEN_CHARGES_SALES RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO


