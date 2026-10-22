
IF NOT EXISTS (
    select 1 
    from sys.tables 
    WHERE name = 'TBL_BUS_CUST'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    CREATE TABLE tbl_bus_cust
(
    row_id INT Not Null,
    cust_name VARCHAR(200),
    bus_cust_id VARCHAR(30),
    note VARCHAR(150),
    web_address VARCHAR(50),
    user_def_id VARCHAR(50),
    svc_tax_no VARCHAR(50),
    tan VARCHAR(50),
    pan VARCHAR(50),
    phone_nos VARCHAR(150),
    cell_no VARCHAR(50),
    email_id TEXT,
    credit_period INT,
    mgmt_mail_id VARCHAR(150),
    credit_amount FLOAT,
    is_sbp INT,
    is_automail INT,
    is_sms INT,
    ref_name VARCHAR(150),
    bc2primary_addr INT,
    bc_billing2address INT,
    bc_type2app_elm INT,
    bc_status2app_elm INT,
    cust_belongs2bus_ac INT,
    stax_app_to2app_elm INT,
    sbillingparty2bus_cust INT,
    bus_cust_sales_exe2contact INT,
    bus_cust_insurance_by2app_elm INT,
    cntr_exe2type INT,
    iscreditallowed INT,
    cash_on_sale INT,
    is_contract INT,
    bus_cust_ledger2ledgers INT,
    cft FLOAT,
    billing_station2branch INT,
    bill_cycle_days FLOAT,
    bill_st_dt DATETIME2,
    cntr_aply_lr_wise INT,
    cntr_aply_lr_itemwise INT,
    is_hamali INT,
    bc_recoverybranch2branch INT,
    ackno_required INT,
    bus_cus_deliveryat2aap_list_elm INT,
    createdate DATETIME2,
    updatedate DATETIME2,
    bus_cust_franchiselnk2branch INT,
    bus_cust_belongs2branch INT,
    is_pdfmail INT,
    is_pdfmailid BIT,
    is_oda INT,
    is_logistics INT,
    bus_cust_rout2rout_mst INT,
    is_deduct INT,
    deduct_amt FLOAT,
    billing_cust2bus_cust INT,
    cntr_rate_inner_qty FLOAT,
    billing_party_gst_no VARCHAR(50),
    fov FLOAT,
    bus_cust_utility2app_elm INT,
    fuel_chrg_wise INT,
    isallowallbranch INT,
    bill_report_path TEXT,
    gst_cust_wise VARCHAR(200),
    ismodern BIT,
    isgeneral BIT,
    weight_round INT,
    lock_days INT,
    single_bill INT,
    bd_cust2contact INT,
    coll_agent2contact INT,
    deliverybranch2branch INT,
    collection_charge FLOAT,
    delivery_charge FLOAT,
    isAllowCcType BIT,
    cft_unit NVARCHAR(60),
    cust_name_lgl VARCHAR(250),
    tds_Allow INT,
    tds_per FLOAT,
    commissionper FLOAT,
    BillingCriteria VARCHAR(30),
    billingcriteria2app_elm INT,
    sezunit VARCHAR(30),
    cft_unit2app_elm INT,
    IsWeightSlabWiseRateApplicable BIT,
    buss_type2app_list_elm INT,
    IsAutoCreatedFromEway BIT,
    address2city INT,
    address2country INT,
    address2area INT,
    address2district INT,
    address2region INT,
    address2state INT,
    line1 VARCHAR(500),
    line2 VARCHAR(500),
    isshippingaddress BIT,
    contract2app_list INT,
    currency2app_list INT,
    paymentterms VARCHAR(500),
    tds_percentage FLOAT,
    bus_cust2region INT,
    latitude VARCHAR(20),
    longitude VARCHAR(25),
    contact_person_name VARCHAR(50),
    cat_vendor_code VARCHAR(25),
    bus_cust2zone INT,
    Cluster2app_list_elm INT,
    is_gst_applicable BIT,
    other_charge_remark VARCHAR(255),
    party_belongsto_customer INT,
    createdBy INT,
    updatedBy INT,
    createdIP VARCHAR(20),
    updatedIP VARCHAR(20),
    ref_row_id INT,
    shipAddress VARCHAR(100),
    shipAddress2city INT,
    shipAddress2country INT,
    Bill_Report_Name VARCHAR(30),
    bank2app_list_elm INT,
    account_no VARCHAR(50),
    ifsc_code VARCHAR(100),
    tds2tds_mastr INT,
    bus_cust_industry2app_list_elm INT,
    is_credit_allowed BIT,
    custentity2app_list_elm INT,
    party_code VARCHAR(50),
    is_email BIT,
    is_whatsapp BIT,
    uploadimg_cnt INT,
    attachmentid TEXT,
    is_superparty BIT,
    docpath TEXT,
	route_name varchar(255)
	
);
END
Else
begin
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='bus_cust_industry2app_list_elm',@DataType = 'int',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='is_credit_allowed',@DataType = 'bit',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='custentity2app_list_elm',@DataType='int',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='party_code',@DataType='varchar(50)',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='address2city',@DataType='int',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='address2country',@DataType='int',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='address2area',@DataType='int',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='address2district',@DataType='int',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='address2region',@DataType='int',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='address2state',@DataType='int',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='line1',@DataType='varchar(500)',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='line2',@DataType='varchar(500)',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='isshippingaddress',@DataType='bit',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='contract2app_list',@DataType='int',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='currency2app_list',@DataType='int',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='paymentterms',@DataType='varchar(500)',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BUS_CUST',@ColumnName='tds_percentage',@DataType='float',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BUS_CUST',@ColumnName='buss_type2app_list_elm',@DataType='int',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BUS_CUST',@ColumnName='bus_cust2region',@DataType='int',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BUS_CUST',@ColumnName='latitude',@DataType='varchar(20)',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BUS_CUST',@ColumnName='longitude',@DataType='varchar(25)',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BUS_CUST',@ColumnName='contact_person_name',@DataType='varchar(50)',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BUS_CUST',@ColumnName='cat_vendor_code',@DataType='varchar(25)',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BUS_CUST',@ColumnName='bus_cust2zone',@DataType='int',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BUS_CUST',@ColumnName='Cluster2app_list_elm',@DataType='int',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BUS_CUST',@ColumnName='is_gst_applicable',@DataType='bit',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BUS_CUST',@ColumnName='other_charge_remark',@DataType='varchar(255)',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BUS_CUST',@ColumnName='party_belongsto_customer',@DataType='int',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BUS_CUST',@ColumnName='createdBy',@DataType='int',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BUS_CUST',@ColumnName='updatedBy',@DataType='int',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BUS_CUST',@ColumnName='createdIP',@DataType='varchar(20)',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BUS_CUST',@ColumnName='updatedIP',@DataType='varchar(20)',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BUS_CUST',@ColumnName='ref_row_id',@DataType='int',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BUS_CUST',@ColumnName='billingcriteria2app_elm',@DataType='int',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BUS_CUST',@ColumnName='sezunit',@DataType='varchar(30)',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BUS_CUST',@ColumnName='BillingCriteria',@DataType='varchar(30)',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BUS_CUST',@ColumnName='bd_cust2contact',@DataType='int',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BUS_CUST',@ColumnName='coll_agent2contact',@DataType='int',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BUS_CUST',@ColumnName='shipAddress',@DataType='varchar(100)',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BUS_CUST',@ColumnName='shipAddress2city',@DataType='int',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BUS_CUST',@ColumnName='shipAddress2country',@DataType='int',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BUS_CUST',@ColumnName='is_email',@DataType='bit',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_BUS_CUST',@ColumnName='is_whatsapp',@DataType='bit',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='docpath',@DataType = 'text',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='uploadimg_cnt',@DataType ='int',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='attachmentid',@DataType ='text',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='is_superparty',@DataType ='bit',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='txp_type',@DataType ='varchar(30)',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='bank2app_list_elm',@DataType ='bit',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='account_no',@DataType ='varchar(500)',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='ifsc_code',@DataType ='varchar(500)',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='tds2tds_mastr',@DataType ='int',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='route_name',@DataType ='varchar(255)',@isnullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='IsExemptgst',@DataType ='bit',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='is_pod_req',@DataType ='int',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='podnotrequired',@DataType ='bit',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='billing_name',@DataType ='varchar(50)',@isnullable = 1;
End
GO


IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_bus_cust'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'tbl_bus_cust', 
        @sSeqName   = 'seq_bus_cust';

    GRANT UPDATE ON OBJECT::seq_TBL_area TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_contact'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'TBL_CONTACT', 
        @sSeqName   = 'seq_contact';

    GRANT UPDATE ON OBJECT::seq_TBL_area TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.tbl_bus_cust')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.tbl_bus_cust
    ADD CONSTRAINT DF_tbl_bus_cust_ROWID
    DEFAULT (NEXT VALUE FOR seq_bus_cust) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.tbl_bus_cust)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.tbl_bus_cust;

    SET @sql = 'ALTER SEQUENCE seq_bus_cust RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO
		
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
    gst_cust_wise VARCHAR(200)
);
END
ELSE
BEGIN
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_address',@ColumnName = 'isprimary',@DataType = 'bit',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_address',@ColumnName = 'isbilling',@DataType = 'bit',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_address',@ColumnName = 'alias',@DataType = 'varchar(100)',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName ='TBL_ADDRESS',@ColumnName = 'party2bus_cust',@DataType ='int',@isnullable =1;
EXEC lgt_sp_AddColumnIfNotExists @TableName ='TBL_ADDRESS',@ColumnName = 'address2region',@DataType ='int',@isnullable =1;
EXEC lgt_sp_AddColumnIfNotExists @TableName ='TBL_ADDRESS',@ColumnName = 'address2city',@DataType ='int',@isnullable =1;
EXEC lgt_sp_AddColumnIfNotExists @TableName ='TBL_ADDRESS',@ColumnName = 'address2bus_cust',@DataType ='int',@isnullable =1;
EXEC lgt_sp_AddColumnIfNotExists @TableName ='TBL_ADDRESS',@ColumnName = 'gst_cust_wise',@DataType ='varchar(200)',@isnullable =1;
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

    GRANT UPDATE ON OBJECT::seq_TBL_area TO PUBLIC;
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

