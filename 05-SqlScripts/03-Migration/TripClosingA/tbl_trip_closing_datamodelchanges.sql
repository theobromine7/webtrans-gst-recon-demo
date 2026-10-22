SET QUOTED_IDENTIFIER ON
GO

-- vehicle_no
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_trip_closing'
      AND LOWER(a.name) = 'vehicle_no'
)
BEGIN
    ALTER TABLE dbo.TBL_TRIP_CLOSING ADD vehicle_no INT NULL;
    PRINT 'new column vehicle_no added in table TBL_TRIP_CLOSING';
END
ELSE
    PRINT 'column vehicle_no already exists in table TBL_TRIP_CLOSING';
GO

-- driver_name
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_trip_closing'
      AND LOWER(a.name) = 'driver_name'
)
BEGIN
    ALTER TABLE dbo.TBL_TRIP_CLOSING ADD driver_name VARCHAR(255) NULL;
    PRINT 'new column driver_name added in table TBL_TRIP_CLOSING';
END
ELSE
    PRINT 'column driver_name already exists in table TBL_TRIP_CLOSING';
GO

-- trip_status
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_trip_closing'
      AND LOWER(a.name) = 'trip_status'
)
BEGIN
    ALTER TABLE dbo.TBL_TRIP_CLOSING ADD trip_status VARCHAR(50) NULL;
    PRINT 'new column trip_status added in table TBL_TRIP_CLOSING';
END
ELSE
    PRINT 'column trip_status already exists in table TBL_TRIP_CLOSING';
GO

-- trip_id
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_trip_closing'
      AND LOWER(a.name) = 'trip_id'
)
BEGIN
    ALTER TABLE dbo.TBL_TRIP_CLOSING ADD trip_id VARCHAR(50) NULL;
    PRINT 'new column trip_id added in table TBL_TRIP_CLOSING';
END
ELSE
    PRINT 'column trip_id already exists in table TBL_TRIP_CLOSING';
GO

-- is_final_close
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_trip_closing'
      AND LOWER(a.name) = 'is_final_close'
)
BEGIN
    ALTER TABLE dbo.TBL_TRIP_CLOSING ADD is_final_close BIT NULL;
    PRINT 'new column is_final_close added in table TBL_TRIP_CLOSING';
END
ELSE
    PRINT 'column is_final_close already exists in table TBL_TRIP_CLOSING';
GO

-- createDate
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_trip_closing'
      AND LOWER(a.name) = 'createdate'
)
BEGIN
    ALTER TABLE dbo.TBL_TRIP_CLOSING ADD createDate DATETIME NULL DEFAULT GETDATE();
    PRINT 'new column createDate added in table TBL_TRIP_CLOSING';
END
ELSE
    PRINT 'column createDate already exists in table TBL_TRIP_CLOSING';
GO

-- updateDate
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_trip_closing'
      AND LOWER(a.name) = 'updatedate'
)
BEGIN
    ALTER TABLE dbo.TBL_TRIP_CLOSING ADD updateDate DATETIME NULL;
    PRINT 'new column updateDate added in table TBL_TRIP_CLOSING';
END
ELSE
    PRINT 'column updateDate already exists in table TBL_TRIP_CLOSING';
GO

-- createdBy
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_trip_closing'
      AND LOWER(a.name) = 'createdby'
)
BEGIN
    ALTER TABLE dbo.TBL_TRIP_CLOSING ADD createdBy INT NULL;
    PRINT 'new column createdBy added in table TBL_TRIP_CLOSING';
END
ELSE
    PRINT 'column createdBy already exists in table TBL_TRIP_CLOSING';
GO

-- updatedBy
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_trip_closing'
      AND LOWER(a.name) = 'updatedby'
)
BEGIN
    ALTER TABLE dbo.TBL_TRIP_CLOSING ADD updatedBy INT NULL;
    PRINT 'new column updatedBy added in table TBL_TRIP_CLOSING';
END
ELSE
    PRINT 'column updatedBy already exists in table TBL_TRIP_CLOSING';
GO

-- createdIP
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_trip_closing'
      AND LOWER(a.name) = 'createdip'
)
BEGIN
    ALTER TABLE dbo.TBL_TRIP_CLOSING ADD createdIP VARCHAR(50) NULL;
    PRINT 'new column createdIP added in table TBL_TRIP_CLOSING';
END
ELSE
    PRINT 'column createdIP already exists in table TBL_TRIP_CLOSING';
GO

-- updatedIP
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_trip_closing'
      AND LOWER(a.name) = 'updatedip'
)
BEGIN
    ALTER TABLE dbo.TBL_TRIP_CLOSING ADD updatedIP VARCHAR(50) NULL;
    PRINT 'new column updatedIP added in table TBL_TRIP_CLOSING';
END
ELSE
    PRINT 'column updatedIP already exists in table TBL_TRIP_CLOSING';
GO

-- row_id2trip on vehicle master keeps the current/open trip reference for the vehicle
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_vehicle_master'
      AND LOWER(a.name) = 'row_id2trip'
)
BEGIN
    ALTER TABLE dbo.tbl_vehicle_master ADD row_id2trip INT NULL;
    PRINT 'new column row_id2trip added in table tbl_vehicle_master';
END
ELSE
    PRINT 'column row_id2trip already exists in table tbl_vehicle_master';
GO

