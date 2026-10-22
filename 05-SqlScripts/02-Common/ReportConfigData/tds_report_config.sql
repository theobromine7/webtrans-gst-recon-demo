/*
	Webtrans migration: tds_report report meta data configurations
	Version: Initial data insert
	Date: 15-Oct-2026		
*/

-- Avoid same literal strings to be used too many times, as it is human error prone
DECLARE @sReportId VARCHAR(200) = 'tds_report';	 	
DECLARE @nReportRowId INT = 0;	
DECLARE @sLogicalSqlId VARCHAR(200) = 'rpt_tds_report';

DECLARE @nReportColumnsRowId INT = 0;
DECLARE @sReportUniqueColumn VARCHAR(200) = 'MemoNo';	 	-- Unique identifier column for grid rows
DECLARE @sColumnDefinations VARCHAR(8000) = '';

-- 1. Configure Master Report Metadata (s_report_config)
IF NOT EXISTS(SELECT 1 FROM s_report_config WHERE LOWER(report_id) = @sReportId) BEGIN
	INSERT INTO s_report_config
		(report_id, report_type, active, title, logical_sql_id, pageload_method_name, comments, create_date, modify_date)
	VALUES
		(@sReportId, 0, 1, 'TDS Report', @sLogicalSqlId, 'getTdsReportPageData',
		'inserted',
		GETDATE(), GETDATE());
	PRINT CONCAT(@sReportId, ' configuration data inserted successfully');		
END ELSE BEGIN
	UPDATE s_report_config
		SET comments = 'updated', modify_date = GETDATE()
	WHERE LOWER(report_id) = @sReportId;
	PRINT CONCAT(@sReportId, ' configuration data updated successfully');		
END; 

SET @nReportRowId = (SELECT row_id FROM s_report_config WHERE LOWER(report_id) = @sReportId);	
	
-- 2. Define AG-Grid Column Schema for version 0
SET @sColumnDefinations = '[
  { "headerName": "Date", "field": "ReportDate" },
  { "headerName": "Name", "field": "VendorName" },
  { "headerName": "PAN No", "field": "PanNo" },
  { "headerName": "Deduction Rate", "field": "DeductionRate" },
  { "headerName": "Net Amount", "field": "NetAmt" },
  { "headerName": "TDS Amount", "field": "TdsAmount" },
  { "headerName": "Section", "field": "Section" },
  { "headerName": "Code No", "field": "CodeNo" },
  { "headerName": "Memo No", "field": "MemoNo" },
  { "headerName": "Memo Date", "field": "MemoDate" }
]';

-- 3. Configure Report Column Metadata (s_report_column_config)
IF (SELECT COUNT(*) 
		FROM s_report_config report_config, s_report_column_config report_column_config
		WHERE report_column_config.column_config2report = report_config.row_id
		AND   LOWER(report_config.report_id) = @sReportId
		AND   report_column_config.version = 0) < 1 
BEGIN
	INSERT INTO s_report_column_config
		(column_config2report, version, active, column_definations, report_unique_column, comments, create_date, modify_date)
	VALUES
		(@nReportRowId, 0, 1, @sColumnDefinations, @sReportUniqueColumn,
		'columns made as std version 0 not for specific client', 
		GETDATE(), GETDATE());
	
	PRINT 'inserted column definations with version 0 successfully';
END ELSE BEGIN
	SET @nReportColumnsRowId = (
		SELECT report_column_config.row_id 
		FROM s_report_config report_config, s_report_column_config report_column_config
		WHERE report_column_config.column_config2report = report_config.row_id
		AND   LOWER(report_config.report_id) = @sReportId
		AND   report_column_config.version = 0);	
		
	UPDATE s_report_column_config
		SET column_definations = @sColumnDefinations, 
		    report_unique_column = @sReportUniqueColumn, 
		    modify_date = GETDATE(), 
		    comments = CONCAT(comments, ' updated') 
	WHERE row_id = @nReportColumnsRowId;	
	
	PRINT 'updated column definations with version 0 successfully';
END;	

GO