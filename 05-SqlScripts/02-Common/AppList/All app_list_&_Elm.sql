-- =========================================================
-- Variables declared ONCE at the top, reused for all blocks
-- =========================================================
DECLARE @NewListId     INT;
DECLARE @ListRowId     INT;
DECLARE @MaxRowId      INT;
DECLARE @ListId        INT;

-- Dedicated vars for JOBCARD / VEHICLE blocks (already named differently)
DECLARE @AppListRowId       INT;
DECLARE @ElmBaseRowId       INT;
DECLARE @VEHICLE_AppListRowId INT;
DECLARE @VEHICLE_ElmBaseRowId INT;
DECLARE @PartsRequiredListId  INT;
DECLARE @RequisitionStatusListId INT;

---------------------------------------------------------
-- TARRIF_TYPE
---------------------------------------------------------
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST WHERE list_ref = 'TARRIF_TYPE')
BEGIN
    SELECT @NewListId = ISNULL(MAX(row_id), 0) + 1 FROM TBL_APP_LIST;
    INSERT INTO TBL_APP_LIST (row_id, name, list_ref, createdate, updatedate)
    VALUES (@NewListId, 'Tarrif Type', 'TARRIF_TYPE', GETDATE(), GETDATE());
END

SELECT @ListRowId = row_id FROM TBL_APP_LIST WHERE list_ref = 'TARRIF_TYPE';
IF @ListRowId IS NULL BEGIN PRINT 'Error: TARRIF_TYPE list not found'; RETURN; END

SELECT @MaxRowId = ISNULL(MAX(row_id), 0) FROM TBL_APP_LIST_ELM;

INSERT INTO TBL_APP_LIST_ELM
    (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
SELECT
    @MaxRowId + ROW_NUMBER() OVER (ORDER BY A.pos),
    A.name, A.pos, A.elm_ref, 0, 1, @ListRowId, A.name, GETDATE(), GETDATE(), 0
FROM (
    SELECT 'Round Trip'    AS name, 1 AS pos, 'ROUND TRIP'      AS elm_ref UNION ALL
    SELECT 'Standard',              2,         'STANDARD'                  UNION ALL
    SELECT 'ODC',                   3,         'ODC'                       UNION ALL
	SELECT 'Dedicated - Daily',     4,         'DEDICATED_DAILY'           UNION ALL
	SELECT 'Milk run',              5,         'MILK_RUN'                  UNION ALL
	SELECT 'Cross Dock',            6,         'CROSS_DOCK'                UNION ALL
	SELECT 'Dedicated - Monthly',   7,         'DEDICATED'                 UNION ALL
	SELECT 'Empty Return',          8,         'EMPTY_RUN'                 UNION ALL
	SELECT 'FTL STOP',              9,         'FTL_STOP'
) A
WHERE NOT EXISTS (
    SELECT 1 FROM TBL_APP_LIST_ELM E
    WHERE E.elm_ref = A.elm_ref AND E.list_elm2app_list = @ListRowId
);

---------------------------------------------------------
-- GST_TYPE
---------------------------------------------------------
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST WHERE list_ref = 'GST_TYPE')
BEGIN
    SELECT @NewListId = ISNULL(MAX(row_id), 0) + 1 FROM TBL_APP_LIST;
    INSERT INTO TBL_APP_LIST (row_id, name, list_ref, createdate, updatedate)
    VALUES (@NewListId, 'GST Type', 'GST_TYPE', GETDATE(), GETDATE());
END

SELECT @ListRowId = row_id FROM TBL_APP_LIST WHERE list_ref = 'GST_TYPE';
IF @ListRowId IS NULL BEGIN PRINT 'Error: GST_TYPE list not found'; RETURN; END

SELECT @MaxRowId = ISNULL(MAX(row_id), 0) FROM TBL_APP_LIST_ELM;

INSERT INTO TBL_APP_LIST_ELM
    (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
SELECT
    @MaxRowId + ROW_NUMBER() OVER (ORDER BY A.pos),
    A.name, A.pos, A.elm_ref, 0, 1, @ListRowId, A.name, GETDATE(), GETDATE(), 0
FROM (
    SELECT 'RCM'    AS name, 1 AS pos, 'RCM'      AS elm_ref UNION ALL
    SELECT 'FCM',           2,         'FCM'                 UNION ALL
    SELECT '0% GST',        3,         'ZERO_GST'
) A
WHERE NOT EXISTS (
    SELECT 1 FROM TBL_APP_LIST_ELM E
    WHERE E.elm_ref = A.elm_ref AND E.list_elm2app_list = @ListRowId
);

---------------------------------------------------------
-- TRANSPORT_MODE
---------------------------------------------------------
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST WHERE list_ref = 'TRANSPORT_MODE')
BEGIN
    SELECT @NewListId = ISNULL(MAX(row_id), 0) + 1 FROM TBL_APP_LIST;
    INSERT INTO TBL_APP_LIST (row_id, name, list_ref, createdate, updatedate)
    VALUES (@NewListId, 'Transport_mode', 'TRANSPORT_MODE', GETDATE(), GETDATE());
END

SELECT @ListRowId = row_id FROM TBL_APP_LIST WHERE list_ref = 'TRANSPORT_MODE';
IF @ListRowId IS NULL BEGIN PRINT 'Error: TRANSPORT_MODE list not found'; RETURN; END

SELECT @MaxRowId = ISNULL(MAX(row_id), 0) FROM TBL_APP_LIST_ELM;

