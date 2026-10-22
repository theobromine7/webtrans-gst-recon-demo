

 INSERT INTO TBL_APP_LIST
(
    row_id,    name,    list_ref,    createdate,    updatedate)
VALUES
(
    998435584,    'PO Status',
    'PO_STATUS',    GETDATE(),   -- createdate
    GETDATE()    -- updatedate
);

INSERT INTO TBL_APP_LIST_ELM
(
    row_id,    name,    pos,    elm_ref,    is_default,    active,    list_elm2app_list,    statname,
    createdate,    updatedate,    IsNOnGSTItem
)
VALUES
(
    999539051,    'Approved',    1,    'APPROVED',    0,    1,    998435584,    'Approved',
    GETDATE(),  GETDATE(),    0
);
