/*
    Webtrans migration: Bill Tracking report meta data configurations
    Version: Initial data insert
    Date: 05-Jun-2026
*/

DECLARE @sReportId VARCHAR(200) = 'tracking_lar_main';
DECLARE @nReportRowId INT = 0;
DECLARE @sLogicalSqlId VARCHAR(200) = 'rpt_tracking_lar_main';

DECLARE @nReportColumnsRowId INT = 0;
DECLARE @sReportUniqueColumn VARCHAR(200) = 'lar_numer';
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

SET @sColumnDefinations = '[   {     "headerName": "LAR No",     "field": "lar_numer",     "columnDrilldownSpec": {       "navigateType": "newtab",       "navigateTag": "LAREntryComponent",       "entityRowIdField": "row_id",       "entityDocIdField": "lar_numer"     }   },   {     "headerName": "GDM No",     "field": "gdm_id",     "columnDrilldownSpec": {       "navigateType": "newtab",       "navigateTag": "GdmentryComponent",       "entityRowIdField": "gdm_row_id",       "entityDocIdField": "gdm_id"     }   },   {     "headerName": "LAR Status",     "field": "lar_status"   },   {     "headerName": "Create Date",     "field": "create_dt"   },   {     "headerName": "ETA",     "field": "gdm_eta"   },   {     "headerName": "Unload Date",     "field": "unloaddate"   },   {     "headerName": "Transit Days",     "field": "transit_days"   },   {     "headerName": "Planned Transit Days",     "field": "PlannedTransitDays"   },   {     "headerName": "Transit Delay",     "field": "TransitDelay"   },   {     "headerName": "Unloading Complete",     "field": "UnloadingComplete"   },   {     "headerName": "Created Branch",     "field": "lar_created_branch"   },   {     "headerName": "Unloaded Branch",     "field": "lar_unloaded_branch"   },   {     "headerName": "Godown Branch",     "field": "lar_godown_branch"   },   {     "headerName": "Created Account",     "field": "lar_created_account"   },   {     "headerName": "Created Department",     "field": "lar_created_dept"   },   {     "headerName": "Created User",     "field": "lar_created_user"   },   {     "headerName": "Supervisor",     "field": "supervisor"   },   {     "headerName": "Unloader",     "field": "lar_unloader"   },   {     "headerName": "LR With Error",     "field": "lr_with_error"   },   {     "headerName": "Penalty Amount",     "field": "PenalityAmt"   },   {     "headerName": "Remarks",     "field": "remarks"   } ]';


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