;WITH CurrentOpenTrip AS
(
    SELECT
        t.row_id,
        t.vehicle_no,
        ROW_NUMBER() OVER (
            PARTITION BY t.vehicle_no
            ORDER BY t.createDate DESC, t.row_id DESC
        ) AS row_num
    FROM dbo.tbl_trip t
    WHERE ISNULL(t.is_final_close, 0) = 0
      AND t.vehicle_no IS NOT NULL
)
UPDATE vm
SET row_id2trip = cot.row_id
FROM dbo.tbl_vehicle_master vm
    JOIN CurrentOpenTrip cot
        ON cot.vehicle_no = vm.row_id
       AND cot.row_num = 1
WHERE vm.row_id2trip IS NULL;
GO
SET QUOTED_IDENTIFIER ON
GO

-- vehicle_no
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_trip_closing'
      AND LOWER(a.name) = 'vehicle_no'
)
BEGIN
    ALTER TABLE dbo.TBL_TRIP_CLOSING ADD vehicle_no INT NULL;
    PRINT 'new column vehicle_no added in table TBL_TRIP_CLOSING';
END
ELSE
    PRINT 'column vehicle_no already exists in table TBL_TRIP_CLOSING';
GO

-- driver_name
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_trip_closing'
      AND LOWER(a.name) = 'driver_name'
)
BEGIN
    ALTER TABLE dbo.TBL_TRIP_CLOSING ADD driver_name VARCHAR(255) NULL;
    PRINT 'new column driver_name added in table TBL_TRIP_CLOSING';
END
ELSE
    PRINT 'column driver_name already exists in table TBL_TRIP_CLOSING';
GO

-- trip_status
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_trip_closing'
      AND LOWER(a.name) = 'trip_status'
)
BEGIN
    ALTER TABLE dbo.TBL_TRIP_CLOSING ADD trip_status VARCHAR(50) NULL;
    PRINT 'new column trip_status added in table TBL_TRIP_CLOSING';
END
ELSE
    PRINT 'column trip_status already exists in table TBL_TRIP_CLOSING';
GO

-- trip_id
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_trip_closing'
      AND LOWER(a.name) = 'trip_id'
)
BEGIN
    ALTER TABLE dbo.TBL_TRIP_CLOSING ADD trip_id VARCHAR(50) NULL;
    PRINT 'new column trip_id added in table TBL_TRIP_CLOSING';
END
ELSE
    PRINT 'column trip_id already exists in table TBL_TRIP_CLOSING';
GO

-- is_final_close
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_trip_closing'
      AND LOWER(a.name) = 'is_final_close'
)
BEGIN
    ALTER TABLE dbo.TBL_TRIP_CLOSING ADD is_final_close BIT NULL;
    PRINT 'new column is_final_close added in table TBL_TRIP_CLOSING';
END
ELSE
    PRINT 'column is_final_close already exists in table TBL_TRIP_CLOSING';
GO

-- createDate
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_trip_closing'
      AND LOWER(a.name) = 'createdate'
)
BEGIN
    ALTER TABLE dbo.TBL_TRIP_CLOSING ADD createDate DATETIME NULL DEFAULT GETDATE();
    PRINT 'new column createDate added in table TBL_TRIP_CLOSING';
END
ELSE
    PRINT 'column createDate already exists in table TBL_TRIP_CLOSING';
GO

-- updateDate
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_trip_closing'
      AND LOWER(a.name) = 'updatedate'
)
BEGIN
    ALTER TABLE dbo.TBL_TRIP_CLOSING ADD updateDate DATETIME NULL;
    PRINT 'new column updateDate added in table TBL_TRIP_CLOSING';
END
ELSE
    PRINT 'column updateDate already exists in table TBL_TRIP_CLOSING';
GO

-- createdBy
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_trip_closing'
      AND LOWER(a.name) = 'createdby'
)
BEGIN
    ALTER TABLE dbo.TBL_TRIP_CLOSING ADD createdBy INT NULL;
    PRINT 'new column createdBy added in table TBL_TRIP_CLOSING';
END
ELSE
    PRINT 'column createdBy already exists in table TBL_TRIP_CLOSING';
GO

-- updatedBy
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_trip_closing'
      AND LOWER(a.name) = 'updatedby'
)
BEGIN
    ALTER TABLE dbo.TBL_TRIP_CLOSING ADD updatedBy INT NULL;
    PRINT 'new column updatedBy added in table TBL_TRIP_CLOSING';
END
ELSE
    PRINT 'column updatedBy already exists in table TBL_TRIP_CLOSING';
GO

-- createdIP
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_trip_closing'
      AND LOWER(a.name) = 'createdip'
)
BEGIN
    ALTER TABLE dbo.TBL_TRIP_CLOSING ADD createdIP VARCHAR(50) NULL;
    PRINT 'new column createdIP added in table TBL_TRIP_CLOSING';
END
ELSE
    PRINT 'column createdIP already exists in table TBL_TRIP_CLOSING';
GO

-- updatedIP
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'tbl_trip_closing'
      AND LOWER(a.name) = 'updatedip'
)
BEGIN
    ALTER TABLE dbo.TBL_TRIP_CLOSING ADD updatedIP VARCHAR(50) NULL;
    PRINT 'new column updatedIP added in table TBL_TRIP_CLOSING';
END
ELSE
    PRINT 'column updatedIP already exists in table TBL_TRIP_CLOSING';
GO

