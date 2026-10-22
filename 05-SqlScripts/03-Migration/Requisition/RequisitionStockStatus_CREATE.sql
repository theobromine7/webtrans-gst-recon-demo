
-- ===============================
-- Requisition Stock Status (Header)
-- ===============================
IF NOT EXISTS (
    SELECT 1 
    FROM TBL_APP_LIST 
    WHERE list_ref = 'REQUISITION_STOCK_STATUS'
)
BEGIN
    INSERT INTO TBL_APP_LIST
    (
        row_id,
        name,
        list_ref,
        createdate,
        updatedate
    )
    VALUES
    (
        (SELECT ISNULL(MAX(row_id), 0) + 1 FROM TBL_APP_LIST),
        'Requisition Stock Status',
        'REQUISITION_STOCK_STATUS',
        GETDATE(),
        GETDATE()
    );
END


IF NOT EXISTS (
    SELECT 1 
    FROM TBL_APP_LIST_ELM 
    WHERE elm_ref = 'IN_STOCK'
      AND list_elm2app_list = (
          SELECT row_id FROM TBL_APP_LIST WHERE list_ref = 'REQUISITION_STOCK_STATUS'
      )
)
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
    (
        row_id, name, pos, elm_ref, is_default, active,
        list_elm2app_list, createdate, updatedate, IsNOnGSTItem
    )
    VALUES
    (
        (SELECT ISNULL(MAX(row_id), 0) + 1 FROM TBL_APP_LIST_ELM),
        'In Stock',
        1,
        'IN_STOCK',
        1,
        1,
        (SELECT row_id FROM TBL_APP_LIST WHERE list_ref = 'REQUISITION_STOCK_STATUS'),
        GETDATE(),
        GETDATE(),
        0
    );
END


IF NOT EXISTS (
    SELECT 1 
    FROM TBL_APP_LIST_ELM 
    WHERE elm_ref = 'LOW_STOCK'
      AND list_elm2app_list = (
          SELECT row_id FROM TBL_APP_LIST WHERE list_ref = 'REQUISITION_STOCK_STATUS'
      )
)
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
    (
        row_id, name, pos, elm_ref, is_default, active,
        list_elm2app_list, createdate, updatedate, IsNOnGSTItem
    )
    VALUES
    (
        (SELECT ISNULL(MAX(row_id), 0) + 1 FROM TBL_APP_LIST_ELM),
        'Low Stock',
        2,
        'LOW_STOCK',
        0,
        1,
        (SELECT row_id FROM TBL_APP_LIST WHERE list_ref = 'REQUISITION_STOCK_STATUS'),
        GETDATE(),
        GETDATE(),
        0
    );
END

IF NOT EXISTS (
    SELECT 1 
    FROM TBL_APP_LIST_ELM 
    WHERE elm_ref = 'OUT_OF_STOCK'
      AND list_elm2app_list = (
          SELECT row_id FROM TBL_APP_LIST WHERE list_ref = 'REQUISITION_STOCK_STATUS'
      )
)
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
    (
        row_id, name, pos, elm_ref, is_default, active,
        list_elm2app_list, createdate, updatedate, IsNOnGSTItem
    )
    VALUES
    (
        (SELECT ISNULL(MAX(row_id), 0) + 1 FROM TBL_APP_LIST_ELM),
        'Out of Stock',
        3,
        'OUT_OF_STOCK',
        0,
        1,
        (SELECT row_id FROM TBL_APP_LIST WHERE list_ref = 'REQUISITION_STOCK_STATUS'),
        GETDATE(),
        GETDATE(),
        0
    );
END

IF NOT EXISTS (
    SELECT 1 
    FROM TBL_APP_LIST_ELM 
    WHERE elm_ref = 'ASSIGNED'
      AND list_elm2app_list = (
          SELECT row_id FROM TBL_APP_LIST WHERE list_ref = 'REQUISITION_STOCK_STATUS'
      )
)
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
    (
        row_id, name, pos, elm_ref, is_default, active,
        list_elm2app_list, createdate, updatedate, IsNOnGSTItem
    )
    VALUES
    (
        (SELECT ISNULL(MAX(row_id), 0) + 1 FROM TBL_APP_LIST_ELM),
        'Assigned',
        4,
        'ASSIGNED',
        0,
        1,
        (SELECT row_id FROM TBL_APP_LIST WHERE list_ref = 'REQUISITION_STOCK_STATUS'),
        GETDATE(),
        GETDATE(),
        0
    );
END

IF NOT EXISTS (
    SELECT 1 
    FROM TBL_APP_LIST_ELM 
    WHERE elm_ref = 'Repair'
      AND list_elm2app_list = (
          SELECT row_id FROM TBL_APP_LIST WHERE list_ref = 'REQUISITION_STOCK_STATUS'
      )
)
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
    (
        row_id, name, pos, elm_ref, is_default, active,
        list_elm2app_list, createdate, updatedate, IsNOnGSTItem
    )
    VALUES
    (
        (SELECT ISNULL(MAX(row_id), 0) + 1 FROM TBL_APP_LIST_ELM),
        'Repair',
        5,
        'Repair',
        0,
        1,
        (SELECT row_id FROM TBL_APP_LIST WHERE list_ref = 'REQUISITION_STOCK_STATUS'),
        GETDATE(),
        GETDATE(),
        0
    );
END

IF NOT EXISTS (
    SELECT 1 
    FROM TBL_APP_LIST_ELM 
    WHERE elm_ref = 'SCRAPPED'
      AND list_elm2app_list = (
          SELECT row_id FROM TBL_APP_LIST WHERE list_ref = 'REQUISITION_STOCK_STATUS'
      )
)
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
    (
        row_id, name, pos, elm_ref, is_default, active,
        list_elm2app_list, createdate, updatedate, IsNOnGSTItem
    )
    VALUES
    (
        (SELECT ISNULL(MAX(row_id), 0) + 1 FROM TBL_APP_LIST_ELM),
        'Scrapped',
        6,
        'SCRAPPED',
        0,
        1,
        (SELECT row_id FROM TBL_APP_LIST WHERE list_ref = 'REQUISITION_STOCK_STATUS'),
        GETDATE(),
        GETDATE(),
        0
    );
END
IF NOT EXISTS (
    SELECT 1 
    FROM TBL_APP_LIST_ELM 
    WHERE elm_ref = 'SOLD'
      AND list_elm2app_list = (
          SELECT row_id FROM TBL_APP_LIST WHERE list_ref = 'REQUISITION_STOCK_STATUS'
      )
)
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
    (
        row_id, name, pos, elm_ref, is_default, active,
        list_elm2app_list, createdate, updatedate, IsNOnGSTItem
    )
    VALUES
    (
        (SELECT ISNULL(MAX(row_id), 0) + 1 FROM TBL_APP_LIST_ELM),
        'Sold',
        7,
        'SOLD',
        0,
        1,
        (SELECT row_id FROM TBL_APP_LIST WHERE list_ref = 'REQUISITION_STOCK_STATUS'),
        GETDATE(),
        GETDATE(),
        0
    );
END
