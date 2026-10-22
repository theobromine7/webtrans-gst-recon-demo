
alter table TBL_VEHICLE_TYPE add Model varchar (200);
alter table TBL_VEHICLE_TYPE add  Make  varchar (200);
alter table TBL_VEHICLE_TYPE add  no_tyre_in_front int;
alter table TBL_VEHICLE_TYPE add no_tyre_in_rear int;
alter table TBL_VEHICLE_TYPE add  no_tyre_in_centre int;




IF NOT EXISTS ( SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'TBL_VEHICLE_TYPE'
AND COLUMN_NAME = 'year'
)
BEGIN
    ALTER TABLE TBL_VEHICLE_TYPE
    ADD year varchar (200);
END



