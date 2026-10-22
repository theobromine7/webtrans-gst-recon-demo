DECLARE @AppListRowId INT;
DECLARE @ElmBaseRowId INT;

/*-------------------------------------------------
  1️⃣ APP LIST : VEHICLE_PARKING_BAY
-------------------------------------------------*/
IF EXISTS (
    SELECT 1 
    FROM TBL_APP_LIST 
    WHERE list_ref = 'VEHICLE_PARKING_BAY'
)
BEGIN
    SELECT 
        'Vehicle Parking Bay already exists in TBL_APP_LIST' AS Message,
        row_id
    FROM TBL_APP_LIST 
    WHERE list_ref = 'VEHICLE_PARKING_BAY';
END
ELSE
BEGIN
    SELECT @AppListRowId = ISNULL(MAX(row_id), 0) + 1
    FROM TBL_APP_LIST;

    INSERT INTO TBL_APP_LIST
    (row_id, name, list_ref, createdate, updatedate)
    VALUES
    (@AppListRowId, 'Vehicle_Parking_Bay', 'VEHICLE_PARKING_BAY', GETDATE(), GETDATE());

    PRINT 'Vehicle Parking Bay inserted into TBL_APP_LIST';
END

/*-------------------------------------------------
  2️⃣ Get AppList RowId
-------------------------------------------------*/
SELECT @AppListRowId = row_id
FROM TBL_APP_LIST
WHERE list_ref = 'VEHICLE_PARKING_BAY';

/*-------------------------------------------------
  3️⃣ INSERT BAY ELEMENTS
-------------------------------------------------*/
IF EXISTS (
    SELECT 1
    FROM TBL_APP_LIST_ELM
    WHERE list_elm2app_list = @AppListRowId
)
BEGIN
    PRINT 'Bay elements already exist';
END
ELSE
BEGIN
    SELECT @ElmBaseRowId = ISNULL(MAX(row_id), 0)
    FROM TBL_APP_LIST_ELM;

    INSERT INTO TBL_APP_LIST_ELM
    (
        row_id, name, pos, elm_ref, is_default, active,
        list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem
    )
    VALUES
    (@ElmBaseRowId + 1, 'Bay 1', 1, 'BAY1', 1, 1, @AppListRowId, NULL, GETDATE(), GETDATE(), 0),
    (@ElmBaseRowId + 2, 'Bay 2', 2, 'BAY2', 0, 1, @AppListRowId, NULL, GETDATE(), GETDATE(), 0),
    (@ElmBaseRowId + 3, 'Bay 3', 3, 'BAY3', 0, 1, @AppListRowId, NULL, GETDATE(), GETDATE(), 0),
    (@ElmBaseRowId + 4, 'Bay 4', 4, 'BAY4', 0, 1, @AppListRowId, NULL, GETDATE(), GETDATE(), 0),
    (@ElmBaseRowId + 5, 'Bay 5', 5, 'BAY5', 0, 1, @AppListRowId, NULL, GETDATE(), GETDATE(), 0),
    (@ElmBaseRowId + 6, 'Bay 6', 6, 'BAY6', 0, 1, @AppListRowId, NULL, GETDATE(), GETDATE(), 0),
    (@ElmBaseRowId + 7, 'Bay 7', 7, 'BAY7', 0, 1, @AppListRowId, NULL, GETDATE(), GETDATE(), 0);

    PRINT 'Vehicle Parking Bays inserted successfully';
END
