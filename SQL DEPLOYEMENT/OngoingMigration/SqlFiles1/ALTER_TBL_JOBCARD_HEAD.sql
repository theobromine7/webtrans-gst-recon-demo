/* =========================================================
   ADD COLUMN parkslot_to2app_elm IN TBL_JOBCARD_HEAD
   ========================================================= */

IF NOT EXISTS (
    SELECT 1 
    FROM sys.columns 
    WHERE Name = 'parkslot_to2app_elm'
      AND Object_ID = Object_ID('TBL_JOBCARD_HEAD')
)
BEGIN
    ALTER TABLE TBL_JOBCARD_HEAD
    ADD parkslot_to2app_elm BIGINT NULL;

    PRINT 'Column parkslot_to2app_elm added successfully in TBL_JOBCARD_HEAD';
END
ELSE
BEGIN
    PRINT 'Column parkslot_to2app_elm already exists in TBL_JOBCARD_HEAD';
END


/* =========================================================
   ADD COLUMN next_service_due IN TBL_JOBCARD_HEAD
   ========================================================= */

IF NOT EXISTS (
    SELECT 1 
    FROM sys.columns 
    WHERE Name = 'next_service_due'
      AND Object_ID = Object_ID('TBL_JOBCARD_HEAD')
)
BEGIN
    ALTER TABLE TBL_JOBCARD_HEAD
    ADD next_service_due INT NULL;

    PRINT 'Column next_service_due added successfully in TBL_JOBCARD_HEAD';
END
ELSE
BEGIN
    PRINT 'Column next_service_due already exists in TBL_JOBCARD_HEAD';
END

IF NOT EXISTS (
    SELECT 1 
    FROM sys.columns 
    WHERE Name = 'next_service_datetime'
      AND Object_ID = Object_ID('TBL_JOBCARD_HEAD')
)
BEGIN
    ALTER TABLE TBL_JOBCARD_HEAD
    ADD next_service_datetime DATETIME NULL;

    PRINT 'Column next_service_datetime added successfully in TBL_JOBCARD_HEAD';
END
ELSE
BEGIN
    PRINT 'Column next_service_datetime already exists in TBL_JOBCARD_HEAD';
END

/* =========================================================
   ADD COLUMN next_service_due IN TBL_VEHICLE_MASTER
   ========================================================= */

IF NOT EXISTS (
    SELECT 1 
    FROM sys.columns 
    WHERE Name = 'next_service_due'
      AND Object_ID = Object_ID('TBL_VEHICLE_MASTER')
)
BEGIN
    ALTER TABLE TBL_VEHICLE_MASTER
    ADD next_service_due INT NULL;

    PRINT 'Column next_service_due added successfully in TBL_VEHICLE_MASTER';
END
ELSE
BEGIN
    PRINT 'Column next_service_due already exists in TBL_VEHICLE_MASTER';
END

GO
