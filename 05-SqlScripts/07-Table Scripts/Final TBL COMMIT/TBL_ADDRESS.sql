 -- Address Table --		
IF NOT EXISTS (
    select 1 
    from sys.tables 
    WHERE name = 'TBL_ADDRESS'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE tbl_address
(
    row_id INT Not Null,
    line1 VARCHAR(500),
    line2 VARCHAR(500),
    pincode VARCHAR(30),
    address2state INT,
    address2country INT,
    address2area INT,
    address2district INT,
    address2region INT,
    address2city INT,
    address2bus_cust INT,
    createdate DATETIME2,
    updatedate DATETIME2,
    active VARCHAR(100),
    IsAutoCreatedFromEway INT,
    party2bus_cust INT,
    additionalcharge_status2app_elm INT,
    isprimary BIT,
    isbilling BIT,
    alias VARCHAR(100),
    gst_cust_wise VARCHAR(200),
	gst_no VARCHAR(200)
);
END
ELSE
BEGIN
EXEC lgt_sp_AddColumnIfNotExists 'tbl_address','line1','VARCHAR(500)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_address','line2','VARCHAR(500)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_address','pincode','VARCHAR(30)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_address','address2state','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_address','address2country','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_address','address2area','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_address','address2district','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_address','createdate','DATETIME2',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_address','updatedate','DATETIME2',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_address','active','VARCHAR(100)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_address','IsAutoCreatedFromEway','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_address','additionalcharge_status2app_elm','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_address','isprimary','bit',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_address','isbilling','bit',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_address','alias','varchar(100)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_address','party2bus_cust','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_address','address2region','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_address','address2city','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_address','address2bus_cust','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_address','gst_cust_wise','varchar(200)',1;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_address','gst_no','varchar(200)',1;
End
Go

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_address'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'tbl_address', 
        @sSeqName   = 'seq_address';

    GRANT UPDATE ON OBJECT::seq_address TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.tbl_address')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.tbl_address
    ADD CONSTRAINT DF_tbl_address_ROWID
    DEFAULT (NEXT VALUE FOR seq_address) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.tbl_address)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.tbl_address;

    SET @sql = 'ALTER SEQUENCE seq_address RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO