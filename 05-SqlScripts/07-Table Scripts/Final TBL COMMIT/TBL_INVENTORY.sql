---------------------------------------------------------
-- STEP 1: CREATE TABLE (IF NOT EXISTS)
-- Creates table only if it does not exist
---------------------------------------------------------
IF NOT EXISTS 
(
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_INVENTORY' 
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

CREATE TABLE [dbo].[TBL_INVENTORY]
(
	row_id INT PRIMARY KEY,
	[quantity] FLOAT NULL,
	[amount] FLOAT NULL,
	[rate] FLOAT NULL,
	[cgst] FLOAT NULL,
	[sgst] FLOAT NULL,
	[igst] FLOAT NULL,
	[ugst] FLOAT NULL,
	[discount] FLOAT NULL,
	[stock_det2item_master] INT NULL,
	[stock_det2stock_head] INT NULL,
	[stock_det2unitapp_list] INT NULL,
	[tyre_no] VARCHAR(500) NULL,
	[tcs] FLOAT NULL,
	[cost_center2cost_centres] VARCHAR(500) NULL,
	[serial_no] INT NOT NULL,
	[poqty2pohead] INT NULL,
	[balancepoqty2pohead] INT NULL,
	[assigneeType] INT NULL,
	[assignee] INT NULL,
	[stock_det2purchase_master] INT NULL,
	[row_id2purchase_order_head] INT NULL,
	[inv2grndet] INT NULL,
	[inv2grnhead] INT NULL,
	[_f_obj_id] INT NULL,
	[_f_row_id] INT NULL,
	[_f_det_row_id] INT NULL,
	[_f_obj] VARCHAR(100) NULL,
	[branch2branch] INT NULL,
	[quantity_out] FLOAT NULL,
	[create_date] DATETIME2(7) NULL,
	[stock_status2app_list_elm] INT NULL
)

-- Default value for serial_no
ALTER TABLE [dbo].[TBL_INVENTORY]
ADD DEFAULT ((0)) FOR [serial_no]

END
ELSE
BEGIN
    ---------------------------------------------------------
    -- STEP 2: SYNC COLUMNS
    -- Adds missing columns safely without dropping data
    ---------------------------------------------------------

    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_INVENTORY','quantity','FLOAT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_INVENTORY','amount','FLOAT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_INVENTORY','rate','FLOAT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_INVENTORY','cgst','FLOAT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_INVENTORY','sgst','FLOAT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_INVENTORY','igst','FLOAT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_INVENTORY','ugst','FLOAT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_INVENTORY','discount','FLOAT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_INVENTORY','stock_det2item_master','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_INVENTORY','stock_det2stock_head','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_INVENTORY','stock_det2unitapp_list','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_INVENTORY','tyre_no','VARCHAR(500)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_INVENTORY','tcs','FLOAT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_INVENTORY','cost_center2cost_centres','VARCHAR(500)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_INVENTORY','serial_no','INT',0;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_INVENTORY','poqty2pohead','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_INVENTORY','balancepoqty2pohead','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_INVENTORY','assigneeType','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_INVENTORY','assignee','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_INVENTORY','stock_det2purchase_master','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_INVENTORY','row_id2purchase_order_head','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_INVENTORY','inv2grndet','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_INVENTORY','inv2grnhead','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_INVENTORY','_f_obj_id','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_INVENTORY','_f_row_id','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_INVENTORY','_f_det_row_id','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_INVENTORY','_f_obj','VARCHAR(100)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_INVENTORY','branch2branch','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_INVENTORY','quantity_out','FLOAT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_INVENTORY','create_date','DATETIME2(7)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'dbo.TBL_INVENTORY','stock_status2app_list_elm','INT',1;

	EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_INVENTORY', @ColumnName = 'inv2batterydet', @DataType   = 'int', @IsNullable = 1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_INVENTORY', @ColumnName = 'inv2tyrehead', @DataType   = 'int', @IsNullable = 1;
    EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_INVENTORY', @ColumnName = 'battery_no', @DataType   = 'varchar', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_INVENTORY', @ColumnName = 'battery_size', @DataType   = 'varchar', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_INVENTORY', @ColumnName = 'model_no', @DataType   = 'varchar', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_INVENTORY', @ColumnName = 'tyre_size', @DataType   = 'varchar', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_INVENTORY', @ColumnName = 'brand_name', @DataType   = 'varchar', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_INVENTORY', @ColumnName = 'inv2tyredet', @DataType   = 'int', @IsNullable = 1;

END
GO

---------------------------------------------------------
-- STEP 3: CREATE SEQUENCE (USED FOR AUTO-GENERATING ROW_ID VALUES)
---------------------------------------------------------

IF NOT EXISTS
(
    SELECT 1
    FROM sys.sequences
    WHERE name = 'seq_inventory'
)
BEGIN

    EXEC rwf_sp_create_seq_for_table
        @sTableName = 'TBL_INVENTORY',
        @sSeqName   = 'seq_inventory';

    GRANT UPDATE ON OBJECT::seq_inventory TO PUBLIC;

END
GO


---------------------------------------------------------
-- STEP 4: ATTACH DEFAULT (LINK SEQUENCE TO ROW_ID COLUMN)
---------------------------------------------------------

IF NOT EXISTS
(
    SELECT 1
    FROM sys.default_constraints dc
    INNER JOIN sys.columns c
        ON dc.parent_object_id = c.object_id
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_INVENTORY')
      AND c.name = 'row_id'
)
BEGIN

    ALTER TABLE dbo.TBL_INVENTORY
    ADD CONSTRAINT DF_TBL_INVENTORY_rowid
    DEFAULT (NEXT VALUE FOR seq_inventory) FOR row_id;

END
GO


---------------------------------------------------------
-- STEP 5: RESEED SEQUENCE (SYNC SEQUENCE WITH MAX ROW_ID)
---------------------------------------------------------

IF EXISTS (SELECT 1 FROM dbo.TBL_INVENTORY)
BEGIN

    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id)
    FROM dbo.TBL_INVENTORY;

    SET @sql =
        'ALTER SEQUENCE seq_inventory RESTART WITH '
        + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);

END
GO