SET QUOTED_IDENTIFIER ON;

-- area_pincode
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_driver_master'
      AND LOWER(a.name) = 'area_pincode'
)
BEGIN
    ALTER TABLE tbl_driver_master ADD area_pincode INT NULL;
    PRINT 'new column area_pincode added in table tbl_driver_master';
END
ELSE
    PRINT 'column area_pincode already exists in table tbl_driver_master';
GO

-- created_by
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_driver_master'
      AND LOWER(a.name) = 'created_by'
)
BEGIN
    ALTER TABLE tbl_driver_master ADD created_by VARCHAR(100) NULL;
    PRINT 'new column created_by added in table tbl_driver_master';
END
ELSE
    PRINT 'column created_by already exists in table tbl_driver_master';
GO

-- created_date
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_driver_master'
      AND LOWER(a.name) = 'created_date'
)
BEGIN
    ALTER TABLE tbl_driver_master ADD created_date DATETIME NULL;
    PRINT 'new column created_date added in table tbl_driver_master';
END
ELSE
    PRINT 'column created_date already exists in table tbl_driver_master';
GO

-- created_ip
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_driver_master'
      AND LOWER(a.name) = 'created_ip'
)
BEGIN
    ALTER TABLE tbl_driver_master ADD created_ip VARCHAR(45) NULL;
    PRINT 'new column created_ip added in table tbl_driver_master';
END
ELSE
    PRINT 'column created_ip already exists in table tbl_driver_master';
GO

-- updated_by
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_driver_master'
      AND LOWER(a.name) = 'updated_by'
)
BEGIN
    ALTER TABLE tbl_driver_master ADD updated_by VARCHAR(100) NULL;
    PRINT 'new column updated_by added in table tbl_driver_master';
END
ELSE
    PRINT 'column updated_by already exists in table tbl_driver_master';
GO

-- updated_date
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_driver_master'
      AND LOWER(a.name) = 'updated_date'
)
BEGIN
    ALTER TABLE tbl_driver_master ADD updated_date DATETIME NULL;
    PRINT 'new column updated_date added in table tbl_driver_master';
END
ELSE
    PRINT 'column updated_date already exists in table tbl_driver_master';
GO

-- updated_ip
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_driver_master'
      AND LOWER(a.name) = 'updated_ip'
)
BEGIN
    ALTER TABLE tbl_driver_master ADD updated_ip VARCHAR(45) NULL;
    PRINT 'new column updated_ip added in table tbl_driver_master';
END
ELSE
    PRINT 'column updated_ip already exists in table tbl_driver_master';
GO
