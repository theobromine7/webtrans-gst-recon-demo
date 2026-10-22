IF NOT EXISTS (
    SELECT 1 
    FROM TBL_APP_CONFIG_VAR 
    WHERE var_name = 'LGT_IS_CALL_OLD_TRACKING_PAGE'
)
BEGIN
    INSERT INTO TBL_APP_CONFIG_VAR (
        row_id, var_name, datatype, scope, var_type, def_value, 
        datatypes2app_elm, scope2app_elm, var_type2app_elm, remark, 
        createdate, updatedate, used_in_pgname
    )
    SELECT 
        ISNULL(MAX(row_id), 0) + 1,
        'LGT_IS_CALL_OLD_TRACKING_PAGE',
        0,
        0,
        0,
        '1',
        268435604,
        268435612,
        268435610,
        NULL,
        GETDATE(),
        GETDATE(),
        'TopbarComponent'
    FROM TBL_APP_CONFIG_VAR;
END




