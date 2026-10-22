


IF NOT EXISTS (
    SELECT 1 
    FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_NAME = 'Tbl_Requisition_Details'
      AND COLUMN_NAME = 'po_number'
)
BEGIN
    ALTER TABLE Tbl_Requisition_Details
    ADD po_number NVARCHAR(50) NULL;
END
GO

IF NOT EXISTS (
    SELECT 1 
    FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_NAME = 'Tbl_Requisition_Details'
      AND COLUMN_NAME = 'po_status2app_list_elm'
)
BEGIN
    ALTER TABLE Tbl_Requisition_Details
    ADD po_status2app_list_elm BIGINT NULL;
END
GO


IF NOT EXISTS (
    SELECT 1 
    FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_NAME = 'Tbl_REQUISITION_HEAD'
      AND COLUMN_NAME = 'approved_date'
)
BEGIN
    ALTER TABLE Tbl_REQUISITION_HEAD
    ADD approved_date DATETIME NULL;
END
GO

IF NOT EXISTS (
    SELECT 1 
    FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_NAME = 'Tbl_REQUISITION_HEAD'
      AND COLUMN_NAME = 'approvedby_user'
)
BEGIN
    ALTER TABLE Tbl_REQUISITION_HEAD
    ADD approvedby_user BIGINT NULL;
END

IF NOT EXISTS (
    SELECT 1 
    FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_NAME = 'Tbl_Requisition_Details'
      AND COLUMN_NAME = 'inventory_item_row_ids'
)
BEGIN
    ALTER TABLE Tbl_Requisition_Details
    ADD inventory_item_row_ids NVARCHAR(100) NULL;
END
GO

IF NOT EXISTS (
    SELECT 1 
    FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_NAME = 'Tbl_Requisition_Details'
      AND COLUMN_NAME = 'po_number'
)
BEGIN
    ALTER TABLE Tbl_Requisition_Details
    ADD po_number NVARCHAR(50) NULL;
END
GO

IF NOT EXISTS (
    SELECT 1 
    FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_NAME = 'Tbl_Requisition_Details'
      AND COLUMN_NAME = 'po_status2app_list_elm'
)
BEGIN
    ALTER TABLE Tbl_Requisition_Details
    ADD po_status2app_list_elm BIGINT NULL;
END
GO


IF NOT EXISTS (
    SELECT 1 
    FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_NAME = 'Tbl_REQUISITION_HEAD'
      AND COLUMN_NAME = 'approved_date'
)
BEGIN
    ALTER TABLE Tbl_REQUISITION_HEAD
    ADD approved_date DATETIME NULL;
END
GO

IF NOT EXISTS (
    SELECT 1 
    FROM INFORMATION_SCHEMA.COLUMNS 
    WHERE TABLE_NAME = 'Tbl_REQUISITION_HEAD'
      AND COLUMN_NAME = 'approvedby_user'
)
BEGIN
    ALTER TABLE Tbl_REQUISITION_HEAD
    ADD approvedby_user BIGINT NULL;
END
GO




IF NOT EXISTS (
    SELECT 1
    FROM INFORMATION_SCHEMA.COLUMNS
    WHERE TABLE_NAME = 'Tbl_Requisition_Details'
      AND COLUMN_NAME = 'specifications'
)
BEGIN
    ALTER TABLE Tbl_Requisition_Details
    ADD specifications NVARCHAR(200) NULL;
END
GO