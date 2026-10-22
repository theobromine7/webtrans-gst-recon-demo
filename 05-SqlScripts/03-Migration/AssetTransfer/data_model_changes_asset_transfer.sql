

IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE Name = 'exchange_head2inventory'
      AND Object_ID = Object_ID('dbo.TBL_EXCHANGE_HEAD')
)
BEGIN
    ALTER TABLE dbo.TBL_EXCHANGE_HEAD
    ADD exchange_head2inventory INT;
END
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE Name = 'assigneeType'
      AND Object_ID = Object_ID('dbo.TBL_EXCHANGE_HEAD')
)
BEGIN
    ALTER TABLE dbo.TBL_EXCHANGE_HEAD
    ADD assigneeType INT;
END
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE Name = 'assignee'
      AND Object_ID = Object_ID('dbo.TBL_EXCHANGE_HEAD')
)
BEGIN
    ALTER TABLE dbo.TBL_EXCHANGE_HEAD
    ADD assignee INT;
END
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE Name = 'inventoryAssigneeType'
      AND Object_ID = Object_ID('dbo.TBL_EXCHANGE_HEAD')
)
BEGIN
    ALTER TABLE dbo.TBL_EXCHANGE_HEAD
    ADD inventoryAssigneeType INT;
END
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE Name = 'inventoryAssignee'
      AND Object_ID = Object_ID('dbo.TBL_EXCHANGE_HEAD')
)
BEGIN
    ALTER TABLE dbo.TBL_EXCHANGE_HEAD
    ADD inventoryAssignee INT;
END
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE Name = 'inventorySerial_no'
      AND Object_ID = Object_ID('dbo.TBL_EXCHANGE_HEAD')
)
BEGIN
    ALTER TABLE dbo.TBL_EXCHANGE_HEAD
    ADD inventorySerial_no INT;
END
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE Name = 'createdBy'
      AND Object_ID = Object_ID('dbo.TBL_EXCHANGE_HEAD')
)
BEGIN
    ALTER TABLE dbo.TBL_EXCHANGE_HEAD
    ADD createdBy INT;
END
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE Name = 'updatedBy'
      AND Object_ID = Object_ID('dbo.TBL_EXCHANGE_HEAD')
)
BEGIN
    ALTER TABLE dbo.TBL_EXCHANGE_HEAD
    ADD updatedBy INT;
END
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE Name = 'createdIp'
      AND Object_ID = Object_ID('dbo.TBL_EXCHANGE_HEAD')
)
BEGIN
    ALTER TABLE dbo.TBL_EXCHANGE_HEAD
    ADD createdIp VARCHAR(20);
END
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE Name = 'updatedIp'
      AND Object_ID = Object_ID('dbo.TBL_EXCHANGE_HEAD')
)
BEGIN
    ALTER TABLE dbo.TBL_EXCHANGE_HEAD
    ADD updatedIp VARCHAR(20);
END
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE Name = 'updatedDate'
      AND Object_ID = Object_ID('dbo.TBL_EXCHANGE_HEAD')
)
BEGIN
    ALTER TABLE dbo.TBL_EXCHANGE_HEAD
    ADD updatedDate DATETIME;
END
GO




IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE Name = 'assigneeType'
      AND Object_ID = Object_ID('dbo.TBL_INVENTORY')
)
BEGIN
    ALTER TABLE dbo.TBL_INVENTORY
    ADD assigneeType INT;
END
GO

IF NOT EXISTS (
    SELECT 1 FROM sys.columns
    WHERE Name = 'assignee'
      AND Object_ID = Object_ID('dbo.TBL_INVENTORY')
)
BEGIN
    ALTER TABLE dbo.TBL_INVENTORY
    ADD assignee INT;
END




IF NOT EXISTS (
    SELECT 1 
    FROM TBL_APP_LIST_ELM 
    WHERE name = 'Employee'
      AND list_elm2app_list = (SELECT TOP 1 row_id FROM TBL_APP_LIST WHERE list_ref = 'ITEM_LIST')
)
INSERT INTO TBL_APP_LIST_ELM (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate)
VALUES (
    (SELECT ISNULL(MAX(row_id),0)+1 FROM TBL_APP_LIST_ELM),
    'Employee',
    0,
    'Employee',
    0,
    1,
    (SELECT TOP 1 row_id FROM TBL_APP_LIST WHERE list_ref = 'ITEM_LIST'),
    NULL,
    GETDATE(),
    NULL
);
GO
