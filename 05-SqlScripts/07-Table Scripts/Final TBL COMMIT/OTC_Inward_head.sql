IF NOT EXISTS (
    SELECT * 
    FROM sys.objects 
    WHERE object_id = OBJECT_ID('OTC_Inward_head') 
    AND type = 'U'
)
BEGIN
    CREATE TABLE OTC_Inward_head (
    row_id INT Not Null,
    inward_id VARCHAR(50) NULL,
    inward_date DATETIME2 NULL,
    agency2bus_cust INT NULL,
    agency_doc_no VARCHAR(50) NULL,
    agency_doc_date DATETIME2 NULL,
    vehicle_number VARCHAR(20) NULL,
    total_docket_count INT NULL,
    entered_docket_count INT NULL,
    remark VARCHAR(255) NULL,
    total_commission FLOAT NULL,
    advance FLOAT NULL,
    created_branch2branch INT NULL,
    dept2bus_dept INT NULL,
    acc2bus_acc INT NULL,
    finance_year2finance_year INT NULL,
    create_date DATETIME2 NULL,
    create_use2user INT NULL,
    modify_date DATETIME2 NULL,
    modify_user2user INT NULL,
    IsFinal BIT NULL,
    driver_name VARCHAR(200) NULL,
    pending_docket_cnt INT NULL,
    total_qty FLOAT NULL,
    total_chrgweight FLOAT NULL,
    total_actualweight FLOAT NULL,
    total_topayamt FLOAT NULL,
    total_paidamt FLOAT NULL,
    total_tbbamt FLOAT NULL,
    total_amt FLOAT NULL,
    );
END
ELSE
BEGIN
EXEC lgt_sp_AddColumnIfNotExists 'OTC_Inward_head','inward_id','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'OTC_Inward_head','inward_date','DATETIME2',1;
EXEC lgt_sp_AddColumnIfNotExists 'OTC_Inward_head','agency2bus_cust','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'OTC_Inward_head','agency_doc_no','VARCHAR(50)',1;
EXEC lgt_sp_AddColumnIfNotExists 'OTC_Inward_head','agency_doc_date','DATETIME2',1;
EXEC lgt_sp_AddColumnIfNotExists 'OTC_Inward_head','vehicle_number','VARCHAR(20)',1;
EXEC lgt_sp_AddColumnIfNotExists 'OTC_Inward_head','total_docket_count','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'OTC_Inward_head','entered_docket_count','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'OTC_Inward_head','remark','VARCHAR(255)',1;
EXEC lgt_sp_AddColumnIfNotExists 'OTC_Inward_head','total_commission','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'OTC_Inward_head','advance','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'OTC_Inward_head','created_branch2branch','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'OTC_Inward_head','dept2bus_dept','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'OTC_Inward_head','acc2bus_acc','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'OTC_Inward_head','finance_year2finance_year','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'OTC_Inward_head','create_date','DATETIME2',1;
EXEC lgt_sp_AddColumnIfNotExists 'OTC_Inward_head','create_use2user','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'OTC_Inward_head','modify_date','DATETIME2',1;
EXEC lgt_sp_AddColumnIfNotExists 'OTC_Inward_head','modify_user2user','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'OTC_Inward_head','IsFinal','BIT',1;
EXEC lgt_sp_AddColumnIfNotExists 'OTC_Inward_head','driver_name','VARCHAR(200)',1;
EXEC lgt_sp_AddColumnIfNotExists 'OTC_Inward_head','pending_docket_cnt','INT',1;
EXEC lgt_sp_AddColumnIfNotExists 'OTC_Inward_head','total_qty','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'OTC_Inward_head','total_chrgweight','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'OTC_Inward_head','total_actualweight','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'OTC_Inward_head','total_topayamt','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'OTC_Inward_head','total_paidamt','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'OTC_Inward_head','total_tbbamt','FLOAT',1;
EXEC lgt_sp_AddColumnIfNotExists 'OTC_Inward_head','total_amt','FLOAT',1;
End
Go

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_OTC_Inward_head'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'OTC_Inward_head', 
        @sSeqName   = 'seq_OTC_Inward_head';

    GRANT UPDATE ON OBJECT::seq_OTC_Inward_head TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.OTC_Inward_head')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.OTC_Inward_head
    ADD CONSTRAINT DF_OTC_Inward_head_ROWID
    DEFAULT (NEXT VALUE FOR seq_OTC_Inward_head) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.OTC_Inward_head)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.OTC_Inward_head;

    SET @sql = 'ALTER SEQUENCE seq_OTC_Inward_head RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO
