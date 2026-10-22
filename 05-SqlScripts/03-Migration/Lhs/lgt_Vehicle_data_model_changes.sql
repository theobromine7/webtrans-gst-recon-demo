IF NOT EXISTS (SELECT * FROM sys.columns WHERE name = 'milage' AND object_id = OBJECT_ID('tbl_vehicle_master'))
BEGIN
    ALTER TABLE tbl_vehicle_master ADD milage VARCHAR(15) NULL;
END;

IF NOT EXISTS (SELECT * FROM sys.columns WHERE name = 'start_reading' AND object_id = OBJECT_ID('tbl_vehicle_master'))
BEGIN
    ALTER TABLE tbl_vehicle_master ADD start_reading INT NULL;
END;

IF NOT EXISTS (SELECT * FROM sys.columns WHERE name = 'reading_cycle' AND object_id = OBJECT_ID('tbl_vehicle_master'))
BEGIN
    ALTER TABLE tbl_vehicle_master ADD reading_cycle INT NULL;
END;

IF NOT EXISTS (SELECT * FROM sys.columns WHERE name = 'purchase_dt' AND object_id = OBJECT_ID('tbl_vehicle_master'))
BEGIN
    ALTER TABLE tbl_vehicle_master ADD purchase_dt DATETIME2(7) NULL;
END;

IF NOT EXISTS (SELECT * FROM sys.columns WHERE name = 'permit_dt' AND object_id = OBJECT_ID('tbl_vehicle_master'))
BEGIN
    ALTER TABLE tbl_vehicle_master ADD permit_dt DATETIME2(7) NULL;
END;

IF NOT EXISTS (SELECT * FROM sys.columns WHERE name = 'ins_from' AND object_id = OBJECT_ID('tbl_vehicle_master'))
BEGIN
    ALTER TABLE tbl_vehicle_master ADD ins_from DATETIME2(7) NULL;
END;

IF NOT EXISTS (SELECT * FROM sys.columns WHERE name = 'ins_to' AND object_id = OBJECT_ID('tbl_vehicle_master'))
BEGIN
    ALTER TABLE tbl_vehicle_master ADD ins_to DATETIME2(7) NULL;
END;

IF NOT EXISTS (SELECT * FROM sys.columns WHERE name = 'rto_reg_dt' AND object_id = OBJECT_ID('tbl_vehicle_master'))
BEGIN
    ALTER TABLE tbl_vehicle_master ADD rto_reg_dt DATETIME2(7) NULL;
END;

IF NOT EXISTS (SELECT * FROM sys.columns WHERE name = 'home_tax' AND object_id = OBJECT_ID('tbl_vehicle_master'))
BEGIN
    ALTER TABLE tbl_vehicle_master ADD home_tax DATETIME2(7) NULL;
END;

IF NOT EXISTS (SELECT * FROM sys.columns WHERE name = 'puc_dt' AND object_id = OBJECT_ID('tbl_vehicle_master'))
BEGIN
    ALTER TABLE tbl_vehicle_master ADD puc_dt DATETIME2(7) NULL;
END;

IF NOT EXISTS (SELECT * FROM sys.columns WHERE name = 'fitness_check' AND object_id = OBJECT_ID('tbl_vehicle_master'))
BEGIN
    ALTER TABLE tbl_vehicle_master ADD fitness_check DATETIME2(7) NULL;
END;

IF NOT EXISTS (SELECT * FROM sys.columns WHERE name = 'vehicle2vehicle_type' AND object_id = OBJECT_ID('tbl_vehicle_master'))
BEGIN
    ALTER TABLE tbl_vehicle_master ADD vehicle2vehicle_type INT NULL;
END;

IF NOT EXISTS (SELECT * FROM sys.columns WHERE name = 'vehicle_ownership2app_elm' AND object_id = OBJECT_ID('tbl_vehicle_master'))
BEGIN
    ALTER TABLE tbl_vehicle_master ADD vehicle_ownership2app_elm INT NULL;
END;

IF NOT EXISTS (SELECT * FROM sys.columns WHERE name = 'veh_vendor2account' AND object_id = OBJECT_ID('tbl_vehicle_master'))
BEGIN
    ALTER TABLE tbl_vehicle_master ADD veh_vendor2account INT NULL;
END;

IF NOT EXISTS (SELECT * FROM sys.columns WHERE name = 'veh_cond_status2app_elm' AND object_id = OBJECT_ID('tbl_vehicle_master'))
BEGIN
    ALTER TABLE tbl_vehicle_master ADD veh_cond_status2app_elm INT NULL;
END;

IF NOT EXISTS (SELECT * FROM sys.columns WHERE name = 'veh_pan_no' AND object_id = OBJECT_ID('tbl_vehicle_master'))
BEGIN
    ALTER TABLE tbl_vehicle_master ADD veh_pan_no VARCHAR(50) NULL;
END;

IF NOT EXISTS (SELECT * FROM sys.columns WHERE name = 'veh_owner2contact' AND object_id = OBJECT_ID('tbl_vehicle_master'))
BEGIN
    ALTER TABLE tbl_vehicle_master ADD veh_owner2contact INT NULL;
END;

IF NOT EXISTS (SELECT * FROM sys.columns WHERE name = 'veh2cost_center' AND object_id = OBJECT_ID('tbl_vehicle_master'))
BEGIN
    ALTER TABLE tbl_vehicle_master ADD veh2cost_center INT NULL;
