
/* ===============================
   CREATEDBY
   =============================== */
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns c
    JOIN sys.objects o ON c.object_id = o.object_id
    WHERE LOWER(o.name) = 'tbl_access_class'
      AND LOWER(c.name) = 'createdby'
)
BEGIN
    ALTER TABLE TBL_ACCESS_CLASS
        ADD createdBy NVARCHAR(50) NULL;

    PRINT 'New column createdBy added in table TBL_ACCESS_CLASS';
END
ELSE
    PRINT 'Column createdBy already exists in table TBL_ACCESS_CLASS';


/* ===============================
   UPDATEDBY
   =============================== */
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns c
    JOIN sys.objects o ON c.object_id = o.object_id
    WHERE LOWER(o.name) = 'tbl_access_class'
      AND LOWER(c.name) = 'updatedby'
)
BEGIN
    ALTER TABLE TBL_ACCESS_CLASS
        ADD updatedBy NVARCHAR(50) NULL;

    PRINT 'New column updatedBy added in table TBL_ACCESS_CLASS';
END
ELSE
    PRINT 'Column updatedBy already exists in table TBL_ACCESS_CLASS';


/* ===============================
   CREATEDIP
   =============================== */
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns c
    JOIN sys.objects o ON c.object_id = o.object_id
    WHERE LOWER(o.name) = 'tbl_access_class'
      AND LOWER(c.name) = 'createdip'
)
BEGIN
    ALTER TABLE TBL_ACCESS_CLASS
        ADD createdIp NVARCHAR(50) NULL;

    PRINT 'New column createdIp added in table TBL_ACCESS_CLASS';
END
ELSE
    PRINT 'Column createdIp already exists in table TBL_ACCESS_CLASS';


/* ===============================
   UPDATEDIP
   =============================== */
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns c
    JOIN sys.objects o ON c.object_id = o.object_id
    WHERE LOWER(o.name) = 'tbl_access_class'
      AND LOWER(c.name) = 'updatedip'
)
BEGIN
    ALTER TABLE TBL_ACCESS_CLASS
        ADD updatedIp NVARCHAR(50) NULL;

    PRINT 'New column updatedIp added in table TBL_ACCESS_CLASS';
END
ELSE
    PRINT 'Column updatedIp already exists in table TBL_ACCESS_CLASS';


	IF EXISTS (
    SELECT 1
    FROM sys.columns
    WHERE object_id = OBJECT_ID('TBL_ACCESS_CLASS')
      AND name = 'user_role'
)
BEGIN
    ALTER TABLE TBL_ACCESS_CLASS
    ALTER COLUMN user_role VARCHAR(100) NULL;
	 PRINT 'Column user_role already exists in table TBL_ACCESS_CLASS Updated';
END
GO

IF EXISTS (
    SELECT 1
    FROM sys.columns
    WHERE object_id = OBJECT_ID('TBL_ACCESS_CLASS')
      AND name = 'read_only'
)
BEGIN
    ALTER TABLE TBL_ACCESS_CLASS
    ALTER COLUMN read_only BIT NULL;
	 PRINT 'Column read_only already exists in table TBL_ACCESS_CLASS Updated';
END
GO

