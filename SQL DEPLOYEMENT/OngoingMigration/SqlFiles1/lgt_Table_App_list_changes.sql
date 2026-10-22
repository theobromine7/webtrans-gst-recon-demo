---------------------------------------------------------
-- 1. Create List if not exists
---------------------------------------------------------
IF NOT EXISTS (
    SELECT 1
    FROM TBL_APP_LIST
    WHERE list_ref = 'PO_STATUS'
)
BEGIN
    DECLARE @NewListId INT;

    SELECT @NewListId = ISNULL(MAX(row_id), 0) + 1
    FROM TBL_APP_LIST;

    INSERT INTO TBL_APP_LIST
    (
        row_id, name, list_ref, createdate, updatedate
    )
    VALUES
    (
        @NewListId,
        'PO Status',
        'PO_STATUS',
        GETDATE(),
        GETDATE()
    );
END

---------------------------------------------------------
-- 2. Get List Row ID
---------------------------------------------------------
DECLARE @ListRowId INT;

SELECT @ListRowId = row_id
FROM TBL_APP_LIST
WHERE list_ref = 'PO_STATUS';

-- Safety check
IF @ListRowId IS NULL
BEGIN
    PRINT 'Error: PO_STATUS list not found';
    RETURN;
END

---------------------------------------------------------
-- 3. Get Max row_id from element table
---------------------------------------------------------
DECLARE @MaxRowId INT;

SELECT @MaxRowId = ISNULL(MAX(row_id), 0)
FROM TBL_APP_LIST_ELM;

---------------------------------------------------------
-- 4. Insert Status (NO DUPLICATES)
---------------------------------------------------------
INSERT INTO TBL_APP_LIST_ELM
(
    row_id,
    name,
    pos,
    elm_ref,
    is_default,
    active,
    list_elm2app_list,
    statname,
    createdate,
    updatedate,
    IsNOnGSTItem
)
SELECT 
    @MaxRowId + ROW_NUMBER() OVER (ORDER BY A.pos),
    A.name,
    A.pos,
    A.elm_ref,
    CASE WHEN A.elm_ref = 'INITIATED' THEN 1 ELSE 0 END,
    1,
    @ListRowId,
    A.name,
    GETDATE(),
    GETDATE(),
    0
FROM (
    SELECT 'Initiated' AS name, 1 AS pos, 'INITIATED' AS elm_ref
    UNION ALL
    SELECT 'Rejected', 2, 'REJECTED'
    UNION ALL
    SELECT 'Approval Pending', 3, 'APPROVAL_PENDING'
    UNION ALL
    SELECT 'Approved', 4, 'APPROVED'
) A
WHERE NOT EXISTS (
    SELECT 1
    FROM TBL_APP_LIST_ELM E
    WHERE 
        E.elm_ref = A.elm_ref
        AND E.list_elm2app_list = @ListRowId
);