END;

IF NOT EXISTS (SELECT * FROM sys.columns WHERE name = 'createdate' AND object_id = OBJECT_ID('tbl_vehicle_master'))
BEGIN
    ALTER TABLE tbl_vehicle_master ADD createdate DATETIME2(7) NULL;
END;

IF NOT EXISTS (SELECT * FROM sys.columns WHERE name = 'updatedate' AND object_id = OBJECT_ID('tbl_vehicle_master'))
BEGIN
    ALTER TABLE tbl_vehicle_master ADD updatedate DATETIME2(7) NULL;
END;

IF NOT EXISTS (SELECT * FROM sys.columns WHERE name = 'vehicle_std_distance' AND object_id = OBJECT_ID('tbl_vehicle_master'))
BEGIN
    ALTER TABLE tbl_vehicle_master ADD vehicle_std_distance INT NULL;
END;

IF NOT EXISTS (SELECT * FROM sys.columns WHERE name = 'vehicle_std_amnt' AND object_id = OBJECT_ID('tbl_vehicle_master'))
BEGIN
    ALTER TABLE tbl_vehicle_master ADD vehicle_std_amnt FLOAT NULL;
END;

IF NOT EXISTS (SELECT * FROM sys.columns WHERE name = 'card_no' AND object_id = OBJECT_ID('tbl_vehicle_master'))
BEGIN
    ALTER TABLE tbl_vehicle_master ADD card_no VARCHAR(100) NULL;
END;

IF NOT EXISTS (SELECT * FROM sys.columns WHERE name = 'vehicle2branch' AND object_id = OBJECT_ID('tbl_vehicle_master'))
BEGIN
    ALTER TABLE tbl_vehicle_master ADD vehicle2branch INT NULL;
END;

IF NOT EXISTS (SELECT * FROM sys.columns WHERE name = 'aadhar_no' AND object_id = OBJECT_ID('tbl_vehicle_master'))
BEGIN
    ALTER TABLE tbl_vehicle_master ADD aadhar_no VARCHAR(100) NULL;
END;

IF NOT EXISTS (SELECT * FROM sys.columns WHERE name = 'Make' AND object_id = OBJECT_ID('tbl_vehicle_master'))
BEGIN
    ALTER TABLE tbl_vehicle_master ADD Make VARCHAR(100) NULL;
END;

IF NOT EXISTS (SELECT * FROM sys.columns WHERE name = 'Body_type' AND object_id = OBJECT_ID('tbl_vehicle_master'))
BEGIN
    ALTER TABLE tbl_vehicle_master ADD Body_type VARCHAR(100) NULL;
END;

IF NOT EXISTS (SELECT * FROM sys.columns WHERE name = 'Fuel_capacity' AND object_id = OBJECT_ID('tbl_vehicle_master'))
BEGIN
    ALTER TABLE tbl_vehicle_master ADD Fuel_capacity FLOAT NULL;
END;

IF NOT EXISTS (SELECT * FROM sys.columns WHERE name = 'No_of_drivers' AND object_id = OBJECT_ID('tbl_vehicle_master'))
BEGIN
    ALTER TABLE tbl_vehicle_master ADD No_of_drivers INT NULL;
END;

IF NOT EXISTS (SELECT * FROM sys.columns WHERE name = 'Ladden_Weight' AND object_id = OBJECT_ID('tbl_vehicle_master'))
BEGIN
    ALTER TABLE tbl_vehicle_master ADD Ladden_Weight FLOAT NULL;
END;

IF NOT EXISTS (SELECT * FROM sys.columns WHERE name = 'veh_status2app_list_elm' AND object_id = OBJECT_ID('tbl_vehicle_master'))
BEGIN
    ALTER TABLE tbl_vehicle_master ADD veh_status2app_list_elm INT NULL;
END;

IF NOT EXISTS (SELECT * FROM sys.columns WHERE name = 'row_id2lhs_Head' AND object_id = OBJECT_ID('tbl_vehicle_master'))
BEGIN
    ALTER TABLE tbl_vehicle_master ADD row_id2lhs_Head INT NULL;
END;

IF NOT EXISTS (SELECT * FROM sys.columns WHERE name = 'TransitStatus' AND object_id = OBJECT_ID('tbl_vehicle_master'))
BEGIN
    ALTER TABLE tbl_vehicle_master ADD TransitStatus VARCHAR(50) NULL;
END;

IF NOT EXISTS (SELECT * FROM sys.columns WHERE name = 'VecicleBranch2lhs_Head' AND object_id = OBJECT_ID('tbl_vehicle_master'))
BEGIN
    ALTER TABLE tbl_vehicle_master ADD VecicleBranch2lhs_Head INT NULL;
END;

IF NOT EXISTS (SELECT * FROM sys.columns WHERE name = 'vehicledriver2contact' AND object_id = OBJECT_ID('tbl_vehicle_master'))
BEGIN
    ALTER TABLE tbl_vehicle_master ADD vehicledriver2contact VARCHAR(30) NULL;
END;

IF NOT EXISTS (SELECT * FROM sys.columns WHERE name = 'TransitStatusDate' AND object_id = OBJECT_ID('tbl_vehicle_master'))
BEGIN
    ALTER TABLE tbl_vehicle_master ADD TransitStatusDate DATETIME NULL;
END;