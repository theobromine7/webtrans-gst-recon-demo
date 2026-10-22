/*
    Webtrans migration: LHS Tracking report meta data configurations
    Version: Initial data insert
    Date: 05-Jun-2026
*/

DECLARE @sReportId VARCHAR(200) = 'tracking_lhs_lar_details';
DECLARE @nReportRowId INT = 0;

DECLARE @sLogicalSqlId VARCHAR(200) = 'rpt_tracking_lhs_lar_details';
DECLARE @nReportColumnsRowId INT = 0;
DECLARE @sReportUniqueColumn VARCHAR(200) = 'lr_no';
DECLARE @sColumnDefinations VARCHAR(MAX) = '';

DECLARE @ActiveVersion INT = 0;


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
"headerName":"LAR No",
"field":"lar_numer",
"columnDrilldownSpec":
{
"navigateType":"newtab",
"navigateTag":"LAREntryComponent",
"entityRowIdField":"lar_head_row_id",
"entityDocIdField":"lar_numer"
}
},

{
"headerName":"LHS No",
"field":"lhs_no",
"columnDrilldownSpec":
{
"navigateType":"newtab",
"navigateTag":"LhsentryComponent",
"entityRowIdField":"lhs_row_id",
"entityDocIdField":"lhs_no"
}
},

{
"headerName":"GDM ID",
"field":"gdm_id",
"columnDrilldownSpec":
{
"navigateType":"newtab",
"navigateTag":"GdmentryComponent",
"entityRowIdField":"gdm_row_id",
"entityDocIdField":"gdm_id"
}
},

{
"headerName":"LAR Date",
"field":"lar_date"
},

{
"headerName":"LR No",
"field":"lr_no",
"columnDrilldownSpec":
{
"navigateType":"newtab",
"navigateTag":"ConsignmentEntryComponent",
"entityRowIdField":"lr_row_id",
"entityDocIdField":"lr_no"
}
},

{
"headerName":"LR Date",
"field":"lr_date"
},

{
"headerName":"Quantity",
"field":"qty"
},

{
"headerName":"Actual Weight",
"field":"actual_weight"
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
"headerName":"LAR No",
"field":"lar_numer",
"columnDrilldownSpec":
{
"navigateType":"newtab",
"navigateTag":"LAREntryComponent",
"entityRowIdField":"lar_head_row_id",
"entityDocIdField":"lar_numer"
}
},

{
"headerName":"LHS No",
"field":"lhs_no",
"columnDrilldownSpec":
{
"navigateType":"newtab",
"navigateTag":"FtllhsentryComponent",
"entityRowIdField":"lhs_row_id",
"entityDocIdField":"lhs_no"
}
},

{
"headerName":"GDM ID",
"field":"gdm_id",
"columnDrilldownSpec":
{
"navigateType":"newtab",
"navigateTag":"GdmentryComponent",
"entityRowIdField":"gdm_row_id",
"entityDocIdField":"gdm_id"
}
},



{
"headerName":"LAR Date",
"field":"lar_date"
},

{
"headerName":"LR No",
"field":"lr_no",
"columnDrilldownSpec":
{
"navigateType":"newtab",
"navigateTag":"IntegratedComponent",
"entityRowIdField":"lr_row_id",
"entityDocIdField":"lr_no"
}
},

{
"headerName":"LR Date",
"field":"lr_date"
},

{
"headerName":"Quantity",
"field":"qty"
},

{
"headerName":"Actual Weight",
"field":"actual_weight"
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
 'client specific version 1 FTL',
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