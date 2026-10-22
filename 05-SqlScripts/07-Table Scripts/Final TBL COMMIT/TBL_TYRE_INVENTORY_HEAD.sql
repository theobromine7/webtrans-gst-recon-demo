IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'TBL_Tyre_Inventory_Head'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE TBL_Tyre_Inventory_Head (
    row_id INT NOT NULL,
    tyre_inv_number TEXT NULL,
    status INT NULL,
    warehouse_location INT NULL,
    vendor INT NULL,
    invoice_no TEXT NULL,
    invoice_date DATE NULL,
    invoice_amt INT NULL,
    payment_mode2app_elm INT NULL,
    cash_trans_no TEXT NULL,
    cash_trans_date DATE NULL,
    manual_indent_no TEXT NULL,
    total_quantity INT NULL,
    unit_cost FLOAT NULL,
    amount FLOAT NULL,
    discount FLOAT NULL,
    taxable_Amount FLOAT NULL,
    cgst FLOAT NULL,
    sgst FLOAT NULL,
    igst FLOAT NULL,
    ugst FLOAT NULL,
    net_Amount FLOAT NULL,
    rounding_amount FLOAT NULL,
    grand_total FLOAT NULL,
    create_date DATETIME NULL,
    modify_date DATETIME NULL,
    create_user INT NULL,
    modify_user INT NULL,
    createdIP VARCHAR(50) NULL,
    UpdatedIP VARCHAR(50) NULL,
    createdby_branch VARCHAR(50) NULL,
    updatedby_branch VARCHAR(50) NULL,
    tyre2ledgers INT NULL,
    currency2app_list INT NULL,
    IsFinal BIT NULL,
    created2bus_dept INT NULL
)
END
ELSE
BEGIN
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Head','tyre_inv_number','TEXT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Head','status','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Head','warehouse_location','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Head','vendor','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Head','invoice_no','TEXT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Head','invoice_date','DATE',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Head','invoice_amt','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Head','payment_mode2app_elm','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Head','cash_trans_no','TEXT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Head','cash_trans_date','DATE',1
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Head','manual_indent_no','TEXT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Head','total_quantity','INT',1
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Head','unit_cost','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Head','amount','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Head','discount','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Head','taxable_Amount','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Head','cgst','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Head','sgst','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Head','igst','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Head','ugst','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Head','net_Amount','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Head','rounding_amount','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Head','grand_total','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Head','create_date','DATETIME',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Head','modify_date','DATETIME',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Head','create_user','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Head','modify_user','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Head','createdIP','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Head','UpdatedIP','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Head','createdby_branch','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Head','updatedby_branch','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Head','tyre2ledgers','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Head','currency2app_list','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Head','IsFinal','BIT',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Head','created2bus_dept','INT',1;

EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Head','createdFinyr','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_Tyre_Inventory_Head','createdAccount','INT',0;

End
Go

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_Tyre_Inventory_Head'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_Tyre_Inventory_Head', 
        @sSeqName   = 'seq_Tyre_Inventory_Head';

    GRANT UPDATE ON OBJECT::seq_Tyre_Inventory_Head TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_Tyre_Inventory_Head')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_Tyre_Inventory_Head
    ADD CONSTRAINT DF_TBL_Tyre_Inventory_Head_ROWID
    DEFAULT (NEXT VALUE FOR seq_Tyre_Inventory_Head) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.TBL_Tyre_Inventory_Head)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_Tyre_Inventory_Head;

    SET @sql = 'ALTER SEQUENCE seq_Tyre_Inventory_Head RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO
