---------------------------------------------------------
-- STEP 1: CREATE TABLE (IF NOT EXISTS)
---------------------------------------------------------
IF NOT EXISTS 
(
    SELECT 1 
    FROM sys.tables 
    WHERE name = 'tbl_employee_master'
    AND schema_id = SCHEMA_ID('dbo')
)
BEGIN

    CREATE TABLE [dbo].[tbl_employee_master](
        [row_id] INT NOT NULL,
        [type2app_elm] INT NULL,
        [blood_group] VARCHAR(50) NULL,
        [joining_date] DATE NULL,
        [empl_no] VARCHAR(50) NULL,
        [name] VARCHAR(100) NULL,
        [mobile] VARCHAR(15) NULL,
        [home_phone] VARCHAR(15) NULL,
        [email] VARCHAR(100) NULL,
        [address] VARCHAR(255) NULL,
        [address_line2] VARCHAR(255) NULL,
        [country] INT NULL,
        [state] INT NULL,
        [city] INT NULL,
        [pincode] INT NULL,
        [dlno] VARCHAR(50) NULL,
        [aadhaarno] VARCHAR(12) NULL,
        [pan_no] VARCHAR(10) NULL,
        [badge_no] VARCHAR(20) NULL,
        [license_class] VARCHAR(20) NULL,
        [license_state] INT NULL,
        [dl_remarks] TEXT NULL,
        [current_trip] INT NULL,
        [status] INT NULL,
        [salary] float NULL,
        [deposit_amount] float NULL,
        [salary_type] INT NULL,
        [leave_date] DATE NULL,
        [bank_account_number] VARCHAR(30) NULL,
        [bank_ifsc_number] VARCHAR(20) NULL,
        [bank_name] VARCHAR(100) NULL,
        [esi_percentage] DECIMAL(5,2) NULL,
        [pf_percentage] DECIMAL(5,2) NULL,
        [insurance_number] VARCHAR(50) NULL,
        [esi_number] VARCHAR(50) NULL,
        [pf_number] VARCHAR(50) NULL,
        [qualification] VARCHAR(100) NULL,
        [languages] VARCHAR(255) NULL,
        [other_training] VARCHAR(255) NULL,
        [certificates] VARCHAR(255) NULL,
        [ref_name] VARCHAR(100) NULL,
        [ref_phone_number] VARCHAR(15) NULL,
        [area_pincode] INT NULL,
        [created_by] VARCHAR(100) NULL,
        [created_date] DATETIME NULL,
        [created_ip] VARCHAR(45) NULL,
        [updated_by] VARCHAR(100) NULL,
        [updated_date] DATETIME NULL,
        [updated_ip] VARCHAR(45) NULL,
        [groupname] VARCHAR(300) NULL,

        CONSTRAINT [PK_tbl_employee_master] PRIMARY KEY CLUSTERED 
        (
            row_id ASC
        )
        WITH 
        (
            PAD_INDEX = OFF,
            STATISTICS_NORECOMPUTE = OFF,
            IGNORE_DUP_KEY = OFF,
            ALLOW_ROW_LOCKS = ON,
            ALLOW_PAGE_LOCKS = ON,
            FILLFACTOR = 90
        )
    ) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]

    PRINT 'tbl_employee_master table created successfully.'

END
ELSE
BEGIN

---------------------------------------------------------
-- STEP 2: SYNC COLUMNS (ADD IF MISSING)
---------------------------------------------------------

    
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','type2app_elm','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','blood_group','VARCHAR(50)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','joining_date','DATE',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','empl_no','VARCHAR(50)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','name','VARCHAR(100)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','mobile','VARCHAR(15)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','home_phone','VARCHAR(15)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','email','VARCHAR(100)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','address','VARCHAR(255)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','address_line2','VARCHAR(255)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','country','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','state','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','city','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','pincode','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','dlno','VARCHAR(50)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','aadhaarno','VARCHAR(12)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','pan_no','VARCHAR(10)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','badge_no','VARCHAR(20)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','license_class','VARCHAR(20)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','license_state','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','dl_remarks','TEXT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','current_trip','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','status','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','salary','float',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','deposit_amount','float',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','salary_type','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','leave_date','DATE',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','bank_account_number','VARCHAR(30)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','bank_ifsc_number','VARCHAR(20)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','bank_name','VARCHAR(100)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','esi_percentage','DECIMAL(5,2)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','pf_percentage','DECIMAL(5,2)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','insurance_number','VARCHAR(50)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','esi_number','VARCHAR(50)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','pf_number','VARCHAR(50)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','qualification','VARCHAR(100)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','languages','VARCHAR(255)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','other_training','VARCHAR(255)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','certificates','VARCHAR(255)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','ref_name','VARCHAR(100)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','ref_phone_number','VARCHAR(15)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','area_pincode','INT',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','created_by','VARCHAR(100)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','created_date','DATETIME',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','created_ip','VARCHAR(45)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','updated_by','VARCHAR(100)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','updated_date','DATETIME',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','updated_ip','VARCHAR(45)',1;
    EXEC lgt_sp_AddColumnIfNotExists 'tbl_employee_master','groupname','VARCHAR(300)',1;

    PRINT 'tbl_employee_master already exists. Missing columns checked.'

END
GO

---------------------------------------------------------
-- STEP 3: CREATE SEQUENCE (FOR AUTO ROW_ID GENERATION)
---------------------------------------------------------

IF NOT EXISTS (
    SELECT 1 
    FROM sys.sequences 
    WHERE name = 'seq_employee_master'
)
BEGIN
    EXEC rwf_sp_create_seq_for_table 
        @sTableName = 'tbl_employee_master', 
        @sSeqName   = 'seq_employee_master';

    GRANT UPDATE ON OBJECT::seq_employee_master TO PUBLIC;
END
GO


---------------------------------------------------------
-- STEP 4: ATTACH DEFAULT (LINK SEQUENCE TO ROW_ID)
---------------------------------------------------------
IF NOT EXISTS (
    SELECT 1
    FROM sys.default_constraints dc
    JOIN sys.columns c 
        ON dc.parent_object_id = c.object_id 
       AND dc.parent_column_id = c.column_id
    WHERE dc.parent_object_id = OBJECT_ID('dbo.tbl_employee_master')
      AND c.name = 'row_id'
)
BEGIN
    ALTER TABLE dbo.tbl_employee_master
    ADD CONSTRAINT DF_tbl_employee_master_ROWID
    DEFAULT (NEXT VALUE FOR seq_employee_master) FOR row_id;
END
GO


---------------------------------------------------------
-- STEP 5: RESEED SEQUENCE (SYNC WITH MAX ROW_ID)
---------------------------------------------------------
IF EXISTS (SELECT 1 FROM dbo.tbl_employee_master)
BEGIN
    DECLARE @maxId BIGINT;
    DECLARE @sql NVARCHAR(MAX);

    SELECT @maxId = MAX(row_id) FROM dbo.tbl_employee_master;

    SET @sql = 'ALTER SEQUENCE seq_employee_master RESTART WITH ' 
               + CAST(ISNULL(@maxId,0) + 1 AS VARCHAR(20));

    EXEC(@sql);
END
GO