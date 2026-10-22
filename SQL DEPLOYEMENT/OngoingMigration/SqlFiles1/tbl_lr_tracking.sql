
CREATE TABLE tbl_lr_tracking (
    row_id INT IDENTITY(1,1) PRIMARY KEY,
    lr_id2lr_head INT,
    status2app_elm INT,
    status VARCHAR(50),
    _f_row_id INT,
    _f_obj_id INT,
    doc_type VARCHAR(100),
    branch2branch int,
    createDate DATETIME DEFAULT GETDATE(),
    createBy VARCHAR(100),
    updateDate DATETIME NULL,
    updateBy VARCHAR(100)
);
