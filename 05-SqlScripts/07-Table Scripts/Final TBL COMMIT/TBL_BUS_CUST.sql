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
    is_pod_req INT,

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
    is_contract bit,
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
    is_logistics Bit,
    podnotrequired Bit,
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
	route varchar(255),
	is_applycontract_innerqty bit ,
	IsPayByCredit bit,
	party2local_route Int,
	billing_name varchar(50),
	IsExemptgst bit
);
END
Else
begin
--EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='cust_name',@DataType = 'varchar(400)',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='bus_cust_id',@DataType = 'varchar(30)',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='note',@DataType = 'varchar(150)',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='web_address',@DataType = 'varchar(50)',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='user_def_id',@DataType = 'varchar(50)',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='svc_tax_no',@DataType = 'varchar(50)',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='tan',@DataType = 'varchar(50)',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='phone_nos',@DataType = 'VARCHAR(150)',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='cell_no',@DataType = 'VARCHAR(50)',@isnullable = 1;
--EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='email_id',@DataType = 'text',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='credit_period',@DataType = 'int',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='is_sbp',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='is_automail',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='is_sms',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='ref_name',@DataType='VARCHAR(150)',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='bc2primary_addr',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='bc_billing2address',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='bc_type2app_elm',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='bc_status2app_elm',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='cust_belongs2bus_ac',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='stax_app_to2app_elm',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='sbillingparty2bus_cust',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='bus_cust_sales_exe2contact',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='bus_cust_insurance_by2app_elm',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='cntr_exe2type',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='iscreditallowed',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='cash_on_sale',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='is_contract',@DataType='BIT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='bus_cust_ledger2ledgers',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='cft',@DataType='FLOAT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='billing_station2branch',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='bill_cycle_days',@DataType='FLOAT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='bill_st_dt',@DataType='DATETIME2',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='cntr_aply_lr_wise',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='cntr_aply_lr_itemwise',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='is_hamali',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='bc_recoverybranch2branch',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='ackno_required',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='bus_cus_deliveryat2aap_list_elm',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='createdate',@DataType='DATETIME2',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='create_date',@DataType='DATETIME2',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='updatedate',@DataType='DATETIME2',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='bus_cust_franchiselnk2branch',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='bus_cust_belongs2branch',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='is_pdfmail',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='is_pdfmailid',@DataType='BIT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='is_oda',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='is_logistics',@DataType='bit',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='bus_cust_rout2rout_mst',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='is_deduct',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='deduct_amt',@DataType='FLOAT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='billing_cust2bus_cust',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='cntr_rate_inner_qty',@DataType='FLOAT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='billing_party_gst_no',@DataType='VARCHAR(50)',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='fov',@DataType='FLOAT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='bus_cust_utility2app_elm',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='fuel_chrg_wise',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='isallowallbranch',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='bill_report_path',@DataType='TEXT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='gst_cust_wise',@DataType='VARCHAR(200)',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='ismodern',@DataType='BIT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='isgeneral',@DataType='BIT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='weight_round',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='lock_days',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='single_bill',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='bd_cust2contact',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='coll_agent2contact',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='deliverybranch2branch',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='collection_charge',@DataType='FLOAT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='delivery_charge',@DataType='FLOAT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='isAllowCcType',@DataType='BIT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='cft_unit',@DataType='NVARCHAR(60)',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='cust_name_lgl',@DataType='VARCHAR(250)',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='tds_Allow',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='tds_per',@DataType='FLOAT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='commissionper',@DataType='FLOAT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='BillingCriteria',@DataType='VARCHAR(30)',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='billingcriteria2app_elm',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='sezunit',@DataType='VARCHAR(30)',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='cft_unit2app_elm',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='IsWeightSlabWiseRateApplicable',@DataType='BIT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='buss_type2app_list_elm',@DataType='INT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='IsAutoCreatedFromEway',@DataType='BIT',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='Bill_Report_Name',@DataType='VARCHAR(30)',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='bus_cust_industry2app_list_elm',@DataType='INT',@isnullable=1;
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
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='bank2app_list_elm',@DataType ='int',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='account_no',@DataType ='varchar(500)',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='ifsc_code',@DataType ='varchar(500)',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='tds2tds_mastr',@DataType ='int',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='route',@DataType ='varchar(255)',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='is_applycontract_innerqty',@DataType ='bit',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='route_name',@DataType ='text',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='isAllowCcType',@DataType ='bit',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='IsPayByCredit',@DataType ='bit',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='IsExemptgst',@DataType ='bit',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='party2local_route',@DataType ='int',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='billing_name',@DataType ='varchar(50)',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='is_pod_req',@DataType ='int',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='podnotrequired',@DataType ='bit',@isnullable = 1;

--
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

    GRANT UPDATE ON OBJECT::seq_bus_cust TO PUBLIC;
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