INSERT INTO TBL_APP_LIST_ELM
    (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
SELECT
    @MaxRowId + ROW_NUMBER() OVER (ORDER BY A.pos),
    A.name, A.pos, A.elm_ref, 0, 1, @ListRowId, A.name, GETDATE(), GETDATE(), 0
FROM (
    SELECT 'SURFACE' AS name, 1 AS pos, 'SURFACE' AS elm_ref UNION ALL
    SELECT 'AIR',            2,         'AIR'                UNION ALL
    SELECT 'TRAIN',          3,         'TRAIN'
) A
WHERE NOT EXISTS (
    SELECT 1 FROM TBL_APP_LIST_ELM E
    WHERE E.elm_ref = A.elm_ref AND E.list_elm2app_list = @ListRowId
);

---------------------------------------------------------
-- PO_STATUS
---------------------------------------------------------
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST WHERE list_ref = 'PO_STATUS')
BEGIN
    SELECT @NewListId = ISNULL(MAX(row_id), 0) + 1 FROM TBL_APP_LIST;
    INSERT INTO TBL_APP_LIST (row_id, name, list_ref, createdate, updatedate)
    VALUES (@NewListId, 'PO Status', 'PO_STATUS', GETDATE(), GETDATE());
END

SELECT @ListRowId = row_id FROM TBL_APP_LIST WHERE list_ref = 'PO_STATUS';
IF @ListRowId IS NULL BEGIN PRINT 'Error: PO_STATUS list not found'; RETURN; END

SELECT @MaxRowId = ISNULL(MAX(row_id), 0) FROM TBL_APP_LIST_ELM;

INSERT INTO TBL_APP_LIST_ELM
    (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
SELECT
    @MaxRowId + ROW_NUMBER() OVER (ORDER BY A.pos),
    A.name, A.pos, A.elm_ref,
    CASE WHEN A.elm_ref = 'INITIATED' THEN 1 ELSE 0 END,
    1, @ListRowId, A.name, GETDATE(), GETDATE(), 0
FROM (
    SELECT 'Initiated'        AS name, 1 AS pos, 'INITIATED'        AS elm_ref UNION ALL
    SELECT 'Rejected',                2,         'REJECTED'                    UNION ALL
    SELECT 'Approval Pending',        3,         'APPROVAL_PENDING'            UNION ALL
    SELECT 'Approved',                4,         'APPROVED'
) A
WHERE NOT EXISTS (
    SELECT 1 FROM TBL_APP_LIST_ELM E
    WHERE E.elm_ref = A.elm_ref AND E.list_elm2app_list = @ListRowId
);

---------------------------------------------------------
-- RECEIPT_STATUS
---------------------------------------------------------
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST WHERE list_ref = 'RECEIPT_STATUS')
BEGIN
    SELECT @NewListId = ISNULL(MAX(row_id), 0) + 1 FROM TBL_APP_LIST;
    INSERT INTO TBL_APP_LIST (row_id, name, list_ref, createdate, updatedate)
    VALUES (@NewListId, 'Receipt_Status', 'RECEIPT_STATUS', GETDATE(), GETDATE());
END

SELECT @ListRowId = row_id FROM TBL_APP_LIST WHERE list_ref = 'RECEIPT_STATUS';
IF @ListRowId IS NULL BEGIN PRINT 'Error: RECEIPT_STATUS list not found'; RETURN; END

SELECT @MaxRowId = ISNULL(MAX(row_id), 0) FROM TBL_APP_LIST_ELM;

INSERT INTO TBL_APP_LIST_ELM
    (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
SELECT
    @MaxRowId + ROW_NUMBER() OVER (ORDER BY A.pos),
    A.name, A.pos, A.elm_ref,
    CASE WHEN A.elm_ref = 'INITIATED' THEN 1 ELSE 0 END,
    1, @ListRowId, A.name, GETDATE(), GETDATE(), 0
FROM (
    SELECT 'Initiated' AS name, 1 AS pos, 'INITIATED' AS elm_ref UNION ALL
    SELECT 'Approved',          2,         'APPROVED'             UNION ALL
    SELECT 'Rejected',          3,         'REJECTED'
) A
WHERE NOT EXISTS (
    SELECT 1 FROM TBL_APP_LIST_ELM E
    WHERE E.elm_ref = A.elm_ref AND E.list_elm2app_list = @ListRowId
);

---------------------------------------------------------
-- CUST_ENTITY
---------------------------------------------------------
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST WHERE list_ref = 'CUST_ENTITY')
BEGIN
    SELECT @NewListId = ISNULL(MAX(row_id), 0) + 1 FROM TBL_APP_LIST;
    INSERT INTO TBL_APP_LIST (row_id, name, list_ref, createdate, updatedate)
    VALUES (@NewListId, 'Cust Entity', 'CUST_ENTITY', GETDATE(), GETDATE());
END

SELECT @ListRowId = row_id FROM TBL_APP_LIST WHERE list_ref = 'CUST_ENTITY';
IF @ListRowId IS NULL BEGIN PRINT 'Error: CUST_ENTITY list not found'; RETURN; END

SELECT @MaxRowId = ISNULL(MAX(row_id), 0) FROM TBL_APP_LIST_ELM;

INSERT INTO TBL_APP_LIST_ELM
    (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
SELECT
    @MaxRowId + ROW_NUMBER() OVER (ORDER BY A.pos),
    A.name, A.pos, A.elm_ref, 0, 1, @ListRowId, A.name, GETDATE(), GETDATE(), 0
FROM (
    SELECT 'MNS'      AS name, 1 AS pos, 'MNS'      AS elm_ref UNION ALL
    SELECT 'Domestic',         2,         'DOMESTIC'
) A
WHERE NOT EXISTS (
    SELECT 1 FROM TBL_APP_LIST_ELM E
    WHERE E.elm_ref = A.elm_ref AND E.list_elm2app_list = @ListRowId
);

---------------------------------------------------------
-- DRIVER_DOCTYPE
---------------------------------------------------------
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST WHERE list_ref = 'DRIVER_DOCTYPE')
BEGIN
    SELECT @NewListId = ISNULL(MAX(row_id), 0) + 1 FROM TBL_APP_LIST;
    INSERT INTO TBL_APP_LIST (row_id, name, list_ref, createdate, updatedate)
    VALUES (@NewListId, 'Driver_Doctype', 'DRIVER_DOCTYPE', GETDATE(), GETDATE());
