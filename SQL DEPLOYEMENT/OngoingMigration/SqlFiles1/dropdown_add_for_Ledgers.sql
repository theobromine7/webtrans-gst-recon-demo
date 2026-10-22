

IF NOT EXISTS (
    SELECT 1
    FROM TBL_APP_LIST
    WHERE list_ref = 'OPEN_BAL'
)
BEGIN
    INSERT INTO TBL_APP_LIST
    (
        row_id,    name,    list_ref,    createdate,      updatedate
    )
    SELECT
        ISNULL(MAX(row_id), 0) + 1,   'OpenBal',    'OPEN_BAL',     GETDATE(),     GETDATE()
    FROM TBL_APP_LIST;
END


INSERT INTO TBL_APP_LIST_ELM
(
    row_id,    name,    pos,    elm_ref,    is_default,    active,    list_elm2app_list,    statname,    createdate,    updatedate,    IsNOnGSTItem
)
SELECT
    ISNULL(MAX(row_id),0) + 1,    'cr.',    1,    'credit',    1,    1,    998435588,    'CR',    GETDATE(),    NULL,    NULL
FROM TBL_APP_LIST_ELM;

INSERT INTO TBL_APP_LIST_ELM
(
    row_id,    name,    pos,    elm_ref,    is_default,    active,    list_elm2app_list,    statname,    createdate,    updatedate,    IsNOnGSTItem)
SELECT
    ISNULL(MAX(row_id),0) + 1,    'dr.',    2,    'debit',    0,    1,    998435588,    'DR',    GETDATE(),    NULL,    NULL
FROM TBL_APP_LIST_ELM;
