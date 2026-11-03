/* Vehicle profitability prerequisite: operations populate these values per trip. */
IF COL_LENGTH('dbo.TBL_TRIP_HEAD','opening_odometer') IS NULL
    ALTER TABLE dbo.TBL_TRIP_HEAD ADD opening_odometer decimal(18,2) NULL;
IF COL_LENGTH('dbo.TBL_TRIP_HEAD','closing_odometer') IS NULL
    ALTER TABLE dbo.TBL_TRIP_HEAD ADD closing_odometer decimal(18,2) NULL;
GO