END

SELECT @ListRowId = row_id FROM TBL_APP_LIST WHERE list_ref = 'DRIVER_DOCTYPE';
IF @ListRowId IS NULL BEGIN PRINT 'Error: DRIVER_DOCTYPE list not found'; RETURN; END

SELECT @MaxRowId = ISNULL(MAX(row_id), 0) FROM TBL_APP_LIST_ELM;

INSERT INTO TBL_APP_LIST_ELM
    (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
SELECT
    @MaxRowId + ROW_NUMBER() OVER (ORDER BY A.pos),
    A.name, A.pos, A.elm_ref, 0, 1, @ListRowId, A.name, GETDATE(), GETDATE(), 0
FROM (
    SELECT 'Aadhar Card'       AS name, 1 AS pos, 'AADHAAR CARD'   AS elm_ref UNION ALL
    SELECT 'Driving License',           2,         'DRIVING LICENSE'           UNION ALL
    SELECT 'Pan Card',                  3,         'PAN CARD'                  UNION ALL
    SELECT 'Passport Details',          4,         'PASSPORTDETAILS'
) A
WHERE NOT EXISTS (
    SELECT 1 FROM TBL_APP_LIST_ELM E
    WHERE E.elm_ref = A.elm_ref AND E.list_elm2app_list = @ListRowId
);

---------------------------------------------------------
-- BANK
---------------------------------------------------------
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST WHERE list_ref = 'BANK')
BEGIN
    SELECT @NewListId = ISNULL(MAX(row_id), 0) + 1 FROM TBL_APP_LIST;
    INSERT INTO TBL_APP_LIST (row_id, name, list_ref, createdate, updatedate)
    VALUES (@NewListId, 'Bank', 'BANK', GETDATE(), GETDATE());
END

SELECT @ListRowId = row_id FROM TBL_APP_LIST WHERE list_ref = 'BANK';
IF @ListRowId IS NULL BEGIN PRINT 'Error: BANK list not found'; RETURN; END

SELECT @MaxRowId = ISNULL(MAX(row_id), 0) FROM TBL_APP_LIST_ELM;

INSERT INTO TBL_APP_LIST_ELM
    (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
SELECT
    @MaxRowId + ROW_NUMBER() OVER (ORDER BY A.pos),
    A.name, A.pos, A.elm_ref, 0, 1, @ListRowId, A.name, GETDATE(), GETDATE(), 0
FROM (
    SELECT 'Kotak' AS name, 1 AS pos, 'KOTAK' AS elm_ref UNION ALL
    SELECT 'SBI',           2,         'SBI'              UNION ALL
    SELECT 'Union',         3,         'UNION'            UNION ALL
    SELECT 'Icici',         4,         'ICICI'
) A
WHERE NOT EXISTS (
    SELECT 1 FROM TBL_APP_LIST_ELM E
    WHERE E.elm_ref = A.elm_ref AND E.list_elm2app_list = @ListRowId
);

---------------------------------------------------------
-- OPEN_BAL
---------------------------------------------------------
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST WHERE list_ref = 'OPEN_BAL')
BEGIN
    SELECT @NewListId = ISNULL(MAX(row_id), 0) + 1 FROM TBL_APP_LIST;
    INSERT INTO TBL_APP_LIST (row_id, name, list_ref, createdate, updatedate)
    VALUES (@NewListId, 'OpenBal', 'OPEN_BAL', GETDATE(), GETDATE());
END

SELECT @ListRowId = row_id FROM TBL_APP_LIST WHERE list_ref = 'OPEN_BAL';
IF @ListRowId IS NULL BEGIN PRINT 'Error: OPEN_BAL list not found'; RETURN; END

SELECT @MaxRowId = ISNULL(MAX(row_id), 0) FROM TBL_APP_LIST_ELM;

INSERT INTO TBL_APP_LIST_ELM
    (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
SELECT
    @MaxRowId + ROW_NUMBER() OVER (ORDER BY A.pos),
    A.name, A.pos, A.elm_ref, 0, 1, @ListRowId, A.name, GETDATE(), GETDATE(), 0
FROM (
    SELECT 'cr.' AS name, 1 AS pos, 'credit' AS elm_ref UNION ALL
    SELECT 'dr.',          2,         'debit'
) A
WHERE NOT EXISTS (
    SELECT 1 FROM TBL_APP_LIST_ELM E
    WHERE E.elm_ref = A.elm_ref AND E.list_elm2app_list = @ListRowId
);

---------------------------------------------------------
-- DRIVER_STATUS
---------------------------------------------------------
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST WHERE list_ref = 'DRIVER_STATUS')
BEGIN
    SELECT @NewListId = ISNULL(MAX(row_id), 0) + 1 FROM TBL_APP_LIST;
    INSERT INTO TBL_APP_LIST (row_id, name, list_ref, createdate, updatedate)
    VALUES (@NewListId, 'Driver Status', 'DRIVER_STATUS', GETDATE(), GETDATE());
END

SELECT @ListRowId = row_id FROM TBL_APP_LIST WHERE list_ref = 'DRIVER_STATUS';
IF @ListRowId IS NULL BEGIN PRINT 'Error: DRIVER_STATUS list not found'; RETURN; END

