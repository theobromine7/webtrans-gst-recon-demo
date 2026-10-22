


--service entry Head
--rwf_sp_create_seq_for_table 'tbl_serviceentry_head','seq_serviceentry_head'
DROP TABLE IF EXISTS TBL_SERVICEENTRY_HEAD;
CREATE TABLE TBL_SERVICEENTRY_HEAD(
    row_id INT PRIMARY KEY,
	service_id NVARCHAR(50) NULL,
    vehicle2vehicle BIGINT NOT NULL,
	vender_to2vender_master BIGINT NOT NULL,  
    driver_to2driver_master BIGINT NULL,
    assigned_to2user INT NULL,                
    invoice_date DATETIME NULL,
	invoice_no NVARCHAR(100) NULL,
	payment_mode2app_elm BIGINT NULL,
    paid_date DATETIME NULL,
    job_no NVARCHAR(100) NULL,
	transactionid NVARCHAR(100) NULL,
    created_br2branch BIGINT NULL,
    odometer INT NULL,
	workorderid2WorkOrder_Head INT NULL,
	workorder_id NVARCHAR(50) NULL,  
    initial_notes NVARCHAR(MAX) NULL,
	createdIp NVARCHAR(100) NULL,  
    created_by2user INT NULL,                 
    created_date DATETIME DEFAULT GETDATE(),
    updated_by2user INT NULL,
    updated_date DATETIME NULL,
	created_for2account BIGINT NULL,
	created2bus_dept BIGINT NULL
);

--rwf_sp_create_seq_for_table 'tbl_serviceentry_details','serviceentry_details'
-- SERVICE ENTRY Details
DROP TABLE IF EXISTS TBL_SERVICEENTRY_DETAILS;
CREATE TABLE TBL_SERVICEENTRY_DETAILS (
    row_id INT PRIMARY KEY,
    servicedetails2head INT NOT NULL,
    job_type BIGINT  NULL,
    job_subtype NVARCHAR(MAX) NULL,  
    service_job_type BIGINT NOT NULL, 
    service_subjobs NVARCHAR(MAX) NULL,   
	service_repairersn_type BIGINT NOT NULL, 
    remarks NVARCHAR(MAX) NULL,

    CONSTRAINT FK_SEDetails_Head FOREIGN KEY (servicedetails2head) 
        REFERENCES TBL_SERVICEENTRY_HEAD(row_id)
);

--rwf_sp_create_seq_for_table 'tbl_workorder_head_reminder','workorder_head_reminder'
-- Service Reminder
DROP TABLE IF EXISTS TBL_SERVICE_REMINDER;
CREATE TABLE TBL_SERVICE_REMINDER (
    row_id INT PRIMARY KEY,
    reminder_name NVARCHAR(200) NOT NULL,        
    reminder_date DATETIME NULL,
    remark NVARCHAR(500) NULL,
    is_active BIT DEFAULT 1,
    created_date DATETIME DEFAULT GETDATE()
);

INSERT INTO TBL_SERVICE_REMINDER 
(row_id, reminder_name, reminder_date, remark, is_active, created_date)
VALUES
(1, 'Engine Oil Change', DATEADD(DAY, 30, GETDATE()), 'Scheduled every 30 days or 3000 km', 1, GETDATE()),
(2, 'Brake Inspection', DATEADD(DAY, 60, GETDATE()), 'Inspect brake pads and fluid levels', 1, GETDATE()),
(3, 'Battery Check', DATEADD(DAY, 90, GETDATE()), 'Check voltage and terminals', 1, GETDATE()),
(4, 'Tyre Rotation', DATEADD(DAY, 120, GETDATE()), 'Rotate tyres to even out wear', 1, GETDATE()),
(5, 'Air Filter Cleaning', DATEADD(DAY, 45, GETDATE()), 'Clean or replace air filter', 1, GETDATE()),
(6, 'Coolant Level Check', DATEADD(DAY, 60, GETDATE()), 'Check coolant and top up if needed', 1, GETDATE());

select * from TBL_SERVICE_REMINDER

