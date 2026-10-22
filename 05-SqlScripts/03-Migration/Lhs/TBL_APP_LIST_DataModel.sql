--select * from TBL_APP_LIST where list_ref='VEHICLE_STATUS'

IF NOT EXISTS (
    SELECT 1 
    FROM TBL_APP_LIST 
    WHERE list_ref = 'VEHICLE_STATUS'
)
BEGIN
declare @newRowId int ;
SELECT @newRowId = ISNULL(MAX(row_id), 0) + 1 FROM TBL_APP_LIST;

    INSERT INTO TBL_APP_LIST (row_id, name, list_ref, createdate, updatedate)
    VALUES (@newRowId, 'vehicle status', 'VEHICLE_STATUS', GETDATE(), GETDATE());

    PRINT 'VEHICLE_STATUS Record added successfully';
END
ELSE
BEGIN
    PRINT 'VEHICLE_STATUS Record already exists';
END

--  select * from TBL_APP_LIST_elm where list_ref='VEHICLE_STATUS'
 DECLARE @vehiclestatusrowid INT;

-- Step 1: Get the row_id from TBL_APP_LIST
SELECT @vehiclestatusrowid = row_id 
FROM TBL_APP_LIST 
WHERE list_ref = 'VEHICLE_STATUS';

-- Step 2: Check and insert if not exists in TBL_APP_LIST_ELM
IF NOT EXISTS (
    SELECT 1 
    FROM TBL_APP_LIST_ELM 
    WHERE elm_ref = 'ReadyForLoading' 
      AND list_elm2app_list = @vehiclestatusrowid
)
BEGIN
declare @newRowIdrl int ;
SELECT @newRowIdrl = ISNULL(MAX(row_id), 0) + 1 FROM TBL_APP_LIST_ELM;
    INSERT INTO TBL_APP_LIST_ELM (
        row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate
    )
    VALUES (
        @newRowIdrl, 'ReadyForLoading', 1, 'ReadyForLoading', 0, 1, @vehiclestatusrowid, NULL, NULL, NULL
    );

    PRINT 'ReadyForLoading Record added successfully to TBL_APP_LIST_ELM';
END
ELSE
BEGIN
    PRINT 'ReadyForLoading Record already exists in TBL_APP_LIST_ELM';
END
---Parked 

IF NOT EXISTS (
    SELECT 1 
    FROM TBL_APP_LIST_ELM 
    WHERE elm_ref = 'PARKED' 
      AND list_elm2app_list = @vehiclestatusrowid
)
BEGIN
declare @newRowIdpr int ;
SELECT @newRowIdpr = ISNULL(MAX(row_id), 0) + 1 FROM TBL_APP_LIST_ELM;
    INSERT INTO TBL_APP_LIST_ELM (
        row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate
    )
    VALUES (
        @newRowIdpr, 'PARKED', 2, 'PARKED', 0, 1, @vehiclestatusrowid, NULL, NULL, NULL
    );

    PRINT 'PARKED Record added successfully to TBL_APP_LIST_ELM';
END
ELSE
BEGIN
    PRINT 'PARKED Record already exists in TBL_APP_LIST_ELM';
END

-- repaire

IF NOT EXISTS (
    SELECT 1 
    FROM TBL_APP_LIST_ELM 
    WHERE elm_ref = 'REPAIRE' 
      AND list_elm2app_list = @vehiclestatusrowid
)
BEGIN
declare @newRowIdrep int ;
SELECT @newRowIdrep = ISNULL(MAX(row_id), 0) + 1 FROM TBL_APP_LIST_ELM;
    INSERT INTO TBL_APP_LIST_ELM (
        row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate
    )
    VALUES (
        @newRowIdrep, 'REPAIRE', 3, 'REPAIRE', 0, 1, @vehiclestatusrowid, NULL, NULL, NULL
    );

    PRINT 'REPAIRE Record added successfully to TBL_APP_LIST_ELM';
END
ELSE
BEGIN
    PRINT 'REPAIRE Record already exists in TBL_APP_LIST_ELM';
END

-- in transit


IF NOT EXISTS (
    SELECT 1 
    FROM TBL_APP_LIST_ELM 
    WHERE elm_ref = 'VEH_IN_TRANSIT_DSBOARD' 
      AND list_elm2app_list = @vehiclestatusrowid
)
BEGIN
declare @newRowIdIntrans int ;
SELECT @newRowIdIntrans = ISNULL(MAX(row_id), 0) + 1 FROM TBL_APP_LIST_ELM;
    INSERT INTO TBL_APP_LIST_ELM (
        row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate
    )
    VALUES (
        @newRowIdIntrans, 'In Transit', 4, 'VEH_IN_TRANSIT_DSBOARD', 0, 1, @vehiclestatusrowid, NULL, NULL, NULL
    );

    PRINT 'In Transit Record added successfully to TBL_APP_LIST_ELM';
END
ELSE
BEGIN
    PRINT 'In Transit Record already exists in TBL_APP_LIST_ELM';
END