SELECT @MaxRowId = ISNULL(MAX(row_id), 0) FROM TBL_APP_LIST_ELM;

INSERT INTO TBL_APP_LIST_ELM
    (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
SELECT
    @MaxRowId + ROW_NUMBER() OVER (ORDER BY A.pos),
    A.name, A.pos, A.elm_ref,
    CASE WHEN A.name = 'Active' THEN 1 ELSE 0 END,
    1, @ListRowId, A.name, GETDATE(), GETDATE(), 0
FROM (
    SELECT 'EMP_Active'   AS name, 1 AS pos, 'ACTIVE_D'   AS elm_ref UNION ALL
    SELECT 'Inactive',          2,         'INACTIVE'            UNION ALL
    SELECT 'Hold',              3,         'HOLD'                UNION ALL
    SELECT 'Resign',            4,         'RESIGN'              UNION ALL
    SELECT 'Suspend',           5,         'SUSPEND'
) A
WHERE NOT EXISTS (
    SELECT 1 FROM TBL_APP_LIST_ELM E
    WHERE E.elm_ref = A.elm_ref AND E.list_elm2app_list = @ListRowId
);

---------------------------------------------------------
-- SALARY_TYPE
---------------------------------------------------------
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST WHERE list_ref = 'SALARY_TYPE')
BEGIN
    SELECT @NewListId = ISNULL(MAX(row_id), 0) + 1 FROM TBL_APP_LIST;
    INSERT INTO TBL_APP_LIST (row_id, name, list_ref, createdate, updatedate)
    VALUES (@NewListId, 'Salary Type', 'SALARY_TYPE', GETDATE(), GETDATE());
END

SELECT @ListRowId = row_id FROM TBL_APP_LIST WHERE list_ref = 'SALARY_TYPE';
IF @ListRowId IS NULL BEGIN PRINT 'Error: SALARY_TYPE list not found'; RETURN; END

SELECT @MaxRowId = ISNULL(MAX(row_id), 0) FROM TBL_APP_LIST_ELM;

INSERT INTO TBL_APP_LIST_ELM
    (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
SELECT
    @MaxRowId + ROW_NUMBER() OVER (ORDER BY A.pos),
    A.name, A.pos, A.elm_ref,
    CASE WHEN A.name = 'Monthly' THEN 1 ELSE 0 END,
    1, @ListRowId, A.name, GETDATE(), GETDATE(), 0
FROM (
    SELECT 'Daily'   AS name, 1 AS pos, 'DAILY'   AS elm_ref UNION ALL
    SELECT 'Weekly',           2,         'WEEKLY'             UNION ALL
    SELECT 'Monthly',          3,         'MONTHLY'            UNION ALL
    SELECT 'Yearly',           4,         'YEARLY'
) A
WHERE NOT EXISTS (
    SELECT 1 FROM TBL_APP_LIST_ELM E
    WHERE E.elm_ref = A.elm_ref AND E.list_elm2app_list = @ListRowId
);

---------------------------------------------------------
-- EMPLOYEE_TYPE
---------------------------------------------------------
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST WHERE list_ref = 'EMPLOYEE_TYPE')
BEGIN
    SELECT @NewListId = ISNULL(MAX(row_id), 0) + 1 FROM TBL_APP_LIST;
    INSERT INTO TBL_APP_LIST (row_id, name, list_ref, createdate, updatedate)
    VALUES (@NewListId, 'Employee Type', 'EMPLOYEE_TYPE', GETDATE(), GETDATE());
END

SELECT @ListRowId = row_id FROM TBL_APP_LIST WHERE list_ref = 'EMPLOYEE_TYPE';
IF @ListRowId IS NULL BEGIN PRINT 'Error: EMPLOYEE_TYPE list not found'; RETURN; END

SELECT @MaxRowId = ISNULL(MAX(row_id), 0) FROM TBL_APP_LIST_ELM;

INSERT INTO TBL_APP_LIST_ELM
    (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
SELECT
    @MaxRowId + ROW_NUMBER() OVER (ORDER BY A.pos),
    A.name, A.pos, A.elm_ref,
    CASE WHEN A.name = 'Driver' THEN 1 ELSE 0 END,
    1, @ListRowId, A.name, GETDATE(), GETDATE(), 0
FROM (
    SELECT 'Driver' AS name, 1 AS pos, 'DRIVER' AS elm_ref UNION ALL
    SELECT 'Others',          2,         'OTHERS'
) A
WHERE NOT EXISTS (
    SELECT 1 FROM TBL_APP_LIST_ELM E
    WHERE E.elm_ref = A.elm_ref AND E.list_elm2app_list = @ListRowId
);

---------------------------------------------------------
-- JOBCARD_OPSSTATUS
---------------------------------------------------------
IF EXISTS (SELECT 1 FROM TBL_APP_LIST WHERE list_ref = 'JOBCARD_OPSSTATUS')
BEGIN
    SELECT 'JobCard_OpsStatus already exists in TBL_APP_LIST' AS Message, row_id
    FROM TBL_APP_LIST WHERE list_ref = 'JOBCARD_OPSSTATUS';
END
ELSE
BEGIN
    SELECT @AppListRowId = ISNULL(MAX(row_id), 0) + 1 FROM TBL_APP_LIST;
    INSERT INTO TBL_APP_LIST (row_id, name, list_ref, createdate, updatedate)
    VALUES (@AppListRowId, 'JobCard_OpsStatus', 'JOBCARD_OPSSTATUS', GETDATE(), GETDATE());
    PRINT 'JobCard_OpsStatus inserted into TBL_APP_LIST';
END

SELECT @AppListRowId = row_id FROM TBL_APP_LIST WHERE list_ref = 'JOBCARD_OPSSTATUS';

IF EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE list_elm2app_list = @AppListRowId)
BEGIN
    PRINT 'Status elements already exist for JobCard_OpsStatus';