--rwf_sp_create_seq_for_table 'TBL_SERVICEENTRY_REMINDER','serviceentry_head_reminder'
--EXEC rwf_sp_drop_seq_for_table 'serviceentry_head_reminder';
-- Work Order Head Reminder
DROP TABLE IF EXISTS TBL_SERVICEENTRY_HEAD_REMINDER;
CREATE TABLE TBL_SERVICEENTRY_HEAD_REMINDER (
    row_id INT PRIMARY KEY,
    serviceentry2head INT  NULL,           
    service_reminder2reminder BIGINT NOT NULL,     
    created_date DATETIME DEFAULT GETDATE(),

    CONSTRAINT FK_SEHeadReminder_Head FOREIGN KEY (serviceentry2head) 
        REFERENCES TBL_SERVICEENTRY_HEAD(row_id),

    CONSTRAINT FK_SEHeadReminder_Reminder FOREIGN KEY (service_reminder2reminder) 
        REFERENCES TBL_SERVICE_REMINDER(row_id)
);

DROP TABLE IF EXISTS TBL_JOB_TYPE;
CREATE TABLE TBL_JOB_TYPE (
     row_id BIGINT PRIMARY KEY,
    JobTypeName NVARCHAR(100) NOT NULL,
    IsActive BIT NOT NULL DEFAULT 1,
    CreatedDate DATETIME NOT NULL DEFAULT GETDATE()
);

select * from TBL_JOB_TYPE
-- Job Subtype

--rwf_sp_create_seq_for_table 'TBL_JOB_SUBTYPE','JobSubType'
DROP TABLE IF EXISTS TBL_JOB_SUBTYPE;
CREATE TABLE TBL_JOB_SUBTYPE (
    row_id INT PRIMARY KEY,
    job_type BIGINT NULL,            
    subtype_name NVARCHAR(200) NOT NULL,        
    is_active BIT DEFAULT 1,
    created_date DATETIME DEFAULT GETDATE(),
	
);
INSERT INTO TBL_JOB_SUBTYPE (row_id, job_type, subtype_name, is_active, created_date)
VALUES
-- ENGINE
(1001, 999539036, 'OIL CHANGE', 1, GETDATE()),
(1002, 999539036, 'ENGINE OVERHAUL', 1, GETDATE()),
(1003, 999539036, 'ENGINE TUNING', 1, GETDATE()),
(1004, 999539036, 'COOLANT FLUSH', 1, GETDATE()),

-- GENERAL
(1005, 999539037, 'GENERAL REPAIRS', 1, GETDATE()),
(1006, 999539037, 'BRAKE ADJUSTMENT', 1, GETDATE()),
(1007, 999539037, 'SUSPENSION CHECK', 1, GETDATE()),
(1008, 999539037, 'BODY FITTING', 1, GETDATE()),

-- ELECTRICAL
(1009, 999539038, 'BATTERY REPLACEMENT', 1, GETDATE()),
(1010, 999539038, 'LIGHTS INSPECTION', 1, GETDATE()),
(1011, 999539038, 'WIRING CHECKUP', 1, GETDATE()),

-- PAINT
(1012, 999539039, 'FULL BODY PAINT', 1, GETDATE()),
(1013, 999539039, 'TOUCH UP PAINT', 1, GETDATE()),
(1014, 999539039, 'RUST REMOVAL', 1, GETDATE());


-- Service Subjob
--rwf_sp_create_seq_for_table 'TBL_SERVICE_SUBJOB','ServiceSubJob'
DROP TABLE IF EXISTS TBL_SERVICE_SUBJOB;
CREATE TABLE TBL_SERVICE_SUBJOB (
    row_id INT PRIMARY KEY,
    subjob_name NVARCHAR(200) NOT NULL,          
    job_type BIGINT NULL,   
    is_active BIT DEFAULT 1,
    created_date DATETIME DEFAULT GETDATE()
);

