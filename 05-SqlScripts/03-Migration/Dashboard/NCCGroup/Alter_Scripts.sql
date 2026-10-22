--ALTER TABLE TBL_VEHICLE_MASTER
--ADD veh_status2app_list_elm INT;

ALTER TABLE TBL_VEHICLE_MASTER
ADD row_id2lhs_Head INT;

ALTER TABLE TBL_VEHICLE_MASTER
ADD row_id2drs_Head INT;

ALTER TABLE TBL_VEHICLE_MASTER
ADD UnderMaintainance INT;

ALTER TABLE TBL_VEHICLE_MASTER
ADD gps_longitude varchar(100);

ALTER TABLE TBL_VEHICLE_MASTER
ADD gps_latitude varchar(100);

ALTER TABLE tbl_bus_cust
ADD latitude varchar(40);

ALTER TABLE tbl_bus_cust
ADD longitude varchar(40);

ALTER TABLE tbl_vehicle_master
ADD 
    gps_location VARCHAR(max) NULL,
    gps_datetime DATETIME2 NULL,
    location_source VARCHAR(200) NULL,
    Tracking_Source VARCHAR(200) NULL;
GO
--  select row_id2lhs_Head,* from tbl_vehicle_master
-- select top 1 * from tbl_app_list where list_ref='VEHICLE_STATUS'
-- row_id	name	list_ref	createdate	updatedate
--268435539	VEHICLE_STATUS	VEHICLE_STATUS	NULL	NULL
-- select top 1 * from TBL_APP_LIST_ELM 
--row_id	name	pos	elm_ref	is_default	active	list_elm2app_list	statname	createdate	updatedate
--8435620	Consignor	4	Consignor	0	1	268435499	NULL	NULL	NULL
-- Applist for tbl_app_list  VEHICLE_STATUS
IF NOT EXISTS (SELECT 1 FROM tbl_app_list WHERE name = 'VEHICLE_STATUS')
BEGIN
    INSERT INTO tbl_app_list (row_id, name, list_ref, createdate, updatedate)
    SELECT ISNULL(MAX(row_id), 0) + 1, 'VEHICLE_STATUS', 'VEHICLE_STATUS', NULL, NULL
    FROM tbl_app_list;
END

-- Insert first 3 Vehicle Status
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'VEH_IN_TRANSIT_DSBOARD')
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active,
         list_elm2app_list, statname, createdate, updatedate)
    SELECT ISNULL(MAX(row_id),0)+1, 'Veh In Transit', 1,
           'VEH_IN_TRANSIT_DSBOARD', 1, 1,
           (SELECT row_id FROM tbl_app_list WHERE name='VEHICLE_STATUS'),
           NULL, NULL, NULL
    FROM TBL_APP_LIST_ELM;
END

IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'VEHICLE_DASHBOARD_PARKED')
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active,
         list_elm2app_list, statname, createdate, updatedate)
    SELECT ISNULL(MAX(row_id),0)+1, 'Unloading Pending', 0,
           'VEHICLE_DASHBOARD_PARKED', 1, 1,
           (SELECT row_id FROM tbl_app_list WHERE name='VEHICLE_STATUS'),
           NULL, NULL, NULL
    FROM TBL_APP_LIST_ELM;
END

IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'ReadyForLoading')
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active,
         list_elm2app_list, statname, createdate, updatedate)
    SELECT ISNULL(MAX(row_id),0)+1, 'Ready For Loading', 0,
           'ReadyForLoading', 1, 1,
           (SELECT row_id FROM tbl_app_list WHERE name='VEHICLE_STATUS'),
           NULL, NULL, NULL
    FROM TBL_APP_LIST_ELM;
END


-- Insert remaining 2 Vehicle Status
IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'PARKED')
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active,
         list_elm2app_list, statname, createdate, updatedate)
    SELECT ISNULL(MAX(row_id),0)+1, 'PARKED', 0,
           'PARKED', 1, 1,
           (SELECT row_id FROM tbl_app_list WHERE name='VEHICLE_STATUS'),
           NULL, NULL, NULL
    FROM TBL_APP_LIST_ELM;
END

IF NOT EXISTS (SELECT 1 FROM TBL_APP_LIST_ELM WHERE elm_ref = 'REPAIRE')
BEGIN
    INSERT INTO TBL_APP_LIST_ELM
        (row_id, name, pos, elm_ref, is_default, active,
         list_elm2app_list, statname, createdate, updatedate)
    SELECT ISNULL(MAX(row_id),0)+1, 'REPAIRE', 0,
           'REPAIRE', 1, 1,
           (SELECT row_id FROM tbl_app_list WHERE name='VEHICLE_STATUS'),
           NULL, NULL, NULL
    FROM TBL_APP_LIST_ELM;
END
--select * from s_legacy_session_data
-- select * from TBL_APP_LIST_ELM
--select Last_Location,Last_Location_Date,* from tbl_lhs_head 
--UPDATE TBL_APP_LIST_ELM
--SET pos = 1, is_default = 1
--WHERE row_id = 805308413;

--UPDATE TBL_APP_LIST_ELM
--SET pos = 2, is_default = 0
--WHERE row_id = 805308414;

--UPDATE TBL_APP_LIST_ELM
--SET pos = 3, is_default = 0
--WHERE row_id = 805308415;

--UPDATE TBL_APP_LIST_ELM
--SET pos = 4, is_default = 0
--WHERE row_id = 805308417;

--UPDATE TBL_APP_LIST_ELM
--SET pos = 5, is_default = 0
--WHERE row_id = 805308416;