

CREATE TABLE TBL_ACCESS_CLASS
(
    row_id            INT NOT NULL PRIMARY KEY,
    title             VARCHAR(50) NULL,
    pass_exp_period   INT NULL,
    warning_period    INT NULL,
    status            INT NULL,
    no_access_db_obj  VARCHAR(MAX) NULL,
    user_role         INT NULL,
    read_only         INT NULL,
	createdBy         INT NULL,
    updatedBy         INT NULL,
    createdate        DATETIME2(7) NULL,
    updatedate        DATETIME2(7) NULL,
	createdIp         VARCHAR(50) NULL,
    updatedIp         VARCHAR(50) NULL
);

ALTER TABLE TBL_ACCESS_CLASS
ADD 
    createdBy INT NULL,
    updatedBy INT NULL,
    createdIp VARCHAR(50) NULL,
    updatedIp VARCHAR(50) NULL;

	ALTER TABLE TBL_ACCESS_CLASS
ALTER COLUMN user_role VARCHAR(100) NULL;
ALTER TABLE TBL_ACCESS_CLASS
ALTER COLUMN read_only bit NULL;




