IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'tbl_additional_charge_head'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
CREATE TABLE tbl_additional_charge_head
(
    row_id INT Not Null,
    doc_no VARCHAR(50),
    doc_date DATETIME2,
    vendor2bus_cust INT,
    tds_nature2tds_nature INT,
    payment_mode2app_elm INT,
    bank2ledgers INT,
    transaction_no VARCHAR(50),
    transaction_date DATETIME2,
    remark VARCHAR(1000),
    total_amount FLOAT,
    tds_amount FLOAT,
    rounding_amount FLOAT,
    grand_total FLOAT,
    branch2branch INT,
    dept2bus_dept INT,
    busacc2bus_acc INT,
    fin_year2fin_year INT,
    create_date DATETIME2,
    create_user VARCHAR(50),
    update_date DATETIME2,
    update_user VARCHAR(50),
    charge_amount FLOAT,
    additionalcharge_status2app_elm INT,
    uploadimg_cnt INT,
    attachment_id VARCHAR(300),
    IsFinal BIT,
    tdspercent FLOAT
);
END
ELSE
BEGIN
EXEC lgt_sp_AddColumnIfNotExists 'tbl_additional_charge_head','doc_no','VARCHAR(50)',50;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_additional_charge_head','doc_date','DATETIME2',0;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_additional_charge_head','vendor2bus_cust','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_additional_charge_head','tds_nature2tds_nature','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_additional_charge_head','payment_mode2app_elm','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_additional_charge_head','bank2ledgers','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_additional_charge_head','transaction_no','VARCHAR(50)',50;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_additional_charge_head','transaction_date','DATETIME2',0;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_additional_charge_head','remark','VARCHAR(1000)',1000;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_additional_charge_head','total_amount','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_additional_charge_head','tds_amount','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_additional_charge_head','rounding_amount','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_additional_charge_head','grand_total','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_additional_charge_head','branch2branch','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_additional_charge_head','dept2bus_dept','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_additional_charge_head','busacc2bus_acc','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_additional_charge_head','fin_year2fin_year','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_additional_charge_head','create_date','DATETIME2',0;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_additional_charge_head','create_user','VARCHAR(50)',50;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_additional_charge_head','update_date','DATETIME2',0;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_additional_charge_head','update_user','VARCHAR(50)',50;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_additional_charge_head','charge_amount','FLOAT',0;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_additional_charge_head','additionalcharge_status2app_elm','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_additional_charge_head','uploadimg_cnt','INT',0;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_additional_charge_head','attachment_id','VARCHAR(300)',300;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_additional_charge_head','IsFinal','BIT',0;
EXEC lgt_sp_AddColumnIfNotExists 'tbl_additional_charge_head','tdspercent','FLOAT',0;

ALTER TABLE tbl_additional_charge_head
ALTER COLUMN trip_id2trip_head INT NULL;

ALTER TABLE tbl_additional_charge_head
ALTER COLUMN bank2ledgers INT NULL;

ALTER TABLE tbl_additional_charge_head
ALTER COLUMN tdspercent INT NULL;

ALTER TABLE tbl_additional_charge_head
ALTER COLUMN transaction_date DATETIME2 NULL;


ALTER TABLE tbl_additional_charge_head
ALTER COLUMN update_date DATETIME2 NULL;



End
Go

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_additional_charge_head'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'tbl_additional_charge_head', 
        @sSeqName   = 'seq_additional_charge_head';

    GRANT UPDATE ON OBJECT::seq_additional_charge_head TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.tbl_additional_charge_head')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.tbl_additional_charge_head
    ADD CONSTRAINT DF_tbl_additional_charge_head_ROWID
    DEFAULT (NEXT VALUE FOR seq_additional_charge_head) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.tbl_additional_charge_head)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.tbl_additional_charge_head;

    SET @sql = 'ALTER SEQUENCE seq_additional_charge_head RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO

ALTER TABLE tbl_additional_charge_head
ALTER COLUMN bank2ledgers INT NULL;

ALTER TABLE tbl_additional_charge_head
ALTER COLUMN tdspercent float NULL;

ALTER TABLE tbl_additional_charge_head
ALTER COLUMN transaction_date datetime2 NULL;

ALTER TABLE tbl_additional_charge_detail
ALTER COLUMN billable_amount float NULL;


ALTER TABLE tbl_additional_charge_detail
ALTER COLUMN cost_center2cost_centres int NULL;


