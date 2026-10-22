/*
    Webtrans migration: LHS Tracking report meta data configurations
    Version: Initial data insert
    Date: 05-Jun-2026
*/

DECLARE @sReportId VARCHAR(200) = 'tracking_lhs_main';
DECLARE @nReportRowId INT = 0;

DECLARE @sLogicalSqlId VARCHAR(200) = 'rpt_tracking_lhs_main';
DECLARE @nReportColumnsRowId INT = 0;
DECLARE @sReportUniqueColumn VARCHAR(200) = 'lhs_no';
DECLARE @sColumnDefinations VARCHAR(MAX) = '';

DECLARE @ActiveVersion INT = 1;


/*====================================================
 Report Configuration
====================================================*/

IF NOT EXISTS
(
    SELECT 1
    FROM s_report_config
    WHERE LOWER(report_id)=LOWER(@sReportId)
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
)

PRINT 'Report configuration inserted';

END

ELSE

BEGIN

UPDATE s_report_config
SET 
comments='updated',
modify_date=GETDATE()
WHERE LOWER(report_id)=LOWER(@sReportId)

PRINT 'Report configuration updated';

END



SET @nReportRowId =
(
SELECT row_id
FROM s_report_config
WHERE LOWER(report_id)=LOWER(@sReportId)
);


-- make all versions inactive

UPDATE s_report_column_config
SET 
active = 0,
modify_date = GETDATE()
WHERE column_config2report = @nReportRowId;


/*====================================================
 VERSION 0 COLUMN CONFIG
====================================================*/


SET @sColumnDefinations =
'
[
 {
  "headerName":"Lhs No",
  "field":"lhs_no",
  "columnDrilldownSpec":{
     "navigateType":"newtab",
     "navigateTag":"LhsentryComponent",
     "entityRowIdField":"lhs_row_id",
     "entityDocIdField":"lhs_no"
  }
 },

 {
  "headerName":"Lhs Status",
  "field":"lhs_status"
 },

 {
  "headerName":"Lhs Date",
  "field":"lhs_date"
 },

 {
  "headerName":"Vehicle No",
  "field":"vehicle_rto_no"
 },

 {
  "headerName":"Vehicle Type",
  "field":"vehicle_type"
 },

 {
  "headerName":"Vendor Name",
  "field":"vendor_name"
 },

 {
  "headerName":"Driver Name",
  "field":"driver_master_name"
 },

 {
  "headerName":"Driver Contact No",
  "field":"driver_contact_no"
 },

 {
  "headerName":"From City",
  "field":"from_city"
 },

 {
  "headerName":"Destination City",
  "field":"destination_city"
 },

 {
  "headerName":"Original Branch",
  "field":"original_branch"
 },

 {
  "headerName":"Current Branch",
  "field":"current_branch"
 },

 {
  "headerName":"Final Branch",
  "field":"final_branch"
 },

 {
  "headerName":"Lhs Weight",
  "field":"lhs_weight"
 },

 {
  "headerName":"Remaining Distance",
  "field":"remaining_distance"
 },

 {
  "headerName":"Earliest ETA",
  "field":"earliest_eta"
 },

 {
  "headerName":"Latest ETA",
  "field":"latest_eta"
 },

 {
  "headerName":"Tracking Source",
  "field":"tracking_source"
 },

 {
  "headerName":"Eway Bill No",
  "field":"eway_bill_no"
 },

 {
  "headerName":"Remarks",
  "field":"remarks"
 },

 {
  "headerName":"Std Freight",
  "field":"std_freight"
 },

 {
  "headerName":"Diesel",
  "field":"diesel"
 },

 {
  "headerName":"Entry Date",
  "field":"entry_date"
 }

]
';



IF
(
SELECT COUNT(*)
FROM s_report_config rc
INNER JOIN s_report_column_config rcc
ON rcc.column_config2report=rc.row_id
WHERE LOWER(rc.report_id)=LOWER(@sReportId)
AND rcc.version=0
)<1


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
 CASE WHEN @ActiveVersion = 0 THEN 1 ELSE 0 END,
 @sColumnDefinations,
 @sReportUniqueColumn,
 'standard version 0',
 GETDATE(),
 GETDATE()
)


