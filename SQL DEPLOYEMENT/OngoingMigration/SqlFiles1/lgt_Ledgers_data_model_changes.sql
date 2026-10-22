SET QUOTED_IDENTIFIER ON;
GO

------------------------------------------------------
-- Create_Date (datetime)
------------------------------------------------------
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    INNER JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_ledgers'
    AND LOWER(a.name) = 'create_date'
)
BEGIN
    ALTER TABLE TBL_LEDGERS ADD create_date DATETIME NULL;
    PRINT 'New column ''Create_Date'' added in table TBL_LEDGERS';
END
ELSE
    PRINT 'Column ''Create_Date'' already exists in table TBL_LEDGERS';


------------------------------------------------------
-- Modify_Date (datetime)
------------------------------------------------------
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    INNER JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_ledgers'
    AND LOWER(a.name) = 'modify_date'
)
BEGIN
    ALTER TABLE TBL_LEDGERS ADD modify_date DATETIME NULL;
    PRINT 'New column ''Modify_Date'' added in table TBL_LEDGERS';
END
ELSE
    PRINT 'Column ''Modify_Date'' already exists in table TBL_LEDGERS';


------------------------------------------------------
-- Create_User (bigint)
------------------------------------------------------
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    INNER JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_ledgers'
    AND LOWER(a.name) = 'create_user'
)
BEGIN
    ALTER TABLE TBL_LEDGERS ADD create_user BIGINT NULL;
    PRINT 'New column ''Create_User'' added in table TBL_LEDGERS';
END
ELSE
    PRINT 'Column ''Create_User'' already exists in table TBL_LEDGERS';


------------------------------------------------------
-- Modify_User (bigint)
------------------------------------------------------
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    INNER JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_ledgers'
    AND LOWER(a.name) = 'modify_user'
)
BEGIN
    ALTER TABLE TBL_LEDGERS ADD modify_user BIGINT NULL;
    PRINT 'New column ''Modify_User'' added in table TBL_LEDGERS';
END
ELSE
    PRINT 'Column ''Modify_User'' already exists in table TBL_LEDGERS';


------------------------------------------------------
-- CreatedIP (nvarchar(64))
------------------------------------------------------
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    INNER JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_ledgers'
    AND LOWER(a.name) = 'createdip'
)
BEGIN
    ALTER TABLE TBL_LEDGERS ADD createdIP NVARCHAR(64) NULL;
    PRINT 'New column ''CreatedIP'' added in table TBL_LEDGERS';
END
ELSE
    PRINT 'Column ''CreatedIP'' already exists in table TBL_LEDGERS';


------------------------------------------------------
-- UpdatedIP (nvarchar(64))
------------------------------------------------------
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    INNER JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_ledgers'
    AND LOWER(a.name) = 'updatedip'
)
BEGIN
    ALTER TABLE TBL_LEDGERS ADD updatedIP NVARCHAR(64) NULL;
    PRINT 'New column ''UpdatedIP'' added in table TBL_LEDGERS';
END
ELSE
    PRINT 'Column ''UpdatedIP'' already exists in table TBL_LEDGERS';


------------------------------------------------------
-- CreatedBy_Branch (bigint)
------------------------------------------------------
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    INNER JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_ledgers'
    AND LOWER(a.name) = 'createdby_branch'
)
BEGIN
    ALTER TABLE TBL_LEDGERS ADD createdBy_Branch BIGINT NULL;
    PRINT 'New column ''CreatedBy_Branch'' added in table TBL_LEDGERS';
END
ELSE
    PRINT 'Column ''CreatedBy_Branch'' already exists in table TBL_LEDGERS';


------------------------------------------------------
-- UpdatedBy_Branch (bigint)
------------------------------------------------------
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    INNER JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_ledgers'
    AND LOWER(a.name) = 'updatedby_branch'
)
BEGIN
    ALTER TABLE TBL_LEDGERS ADD updatedBy_Branch BIGINT NULL;
    PRINT 'New column ''UpdatedBy_Branch'' added in table TBL_LEDGERS';
END
ELSE
    PRINT 'Column ''UpdatedBy_Branch'' already exists in table TBL_LEDGERS';

------------------------------------------------------
-- short_name (ShortName)
------------------------------------------------------
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    INNER JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_ledgers'
    AND LOWER(a.name) = 'short_name'
)
BEGIN
    ALTER TABLE TBL_LEDGERS ADD short_name VARCHAR(50)NULL;
    PRINT 'New column ''short_name'' added in table TBL_LEDGERS';
END
ELSE
    PRINT 'Column ''short_name'' already exists in table TBL_LEDGERS';


GO

