--select * from TBL_ACCESS_CLASS
-- tbl_user_role table Changes : 
IF NOT EXISTS (
    SELECT 1
    FROM sys.tables
    WHERE name = 'TBL_ACCESS_CLASS'
)
BEGIN
    CREATE TABLE TBL_ACCESS_CLASS
(
    row_id            INT NOT NULL PRIMARY KEY,
    title             VARCHAR(50) NULL,
    pass_exp_period   INT NULL,
    warning_period    INT NULL,
    status            INT NULL,
    no_access_db_obj  VARCHAR(MAX) NULL,
    user_role         VARCHAR(100) NULL,
    read_only         BIT NULL,
    createdate        DATETIME2(7) NULL,
    updatedate        DATETIME2(7) NULL,
	createdBy         INT NULL,
    updatedBy         INT NULL,
	createdIp         VARCHAR(50) NULL,
    updatedIp         VARCHAR(50) NULL
);




    PRINT 'Table TBL_ACCESS_CLASS created successfully';
END
ELSE
BEGIN
    PRINT 'Table TBL_ACCESS_CLASS already exists';
END
GO


