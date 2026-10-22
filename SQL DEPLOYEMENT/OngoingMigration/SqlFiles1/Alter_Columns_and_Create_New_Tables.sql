                                   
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
        [dept2bus_dept] INT NULL,
        ConSTRAINT PK_tbl_bus_cust_dept PRIMARY KEY (row_id)
    );
END
GO

IF NOT EXISTS (
    select 1 
    from sys.tables 
    WHERE name = 'tbl_party_belongs_cust'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
    CREATE TABLE [dbo].[tbl_party_belongs_cust] (
        [row_id] INT IDENTITY(1,1) NOT NULL,
        [party2bus_cust] INT NULL,
        [cust2bus_cust] INT NULL,
        ConSTRAINT PK_tbl_party_belongs_cust PRIMARY KEY (row_id)
    );
END
GO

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
GO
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
GO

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
GO
Alter table tbl_bus_cust
Alter column is_pdfmailid bit;
Alter table tbl_bus_cust
Alter column ismodern bit;
Alter table tbl_bus_cust
Alter column isgeneral bit;
Alter table tbl_bus_cust
Alter column isgeneral bit;
Alter table tbl_bus_cust
Alter column gst_cust_wise varchar(50);