-- Bus Cust --
IF NOT EXISTS (
    select 1 
    from sys.tables 
    WHERE name = 'tbl_bus_cust_dept'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    CREATE TABLE [dbo].[tbl_bus_cust_dept] (
        [row_id] INT NOT NULL,
        [party2bus_cust] INT NULL,
        [dept2bus_dept] INT NULL
    );
END
GO

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_bus_cust_dept'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'tbl_bus_cust_dept', 
        @sSeqName   = 'seq_bus_cust_dept';

    GRANT UPDATE ON OBJECT::seq_TBL_area TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.tbl_bus_cust_dept')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.tbl_bus_cust_dept
    ADD CONSTRAINT DF_tbl_bus_cust_dept_ROWID
    DEFAULT (NEXT VALUE FOR seq_bus_cust_dept) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.tbl_bus_cust_dept)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.tbl_bus_cust_dept;

    SET @sql = 'ALTER SEQUENCE seq_bus_cust_dept RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO

-- Party Belongs To Customer -- 
IF NOT EXISTS (
    select 1 
    from sys.tables 
    WHERE name = 'tbl_party_belongs_cust'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    CREATE TABLE [dbo].[tbl_party_belongs_cust] (
        [row_id] INT  NOT NULL,
        [party2bus_cust] INT NULL,
        [cust2bus_cust] INT NULL,
    );
END
GO

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_party_belongs_cust'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'tbl_party_belongs_cust', 
        @sSeqName   = 'seq_party_belongs_cust';

    GRANT UPDATE ON OBJECT::seq_party_belongs_cust TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.tbl_party_belongs_cust')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.tbl_party_belongs_cust
    ADD CONSTRAINT DF_tbl_party_belongs_cust_ROWID
    DEFAULT (NEXT VALUE FOR seq_party_belongs_cust) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.tbl_party_belongs_cust)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.TBL_AREA;

    SET @sql = 'ALTER SEQUENCE seq_party_belongs_cust RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO

-- Bus Customer Billing Cycle -- 
IF NOT EXISTS (
    select 1 
    from sys.tables 
    WHERE name = 'tbl_bus_cust_billing_cycle'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    CREATE TABLE tbl_bus_cust_billing_cycle (
        row_id INT NOT NULL,
		party2bus_cust Int Null,
        day_of_the_month INT NULL,
        remark varchar(50) NULL
    );
END
GO

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_billing_cycle'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'tbl_bus_cust_billing_cycle', 
        @sSeqName   = 'seq_billing_cycle';

    GRANT UPDATE ON OBJECT::seq_billing_cycle TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.tbl_bus_cust_billing_cycle')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.tbl_bus_cust_billing_cycle
    ADD CONSTRAINT DF_tbl_bus_cust_billing_cycle_ROWID
    DEFAULT (NEXT VALUE FOR seq_billing_cycle) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.tbl_bus_cust_billing_cycle)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.tbl_bus_cust_billing_cycle;

    SET @sql = 'ALTER SEQUENCE seq_billing_cycle RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO


-- Weekly Off --
IF NOT EXISTS (
    select 1 
    from sys.tables 
    WHERE name = 'tbl_weekly_off'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    CREATE TABLE tbl_weekly_off (
        row_id INT NOT NULL,
		party2bus_cust Int Null,
        day varchar(50) NULL
    );
END
GO

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_weekly_off'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'tbl_weekly_off', 
        @sSeqName   = 'seq_weekly_off';

    GRANT UPDATE ON OBJECT::seq_weekly_off TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.tbl_weekly_off')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.tbl_weekly_off
    ADD CONSTRAINT DF_tbl_weekly_off_ROWID
    DEFAULT (NEXT VALUE FOR seq_weekly_off) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.tbl_weekly_off)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.tbl_weekly_off;

    SET @sql = 'ALTER SEQUENCE seq_weekly_off RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO

