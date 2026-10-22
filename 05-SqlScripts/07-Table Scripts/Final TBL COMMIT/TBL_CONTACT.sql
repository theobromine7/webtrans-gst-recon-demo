IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'tbl_contact'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE tbl_contact
(
    row_id INT Not Null,
    salutation VARCHAR(10),
    fname VARCHAR(50),
    mname VARCHAR(50),
    lname VARCHAR(50),
    dob DATETIME2,
    email_id VARCHAR(50),
    cellno VARCHAR(50),
    alt_phone VARCHAR(50),
    contact2primary_address INT,
    contact_role2app_elm INT,
    contact_status2app_elm INT,
    contact_user2user INT,
    contact_primary2bus_acc INT,
    contact_primary2bus_cust INT,
    contact_ledger2ledger INT,
    is_master INT,
    licencsenumber VARCHAR(20),
    license_frdate DATETIME2,
    license_todate DATETIME2,
    driver_joindate DATETIME2,
    contact_license_type2app_elm INT,
    pan_no VARCHAR(50),
    other_role VARCHAR(20),
    createdate DATETIME2 DEFAULT GETDATE(),
    updatedate DATETIME2,
    link_contact_to_cost INT,
    party_role2app_elm INT
);
END
ELSE
BEGIN
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CONTACT','salutation','VARCHAR(10)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CONTACT','fname','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CONTACT','mname','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CONTACT','lname','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CONTACT','dob','DATETIME2',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CONTACT','email_id','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CONTACT','cellno','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CONTACT','alt_phone','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CONTACT','contact2primary_address','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CONTACT','contact_role2app_elm','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CONTACT','contact_status2app_elm','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CONTACT','contact_user2user','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CONTACT','contact_primary2bus_acc','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CONTACT','contact_primary2bus_cust','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CONTACT','contact_ledger2ledger','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CONTACT','is_master','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CONTACT','licencsenumber','VARCHAR(20)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CONTACT','license_frdate','DATETIME2',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CONTACT','license_todate','DATETIME2',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CONTACT','driver_joindate','DATETIME2',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CONTACT','contact_license_type2app_elm','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CONTACT','pan_no','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CONTACT','other_role','VARCHAR(20)',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CONTACT','createdate','DATETIME2',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CONTACT','updatedate','DATETIME2',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CONTACT','link_contact_to_cost','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_CONTACT','party_role2app_elm','int',1;
End
Go

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_contact'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_CONTACT', 
        @sSeqName   = 'seq_contact';

    GRANT UPDATE ON OBJECT::seq_contact TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.TBL_CONTACT')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.TBL_CONTACT
    ADD CONSTRAINT DF_TBL_CONTACT_ROWID
    DEFAULT (NEXT VALUE FOR seq_contact) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.TBL_CONTACT)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_CONTACT;

    SET @sql = 'ALTER SEQUENCE seq_contact RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO