EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_address',@ColumnName = 'isprimary',@DataType = 'bit',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_address',@ColumnName = 'isbilling',@DataType = 'bit',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_address',@ColumnName = 'alias',@DataType = 'varchar(100)',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName ='TBL_ADDRESS',@ColumnName = 'party2bus_cust',@DataType ='int',@isnullable =1;
EXEC lgt_sp_AddColumnIfNotExists @TableName ='TBL_ADDRESS',@ColumnName = 'address2region',@DataType ='int',@isnullable =1;
EXEC lgt_sp_AddColumnIfNotExists @TableName ='TBL_ADDRESS',@ColumnName = 'address2city',@DataType ='int',@isnullable =1;
EXEC lgt_sp_AddColumnIfNotExists @TableName ='TBL_ADDRESS',@ColumnName = 'address2bus_cust',@DataType ='int',@isnullable =1;
EXEC lgt_sp_AddColumnIfNotExists @TableName ='TBL_ADDRESS',@ColumnName = 'gst_cust_wise',@DataType ='varchar(200)',@isnullable =1;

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

EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust_sales_executive',@ColumnName='createdate',@DataType='datetime',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust_sales_executive',@ColumnName='updateDate',@DataType='datetime',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust_sales_executive',@ColumnName='createdBy',@DataType='int',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust_sales_executive',@ColumnName='updatedBy',@DataType='int',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust_sales_executive',@ColumnName='salesexecutive2bus_cust',@DataType='int',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust_sales_executive',@ColumnName='party2employee_master',@DataType='int',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust_sales_executive',@ColumnName='createdIP',@DataType='varchar(20)',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust_sales_executive',@ColumnName='updatedIP',@DataType='varchar(20)',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_holiday',@ColumnName='Name',@DataType='varchar(50)',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_holiday',@ColumnName='branch2branch',@DataType='int',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_holiday',@ColumnName='party2bus_cust',@DataType='int',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_LEDGERS',@ColumnName='create_date',@DataType='datetime',@isnullable=1;


EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='bank2app_list_elm',@DataType ='bit',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='account_no',@DataType ='varchar(500)',@isnullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_bus_cust',@ColumnName='ifsc_code',@DataType ='varchar(500)',@isnullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_LR_CHARGES',@ColumnName='lr_chrg_add_charge2detail',@DataType='int',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_REFERENCE',@ColumnName='Ref_fromDocument',@DataType='int',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_REFERENCE',@ColumnName='party2Buscust',@DataType='int',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_REFERENCE',@ColumnName='Total_Received_Amount',@DataType='float',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='TBL_REFERENCE',@ColumnName='parent_ref2Reference',@DataType='int',@isnullable=1;

EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_party_documents',@ColumnName='doctype2applist',@DataType='int',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_party_documents',@ColumnName='doc_no',@DataType='varchar(500)',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_party_documents',@ColumnName='remark',@DataType='varchar(500)',@isnullable=1;
EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_party_documents',@ColumnName='actual_file_name',@DataType='text',@isnullable=1;

