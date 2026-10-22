--ALTER TABLE tbl_vehicle_master
--ADD 
--    bankname2bank INT NULL,
--    loanamt FLOAT NULL,
--    downpymntamt FLOAT NULL,
--    monthlyemi FLOAT NULL,
--    intrest FLOAT NULL,
--    loanstartdate DATETIME2 NULL,
--    loanenddate DATETIME2 NULL,
--    tenturetype2applist INT NULL
--	, gpsid varchar(50) NULL,
--    rto_reg_uptodt datetime2 null,
--	tollid varchar(50) null,
--	driversal FLOAT NULL
--	,  RcPath NVARCHAR(500) NULL,
--    InsurancePath NVARCHAR(500) NULL,
--	  regstate2state int null,
--	  pan_no varchar(10) null ,

--   AdharPath NVARCHAR(500) NULL
--  ;




-- 1) drivername
IF COL_LENGTH('dbo.TBL_VEHICLE_MASTER', 'drivername') IS NOT NULL
    PRINT 'Column drivername already exists in TBL_VEHICLE_MASTER';
ELSE
BEGIN
    ALTER TABLE dbo.TBL_VEHICLE_MASTER ADD drivername VARCHAR(250) NULL;
    PRINT 'Column drivername added successfully to TBL_VEHICLE_MASTER';
END
GO

-- 2) insurence_no
IF COL_LENGTH('dbo.TBL_VEHICLE_MASTER', 'insurence_no') IS NOT NULL
    PRINT 'Column insurence_no already exists in TBL_VEHICLE_MASTER';
ELSE
BEGIN
    ALTER TABLE dbo.TBL_VEHICLE_MASTER ADD insurence_no VARCHAR(100) NULL;
    PRINT 'Column insurence_no added successfully to TBL_VEHICLE_MASTER';
END
GO

-- 3) rc_no
IF COL_LENGTH('dbo.TBL_VEHICLE_MASTER', 'rc_no') IS NOT NULL
    PRINT 'Column rc_no already exists in TBL_VEHICLE_MASTER';
ELSE
BEGIN
    ALTER TABLE dbo.TBL_VEHICLE_MASTER ADD rc_no VARCHAR(100) NULL;
    PRINT 'Column rc_no added successfully to TBL_VEHICLE_MASTER';
END
GO

-- 4) rc_valid_till
IF COL_LENGTH('dbo.TBL_VEHICLE_MASTER', 'rc_valid_till') IS NOT NULL
    PRINT 'Column rc_valid_till already exists in TBL_VEHICLE_MASTER';
ELSE
BEGIN
    ALTER TABLE dbo.TBL_VEHICLE_MASTER ADD rc_valid_till DATETIME2 NULL;
    PRINT 'Column rc_valid_till added successfully to TBL_VEHICLE_MASTER';
END
GO

-- 5) fit_cert_no
IF COL_LENGTH('dbo.TBL_VEHICLE_MASTER', 'fit_cert_no') IS NOT NULL
    PRINT 'Column fit_cert_no already exists in TBL_VEHICLE_MASTER';
ELSE
BEGIN
    ALTER TABLE dbo.TBL_VEHICLE_MASTER ADD fit_cert_no VARCHAR(100) NULL;
    PRINT 'Column fit_cert_no added successfully to TBL_VEHICLE_MASTER';
END
GO

-- 6) fit_cert_valid_till
IF COL_LENGTH('dbo.TBL_VEHICLE_MASTER', 'fit_cert_valid_till') IS NOT NULL
    PRINT 'Column fit_cert_valid_till already exists in TBL_VEHICLE_MASTER';
ELSE
BEGIN
    ALTER TABLE dbo.TBL_VEHICLE_MASTER ADD fit_cert_valid_till DATETIME2 NULL;
    PRINT 'Column fit_cert_valid_till added successfully to TBL_VEHICLE_MASTER';
END
GO

-- 7) permit_no
IF COL_LENGTH('dbo.TBL_VEHICLE_MASTER', 'permit_no') IS NOT NULL
    PRINT 'Column permit_no already exists in TBL_VEHICLE_MASTER';
ELSE
BEGIN
    ALTER TABLE dbo.TBL_VEHICLE_MASTER ADD permit_no VARCHAR(100) NULL;
    PRINT 'Column permit_no added successfully to TBL_VEHICLE_MASTER';
END
GO

-- 8) permit_valid_till
IF COL_LENGTH('dbo.TBL_VEHICLE_MASTER', 'permit_valid_till') IS NOT NULL
    PRINT 'Column permit_valid_till already exists in TBL_VEHICLE_MASTER';
ELSE
BEGIN
    ALTER TABLE dbo.TBL_VEHICLE_MASTER ADD permit_valid_till DATETIME2 NULL;
    PRINT 'Column permit_valid_till added successfully to TBL_VEHICLE_MASTER';
END
GO

-- 9) is_stellantis_veh
IF COL_LENGTH('dbo.TBL_VEHICLE_MASTER', 'is_stellantis_veh') IS NOT NULL
    PRINT 'Column is_stellantis_veh already exists in TBL_VEHICLE_MASTER';
ELSE
BEGIN
    ALTER TABLE dbo.TBL_VEHICLE_MASTER ADD is_stellantis_veh BIT NULL;
    PRINT 'Column is_stellantis_veh added successfully to TBL_VEHICLE_MASTER';
END
GO

-- 10) veh_trip_status2applist_elm
IF COL_LENGTH('dbo.TBL_VEHICLE_MASTER', 'veh_trip_status2applist_elm') IS NOT NULL
    PRINT 'Column veh_trip_status2applist_elm already exists in TBL_VEHICLE_MASTER';
ELSE
BEGIN
    ALTER TABLE dbo.TBL_VEHICLE_MASTER ADD veh_trip_status2applist_elm INT NULL;
    PRINT 'Column veh_trip_status2applist_elm added successfully to TBL_VEHICLE_MASTER';
END
GO

-- 11) gps_longitude
IF COL_LENGTH('dbo.TBL_VEHICLE_MASTER', 'gps_longitude') IS NOT NULL
    PRINT 'Column gps_longitude already exists in TBL_VEHICLE_MASTER';
ELSE
BEGIN
    ALTER TABLE dbo.TBL_VEHICLE_MASTER ADD gps_longitude VARCHAR(100) NULL;
    PRINT 'Column gps_longitude added successfully to TBL_VEHICLE_MASTER';
END
GO

-- 12) gps_latitude
IF COL_LENGTH('dbo.TBL_VEHICLE_MASTER', 'gps_latitude') IS NOT NULL
    PRINT 'Column gps_latitude already exists in TBL_VEHICLE_MASTER';
ELSE
BEGIN
    ALTER TABLE dbo.TBL_VEHICLE_MASTER ADD gps_latitude VARCHAR(100) NULL;
    PRINT 'Column gps_latitude added successfully to TBL_VEHICLE_MASTER';
END
GO

-- 13) gps_location
IF COL_LENGTH('dbo.TBL_VEHICLE_MASTER', 'gps_location') IS NOT NULL
    PRINT 'Column gps_location already exists in TBL_VEHICLE_MASTER';
ELSE
BEGIN
    ALTER TABLE dbo.TBL_VEHICLE_MASTER ADD gps_location VARCHAR(500) NULL;
    PRINT 'Column gps_location added successfully to TBL_VEHICLE_MASTER';
END
GO

-- 14) gps_datetime
IF COL_LENGTH('dbo.TBL_VEHICLE_MASTER', 'gps_datetime') IS NOT NULL
    PRINT 'Column gps_datetime already exists in TBL_VEHICLE_MASTER';
ELSE
BEGIN
    ALTER TABLE dbo.TBL_VEHICLE_MASTER ADD gps_datetime DATETIME NULL;
    PRINT 'Column gps_datetime added successfully to TBL_VEHICLE_MASTER';
END
GO

-- 15) location_source
IF COL_LENGTH('dbo.TBL_VEHICLE_MASTER', 'location_source') IS NOT NULL
    PRINT 'Column location_source already exists in TBL_VEHICLE_MASTER';
ELSE
BEGIN
    ALTER TABLE dbo.TBL_VEHICLE_MASTER ADD location_source VARCHAR(100) NULL;
    PRINT 'Column location_source added successfully to TBL_VEHICLE_MASTER';
END
GO

-- 16) Tracking_Source
IF COL_LENGTH('dbo.TBL_VEHICLE_MASTER', 'Tracking_Source') IS NOT NULL
    PRINT 'Column Tracking_Source already exists in TBL_VEHICLE_MASTER';
ELSE
BEGIN
    ALTER TABLE dbo.TBL_VEHICLE_MASTER ADD Tracking_Source VARCHAR(100) NULL;
    PRINT 'Column Tracking_Source added successfully to TBL_VEHICLE_MASTER';
END
GO

