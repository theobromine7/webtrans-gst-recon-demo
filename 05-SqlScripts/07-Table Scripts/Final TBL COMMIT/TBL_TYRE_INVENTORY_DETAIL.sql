IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_Tyre_Inventory_Detail'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE TBL_Tyre_Inventory_Detail
(
    row_id INT NOT NULL,
    tyre_det2tyre_head INT NULL,
    tyre_id TEXT NULL,
    tyre_no VARCHAR(500) NULL,
    tyre_size VARCHAR(500) NULL,
    tyre_expence FLOAT NULL,
    tyre_expence_date DATE NULL,
    tyre_det2item_master INT NULL,
    tyre_det2unitapp_list INT NULL,
    model_no TEXT NULL,
    brand_name VARCHAR(500) NULL,
    serial_no VARCHAR(500) NULL,
    quantity FLOAT NULL,
    status INT NULL
);
END
ELSE
BEGIN
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Detail','tyre_det2tyre_head','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Detail','tyre_id','TEXT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Detail','tyre_no','VARCHAR(500)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Detail','tyre_size','VARCHAR(500)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Detail','tyre_expence','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Detail','tyre_expence_date','DATE',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Detail','tyre_det2item_master','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Detail','tyre_det2unitapp_list','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Detail','model_no','TEXT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Detail','brand_name','VARCHAR(500)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Detail','serial_no','VARCHAR(500)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Detail','quantity','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Detail','status','INT',1;
End
Go

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_Tyre_Inventory_Detail'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_Tyre_Inventory_Detail', 
        @sSeqName   = 'seq_Tyre_Inventory_Detail';

    GRANT UPDATE ON OBJECT::seq_Tyre_Inventory_Detail TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_Tyre_Inventory_Detail')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_Tyre_Inventory_Detail
    ADD CONSTRAINT DF_TBL_Tyre_Inventory_Detail_ROWID
    DEFAULT (NEXT VALUE FOR seq_Tyre_Inventory_Detail) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.TBL_Tyre_Inventory_Detail)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_Tyre_Inventory_Detail;

    SET @sql = 'ALTER SEQUENCE seq_Tyre_Inventory_Detail RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO