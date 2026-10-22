IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_Battery_Detail'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
Create TABLE [dbo].TBL_Battery_Detail(
	[row_id] [int] NOT NULL,
    battery_det2battery_head INT NULL,
    battery_no VARCHAR(500) NULL,
    battery_size VARCHAR(500) NULL,
    battery_expence FLOAT NULL,
    battery_expence_date DATE NULL,
    battery_det2item_master INT NULL,
    model_no TEXT NULL,
    brand_name VARCHAR(500) NULL,
    capacityAh FLOAT NULL,
    voltage FLOAT NULL,
    manufacture_date DATE NULL,
    expiry_date DATE NULL,
    serial_no VARCHAR(500) NULL,
    quantity FLOAT NULL,
    rate FLOAT NULL,
    status INT NULL
	
 CONSTRAINT [PK_TBL_battery_Inventory_Detail] PRIMARY KEY CLUSTERED 
(
	[row_id] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, FILLFACTOR = 90) ON [PRIMARY]
) ON [PRIMARY]
END
ELSE
BEGIN
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Battery_Detail','battery_det2battery_head','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Battery_Detail','battery_no','VARCHAR(500)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Battery_Detail','battery_size','VARCHAR(500)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Battery_Detail','battery_expence','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Battery_Detail','battery_expence_date','DATE',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Battery_Detail','battery_det2item_master','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Battery_Detail','model_no','TEXT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Battery_Detail','brand_name','VARCHAR(500)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Battery_Detail','capacityAh','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Battery_Detail','voltage','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Battery_Detail','manufacture_date','DATE',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Battery_Detail','expiry_date','DATE',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Battery_Detail','serial_no','VARCHAR(500)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Battery_Detail','quantity','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Battery_Detail','rate','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Battery_Detail','status','INT',1;
End
Go

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_Battery_Detail'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_Battery_Detail', 
        @sSeqName   = 'seq_Battery_Detail';

    GRANT UPDATE ON OBJECT::seq_Battery_Detail TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_Battery_Detail')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_Battery_Detail
    ADD CONSTRAINT DF_TBL_Battery_Detail_ROWID
    DEFAULT (NEXT VALUE FOR seq_Battery_Detail) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.TBL_Battery_Detail)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_Battery_Detail;

    SET @sql = 'ALTER SEQUENCE seq_Battery_Detail RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO
