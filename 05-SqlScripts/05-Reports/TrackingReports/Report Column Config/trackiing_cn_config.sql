/*
    Webtrans migration: Bill Tracking report meta data configurations
    Version: Initial data insert
    Date: 05-Jun-2026
*/

DECLARE @sReportId VARCHAR(200) = 'tracking_cn';
DECLARE @nReportRowId INT = 0;
DECLARE @sLogicalSqlId VARCHAR(200) = 'rpt_cn_tracking';

DECLARE @nReportColumnsRowId INT = 0;
DECLARE @sReportUniqueColumn VARCHAR(200) = 'lr_no';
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

/* Disable old versions */

UPDATE s_report_column_config
SET
active=0,
modify_date=GETDATE()
WHERE column_config2report=@nReportRowId;



/*====================================================
 VERSION 0 CONFIGURATION
====================================================*/


/* Column Definition */

SET @sColumnDefinations = '[   

{ 
"headerName": "LR No", 
"field": "lr_no", "columnDrilldownSpec":{
"navigateType": "newtab", 
"navigateTag": "ConsignmentEntryComponent",
"entityRowIdField": "lr_row_id", 
"entityDocIdField": "lr_no" 
}
},
{ "headerName": "Consignor", "field": "consignor" }, 
{ "headerName": "Consignee", "field": "consignee" }, 
 
{ "headerName": "Consignor Mobile No", "field": "consignor_mobile_no" },
{ "headerName": "Consignee Mobile No", "field": "consignee_mobile_no" }, 

{ "headerName": "Pay Type", "field": "pay_type" },
{ "headerName": "Current Branch", "field": "current_branch" }, 
{ "headerName": "Booking Branch", "field": "booking_branch" },
{ "headerName": "To Branch", "field": "to_branch" },
{ "headerName": "Qty", "field": "qty" }, 
{ "headerName": "Destination Branch", "field": "to_branch" },

{ "headerName": "LR Date", "field": "lr_date" }, 
{ "headerName": "Updated Status", "field": "updated_status" }, 

{ "headerName": "Billing Party", "field": "billing_party" },  
{ "headerName": "Del Date", "field": "del_date" },  
{ "headerName": "Reference No", "field": "reference_no" }, 
{ "headerName": "Eway Bill No", "field": "eway_bill_no" },   

   
{ "headerName": "City", "field": "city" }, 
{ "headerName": "Delivery At", "field": "delivery_at" },  
{ "headerName": "Delivery Type", "field": "del_type" }, 
{ "headerName": "Invno", "field": "invno" },   

{ "headerName": "Weight", "field": "weight" },   

{ "headerName": "Booking Amount", "field": "booking_amount" }, 
{ "headerName": "Destination", "field": "to_branch" }, 

{ "headerName": "User Name", "field": "user_name" }, 
{ "headerName": "Is Pod Created", "field": "is_pod_created" },
{ "headerName": "Collection Status", "field": "CollectionStatus" },
{ "headerName": "Delivery Mark", "field": "delivery_mark" },  
{ "headerName": "POD Status", "field": "pod_status" },
{ "headerName": "Is Pod Upload", "field": "is_pod_upload" }, 
{ "headerName": "Pod Upload Date", "field": "pod_upload_date" },
{ "headerName": "Entry Date", "field": "entry_date" } ]';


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
       CASE WHEN @ActiveVersion=0 THEN 1 ELSE 0 END,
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
       SET 
	   active=CASE WHEN @ActiveVersion=0 THEN 1 ELSE 0 END,
	   column_definations = @sColumnDefinations,
           report_unique_column = @sReportUniqueColumn,
           modify_date = GETDATE(),
           comments = CONCAT(ISNULL(comments,''),' updated')
    WHERE row_id = @nReportColumnsRowId;

    PRINT 'updated column definitions with version 0 successfully';

END;

/*====================================================
 VERSION 1 CONFIGURATION
====================================================*/


/* Column Definition */

SET @sColumnDefinations = '[   

{ 
 "headerName": "LR No", 
  "field": "lr_no", 
"columnDrilldownSpec": {
"navigateType": "newtab",
"navigateTag": "JwfLrEntry_BD",
"entityRowIdField": "lr_row_id", 
"entityDocIdField": "lr_no" 
 }
},

{ "headerName": "Is Pod Created", "field": "is_pod_created" },
{ "headerName": "Collection Status", "field": "CollectionStatus" },
{ "headerName": "LR Date", "field": "lr_date" }, 
{ "headerName": "Updated Status", "field": "updated_status" },  
{ "headerName": "Delivery Mark", "field": "delivery_mark" },  
{ "headerName": "POD Status", "field": "pod_status" },  
{ "headerName": "Is Pod Upload", "field": "is_pod_upload" }, 
{ "headerName": "Pod Upload Date", "field": "pod_upload_date" },
{ "headerName": "Del Date", "field": "del_date" },  
{ "headerName": "Reference No", "field": "reference_no" }, 
{ "headerName": "Eway Bill No", "field": "eway_bill_no" },   
{ "headerName": "Consignor", "field": "consignor" }, 
{ "headerName": "Consignee", "field": "consignee" },  
{ "headerName": "Consignor Mobile No", "field": "consignor_mobile_no" },
{ "headerName": "Consignee Mobile No", "field": "consignee_mobile_no" }, 
{ "headerName": "Billing Party", "field": "billing_party" },  
{ "headerName": "Booking Branch", "field": "booking_branch" },
{ "headerName": "Current Branch", "field": "current_branch" }, 
{ "headerName": "Destination Branch", "field": "to_branch" },   
{ "headerName": "City", "field": "city" }, 
{ "headerName": "Delivery At", "field": "delivery_at" },  
{ "headerName": "Delivery Type", "field": "del_type" }, 
{ "headerName": "Invno", "field": "invno" },   
{ "headerName": "Qty", "field": "qty" }, 
{ "headerName": "Weight", "field": "weight" },   
{ "headerName": "Pay Type", "field": "pay_type" },
{ "headerName": "Booking Amount", "field": "booking_amount" }, 
{ "headerName": "Destination", "field": "to_branch" }, 
{ "headerName": "To Branch", "field": "to_branch" }, 
{ "headerName": "User Name", "field": "user_name" }, 
{ "headerName": "Entry Date", "field": "entry_date" } ]';




IF NOT EXISTS
(
SELECT 1
FROM s_report_column_config
WHERE column_config2report=@nReportRowId
AND version=1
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
CASE WHEN @ActiveVersion=1 THEN 1 ELSE 0 END,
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
SELECT row_id
FROM s_report_column_config
WHERE column_config2report=@nReportRowId
AND version=1
)



UPDATE s_report_column_config

SET
active=CASE WHEN @ActiveVersion=1 THEN 1 ELSE 0 END,
column_definations=@sColumnDefinations,
report_unique_column=@sReportUniqueColumn,
modify_date=GETDATE(),
comments=CONCAT(ISNULL(comments,''),' updated')

WHERE row_id=@nReportColumnsRowId


PRINT 'Version 1 updated'


END;

GO

GO