-- Party Documents -- 
IF NOT EXISTS (
    select 1 
    from sys.tables 
    WHERE name = 'tbl_party_documents'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
create table tbl_party_documents(
row_id int Not Null,
documents2party int Null,
attachmentid text Null,
img_name text Null,
img_extension varchar(255),
Doc_No varchar(255)
);
END
ELSE
BEGIN
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_party_documents',@ColumnName='doctype2applist',@DataType='int',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_party_documents',@ColumnName='doc_no',@DataType='varchar(500)',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_party_documents',@ColumnName='remark',@DataType='varchar(500)',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_party_documents',@ColumnName='actual_file_name',@DataType='text',@isnullable=1;
END
GO

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_party_documents'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'tbl_party_documents', 
        @sSeqName   = 'seq_party_documents';

    GRANT UPDATE ON OBJECT::seq_TBL_area TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.tbl_party_documents')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.tbl_party_documents
    ADD CONSTRAINT DF_tbl_party_documents_ROWID
    DEFAULT (NEXT VALUE FOR seq_party_documents) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.tbl_party_documents)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.tbl_party_documents;

    SET @sql = 'ALTER SEQUENCE seq_party_documents RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO

-- Route Master --
IF NOT EXISTS (
    select 1 
    from sys.tables 
    WHERE name = 'TBL_ROUTE_MasTER_SUPPLIER'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    CREATE TABLE TBL_ROUTE_MasTER_SUPPLIER (
        row_id INT NOT NULL,
        tarriftype_trans2app_elm INT NULL,
        route_id varchar(100) NULL,
        route_description nvarchar(1000) Null,
		zone int Null,
		area_covered ntext Null,
		created_by int Null,
		created_on datetime Null,
		modify_by int Null,
		modify_on datetime Null,
		is_active bit Null
    );
END
Go

IF NOT EXISTS (
    select 1 
    from sys.tables 
    WHERE name = 'tbl_zone'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    CREATE TABLE tbl_zone (
		row_id Int Not Null,
		zone_name text Null
    );
END
GO

-- Sales Executive -- 
IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'tbl_bus_cust_sales_executive'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    CREATE TABLE [dbo].[tbl_bus_cust_sales_executive]
    (
        row_id INT  NOT NULL,
        employee_name VARCHAR(200) NULL,
        from_date DATETIME NULL,
        to_date DATETIME NULL,
        incentive FLOAT NULL,
        createdate DATETIME DEFAULT GETDATE(),
        updateDate DATETIME NULL,
        createdBy INT NULL,
        updatedBy INT NULL,
        createdIP VARCHAR(50) NULL,
        updatedIP VARCHAR(50) NULL,
        salesexecutive2bus_cust INT NULL,
        party2employee_master INT NULL,
    );
END
Else
begin
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust_sales_executive',@ColumnName='createdate',@DataType='datetime',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust_sales_executive',@ColumnName='updateDate',@DataType='datetime',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust_sales_executive',@ColumnName='createdBy',@DataType='int',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust_sales_executive',@ColumnName='updatedBy',@DataType='int',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust_sales_executive',@ColumnName='salesexecutive2bus_cust',@DataType='int',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust_sales_executive',@ColumnName='party2employee_master',@DataType='int',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust_sales_executive',@ColumnName='createdIP',@DataType='varchar(20)',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust_sales_executive',@ColumnName='updatedIP',@DataType='varchar(20)',@isnullable=1;
End
Go

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_salesexecutive'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'tbl_bus_cust_sales_executive', 
        @sSeqName   = 'seq_salesexecutive';

    GRANT UPDATE ON OBJECT::seq_salesexecutive TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.tbl_bus_cust_sales_executive')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.tbl_bus_cust_sales_executive
    ADD CONSTRAINT DF_tbl_bus_cust_sales_executive_ROWID
    DEFAULT (NEXT VALUE FOR seq_salesexecutive) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.tbl_bus_cust_sales_executive)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.tbl_bus_cust_sales_executive;

    SET @sql = 'ALTER SEQUENCE seq_salesexecutive RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO

IF NOT EXISTS (
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'tbl_holiday'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    CREATE TABLE [dbo].[tbl_holiday]
    (
        ROW_ID INT NOT NULL,
        LOCATION REAL NULL,
        HOLIDAY NVARCHAR(200) NULL,
        DATE DATETIME NULL,    
        DAY NVARCHAR(50) NULL,  
        Name VARCHAR(200) NULL, 
        branch2branch INT NULL,
        party2bus_cust INT NULL,
    );
END
ELSE
BEGIN
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_holiday',@ColumnName='Name',@DataType='varchar(50)',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_holiday',@ColumnName='branch2branch',@DataType='int',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_holiday',@ColumnName='party2bus_cust',@DataType='int',@isnullable=1;
End
Go

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_holiday'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'tbl_holiday', 
        @sSeqName   = 'seq_holiday';

    GRANT UPDATE ON OBJECT::seq_holiday TO PUBLIC;
END
GO

IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.tbl_holiday')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.tbl_holiday
    ADD CONSTRAINT DF_tbl_holiday_ROWID
    DEFAULT (NEXT VALUE FOR seq_holiday) FOR row_id;
END
GO

IF EXISTS (SELECT 1 FROM dbo.tbl_holiday)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.tbl_holiday;

    SET @sql = 'ALTER SEQUENCE seq_holiday RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO


