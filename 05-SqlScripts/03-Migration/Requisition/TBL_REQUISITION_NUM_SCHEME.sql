IF NOT EXISTS (
    SELECT 1 
    FROM tbl_nms 
    WHERE name = 'REQ_HEAD'
)
BEGIN
    INSERT INTO tbl_nms
    (
        tbl_id,
        name,
        type,
        attr_type,
        group_cat,
        comment,
        WF_SPEC,
        CWF_REL,
        PWF_ID,
        title
    )
    VALUES
    (
        (SELECT ISNULL(MAX(tbl_id),0) + 1 FROM tbl_nms),
        'REQ_HEAD',
        0,
        0,
        'Auto Trans',
        'Tables created for new requisition angular',
        NULL,
        NULL,
        NULL,
        NULL
    );
END