END
ELSE
BEGIN
    SELECT @ElmBaseRowId = ISNULL(MAX(row_id), 0) FROM TBL_APP_LIST_ELM;
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
    VALUES
        (@ElmBaseRowId + 1, 'Initiated',           1, 'INITIATED',        1, 1, @AppListRowId, NULL, GETDATE(), GETDATE(), 0),
        (@ElmBaseRowId + 2, 'Active-Inprogress',   2, 'INPROGRESS_START', 0, 1, @AppListRowId, NULL, GETDATE(), GETDATE(), 0),
        (@ElmBaseRowId + 3, 'Paused-Inprogress',   3, 'INPROGRESS_PAUSE', 0, 1, @AppListRowId, NULL, GETDATE(), GETDATE(), 0),
        (@ElmBaseRowId + 4, 'Waiting For Part',    4, 'WAITING_FOR_PART', 0, 1, @AppListRowId, NULL, GETDATE(), GETDATE(), 0),
        (@ElmBaseRowId + 5, 'Complete',            5, 'COMPLETE',         0, 1, @AppListRowId, NULL, GETDATE(), GETDATE(), 0);
    PRINT 'JobCard_OpsStatus elements inserted successfully';
END

---------------------------------------------------------
-- PARTS_REQUIRED
---------------------------------------------------------
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST WHERE list_ref = 'PARTS_REQUIRED')
BEGIN
    INSERT INTO TBL_APP_LIST (row_id, name, list_ref, createdate, updatedate)
    VALUES ((SELECT MAX(row_id) + 1 FROM TBL_APP_LIST), 'Parts_Required', 'PARTS_REQUIRED', GETDATE(), GETDATE());
END

SELECT @PartsRequiredListId = row_id FROM TBL_APP_LIST WHERE list_ref = 'PARTS_REQUIRED';

IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'INITIATED'       AND list_elm2app_list = @PartsRequiredListId)
    INSERT INTO TBL_APP_LIST_ELM (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, createdate, updatedate)
    VALUES ((SELECT ISNULL(MAX(row_id),0)+1 FROM TBL_APP_LIST_ELM), 'Initiated',      1, 'INITIATED',      1, 1, @PartsRequiredListId, GETDATE(), GETDATE());

IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'REQUESTED'       AND list_elm2app_list = @PartsRequiredListId)
    INSERT INTO TBL_APP_LIST_ELM (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, createdate, updatedate)
    VALUES ((SELECT ISNULL(MAX(row_id),0)+1 FROM TBL_APP_LIST_ELM), 'Requested',      2, 'REQUESTED',      1, 1, @PartsRequiredListId, GETDATE(), GETDATE());

IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'ISSUE_INITIATED' AND list_elm2app_list = @PartsRequiredListId)
    INSERT INTO TBL_APP_LIST_ELM (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, createdate, updatedate)
    VALUES ((SELECT ISNULL(MAX(row_id),0)+1 FROM TBL_APP_LIST_ELM), 'IssueInitiated', 3, 'ISSUE_INITIATED', 1, 1, @PartsRequiredListId, GETDATE(), GETDATE());

IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'ISSUED'          AND list_elm2app_list = @PartsRequiredListId)
    INSERT INTO TBL_APP_LIST_ELM (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, createdate, updatedate)
    VALUES ((SELECT ISNULL(MAX(row_id),0)+1 FROM TBL_APP_LIST_ELM), 'Issued',         4, 'ISSUED',          1, 1, @PartsRequiredListId, GETDATE(), GETDATE());

IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'ORDERED'         AND list_elm2app_list = @PartsRequiredListId)
    INSERT INTO TBL_APP_LIST_ELM (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, createdate, updatedate)
    VALUES ((SELECT ISNULL(MAX(row_id),0)+1 FROM TBL_APP_LIST_ELM), 'Ordered',        5, 'ORDERED',         1, 1, @PartsRequiredListId, GETDATE(), GETDATE());

---------------------------------------------------------
-- REQUISION_STATUS
---------------------------------------------------------
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST WHERE list_ref = 'REQUISION_STATUS')
BEGIN
    INSERT INTO TBL_APP_LIST (row_id, name, list_ref, createdate, updatedate)
    VALUES ((SELECT ISNULL(MAX(row_id),0)+1 FROM TBL_APP_LIST), 'RequisionStatus', 'REQUISION_STATUS', GETDATE(), GETDATE());
END

SELECT @RequisitionStatusListId = row_id FROM TBL_APP_LIST WHERE list_ref = 'REQUISION_STATUS';

IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'INITIATED'       AND list_elm2app_list = @RequisitionStatusListId)
    INSERT INTO TBL_APP_LIST_ELM (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, createdate, updatedate)
    VALUES ((SELECT ISNULL(MAX(row_id),0)+1 FROM TBL_APP_LIST_ELM), 'Initiated',      1, 'INITIATED',       1, 1, @RequisitionStatusListId, GETDATE(), GETDATE());

IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'CLOSE'           AND list_elm2app_list = @RequisitionStatusListId)
    INSERT INTO TBL_APP_LIST_ELM (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, createdate, updatedate)
    VALUES ((SELECT ISNULL(MAX(row_id),0)+1 FROM TBL_APP_LIST_ELM), 'Close',          2, 'CLOSE',           1, 1, @RequisitionStatusListId, GETDATE(), GETDATE());

IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'APPROVED'        AND list_elm2app_list = @RequisitionStatusListId)
    INSERT INTO TBL_APP_LIST_ELM (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, createdate, updatedate)
    VALUES ((SELECT ISNULL(MAX(row_id),0)+1 FROM TBL_APP_LIST_ELM), 'Approved',       3, 'APPROVED',        1, 1, @RequisitionStatusListId, GETDATE(), GETDATE());

IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'ISSUED'          AND list_elm2app_list = @RequisitionStatusListId)
    INSERT INTO TBL_APP_LIST_ELM (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, createdate, updatedate)
    VALUES ((SELECT ISNULL(MAX(row_id),0)+1 FROM TBL_APP_LIST_ELM), 'Issued',         4, 'ISSUED',          1, 1, @RequisitionStatusListId, GETDATE(), GETDATE());

IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'ORDERED'         AND list_elm2app_list = @RequisitionStatusListId)
    INSERT INTO TBL_APP_LIST_ELM (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, createdate, updatedate)
    VALUES ((SELECT ISNULL(MAX(row_id),0)+1 FROM TBL_APP_LIST_ELM), 'Ordered',        5, 'ORDERED',         1, 1, @RequisitionStatusListId, GETDATE(), GETDATE());

IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'REQUESTED'       AND list_elm2app_list = @RequisitionStatusListId)
    INSERT INTO TBL_APP_LIST_ELM (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, createdate, updatedate)
    VALUES ((SELECT ISNULL(MAX(row_id),0)+1 FROM TBL_APP_LIST_ELM), 'Requested',      6, 'REQUESTED',       1, 1, @RequisitionStatusListId, GETDATE(), GETDATE());

IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'ISSUE_INITIATED' AND list_elm2app_list = @RequisitionStatusListId)
    INSERT INTO TBL_APP_LIST_ELM (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, createdate, updatedate)
    VALUES ((SELECT ISNULL(MAX(row_id),0)+1 FROM TBL_APP_LIST_ELM), 'IssueInitiated', 7, 'ISSUE_INITIATED', 1, 1, @RequisitionStatusListId, GETDATE(), GETDATE());

---------------------------------------------------------
-- VEHICLE_PARKING_BAY
---------------------------------------------------------
IF EXISTS (SELECT 1 FROM TBL_APP_LIST WHERE list_ref = 'VEHICLE_PARKING_BAY')
BEGIN
    SELECT 'Vehicle Parking Bay already exists in TBL_APP_LIST' AS Message, row_id
    FROM TBL_APP_LIST WHERE list_ref = 'VEHICLE_PARKING_BAY';
END
ELSE
BEGIN
    SELECT @VEHICLE_AppListRowId = ISNULL(MAX(row_id), 0) + 1 FROM TBL_APP_LIST;
    INSERT INTO TBL_APP_LIST (row_id, name, list_ref, createdate, updatedate)
    VALUES (@VEHICLE_AppListRowId, 'Vehicle_Parking_Bay', 'VEHICLE_PARKING_BAY', GETDATE(), GETDATE());
    PRINT 'Vehicle Parking Bay inserted into TBL_APP_LIST';
END

SELECT @VEHICLE_AppListRowId = row_id FROM TBL_APP_LIST WHERE list_ref = 'VEHICLE_PARKING_BAY';

IF EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE list_elm2app_list = @VEHICLE_AppListRowId)
BEGIN
    PRINT 'Bay elements already exist';
END
ELSE
BEGIN
    SELECT @VEHICLE_ElmBaseRowId = ISNULL(MAX(row_id), 0) FROM TBL_APP_LIST_ELM;
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
    VALUES
        (@VEHICLE_ElmBaseRowId + 1, 'Bay 1', 1, 'BAY1', 1, 1, @VEHICLE_AppListRowId, NULL, GETDATE(), GETDATE(), 0),
        (@VEHICLE_ElmBaseRowId + 2, 'Bay 2', 2, 'BAY2', 0, 1, @VEHICLE_AppListRowId, NULL, GETDATE(), GETDATE(), 0),
        (@VEHICLE_ElmBaseRowId + 3, 'Bay 3', 3, 'BAY3', 0, 1, @VEHICLE_AppListRowId, NULL, GETDATE(), GETDATE(), 0),
        (@VEHICLE_ElmBaseRowId + 4, 'Bay 4', 4, 'BAY4', 0, 1, @VEHICLE_AppListRowId, NULL, GETDATE(), GETDATE(), 0),
        (@VEHICLE_ElmBaseRowId + 5, 'Bay 5', 5, 'BAY5', 0, 1, @VEHICLE_AppListRowId, NULL, GETDATE(), GETDATE(), 0),
        (@VEHICLE_ElmBaseRowId + 6, 'Bay 6', 6, 'BAY6', 0, 1, @VEHICLE_AppListRowId, NULL, GETDATE(), GETDATE(), 0),
        (@VEHICLE_ElmBaseRowId + 7, 'Bay 7', 7, 'BAY7', 0, 1, @VEHICLE_AppListRowId, NULL, GETDATE(), GETDATE(), 0);
    PRINT 'Vehicle Parking Bays inserted successfully';
END

---------------------------------------------------------
-- REQUISITION_STOCK_STATUS
---------------------------------------------------------
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST WHERE list_ref = 'REQUISITION_STOCK_STATUS')
BEGIN
    INSERT INTO TBL_APP_LIST (row_id, name, list_ref, createdate, updatedate)
    VALUES ((SELECT ISNULL(MAX(row_id),0)+1 FROM TBL_APP_LIST), 'Requisition Stock Status', 'REQUISITION_STOCK_STATUS', GETDATE(), GETDATE());
END

SELECT TOP 1 @ListId = row_id FROM TBL_APP_LIST WHERE list_ref = 'REQUISITION_STOCK_STATUS';

IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'IN_STOCK'     AND list_elm2app_list = @ListId)
    INSERT INTO TBL_APP_LIST_ELM (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, createdate, updatedate)
    VALUES ((SELECT ISNULL(MAX(row_id),0)+1 FROM TBL_APP_LIST_ELM), 'In Stock',     1, 'IN_STOCK',     1, 1, @ListId, GETDATE(), GETDATE());

IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'LOW_STOCK'    AND list_elm2app_list = @ListId)
    INSERT INTO TBL_APP_LIST_ELM (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, createdate, updatedate)
    VALUES ((SELECT ISNULL(MAX(row_id),0)+1 FROM TBL_APP_LIST_ELM), 'Low Stock',    2, 'LOW_STOCK',    0, 1, @ListId, GETDATE(), GETDATE());

IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'OUT_OF_STOCK' AND list_elm2app_list = @ListId)
    INSERT INTO TBL_APP_LIST_ELM (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, createdate, updatedate)
    VALUES ((SELECT ISNULL(MAX(row_id),0)+1 FROM TBL_APP_LIST_ELM), 'Out of Stock', 3, 'OUT_OF_STOCK', 0, 1, @ListId, GETDATE(), GETDATE());

---------------------------------------------------------
-- BILLFORWARDING
---------------------------------------------------------
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST WHERE list_ref = 'BILLFORWARDING')
BEGIN
    SELECT @NewListId = ISNULL(MAX(row_id), 0) + 1 FROM TBL_APP_LIST;
    INSERT INTO TBL_APP_LIST (row_id, name, list_ref, createdate, updatedate)
    VALUES (@NewListId, 'BillForwarding', 'BILLFORWARDING', GETDATE(), GETDATE());
END

SELECT @ListRowId = row_id FROM TBL_APP_LIST WHERE list_ref = 'BILLFORWARDING';
IF @ListRowId IS NULL BEGIN PRINT 'Error: BILLFORWARDING list not found'; RETURN; END

SELECT @MaxRowId = ISNULL(MAX(row_id), 0) FROM TBL_APP_LIST_ELM;

INSERT INTO TBL_APP_LIST_ELM
    (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
SELECT
    @MaxRowId + ROW_NUMBER() OVER (ORDER BY A.pos),
    A.name, A.pos, A.elm_ref, 0, 1, @ListRowId, A.name, GETDATE(), GETDATE(), 0
FROM (
    SELECT 'Forwarded' AS name, 1 AS pos, 'FORWARDED' AS elm_ref UNION ALL
    SELECT 'Received',          2,         'RECEIVED'
) A
WHERE NOT EXISTS (
    SELECT 1 FROM TBL_APP_LIST_ELM E
    WHERE E.elm_ref = A.elm_ref AND E.list_elm2app_list = @ListRowId
);

---------------------------------------------------------
-- PODFORWARDING
---------------------------------------------------------
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST WHERE list_ref = 'PODFORWARDING')
BEGIN
    SELECT @NewListId = ISNULL(MAX(row_id), 0) + 1 FROM TBL_APP_LIST;
    INSERT INTO TBL_APP_LIST (row_id, name, list_ref, createdate, updatedate)
    VALUES (@NewListId, 'PodForwarding', 'PODFORWARDING', GETDATE(), GETDATE());
END

SELECT @ListRowId = row_id FROM TBL_APP_LIST WHERE list_ref = 'PODFORWARDING';
IF @ListRowId IS NULL BEGIN PRINT 'Error: PODFORWARDING list not found'; RETURN; END

SELECT @MaxRowId = ISNULL(MAX(row_id), 0) FROM TBL_APP_LIST_ELM;

INSERT INTO TBL_APP_LIST_ELM
    (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
SELECT
    @MaxRowId + ROW_NUMBER() OVER (ORDER BY A.pos),
    A.name, A.pos, A.elm_ref, 0, 1, @ListRowId, A.name, GETDATE(), GETDATE(), 0
FROM (
    SELECT 'Forwarded' AS name, 1 AS pos, 'FORWARDED' AS elm_ref UNION ALL
    SELECT 'Received',          2,         'RECEIVED'
) A
WHERE NOT EXISTS (
    SELECT 1 FROM TBL_APP_LIST_ELM E
    WHERE E.elm_ref = A.elm_ref AND E.list_elm2app_list = @ListRowId
);

---------------------------------------------------------
-- PODSUBMISSION
---------------------------------------------------------
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST WHERE list_ref = 'PODSUBMISSION')
BEGIN
    SELECT @NewListId = ISNULL(MAX(row_id), 0) + 1 FROM TBL_APP_LIST;
    INSERT INTO TBL_APP_LIST (row_id, name, list_ref, createdate, updatedate)
    VALUES (@NewListId, 'PodSubmission', 'PODSUBMISSION', GETDATE(), GETDATE());
END

SELECT @ListRowId = row_id FROM TBL_APP_LIST WHERE list_ref = 'PODSUBMISSION';
IF @ListRowId IS NULL BEGIN PRINT 'Error: PODSUBMISSION list not found'; RETURN; END

SELECT @MaxRowId = ISNULL(MAX(row_id), 0) FROM TBL_APP_LIST_ELM;

INSERT INTO TBL_APP_LIST_ELM
    (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
SELECT
    @MaxRowId + ROW_NUMBER() OVER (ORDER BY A.pos),
    A.name, A.pos, A.elm_ref, 0, 1, @ListRowId, A.name, GETDATE(), GETDATE(), 0
FROM (
    SELECT 'Submitted'    AS name, 1 AS pos, 'SUBMITTED'    AS elm_ref UNION ALL
    SELECT 'Acknowledged',         2,         'ACKNOWLEDGED'
) A
WHERE NOT EXISTS (
    SELECT 1 FROM TBL_APP_LIST_ELM E
    WHERE E.elm_ref = A.elm_ref AND E.list_elm2app_list = @ListRowId
);

---------------------------------------------------------
-- CONTACT_ROLES
---------------------------------------------------------
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST WHERE list_ref = 'CONTACT_ROLES')
BEGIN
    SELECT @NewListId = ISNULL(MAX(row_id), 0) + 1 FROM TBL_APP_LIST;
    INSERT INTO TBL_APP_LIST (row_id, name, list_ref, createdate, updatedate)
    VALUES (@NewListId, 'Contact Roles', 'CONTACT_ROLES', GETDATE(), GETDATE());
