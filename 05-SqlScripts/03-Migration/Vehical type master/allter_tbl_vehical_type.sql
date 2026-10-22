
alter table TBL_VEHICLE_TYPE add Model varchar (200);
alter table TBL_VEHICLE_TYPE add  Make  varchar (200);
alter table TBL_VEHICLE_TYPE add  no_tyre_in_front int;
alter table TBL_VEHICLE_TYPE add no_tyre_in_rear int;
alter table TBL_VEHICLE_TYPE add  no_tyre_in_centre int;

EXEC lgt_sp_AddColumnIfNotExists 'TBL_VEHICLE_TYPE','createdBy','int',1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_VEHICLE_TYPE','updatedBy','int',1;



EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_VEHICLE_TYPE', @ColumnName = 'created_date', @DataType   = 'datetime', @IsNullable = 1;


EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_VEHICLE_TYPE', @ColumnName = 'updated_date', @DataType   = 'datetime', @IsNullable = 1;




IF NOT EXISTS ( SELECT 1 FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = 'TBL_VEHICLE_TYPE'
AND COLUMN_NAME = 'year'
)
BEGIN
    ALTER TABLE TBL_VEHICLE_TYPE
    ADD year varchar (200);
END


select * from TBL_VEHICLE_TYPE