-- 17) lhs_no
IF COL_LENGTH('dbo.TBL_VEHICLE_MASTER', 'lhs_no') IS NOT NULL
    PRINT 'Column lhs_no already exists in TBL_VEHICLE_MASTER';
ELSE
BEGIN
    ALTER TABLE dbo.TBL_VEHICLE_MASTER ADD lhs_no VARCHAR(100) NULL;
    PRINT 'Column lhs_no added successfully to TBL_VEHICLE_MASTER';
END
GO

-- 18) dimensions
IF COL_LENGTH('dbo.TBL_VEHICLE_MASTER', 'dimensions') IS NOT NULL
    PRINT 'Column dimensions already exists in TBL_VEHICLE_MASTER';
ELSE
BEGIN
    ALTER TABLE dbo.TBL_VEHICLE_MASTER ADD dimensions NVARCHAR(100) NULL;
    PRINT 'Column dimensions added successfully to TBL_VEHICLE_MASTER';
END
GO

-- 19) wheels
IF COL_LENGTH('dbo.TBL_VEHICLE_MASTER', 'wheels') IS NOT NULL
    PRINT 'Column wheels already exists in TBL_VEHICLE_MASTER';
ELSE
BEGIN
    ALTER TABLE dbo.TBL_VEHICLE_MASTER ADD wheels VARCHAR(200) NULL;
    PRINT 'Column wheels added successfully to TBL_VEHICLE_MASTER';
END
GO

-- 20) safeweight
IF COL_LENGTH('dbo.TBL_VEHICLE_MASTER', 'safeweight') IS NOT NULL
    PRINT 'Column safeweight already exists in TBL_VEHICLE_MASTER';
ELSE
BEGIN
    ALTER TABLE dbo.TBL_VEHICLE_MASTER ADD safeweight VARCHAR(200) NULL;
    PRINT 'Column safeweight added successfully to TBL_VEHICLE_MASTER';
END
GO

-- 21) eng_type2app_elm
IF COL_LENGTH('dbo.TBL_VEHICLE_MASTER', 'eng_type2app_elm') IS NOT NULL
    PRINT 'Column eng_type2app_elm already exists in TBL_VEHICLE_MASTER';
ELSE
BEGIN
    ALTER TABLE dbo.TBL_VEHICLE_MASTER ADD eng_type2app_elm INT NULL;
    PRINT 'Column eng_type2app_elm added successfully to TBL_VEHICLE_MASTER';
END
GO

-- Bank Name
IF COL_LENGTH('dbo.tbl_vehicle_master', 'bankname2bank') IS NOT NULL
    PRINT 'Column bankname2bank already exists in tbl_vehicle_master';
ELSE
BEGIN
    ALTER TABLE dbo.tbl_vehicle_master ADD bankname2bank INT NULL;
    PRINT 'Column bankname2bank added successfully to tbl_vehicle_master';
END

-- Loan Amount
IF COL_LENGTH('dbo.tbl_vehicle_master', 'loanamt') IS NOT NULL
    PRINT 'Column loanamt already exists in tbl_vehicle_master';
ELSE
BEGIN
    ALTER TABLE dbo.tbl_vehicle_master ADD loanamt FLOAT NULL;
    PRINT 'Column loanamt added successfully to tbl_vehicle_master';
END

-- Down Payment Amount
IF COL_LENGTH('dbo.tbl_vehicle_master', 'downpymntamt') IS NOT NULL
    PRINT 'Column downpymntamt already exists in tbl_vehicle_master';
ELSE
BEGIN
    ALTER TABLE dbo.tbl_vehicle_master ADD downpymntamt FLOAT NULL;
    PRINT 'Column downpymntamt added successfully to tbl_vehicle_master';
END

-- Monthly EMI
IF COL_LENGTH('dbo.tbl_vehicle_master', 'monthlyemi') IS NOT NULL
    PRINT 'Column monthlyemi already exists in tbl_vehicle_master';
ELSE
BEGIN
    ALTER TABLE dbo.tbl_vehicle_master ADD monthlyemi FLOAT NULL;
    PRINT 'Column monthlyemi added successfully to tbl_vehicle_master';
END

-- Interest
IF COL_LENGTH('dbo.tbl_vehicle_master', 'intrest') IS NOT NULL
    PRINT 'Column intrest already exists in tbl_vehicle_master';
ELSE
BEGIN
    ALTER TABLE dbo.tbl_vehicle_master ADD intrest FLOAT NULL;
    PRINT 'Column intrest added successfully to tbl_vehicle_master';
END

-- Loan Start Date
IF COL_LENGTH('dbo.tbl_vehicle_master', 'loanstartdate') IS NOT NULL
    PRINT 'Column loanstartdate already exists in tbl_vehicle_master';
ELSE
BEGIN
    ALTER TABLE dbo.tbl_vehicle_master ADD loanstartdate DATETIME2 NULL;
    PRINT 'Column loanstartdate added successfully to tbl_vehicle_master';
END

-- Loan End Date
IF COL_LENGTH('dbo.tbl_vehicle_master', 'loanenddate') IS NOT NULL
    PRINT 'Column loanenddate already exists in tbl_vehicle_master';
ELSE
BEGIN
    ALTER TABLE dbo.tbl_vehicle_master ADD loanenddate DATETIME2 NULL;
    PRINT 'Column loanenddate added successfully to tbl_vehicle_master';
END

-- Tenure Type
IF COL_LENGTH('dbo.tbl_vehicle_master', 'tenturetype2applist') IS NOT NULL
    PRINT 'Column tenturetype2applist already exists in tbl_vehicle_master';
ELSE
BEGIN
    ALTER TABLE dbo.tbl_vehicle_master ADD tenturetype2applist INT NULL;
    PRINT 'Column tenturetype2applist added successfully to tbl_vehicle_master';
END

-- GPS ID
IF COL_LENGTH('dbo.tbl_vehicle_master', 'gpsid') IS NOT NULL
    PRINT 'Column gpsid already exists in tbl_vehicle_master';
ELSE
BEGIN
    ALTER TABLE dbo.tbl_vehicle_master ADD gpsid VARCHAR(50) NULL;
    PRINT 'Column gpsid added successfully to tbl_vehicle_master';
END

-- RTO Reg Upto
IF COL_LENGTH('dbo.tbl_vehicle_master', 'rto_reg_uptodt') IS NOT NULL
    PRINT 'Column rto_reg_uptodt already exists in tbl_vehicle_master';
ELSE
BEGIN
    ALTER TABLE dbo.tbl_vehicle_master ADD rto_reg_uptodt DATETIME2 NULL;
    PRINT 'Column rto_reg_uptodt added successfully to tbl_vehicle_master';
END

-- Toll ID
IF COL_LENGTH('dbo.tbl_vehicle_master', 'tollid') IS NOT NULL
    PRINT 'Column tollid already exists in tbl_vehicle_master';
ELSE
BEGIN
    ALTER TABLE dbo.tbl_vehicle_master ADD tollid VARCHAR(50) NULL;
    PRINT 'Column tollid added successfully to tbl_vehicle_master';
END

-- Driversal
IF COL_LENGTH('dbo.tbl_vehicle_master', 'driversal') IS NOT NULL
    PRINT 'Column driversal already exists in tbl_vehicle_master';
ELSE
BEGIN
    ALTER TABLE dbo.tbl_vehicle_master ADD driversal FLOAT NULL;
    PRINT 'Column driversal added successfully to tbl_vehicle_master';
END

-- RC Path
IF COL_LENGTH('dbo.tbl_vehicle_master', 'RcPath') IS NOT NULL
    PRINT 'Column RcPath already exists in tbl_vehicle_master';
ELSE
BEGIN
    ALTER TABLE dbo.tbl_vehicle_master ADD RcPath NVARCHAR(500) NULL;
    PRINT 'Column RcPath added successfully to tbl_vehicle_master';
END

-- Insurance Path
IF COL_LENGTH('dbo.tbl_vehicle_master', 'InsurancePath') IS NOT NULL
    PRINT 'Column InsurancePath already exists in tbl_vehicle_master';
ELSE
BEGIN
    ALTER TABLE dbo.tbl_vehicle_master ADD InsurancePath NVARCHAR(500) NULL;
    PRINT 'Column InsurancePath added successfully to tbl_vehicle_master';
END

-- Reg State
IF COL_LENGTH('dbo.tbl_vehicle_master', 'regstate2state') IS NOT NULL
    PRINT 'Column regstate2state already exists in tbl_vehicle_master';
ELSE
BEGIN
    ALTER TABLE dbo.tbl_vehicle_master ADD regstate2state INT NULL;
    PRINT 'Column regstate2state added successfully to tbl_vehicle_master';
END

-- PAN No
IF COL_LENGTH('dbo.tbl_vehicle_master', 'pan_no') IS NOT NULL
    PRINT 'Column pan_no already exists in tbl_vehicle_master';