END

SELECT @ListRowId = row_id FROM TBL_APP_LIST WHERE list_ref = 'CONTACT_ROLES';
IF @ListRowId IS NULL BEGIN PRINT 'Error: CONTACT_ROLES list not found'; RETURN; END

SELECT @MaxRowId = ISNULL(MAX(row_id), 0) FROM TBL_APP_LIST_ELM;

INSERT INTO TBL_APP_LIST_ELM
    (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
SELECT
    @MaxRowId + ROW_NUMBER() OVER (ORDER BY A.pos),
    A.name, A.pos, A.elm_ref, 0, 1, @ListRowId, A.name, GETDATE(), GETDATE(), 0
FROM (
    SELECT 'Manager'   AS name, 1 AS pos, 'MANAGER'                AS elm_ref UNION ALL
    SELECT 'Driver',            2,         'DRIVER'                             UNION ALL
    SELECT 'Clark',             3,         'CLARK'                              UNION ALL
    SELECT 'Accountant',        4,         'ACCOUNTANT'                         UNION ALL
    SELECT 'Employee',          5,         'EMPLOYEE'                           UNION ALL
    SELECT 'Party',             6,         'CUSTOMER_CONTACT_ROLES'             UNION ALL
    SELECT 'Loader',            7,         'LOADER'                             UNION ALL
    SELECT 'Other',             8,         'OTHER'
) A
WHERE NOT EXISTS (
    SELECT 1 FROM TBL_APP_LIST_ELM E
    WHERE E.elm_ref = A.elm_ref AND E.list_elm2app_list = @ListRowId
);

---------------------------------------------------------
-- DOCUMENT_SENT
---------------------------------------------------------
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST WHERE list_ref = 'DOCUMENT_SENT')
BEGIN
    SELECT @NewListId = ISNULL(MAX(row_id), 0) + 1 FROM TBL_APP_LIST;
    INSERT INTO TBL_APP_LIST (row_id, name, list_ref, createdate, updatedate)
    VALUES (@NewListId, 'Document Sent', 'DOCUMENT_SENT', GETDATE(), GETDATE());
END

SELECT @ListRowId = row_id FROM TBL_APP_LIST WHERE list_ref = 'DOCUMENT_SENT';
IF @ListRowId IS NULL BEGIN PRINT 'Error: DOCUMENT_SENT list not found'; RETURN; END

SELECT @MaxRowId = ISNULL(MAX(row_id), 0) FROM TBL_APP_LIST_ELM;

INSERT INTO TBL_APP_LIST_ELM
    (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
SELECT
    @MaxRowId + ROW_NUMBER() OVER (ORDER BY A.pos),
    A.name, A.pos, A.elm_ref, 0, 1, @ListRowId, A.name, GETDATE(), GETDATE(), 0
FROM (
    SELECT 'By Courier' AS name, 1 AS pos, 'BY_COURIER' AS elm_ref UNION ALL
    SELECT 'By Post',            2,         'BY_POST'               UNION ALL
    SELECT 'By Bus',             3,         'BY_BUS'                UNION ALL
    SELECT 'By Train',           4,         'BY_TRAIN'              UNION ALL
    SELECT 'By Air',             5,         'BY_AIR'
) A
WHERE NOT EXISTS (
    SELECT 1 FROM TBL_APP_LIST_ELM E
    WHERE E.elm_ref = A.elm_ref AND E.list_elm2app_list = @ListRowId
);


--INVOICE TYPE
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST WHERE list_ref = 'INVOICE_TYPE_CREDITINVOICE')
BEGIN
    SELECT @NewListId = ISNULL(MAX(row_id), 0) + 1 FROM TBL_APP_LIST;
    INSERT INTO TBL_APP_LIST (row_id, name, list_ref, createdate, updatedate)
    VALUES (@NewListId, 'INVOICE_TYPE_CREDITINVOICE', 'INVOICE_TYPE_CREDITINVOICE', GETDATE(), GETDATE());
END

SELECT @ListRowId = row_id FROM TBL_APP_LIST WHERE list_ref = 'INVOICE_TYPE_CREDITINVOICE';
IF @ListRowId IS NULL BEGIN PRINT 'Error: INVOICE_TYPE_CREDITINVOICE list not found'; RETURN; END

SELECT @MaxRowId = ISNULL(MAX(row_id), 0) FROM TBL_APP_LIST_ELM;

INSERT INTO TBL_APP_LIST_ELM
    (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
SELECT
    @MaxRowId + ROW_NUMBER() OVER (ORDER BY A.pos),
    A.name, A.pos, A.elm_ref, 0, 1, @ListRowId, A.name, GETDATE(), GETDATE(), 0
FROM (
    SELECT 'GST' AS name, 1 AS pos, 'GST' AS elm_ref UNION ALL
    SELECT 'NON GST',            2,         'NON_GST'                UNION ALL
    SELECT 'POY',          3,         'POY'
) A
WHERE NOT EXISTS (
    SELECT 1 FROM TBL_APP_LIST_ELM E
    WHERE E.elm_ref = A.elm_ref AND E.list_elm2app_list = @ListRowId
);





