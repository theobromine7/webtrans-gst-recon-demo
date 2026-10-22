-- =========================================================
-- Variables declared ONCE at the top, reused for all blocks
-- =========================================================
DECLARE @NewListId            INT;
DECLARE @ListRowId            INT;
DECLARE @MaxRowId             INT;
DECLARE @ListId               INT;

-- Dedicated vars for JOBCARD / VEHICLE blocks
DECLARE @AppListRowId         INT;
DECLARE @ElmBaseRowId         INT;
DECLARE @VEHICLE_AppListRowId INT;
DECLARE @VEHICLE_ElmBaseRowId INT;
DECLARE @PartsRequiredListId  INT;
DECLARE @RequisitionStatusListId INT;

---------------------------------------------------------
-- 1. Customer Ticket Status
---------------------------------------------------------

IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST WHERE list_ref = 'CUSTOMER_TICKET_STATUS')
BEGIN
    SELECT @NewListId = ISNULL(MAX(row_id), 0) + 1 FROM TBL_APP_LIST;
    INSERT INTO TBL_APP_LIST (row_id, name, list_ref, createdate, updatedate)
    VALUES (@NewListId, 'Customer Ticket Status', 'CUSTOMER_TICKET_STATUS', GETDATE(), GETDATE());
END

SELECT @ListRowId = row_id FROM TBL_APP_LIST WHERE list_ref = 'CUSTOMER_TICKET_STATUS';

IF @ListRowId IS NULL 
BEGIN 
    PRINT 'Error: CUSTOMER_TICKET_STATUS list not found'; 
    RETURN; 
END

SELECT @MaxRowId = ISNULL(MAX(row_id), 0) FROM TBL_APP_LIST_ELM;

INSERT INTO TBL_APP_LIST_ELM
    (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
SELECT
    @MaxRowId + ROW_NUMBER() OVER (ORDER BY A.pos),
    A.name, A.pos, A.elm_ref, 0, 1, @ListRowId, A.name, GETDATE(), GETDATE(), 0
FROM (
    SELECT 'Open' AS name, 1 AS pos, 'OPEN' AS elm_ref UNION ALL
    SELECT 'In Progress',  2,        'IN_PROGRESS'     UNION ALL
    SELECT 'Resolved',     3,        'RESOLVED'        UNION ALL
    SELECT 'Re-Open',      4,        'RE_OPEN'         UNION ALL
    SELECT 'Hold',         5,        'HOLD'            UNION ALL
    SELECT 'Closed',       6,        'CLOSED'          UNION ALL
    SELECT 'Cancle',       7,        'CANCLE'
) A
WHERE NOT EXISTS (
    SELECT 1 FROM TBL_APP_LIST_ELM E
    WHERE E.elm_ref = A.elm_ref AND E.list_elm2app_list = @ListRowId
);


---------------------------------------------------------
-- 2. Customer Ticket Category
---------------------------------------------------------

IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST WHERE list_ref = 'CUSTOMER_TICKET_CATEGORY')
BEGIN
    SELECT @NewListId = ISNULL(MAX(row_id), 0) + 1 FROM TBL_APP_LIST;
    INSERT INTO TBL_APP_LIST (row_id, name, list_ref, createdate, updatedate)
    VALUES (@NewListId, 'Customer Ticket Category', 'CUSTOMER_TICKET_CATEGORY', GETDATE(), GETDATE());
END

SELECT @ListRowId = row_id FROM TBL_APP_LIST WHERE list_ref = 'CUSTOMER_TICKET_CATEGORY';

IF @ListRowId IS NULL 
BEGIN 
    PRINT 'Error: CUSTOMER_TICKET_CATEGORY list not found'; 
    RETURN; 
END

SELECT @MaxRowId = ISNULL(MAX(row_id), 0) FROM TBL_APP_LIST_ELM;

INSERT INTO TBL_APP_LIST_ELM
    (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
SELECT
    @MaxRowId + ROW_NUMBER() OVER (ORDER BY A.pos),
    A.name, A.pos, A.elm_ref, 0, 1, @ListRowId, A.name, GETDATE(), GETDATE(), 0
FROM (
    SELECT 'Operation' AS name, 1 AS pos, 'OPERATION' AS elm_ref UNION ALL
    SELECT 'Billing/Finance',   2,        'BILLING_FINANCE'  UNION ALL
    SELECT 'Other',             3,        'OTHER'
) A
WHERE NOT EXISTS (
    SELECT 1 FROM TBL_APP_LIST_ELM E
    WHERE E.elm_ref = A.elm_ref AND E.list_elm2app_list = @ListRowId
);