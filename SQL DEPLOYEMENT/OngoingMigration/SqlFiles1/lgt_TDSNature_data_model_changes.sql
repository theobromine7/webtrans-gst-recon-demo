SET QUOTED_IDENTIFIER ON;
GO

------------------------------------------------------
-- Create_Date (datetime)
------------------------------------------------------
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    INNER JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_tds_nature'
    AND LOWER(a.name) = 'create_date'
)
BEGIN
    ALTER TABLE TBL_TDS_NATURE ADD Create_Date DATETIME NULL;
    PRINT 'New column ''Create_Date'' added in table TBL_TDS_NATURE';
END
ELSE
    PRINT 'Column ''Create_Date'' already exists in table TBL_TDS_NATURE';


------------------------------------------------------
-- Modify_Date (datetime)
------------------------------------------------------
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    INNER JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_tds_nature'
    AND LOWER(a.name) = 'modify_date'
)
BEGIN
    ALTER TABLE TBL_TDS_NATURE ADD Modify_Date DATETIME NULL;
    PRINT 'New column ''Modify_Date'' added in table TBL_TDS_NATURE';
END
ELSE
    PRINT 'Column ''Modify_Date'' already exists in table TBL_TDS_NATURE';


------------------------------------------------------
-- Create_User (bigint)
------------------------------------------------------
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    INNER JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_tds_nature'
    AND LOWER(a.name) = 'create_user'
)
BEGIN
    ALTER TABLE TBL_TDS_NATURE ADD Create_User BIGINT NULL;
    PRINT 'New column ''Create_User'' added in table TBL_TDS_NATURE';
END
ELSE
    PRINT 'Column ''Create_User'' already exists in table TBL_TDS_NATURE';


------------------------------------------------------
-- Modify_User (bigint)
------------------------------------------------------
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    INNER JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_tds_nature'
    AND LOWER(a.name) = 'modify_user'
)
BEGIN
    ALTER TABLE TBL_TDS_NATURE ADD Modify_User BIGINT NULL;
    PRINT 'New column ''Modify_User'' added in table TBL_TDS_NATURE';
END
ELSE
    PRINT 'Column ''Modify_User'' already exists in table TBL_TDS_NATURE';


------------------------------------------------------
-- CreatedIP (nvarchar(64))
------------------------------------------------------
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    INNER JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_tds_nature'
    AND LOWER(a.name) = 'createdip'
)
BEGIN
    ALTER TABLE TBL_TDS_NATURE ADD CreatedIP NVARCHAR(64) NULL;
    PRINT 'New column ''CreatedIP'' added in table TBL_TDS_NATURE';
END
ELSE
    PRINT 'Column ''CreatedIP'' already exists in table TBL_TDS_NATURE';


------------------------------------------------------
-- UpdatedIP (nvarchar(64))
------------------------------------------------------
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    INNER JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_tds_nature'
    AND LOWER(a.name) = 'updatedip'
)
BEGIN
    ALTER TABLE TBL_TDS_NATURE ADD UpdatedIP NVARCHAR(64) NULL;
    PRINT 'New column ''UpdatedIP'' added in table TBL_TDS_NATURE';
END
ELSE
    PRINT 'Column ''UpdatedIP'' already exists in table TBL_TDS_NATURE';


------------------------------------------------------
-- CreatedBy_Branch (bigint)
------------------------------------------------------
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    INNER JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_tds_nature'
    AND LOWER(a.name) = 'createdby_branch'
)
BEGIN
    ALTER TABLE TBL_TDS_NATURE ADD CreatedBy_Branch BIGINT NULL;
    PRINT 'New column ''CreatedBy_Branch'' added in table TBL_TDS_NATURE';
END
ELSE
    PRINT 'Column ''CreatedBy_Branch'' already exists in table TBL_TDS_NATURE';


------------------------------------------------------
-- UpdatedBy_Branch (bigint)
------------------------------------------------------
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    INNER JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_tds_nature'
    AND LOWER(a.name) = 'updatedby_branch'
)
BEGIN
    ALTER TABLE TBL_TDS_NATURE ADD UpdatedBy_Branch BIGINT NULL;
    PRINT 'New column ''UpdatedBy_Branch'' added in table TBL_TDS_NATURE';
END
ELSE
    PRINT 'Column ''UpdatedBy_Branch'' already exists in table TBL_TDS_NATURE';

GO