END

ELSE

BEGIN


SET @nReportColumnsRowId =
(
SELECT rcc.row_id
FROM s_report_config rc
INNER JOIN s_report_column_config rcc
ON rcc.column_config2report=rc.row_id
WHERE LOWER(rc.report_id)=LOWER(@sReportId)
AND rcc.version=0
)


UPDATE s_report_column_config

SET
active = CASE WHEN @ActiveVersion = 0 THEN 1 ELSE 0 END,
column_definations=@sColumnDefinations,
report_unique_column=@sReportUniqueColumn,
modify_date=GETDATE(),
comments=CONCAT(ISNULL(comments,''),' updated')

WHERE row_id=@nReportColumnsRowId


END





/*====================================================
 VERSION 1 COLUMN CONFIG
====================================================*/


SET @sColumnDefinations =
'
[
  {
  "headerName":"Lhs No",
  "field":"lhs_no",
  "columnDrilldownSpec":{
     "navigateType":"newtab",
     "navigateTag":"FtllhsentryComponent",
     "entityRowIdField":"lhs_row_id",
     "entityDocIdField":"lhs_no"
  }
 },
 {
  "headerName":"Lhs Status",
  "field":"lhs_status"
 },
 {
  "headerName":"Vehicle No",
  "field":"vehicle_rto_no"
 },
 {
  "headerName":"Vendor Name",
  "field":"vendor_name"
 },

 {
  "headerName":"Vehicle Type",
  "field":"vehicle_type"
 },
 {
  "headerName":"Driver Contact",
  "field":"driver_contact_no"
 },
 {
  "headerName":"From City",
  "field":"from_city"
 },
 {
  "headerName":"Destination City",
  "field":"destination_city"
 },
 {
  "headerName":"Current Branch",
  "field":"current_branch"
 },
 {
  "headerName":"GPS Latitude",
  "field":"gps_latitude"
 },
 {
  "headerName":"GPS Longitude",
  "field":"gps_longitude"
 },
 {
  "headerName":"First Location",
  "field":"first_location"
 },
 {
  "headerName":"Last Location",
  "field":"last_location"
 },
 {
  "headerName":"Remaining KM",
  "field":"remaining_distance"
 },
 {
  "headerName":"Tracking Source",
  "field":"tracking_source"
 },
 {
  "headerName":"Demand Amount",
  "field":"demand_amount"
 },
 {
  "headerName":"Approved Amount",
  "field":"demand_approved_amount"
 },
 {
  "headerName":"Demand Status",
  "field":"demand_status"
 },
 {
  "headerName":"Created User",
  "field":"created_by_user"
 },
 {
  "headerName":"Created Department",
  "field":"created_by_department"
 },
 {
  "headerName":"Entry Date",
  "field":"entry_date"
 }
]
';



IF
(
SELECT COUNT(*)
FROM s_report_config rc
INNER JOIN s_report_column_config rcc
ON rcc.column_config2report=rc.row_id
WHERE LOWER(rc.report_id)=LOWER(@sReportId)
AND rcc.version=1
)<1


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
 1,
 CASE WHEN @ActiveVersion = 1 THEN 1 ELSE 0 END,
 @sColumnDefinations,
 @sReportUniqueColumn,
 'client specific version 1',
 GETDATE(),
 GETDATE()
)


PRINT 'Version 1 inserted'


END


ELSE

BEGIN


SET @nReportColumnsRowId =
(
SELECT rcc.row_id
FROM s_report_config rc
INNER JOIN s_report_column_config rcc
ON rcc.column_config2report=rc.row_id
WHERE LOWER(rc.report_id)=LOWER(@sReportId)
AND rcc.version=1
)



UPDATE s_report_column_config

SET
active = CASE WHEN @ActiveVersion = 1 THEN 1 ELSE 0 END,
column_definations=@sColumnDefinations,
report_unique_column=@sReportUniqueColumn,
modify_date=GETDATE(),
comments=CONCAT(ISNULL(comments,''),' updated')

WHERE row_id=@nReportColumnsRowId



PRINT 'Version 1 updated'

END


GO