
IF NOT EXISTS (
    SELECT 1 FROM sys.columns c
    INNER JOIN sys.objects o ON c.object_id = o.object_id
    WHERE LOWER(o.name) = 'tbl_tds_master'
      AND LOWER(c.name) = 'title'
)
BEGIN
    ALTER TABLE TBL_TDS_MASTER ADD title VARCHAR(100) NULL;
    PRINT 'Column ''title'' added in table TBL_TDS_MASTER';
END
ELSE PRINT 'Column ''title'' already exists in table TBL_TDS_MASTER';


IF NOT EXISTS (
    SELECT 1 FROM sys.columns c
    INNER JOIN sys.objects o ON c.object_id = o.object_id
    WHERE LOWER(o.name) = 'tbl_tds_master'
      AND LOWER(c.name) = 'taxrate'
)
BEGIN
    ALTER TABLE TBL_TDS_MASTER ADD taxrate FLOAT NULL;
    PRINT 'Column ''taxrate'' added in table TBL_TDS_MASTER';
END
ELSE PRINT 'Column ''taxrate'' already exists in table TBL_TDS_MASTER';


IF NOT EXISTS (
    SELECT 1 FROM sys.columns c
    INNER JOIN sys.objects o ON c.object_id = o.object_id
    WHERE LOWER(o.name) = 'tbl_tds_master'
      AND LOWER(c.name) = 'single_threshold'
)
BEGIN
    ALTER TABLE TBL_TDS_MASTER ADD single_threshold FLOAT NULL;
    PRINT 'Column ''single_threshold'' added in table TBL_TDS_MASTER';
END
ELSE PRINT 'Column ''single_threshold'' already exists in table TBL_TDS_MASTER';


IF NOT EXISTS (
    SELECT 1 FROM sys.columns c
    INNER JOIN sys.objects o ON c.object_id = o.object_id
    WHERE LOWER(o.name) = 'tbl_tds_master'
      AND LOWER(c.name) = 'cumulative_threshold'
)
BEGIN
    ALTER TABLE TBL_TDS_MASTER ADD cumulative_threshold FLOAT NULL;
    PRINT 'Column ''cumulative_threshold'' added in table TBL_TDS_MASTER';
END
ELSE PRINT 'Column ''cumulative_threshold'' already exists in table TBL_TDS_MASTER';


IF NOT EXISTS (
    SELECT 1 FROM sys.columns c
    INNER JOIN sys.objects o ON c.object_id = o.object_id
    WHERE LOWER(o.name) = 'tbl_tds_master'
      AND LOWER(c.name) = 'tds2ledger'
)
BEGIN
    ALTER TABLE TBL_TDS_MASTER ADD tds2ledger INT NULL;
    PRINT 'Column ''tds2ledger'' added in table TBL_TDS_MASTER';
END
ELSE PRINT 'Column ''tds2ledger'' already exists in table TBL_TDS_MASTER';


IF NOT EXISTS (
    SELECT 1 FROM sys.columns c
    INNER JOIN sys.objects o ON c.object_id = o.object_id
    WHERE LOWER(o.name) = 'tbl_tds_master'
      AND LOWER(c.name) = 'create_date'
)
BEGIN
    ALTER TABLE TBL_TDS_MASTER ADD create_date DATETIME NULL;
    PRINT 'Column ''create_date'' added in table TBL_TDS_MASTER';
END
ELSE PRINT 'Column ''create_date'' already exists in table TBL_TDS_MASTER';


IF NOT EXISTS (
    SELECT 1 FROM sys.columns c
    INNER JOIN sys.objects o ON c.object_id = o.object_id
    WHERE LOWER(o.name) = 'tbl_tds_master'
      AND LOWER(c.name) = 'modify_date'
)
BEGIN
    ALTER TABLE TBL_TDS_MASTER ADD modify_date DATETIME NULL;
    PRINT 'Column ''modify_date'' added in table TBL_TDS_MASTER';
END
ELSE PRINT 'Column ''modify_date'' already exists in table TBL_TDS_MASTER';


