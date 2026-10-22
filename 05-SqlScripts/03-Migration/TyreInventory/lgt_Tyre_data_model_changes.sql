	

	EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_Tyre_Inventory_Head', @ColumnName = 'tyre2ledgers', @DataType   = 'INT', @IsNullable = 1;

	EXEC lgt_sp_AddColumnIfNotExists @TableName = 'TBL_Tyre_Inventory_Head', @ColumnName = 'currency2app_list',	@DataType = 'INT',  @IsNullable = 1;
	EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_Tyre_Inventory_Head', @ColumnName = 'IsFinal', @DataType   = 'bit', @IsNullable = 1;
	EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_Tyre_Inventory_Head', @ColumnName = 'created2bus_dept', @DataType   = 'int', @IsNullable = 1;

---------------------------------------------
-- 1. Insert into TBL_APP_LIST if not exists
---------------------------------------------
IF NOT EXISTS (
    SELECT 1 FROM dbo.TBL_APP_LIST
    WHERE row_id = 2
)
BEGIN
    INSERT INTO [dbo].[TBL_APP_LIST] (
        [row_id],
        [name],
        [list_ref],
        [createdate],
        [updatedate]
    )
    VALUES 
    (2, 'Tyre Status', 'TYRE_STATUS', GETDATE(), GETDATE());

    PRINT 'Inserted Tyre Status in TBL_APP_LIST';
END
ELSE
BEGIN
    PRINT 'Tyre Status already exists in TBL_APP_LIST';
END
GO
---------------------------------------------
-- 2. Delete specific element if exists
---------------------------------------------
IF EXISTS (
    SELECT 1 FROM dbo.TBL_APP_LIST_ELM
    WHERE [list_elm2app_list] = 2 AND [statname] = 'Tyre Status'
)
BEGIN
    DELETE FROM [dbo].[TBL_APP_LIST_ELM]
    WHERE [list_elm2app_list] = 2 AND [statname] = 'Tyre Status';

    PRINT 'Deleted old Tyre Status elements from TBL_APP_LIST_ELM';
END
ELSE
BEGIN
    PRINT 'No old Tyre Status elements found in TBL_APP_LIST_ELM';
END
GO
------------------------------------------------------------
-- 3. Insert new elements ONLY if row_id does not exist
------------------------------------------------------------
IF NOT EXISTS (SELECT 1 FROM dbo.TBL_APP_LIST_ELM WHERE row_id = 11)
INSERT INTO [dbo].[TBL_APP_LIST_ELM] VALUES
(11, 'New', 1, 'TYRE_STATUS_NEW', 1, 1, 2, 'Tyre Status', GETDATE(), GETDATE(), 0);

IF NOT EXISTS (SELECT 1 FROM dbo.TBL_APP_LIST_ELM WHERE row_id = 12)
INSERT INTO [dbo].[TBL_APP_LIST_ELM] VALUES
(12, 'Used', 2, 'TYRE_STATUS_USED', 0, 1, 2, 'Tyre Status', GETDATE(), GETDATE(), 0);

IF NOT EXISTS (SELECT 1 FROM dbo.TBL_APP_LIST_ELM WHERE row_id = 13)
INSERT INTO [dbo].[TBL_APP_LIST_ELM] VALUES
(13, 'Retreaded', 3, 'TYRE_STATUS_RETREADED', 0, 1, 2, 'Tyre Status', GETDATE(), GETDATE(), 0);

IF NOT EXISTS (SELECT 1 FROM dbo.TBL_APP_LIST_ELM WHERE row_id = 14)
INSERT INTO [dbo].[TBL_APP_LIST_ELM] VALUES
(14, 'Scrap', 4, 'TYRE_STATUS_SCRAP', 0, 1, 2, 'Tyre Status', GETDATE(), GETDATE(), 0);

IF NOT EXISTS (SELECT 1 FROM dbo.TBL_APP_LIST_ELM WHERE row_id = 15)
INSERT INTO [dbo].[TBL_APP_LIST_ELM] VALUES
(15, 'Under Repair', 5, 'TYRE_STATUS_UNDER_REPAIR', 0, 1, 2, 'Tyre Status', GETDATE(), GETDATE(), 0);

PRINT 'Inserted Tyre Status elements (if not already existing).';
GO
---------------------------------------------
-- 4. Alter invoice_no column if not already max
---------------------------------------------
IF EXISTS (
    SELECT 1 FROM sys.columns 
    WHERE object_id = OBJECT_ID('TBL_Tyre_Inventory_Head')
      AND name = 'invoice_no'
      AND system_type_id <> 167  -- varchar
)
BEGIN
    ALTER TABLE TBL_Tyre_Inventory_Head
    ALTER COLUMN invoice_no VARCHAR(MAX);

    PRINT 'invoice_no column altered to VARCHAR(MAX)';
END
ELSE
BEGIN
    PRINT 'invoice_no column is already VARCHAR(MAX)';
END
GO
----------------------------------------------------------
-- 5. Add default constraint if does not already exist
----------------------------------------------------------
IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints
    WHERE name = 'DF_TBL_Tyre_Inventory_Detail_RowId'
)
BEGIN
    ALTER TABLE dbo.TBL_Tyre_Inventory_Detail
    ADD CONSTRAINT DF_TBL_Tyre_Inventory_Detail_RowId
    DEFAULT (NEXT VALUE FOR dbo.seq_Tyre_Inventory_Detail) FOR row_id;

    PRINT 'Default constraint DF_TBL_Tyre_Inventory_Detail_RowId added.';
END
ELSE
BEGIN
    PRINT 'Default constraint DF_TBL_Tyre_Inventory_Detail_RowId already exists.';
END
GO


------------------------------------------------------
-- Status (int)
------------------------------------------------------
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    INNER JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'TBL_Tyre_Inventory_Detail'
    AND LOWER(a.name) = 'status'
)
BEGIN
    ALTER TABLE TBL_Tyre_Inventory_Detail ADD status INT NULL;
    PRINT 'New column ''Status'' added in table TBL_Tyre_Inventory_Detail';
END
ELSE
    PRINT 'Column ''Status'' already exists in table TBL_Tyre_Inventory_Detail';

------------------------------------------------------------------------

------------------------------------------------------------------------
