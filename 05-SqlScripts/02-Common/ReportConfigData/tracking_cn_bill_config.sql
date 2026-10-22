/*
    Webtrans migration: Bill Tracking report meta data configurations
    Version: Initial data insert
    Date: 05-Jun-2026
*/

DECLARE @sReportId VARCHAR(200) = 'tracking_bill';
DECLARE @nReportRowId INT = 0;
DECLARE @sLogicalSqlId VARCHAR(200) = 'rpt_cn_bill_tracking';

DECLARE @nReportColumnsRowId INT = 0;
DECLARE @sReportUniqueColumn VARCHAR(200) = 'lhs_no';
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

SET @sColumnDefinations = '[{ "headerName": "Bill No", "field": "billno","columnDrilldownSpec": {"navigateType": "newtab","navigateTag": "CreditInvoiceEntryComponent",        "entityRowIdField": "bill_row_id","entityDocIdField": "billno"}},  
{ "headerName": "Lr No", "field": "lrno","columnDrilldownSpec": {"navigateType": "newtab","navigateTag": "ConsignmentEntryComponent",        "entityRowIdField": "lr_row_id","entityDocIdField": "lrno"}},   { "headerName": "Bill Date", "field": "billdate" },      { "headerName": "Billing Party", "field": "billing_party" },      { "headerName": "Bill Amount", "field": "billamount" },  { "headerName": "Received Amount", "field": "recvdamt" },      { "headerName": "Reference No", "field": "reference_no" },      { "headerName": "Billing Branch", "field": "billing_branch" },      { "headerName": "User Id", "field": "userid" },      { "headerName": "Bill Type", "field": "bil_type" },      { "headerName": "Description", "field": "description" }]';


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