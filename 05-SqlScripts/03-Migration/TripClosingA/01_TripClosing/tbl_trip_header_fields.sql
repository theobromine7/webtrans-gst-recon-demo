IF OBJECT_ID('dbo.tbl_trip', 'U') IS NOT NULL
   AND COL_LENGTH('dbo.tbl_trip', 'empty_run_km') IS NULL
BEGIN
    ALTER TABLE dbo.tbl_trip ADD empty_run_km DECIMAL(18, 2) NULL;
END
GO

IF OBJECT_ID('dbo.tbl_trip', 'U') IS NOT NULL
   AND COL_LENGTH('dbo.tbl_trip', 'gps_km') IS NULL
BEGIN
    ALTER TABLE dbo.tbl_trip ADD gps_km DECIMAL(18, 2) NULL;
END
GO

IF OBJECT_ID('dbo.tbl_trip', 'U') IS NOT NULL
   AND COL_LENGTH('dbo.tbl_trip', 'loaded_km') IS NULL
BEGIN
    ALTER TABLE dbo.tbl_trip ADD loaded_km DECIMAL(18, 2) NULL;
END
GO

IF OBJECT_ID('dbo.tbl_trip', 'U') IS NOT NULL
   AND COL_LENGTH('dbo.tbl_trip', 'operation_km') IS NULL
BEGIN
    ALTER TABLE dbo.tbl_trip ADD operation_km DECIMAL(18, 2) NULL;
END
GO

IF OBJECT_ID('dbo.tbl_trip', 'U') IS NOT NULL
   AND COL_LENGTH('dbo.tbl_trip', 'close_date') IS NULL
BEGIN
    ALTER TABLE dbo.tbl_trip ADD close_date DATETIME NULL;
END
GO
