


-- Applist for tbl_app_list
IF NOT EXISTS (SELECT 1 FROM tbl_app_list WHERE name = 'VEHICLE_ACCESSORIES')
BEGIN
    INSERT INTO tbl_app_list (row_id, name, list_ref, createdate, updatedate)
    SELECT ISNULL(MAX(row_id), 0) + 1, 'VEHICLE_ACCESSORIES', 'VEHICLE_ACCESSORIES', NULL, NULL
    FROM tbl_app_list;
END


-- Insert AVAILABLE   TBL_APP_LIST_ELM
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'AVAILABLE')
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
    SELECT ISNULL(MAX(row_id), 0) + 1, 'AVAILABLE', 1, 'AVAILABLE', 1, 1,
           (SELECT row_id FROM tbl_app_list WHERE name = 'VEHICLE_ACCESSORIES'),
           '', NULL, NULL, 0
    FROM TBL_APP_LIST_ELM;
END

-- Insert LOST   TBL_APP_LIST_ELM
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'LOST')
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
    SELECT ISNULL(MAX(row_id), 0) + 1, 'LOST', 1, 'LOST', 1, 1,
           (SELECT row_id FROM tbl_app_list WHERE name = 'VEHICLE_ACCESSORIES'),
           '', NULL, NULL, 0
    FROM TBL_APP_LIST_ELM;
END

-- Insert DAMAGE   TBL_APP_LIST_ELM
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'DAMAGE')
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
    SELECT ISNULL(MAX(row_id), 0) + 1, 'DAMAGE', 1, 'DAMAGE', 1, 1,
           (SELECT row_id FROM tbl_app_list WHERE name = 'VEHICLE_ACCESSORIES'),
           '', NULL, NULL, 0
    FROM TBL_APP_LIST_ELM;
END




-- Applist for tbl_app_list
IF NOT EXISTS (SELECT 1 FROM tbl_app_list WHERE name = 'VEHICLE_EMI')
BEGIN
    INSERT INTO tbl_app_list (row_id, name, list_ref, createdate, updatedate)
    SELECT ISNULL(MAX(row_id), 0) + 1, 'VEHICLE_EMI', 'VEHICLE_EMI', NULL, NULL
    FROM tbl_app_list;
END

-- Insert PAYED   TBL_APP_LIST_ELM
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'PAYED')
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
    SELECT ISNULL(MAX(row_id), 0) + 1, 'PAYED', 1, 'PAYED', 1, 1,
           (SELECT row_id FROM tbl_app_list WHERE name = 'VEHICLE_EMI'),
           '', NULL, NULL, 0
    FROM TBL_APP_LIST_ELM;
END

-- Insert PENDING   TBL_APP_LIST_ELM
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'PENDING')
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
    SELECT ISNULL(MAX(row_id), 0) + 1, 'PENDING', 1, 'PENDING', 1, 1,
           (SELECT row_id FROM tbl_app_list WHERE name = 'VEHICLE_EMI'),
           '', NULL, NULL, 0
    FROM TBL_APP_LIST_ELM;
END
IF NOT EXISTS (SELECT 1 FROM tbl_app_list WHERE name = 'VEHICLE_DOCUMENT_TYPE')
BEGIN
    INSERT INTO tbl_app_list (row_id, name, list_ref, createdate, updatedate)
    SELECT ISNULL(MAX(row_id), 0) + 1, 'VEHICLE_DOCUMENT_TYPE', 'VEHICLE_DOCUMENT_TYPE', NULL, NULL
    FROM tbl_app_list;
END


-- Insert RC
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'RC')
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
    SELECT ISNULL(MAX(row_id), 0) + 1, 'RC', 1, 'RC', 1, 1,
           (SELECT row_id FROM tbl_app_list WHERE name = 'VEHICLE_DOCUMENT_TYPE'),
           '', NULL, NULL, 0
    FROM TBL_APP_LIST_ELM;
END

-- Insert INSURANCE
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'INSURANCE')
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
    SELECT ISNULL(MAX(row_id), 0) + 1, 'INSURANCE', 2, 'INSURANCE', 1, 1,
           (SELECT row_id FROM tbl_app_list WHERE name = 'VEHICLE_DOCUMENT_TYPE'),
           '', NULL, NULL, 0
    FROM TBL_APP_LIST_ELM;
END

-- Insert FITNESS
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'FITNESS')
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
    SELECT ISNULL(MAX(row_id), 0) + 1, 'FITNESS', 3, 'FITNESS', 1, 1,
           (SELECT row_id FROM tbl_app_list WHERE name = 'VEHICLE_DOCUMENT_TYPE'),
           '', NULL, NULL, 0
    FROM TBL_APP_LIST_ELM;
END

-- Insert PUC
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'PUC')
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
    SELECT ISNULL(MAX(row_id), 0) + 1, 'PUC', 4, 'PUC', 1, 1,
           (SELECT row_id FROM tbl_app_list WHERE name = 'VEHICLE_DOCUMENT_TYPE'),
           '', NULL, NULL, 0
    FROM TBL_APP_LIST_ELM;
END