INSERT INTO TBL_SERVICE_SUBJOB (row_id, subjob_name, job_type, is_active, created_date)
VALUES
-- ENGINE
(2001, 'OIL FILTER CHANGE', 999539036, 1, GETDATE()),
(2002, 'ENGINE CLEANING', 999539036, 1, GETDATE()),
(2003, 'ENGINE MOUNT CHECK', 999539036, 1, GETDATE()),

-- GENERAL
(2004, 'BRAKE PAD REPLACEMENT', 999539037, 1, GETDATE()),
(2005, 'CLUTCH ADJUSTMENT', 999539037, 1, GETDATE()),
(2006, 'BODY TIGHTENING', 999539037, 1, GETDATE()),

-- ELECTRICAL
(2007, 'HEADLIGHT FOCUS', 999539038, 1, GETDATE()),
(2008, 'FUSE REPLACEMENT', 999539038, 1, GETDATE()),
(2009, 'ALTERNATOR CHECKUP', 999539038, 1, GETDATE()),

-- PAINT
(2010, 'SURFACE PREPARATION', 999539039, 1, GETDATE()),
(2011, 'PRIMER APPLICATION', 999539039, 1, GETDATE()),
(2012, 'FINAL COATING', 999539039, 1, GETDATE());





-- Work Order Detail Subjob (link table for many-to-many)
DROP TABLE IF EXISTS TBL_WORKORDER_DETAIL_SUBJOB;
CREATE TABLE TBL_WORKORDER_DETAIL_SUBJOB (
    row_id BIGINT PRIMARY KEY,
    workorder_detail2detail INT NOT NULL,     
    service_subjob2subjob BIGINT NOT NULL,       
    created_date DATETIME DEFAULT GETDATE(),

    CONSTRAINT FK_WODetailSubJob_Detail FOREIGN KEY (workorder_detail2detail) 
        REFERENCES TBL_WORKORDER_DETAILS(row_id),
    CONSTRAINT FK_WODetailSubJob_SubJob FOREIGN KEY (service_subjob2subjob) 
        REFERENCES TBL_SERVICE_SUBJOB(row_id),
    CONSTRAINT UQ_WODetail_SubJob UNIQUE(workorder_detail2detail, service_subjob2subjob)
);

DROP TABLE IF EXISTS TBL_SERVICEREMINDER_MASTER;
CREATE TABLE TBL_SERVICEREMINDER_MASTER (
    row_id BIGINT PRIMARY KEY,
    reminder_name NVARCHAR(200) NOT NULL,
    reminder_description NVARCHAR(500) NULL,
    is_active BIT NOT NULL DEFAULT 1,
    created_date DATETIME NOT NULL DEFAULT GETDATE()
);

INSERT INTO TBL_SERVICEREMINDER_MASTER (row_id, reminder_name, reminder_description)
VALUES 
(1, 'ENGINE OIL CHANGE', 'Change engine oil regularly'),
(2, 'OIL FILTER REPLACEMENT', 'Replace oil filter'),
(3, 'AIR FILTER CLEANING', 'Clean or replace air filter'),
(4, 'BRAKE INSPECTION', 'Check brake pads and discs'),
(5, 'BATTERY CHECK', 'Check battery condition and water level'),
(6, 'GENERAL SERVICE', 'Full vehicle inspection and service');

DROP TABLE IF EXISTS TBL_SERVICE_REPAIR_REASON_TYPE;
CREATE TABLE TBL_SERVICE_REPAIR_REASON_TYPE
(
    row_id BIGINT PRIMARY KEY,
    reason_name VARCHAR(100) NOT NULL,
    active BIT DEFAULT 1,
    createdate DATETIME DEFAULT GETDATE(),
    updatedate DATETIME DEFAULT GETDATE()
);

INSERT INTO TBL_SERVICE_REPAIR_REASON_TYPE (row_id,reason_name)
VALUES
(1,'Engine Overheating'),    -- ENGINE
(2,'Oil Leakage'),
(3,'Brake Failure'),         -- GENERAL
(4,'Electrical Issue'),
(5,'Body Damage'),
(6,'Coolant Leakage');