ELSE
BEGIN
    ALTER TABLE dbo.tbl_vehicle_master ADD pan_no VARCHAR(10) NULL;
    PRINT 'Column pan_no added successfully to tbl_vehicle_master';
END

-- Aadhaar Path
IF COL_LENGTH('dbo.tbl_vehicle_master', 'AdharPath') IS NOT NULL
    PRINT 'Column AdharPath already exists in tbl_vehicle_master';
ELSE
BEGIN
    ALTER TABLE dbo.tbl_vehicle_master ADD AdharPath NVARCHAR(500) NULL;
    PRINT 'Column AdharPath added successfully to tbl_vehicle_master';
END



--	select Make,regstate2state, * from tbl_vehicle_master

--select * from tbl_app_list where name='VEHICLE_DOCUMENT_TYPE'

IF NOT EXISTS (SELECT 1 FROM tbl_app_list WHERE name = 'VEHICLE_DOCUMENT_TYPE')
BEGIN
    INSERT INTO tbl_app_list (row_id, name, list_ref, createdate, updatedate)
    SELECT ISNULL(MAX(row_id), 0) + 1, 'VEHICLE_DOCUMENT_TYPE', 'VEHICLE_DOCUMENT_TYPE', NULL, NULL
    FROM tbl_app_list;
END


-- Insert RC
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'RC')
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
    SELECT ISNULL(MAX(row_id), 0) + 1, 'RC', 1, 'RC', 1, 1,
           (SELECT row_id FROM tbl_app_list WHERE name = 'VEHICLE_DOCUMENT_TYPE'),
           '', NULL, NULL, 0
    FROM TBL_APP_LIST_ELM;
END

-- Insert INSURANCE
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'INSURANCE')
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
    SELECT ISNULL(MAX(row_id), 0) + 1, 'INSURANCE', 2, 'INSURANCE', 1, 1,
           (SELECT row_id FROM tbl_app_list WHERE name = 'VEHICLE_DOCUMENT_TYPE'),
           '', NULL, NULL, 0
    FROM TBL_APP_LIST_ELM;
END

-- Insert FITNESS
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'FITNESS')
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
    SELECT ISNULL(MAX(row_id), 0) + 1, 'FITNESS', 3, 'FITNESS', 1, 1,
           (SELECT row_id FROM tbl_app_list WHERE name = 'VEHICLE_DOCUMENT_TYPE'),
           '', NULL, NULL, 0
    FROM TBL_APP_LIST_ELM;
END

-- Insert PUC
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'PUC')
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active, list_elm2app_list, statname, createdate, updatedate, IsNOnGSTItem)
    SELECT ISNULL(MAX(row_id), 0) + 1, 'PUC', 4, 'PUC', 1, 1,
           (SELECT row_id FROM tbl_app_list WHERE name = 'VEHICLE_DOCUMENT_TYPE'),
           '', NULL, NULL, 0
    FROM TBL_APP_LIST_ELM;
END
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_VEHICLE_MASTER', @ColumnName = 'Model', @DataType   = 'varchar(200)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'Tbl_REQUISITION_HEAD', @ColumnName = 'po_number', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'Tbl_REQUISITION_HEAD', @ColumnName = 'po_status2app_list_elm', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_ITEM_PURCHASE', @ColumnName = 'Unit2unit', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_ITEM_PURCHASE', @ColumnName = 'Part_no', @DataType   = 'varchar(200)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_ITEM_PURCHASE', @ColumnName = 'min_qty', @DataType   = 'varchar(200)', @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_ITEM_PURCHASE', @ColumnName = 'brand_name', @DataType   = 'varchar(200)', @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_ITEM_PURCHASE', @ColumnName = 'status2app_elm', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_BUS_ACC', @ColumnName = 'Company_id', @DataType   = 'varchar(200)', @IsNullable = 1;


EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_VEHICLE_MASTER', @ColumnName = 'veh_category2app_elm', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_VEHICLE_MASTER', @ColumnName = 'veh_trailerno2app_elm', @DataType   = 'int', @IsNullable = 1;

--select * from TBL_APP_LIST_ELM where elm_ref ='RC'
--insert into TBL_APP_LIST_ELM(row_id,name,pos,elm_ref,is_default,active,list_elm2app_list,statname,createdate,updatedate,IsNOnGSTItem)
--SELECT ISNULL(MAX(row_id), 0) + 1, 'RC','RC',1,1,(select row_id from tbl_app_list where name='VEHICLE_DOCUMENT_TYPE'),'',null,null,0
-- FROM TBL_APP_LIST_ELM;