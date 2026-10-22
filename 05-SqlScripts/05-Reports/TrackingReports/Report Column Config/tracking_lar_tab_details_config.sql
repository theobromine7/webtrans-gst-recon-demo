/*
    Webtrans migration: Bill Tracking report meta data configurations
    Version: Initial data insert
    Date: 05-Jun-2026
*/

DECLARE @sReportId VARCHAR(200) = 'tracking_lar_tab_details';
DECLARE @nReportRowId INT = 0;
DECLARE @sLogicalSqlId VARCHAR(200) = 'rpt_tracking_lar_tab_details';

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

SET @sColumnDefinations = '[   {     "headerName": "GDM No",     "field": "gdm_id",     "columnDrilldownSpec": {       "navigateType": "newtab",       "navigateTag": "GdmentryComponent",       "entityRowIdField": "gdm_row_id",       "entityDocIdField": "gdm_id"     }   },   {     "headerName": "LR No",     "field": "lr_no",     "columnDrilldownSpec": {       "navigateType": "newtab",       "navigateTag": "ConsignmentEntryComponent",       "entityRowIdField": "lar_det_lr_row_id",       "entityDocIdField": "lr_no"     }   },   {     "headerName": "Item Status",     "field": "lar_item_status"   },   {     "headerName": "Delivery Type",     "field": "lar_delivery_type"   },   {     "headerName": "Consignee",     "field": "LrConsinee"   },   {     "headerName": "Consignee Route",     "field": "LrConsinee_Route"   },   {     "headerName": "Invoice No",     "field": "InvoiceNo"   },   {     "headerName": "Item",     "field": "Item"   },   {     "headerName": "Package Type",     "field": "PackageType"   },   {     "headerName": "Dispatch Qty",     "field": "qty_disp"   },   {     "headerName": "Good Qty Received",     "field": "good_qty_rec"   },   {     "headerName": "Bad Qty Received",     "field": "bad_qty_rec"   },   {     "headerName": "Short Qty",     "field": "ShortQuantity"   },   {     "headerName": "Delivered",     "field": "isdeliverd"   },   {     "headerName": "Image Upload",     "field": "IsImageUpload"   },   {     "headerName": "POD Upload",     "field": "IsPodUpload"   },   {     "headerName": "Remark",     "field": "remark"   },   {     "headerName": "Upload Path",     "field": "upload_path"   } ]';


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