IF NOT EXISTS (
    SELECT 1 FROM sys.columns c
    INNER JOIN sys.objects o ON c.object_id = o.object_id
    WHERE LOWER(o.name) = 'tbl_tds_master'
      AND LOWER(c.name) = 'create_user'
)
BEGIN
    ALTER TABLE TBL_TDS_MASTER ADD create_user INT NULL;
    PRINT 'Column ''create_user'' added in table TBL_TDS_MASTER';
END
ELSE PRINT 'Column ''create_user'' already exists in table TBL_TDS_MASTER';


IF NOT EXISTS (
    SELECT 1 FROM sys.columns c
    INNER JOIN sys.objects o ON c.object_id = o.object_id
    WHERE LOWER(o.name) = 'tbl_tds_master'
      AND LOWER(c.name) = 'modify_user'
)
BEGIN
    ALTER TABLE TBL_TDS_MASTER ADD modify_user INT NULL;
    PRINT 'Column ''modify_user'' added in table TBL_TDS_MASTER';
END
ELSE PRINT 'Column ''modify_user'' already exists in table TBL_TDS_MASTER';


IF NOT EXISTS (
    SELECT 1 FROM sys.columns c
    INNER JOIN sys.objects o ON c.object_id = o.object_id
    WHERE LOWER(o.name) = 'tbl_tds_master'
      AND LOWER(c.name) = 'createdip'
)
BEGIN
    ALTER TABLE TBL_TDS_MASTER ADD createdIP VARCHAR(50) NULL;
    PRINT 'Column ''createdIP'' added in table TBL_TDS_MASTER';
END
ELSE PRINT 'Column ''createdIP'' already exists in table TBL_TDS_MASTER';


IF NOT EXISTS (
    SELECT 1 FROM sys.columns c
    INNER JOIN sys.objects o ON c.object_id = o.object_id
    WHERE LOWER(o.name) = 'tbl_tds_master'
      AND LOWER(c.name) = 'updatedip'
)
BEGIN
    ALTER TABLE TBL_TDS_MASTER ADD UpdatedIP VARCHAR(50) NULL;
    PRINT 'Column ''UpdatedIP'' added in table TBL_TDS_MASTER';
END
ELSE PRINT 'Column ''UpdatedIP'' already exists in table TBL_TDS_MASTER';


IF NOT EXISTS (
    SELECT 1 FROM sys.columns c
    INNER JOIN sys.objects o ON c.object_id = o.object_id
    WHERE LOWER(o.name) = 'tbl_tds_master'
      AND LOWER(c.name) = 'createdby_branch'
)
BEGIN
    ALTER TABLE TBL_TDS_MASTER ADD createdby_branch VARCHAR(50) NULL;
    PRINT 'Column ''createdby_branch'' added in table TBL_TDS_MASTER';
END
ELSE PRINT 'Column ''createdby_branch'' already exists in table TBL_TDS_MASTER';


IF NOT EXISTS (
    SELECT 1 FROM sys.columns c
    INNER JOIN sys.objects o ON c.object_id = o.object_id
    WHERE LOWER(o.name) = 'tbl_tds_master'
      AND LOWER(c.name) = 'updatedby_branch'
)
BEGIN
    ALTER TABLE TBL_TDS_MASTER ADD updatedby_branch VARCHAR(50) NULL;
    PRINT 'Column ''updatedby_branch'' added in table TBL_TDS_MASTER';
END
ELSE PRINT 'Column ''updatedby_branch'' already exists in table TBL_TDS_MASTER';


-- CATEGORY_ID
IF NOT EXISTS (
    SELECT 1 FROM sys.columns c
    INNER JOIN sys.objects o ON c.object_id = o.object_id
    WHERE LOWER(o.name) = 'tbl_tds_master'
      AND LOWER(c.name) = 'category_id'
)
BEGIN
    ALTER TABLE TBL_TDS_MASTER ADD category_id BIGINT NULL;
    PRINT 'Column ''category_id'' added in table TBL_TDS_MASTER';
END
ELSE PRINT 'Column ''category_id'' already exists in table TBL_TDS_MASTER';
