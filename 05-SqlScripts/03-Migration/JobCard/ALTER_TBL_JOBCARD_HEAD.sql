/* =========================================================
   ADD COLUMN parkslot_to2app_elm IN TBL_JOBCARD_HEAD
   ========================================================= */

IF NOT EXISTS (
    SELECT 1 
    FROM sys.columns 
    WHERE Name = 'parkslot_to2app_elm'
      AND Object_ID = Object_ID('TBL_JOBCARD_HEAD')
)
BEGIN
    ALTER TABLE TBL_JOBCARD_HEAD
    ADD parkslot_to2app_elm BIGINT NULL;

    PRINT 'Column parkslot_to2app_elm added successfully in TBL_JOBCARD_HEAD';
END
ELSE
BEGIN
    PRINT 'Column parkslot_to2app_elm already exists in TBL_JOBCARD_HEAD';
END


/* =========================================================
   ADD COLUMN next_service_due IN TBL_JOBCARD_HEAD
   ========================================================= */

IF NOT EXISTS (
    SELECT 1 
    FROM sys.columns 
    WHERE Name = 'next_service_due'
      AND Object_ID = Object_ID('TBL_JOBCARD_HEAD')
)
BEGIN
    ALTER TABLE TBL_JOBCARD_HEAD
    ADD next_service_due INT NULL;

    PRINT 'Column next_service_due added successfully in TBL_JOBCARD_HEAD';
END
ELSE
BEGIN
    PRINT 'Column next_service_due already exists in TBL_JOBCARD_HEAD';
END

IF NOT EXISTS (
    SELECT 1 
    FROM sys.columns 
    WHERE Name = 'next_service_datetime'
      AND Object_ID = Object_ID('TBL_JOBCARD_HEAD')
)
BEGIN
    ALTER TABLE TBL_JOBCARD_HEAD
    ADD next_service_datetime DATETIME NULL;

    PRINT 'Column next_service_datetime added successfully in TBL_JOBCARD_HEAD';
END
ELSE
BEGIN
    PRINT 'Column next_service_datetime already exists in TBL_JOBCARD_HEAD';
END

/* =========================================================
   ADD COLUMN next_service_due IN TBL_VEHICLE_MASTER
   ========================================================= */

IF NOT EXISTS (
    SELECT 1 
    FROM sys.columns 
    WHERE Name = 'next_service_due'
      AND Object_ID = Object_ID('TBL_VEHICLE_MASTER')
)
BEGIN
    ALTER TABLE TBL_VEHICLE_MASTER
    ADD next_service_due INT NULL;

    PRINT 'Column next_service_due added successfully in TBL_VEHICLE_MASTER';
END
ELSE
BEGIN
    PRINT 'Column next_service_due already exists in TBL_VEHICLE_MASTER';
END

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_REQUISITION_DETAILS'
	and   lower(a.name) = 'attachment_id'
)
begin
	alter table TBL_REQUISITION_DETAILS add attachment_id varchar(300) null;
	print 'new column attachment_id added in table TBL_REQUISITION_DETAILS';
end else
	print 'new column attachment_id already exists in table TBL_REQUISITION_DETAILS';

GO



EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_JOBCARD_HEAD', @ColumnName = 'sro_charges', @DataType   = 'float', @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_JobCard_details', @ColumnName = 'mechanic', @DataType = 'varchar(max)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName = 'tbl_requisition_head', @ColumnName = 'req2jobcardinv', @DataType = 'int', @IsNullable = 1;