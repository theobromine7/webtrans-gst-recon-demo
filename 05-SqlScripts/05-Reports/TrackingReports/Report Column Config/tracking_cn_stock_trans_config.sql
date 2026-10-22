/*
    Webtrans migration: Stock Transfer Tracking report meta data configurations
    Version: Initial data insert
    Date: 05-Jun-2026
*/

DECLARE @sReportId VARCHAR(200) = 'tracking_stock_transfer';
DECLARE @nReportRowId INT = 0;
DECLARE @sLogicalSqlId VARCHAR(200) = 'rpt_stock_transfer_tracking';

DECLARE @nReportColumnsRowId INT = 0;
DECLARE @sReportUniqueColumn VARCHAR(200) = 'transferno';
DECLARE @sColumnDefinations VARCHAR(8000) = '';

DECLARE @ActiveVersion INT = 0;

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
        'Stock Transfer Tracking',
        @sLogicalSqlId,
        'getTrackingPageData',
        'inserted',
        GETDATE(),
        GETDATE()
    );

    PRINT CONCAT(@sReportId, ' configuration data inserted successfully');

END
ELSE
BEGIN

    UPDATE s_report_config
       SET comments = 'updated',
           modify_date = GETDATE()
    WHERE LOWER(report_id) = LOWER(@sReportId);

    PRINT CONCAT(@sReportId, ' configuration data updated successfully');

END;

SET @nReportRowId =
(
    SELECT row_id
    FROM s_report_config
    WHERE LOWER(report_id) = LOWER(@sReportId)
);

/* Disable old versions */
UPDATE s_report_column_config
SET
    active = 0,
    modify_date = GETDATE()
WHERE column_config2report = @nReportRowId;


/*====================================================
 VERSION 0 CONFIGURATION
====================================================*/

/* Column Definition */
SET @sColumnDefinations = '[   
{ 
  "headerName": "Transfer No", 
  "field": "transferno", 
  "columnDrilldownSpec": {
    "navigateType": "newtab", 
    "navigateTag": "StocktransferentryComponent",
    "entityRowIdField": "row_id", 
    "entityDocIdField": "transferno" 
  }
},
{ "headerName": "Transfer Date", "field": "transdate" }, 
{ "headerName": "Park Date", "field": "park_date" }, 
{ "headerName": "From Branch", "field": "from_branch" }, 
{ "headerName": "To Branch", "field": "to_branch" }, 
{ "headerName": "Vehicle No", "field": "vehicle_no" }, 
{ "headerName": "LR No", "field": "LrNo" }, 
{ "headerName": "Created By", "field": "created_user" }
]';

IF (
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
        CASE WHEN @ActiveVersion = 0 THEN 1 ELSE 0 END,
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
       SET active = CASE WHEN @ActiveVersion = 0 THEN 1 ELSE 0 END,
           column_definations = @sColumnDefinations,
           report_unique_column = @sReportUniqueColumn,
           modify_date = GETDATE(),
           comments = CONCAT(ISNULL(comments, ''), ' updated')
    WHERE row_id = @nReportColumnsRowId;

    PRINT 'updated column definitions with version 0 successfully';

END;


/*====================================================
 VERSION 1 CONFIGURATION
====================================================*/

/* Column Definition */
SET @sColumnDefinations = '[   
{ 
  "headerName": "Transfer No", 
  "field": "transferno", 
  "columnDrilldownSpec": {
    "navigateType": "newtab", 
    "navigateTag": "StockTransferEntryComponent",
    "entityRowIdField": "row_id", 
    "entityDocIdField": "transferno" 
  }
},
{ "headerName": "Transfer Date", "field": "transdate" }, 
{ "headerName": "Park Date", "field": "park_date" }, 
{ "headerName": "LR No", "field": "LrNo" }, 
{ "headerName": "From Branch", "field": "from_branch" }, 
{ "headerName": "To Branch", "field": "to_branch" }, 
{ "headerName": "Vehicle No", "field": "vehicle_no" }, 
{ "headerName": "User Name", "field": "created_name" }
]';

IF NOT EXISTS
(
    SELECT 1
    FROM s_report_column_config
    WHERE column_config2report = @nReportRowId
    AND version = 1
)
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
    );

    PRINT 'Version 1 inserted';

END
ELSE
BEGIN

    SET @nReportColumnsRowId =
    (
        SELECT row_id
        FROM s_report_column_config
        WHERE column_config2report = @nReportRowId
        AND version = 1
    );

    UPDATE s_report_column_config
    SET active = CASE WHEN @ActiveVersion = 1 THEN 1 ELSE 0 END,
        column_definations = @sColumnDefinations,
        report_unique_column = @sReportUniqueColumn,
        modify_date = GETDATE(),
        comments = CONCAT(ISNULL(comments, ''), ' updated')
    WHERE row_id = @nReportColumnsRowId;

    PRINT 'Version 1 updated';

END;
GO