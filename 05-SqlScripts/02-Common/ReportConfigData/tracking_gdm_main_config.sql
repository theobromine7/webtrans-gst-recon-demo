/*
    Webtrans migration: Bill Tracking report meta data configurations
    Version: Initial data insert
    Date: 05-Jun-2026
*/

DECLARE @sReportId VARCHAR(200) = 'tracking_gdm_main';
DECLARE @nReportRowId INT = 0;
DECLARE @sLogicalSqlId VARCHAR(200) = 'rpt_tracking_gdm_main';

DECLARE @nReportColumnsRowId INT = 0;
DECLARE @sReportUniqueColumn VARCHAR(200) = 'gdm_id';
DECLARE @sColumnDefinations VARCHAR(8000) = '';

/* Report Configuration */
IF NOT EXISTS
(
    SELECT 1
    FROM s_report_config
    WHERE LOWER(report_id) = LOWER(@sReportId)
)
BEGIN

    INSERT INTO s_report_config
    (
	    row_id,
        report_id,
        report_type,
        active,
        title,
        logical_sql_id,
        pageload_method_name,
        comments,
        create_date,
        modify_date
    )
    VALUES
     (
        NEXT VALUE FOR seq_report_config,
        @sReportId,
        0,
        1,
        'Tracking',
        @sLogicalSqlId,
        'getTrackingPageData',
        'inserted',
        GETDATE(),
        GETDATE()
    );

    PRINT CONCAT(@sReportId,' configuration data inserted successfully');

END
ELSE
BEGIN

    UPDATE s_report_config
       SET comments = 'updated',
           modify_date = GETDATE()
    WHERE LOWER(report_id) = LOWER(@sReportId);

    PRINT CONCAT(@sReportId,' configuration data updated successfully');

END;

SET @nReportRowId =
(
    SELECT row_id
    FROM s_report_config
    WHERE LOWER(report_id) = LOWER(@sReportId)
);

/* Column Definition */

SET @sColumnDefinations = '[   {     "headerName": "GDM No",     "field": "gdm_id",     "columnDrilldownSpec": {       "navigateType": "newtab",       "navigateTag": "GdmentryComponent",       "entityRowIdField": "row_id",       "entityDocIdField": "gdm_id"     }   },   {     "headerName": "GDM Status",     "field": "GdmStatus"   },   {     "headerName": "GDM State",     "field": "GdmState"   },   {     "headerName": "From Branch",     "field": "FromBranch"   },   {     "headerName": "To Branch",     "field": "ToBranch"   },   {     "headerName": "To City",     "field": "ToCity"   },   {     "headerName": "Vehicle No",     "field": "vehicle_no"   },   {     "headerName": "Driver Name",     "field": "driver_name"   },   {     "headerName": "Vehicle Contact No",     "field": "vehicle_contact_no"   },   {     "headerName": "Vehicle Type",     "field": "VehicleType"   },   {     "headerName": "Vehicle Nature",     "field": "VehicleNature"   },   {     "headerName": "Vehicle Vendor",     "field": "VehicleVendor"   },   {     "headerName": "Vehicle RTO No",     "field": "VehicleRtoNo"   },   {     "headerName": "Driver Master",     "field": "DriverMaster"   },   {     "headerName": "Is Driver Master",     "field": "is_driver_master"   },   {     "headerName": "GDM Weight",     "field": "gdm_weight"   },   {     "headerName": "User Weight",     "field": "user_weight"   },   {     "headerName": "Entry Date",     "field": "entry_date"   },   {     "headerName": "Reporting Date",     "field": "reporting_date"   },   {     "headerName": "Create Date",     "field": "create_date"   },   {     "headerName": "GDM Type",     "field": "GdmType"   },   {     "headerName": "VM Type",     "field": "VmType"   },   {     "headerName": "Created By Branch",     "field": "CreatedByBranch"   },   {     "headerName": "Created By User",     "field": "CreatedByUser"   },   {     "headerName": "Created For Account",     "field": "CreatedForAccount"   },   {     "headerName": "Created By Department",     "field": "CreatedByDept"   },   {     "headerName": "Loader",     "field": "Loader"   },   {     "headerName": "Supervisor",     "field": "Supervisor"   },   {     "headerName": "Driver Amount",     "field": "driver_amount"   },   {     "headerName": "Consolidate Eway Bills",     "field": "consolidateewaybills"   },   {     "headerName": "Note",     "field": "note"   },   {     "headerName": "Remarks",     "field": "remarks"   },   {     "headerName": "Disable Modify",     "field": "IsDisableModify"   } ]';


IF
(
    SELECT COUNT(*)
    FROM s_report_config rc,
         s_report_column_config rcc
    WHERE rcc.column_config2report = rc.row_id
    AND LOWER(rc.report_id) = LOWER(@sReportId)
    AND rcc.version = 0
) < 1
BEGIN

    INSERT INTO s_report_column_config
    (
	    row_id,
        column_config2report,
        version,
        active,
        column_definations,
        report_unique_column,
        comments,
        create_date,
        modify_date
    )
    VALUES
    (
    	NEXT VALUE FOR seq_report_column_config,
        @nReportRowId,
        0,
        1,
        @sColumnDefinations,
        @sReportUniqueColumn,
        'columns made as std version 0 not for specific client',
        GETDATE(),
        GETDATE()
    );

    PRINT 'inserted column definitions with version 0 successfully';

END
ELSE
BEGIN

    SET @nReportColumnsRowId =
    (
        SELECT rcc.row_id
        FROM s_report_config rc,
             s_report_column_config rcc
        WHERE rcc.column_config2report = rc.row_id
        AND LOWER(rc.report_id) = LOWER(@sReportId)
        AND rcc.version = 0
    );

    UPDATE s_report_column_config
       SET column_definations = @sColumnDefinations,
           report_unique_column = @sReportUniqueColumn,
           modify_date = GETDATE(),
           comments = CONCAT(ISNULL(comments,''),' updated')
    WHERE row_id = @nReportColumnsRowId;

    PRINT 'updated column definitions with version 0 successfully';

END;

GO