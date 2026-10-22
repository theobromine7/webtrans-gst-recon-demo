
DECLARE @AppListRowId INT;
DECLARE @ElmBaseRowId INT;

/*-------------------------------------------------
  1 APP LIST : JobCard_OpsStatus
-------------------------------------------------*/
IF EXISTS (
    SELECT 1 
    FROM TBL_APP_LIST 
    WHERE list_ref = 'JOBCARD_OPSSTATUS'
)
BEGIN
    SELECT 
        ' JobCard_OpsStatus already exists in TBL_APP_LIST' AS Message,
        row_id
    FROM TBL_APP_LIST 
    WHERE list_ref = 'JOBCARD_OPSSTATUS';
END
ELSE
BEGIN
    SELECT @AppListRowId = ISNULL(MAX(row_id), 0) + 1
    FROM TBL_APP_LIST;

    INSERT INTO TBL_APP_LIST
    (row_id, name, list_ref, createdate, updatedate)
    VALUES
    (@AppListRowId, 'JobCard_OpsStatus', 'JOBCARD_OPSSTATUS', GETDATE(), GETDATE());

    PRINT ' JobCard_OpsStatus inserted into TBL_APP_LIST';
END

/*-------------------------------------------------
  2️ Get AppList RowId (existing or new)
-------------------------------------------------*/
SELECT @AppListRowId = row_id
FROM TBL_APP_LIST
WHERE list_ref = 'JOBCARD_OPSSTATUS';

/*-------------------------------------------------
  3️ APP LIST ELEMENTS
-------------------------------------------------*/
IF EXISTS (
    SELECT 1
    FROM TBL_APP_LIST_ELM
    WHERE list_elm2app_list = @AppListRowId
)
BEGIN
    PRINT ' Status elements already exist for JobCard_OpsStatus';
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
    (@ElmBaseRowId + 1, 'Initiated', 1, 'INITIATED', 1, 1, @AppListRowId, NULL, GETDATE(), GETDATE(), 0),
    (@ElmBaseRowId + 2, 'Active-Inprogress', 2, 'INPROGRESS_START', 0, 1, @AppListRowId, NULL, GETDATE(), GETDATE(), 0),
    (@ElmBaseRowId + 3, 'Paused-Inprogress', 3, 'INPROGRESS_PAUSE', 0, 1, @AppListRowId, NULL, GETDATE(), GETDATE(), 0),
    (@ElmBaseRowId + 4, 'Waiting For Part', 4, 'WAITING_FOR_PART', 0, 1, @AppListRowId, NULL, GETDATE(), GETDATE(), 0),
    (@ElmBaseRowId + 5, 'Complete', 5, 'COMPLETE', 0, 1, @AppListRowId, NULL, GETDATE(), GETDATE(), 0);

    PRINT ' JobCard_OpsStatus elements inserted successfully';
END
