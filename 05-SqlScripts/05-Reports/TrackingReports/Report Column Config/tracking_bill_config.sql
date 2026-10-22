/*
	Webtrans migration: LHS tracking meta data configurations
	Version: Initial data insert
	Date: 24-Dec-2025		
*/

-- Avoid same literal strings to be used too many times, as it is human error prone
declare @sReportId varchar(200) = 'tracking_bill';	 	
declare @nReportRowId int = 0;	
declare @sLogicalSqlId varchar(200) = 'rpt_tracking';

declare @nReportColumnsRowId int = 0;
declare @sReportUniqueColumn varchar(200) = 'lhs_no';	 	-- mostly unique column will be same across all columns variations
declare @sColumnDefinations varchar(8000) = '';

if not exists(select 1 from s_report_config where lower(report_id) = @sReportId) begin
	insert into s_report_config
		(report_id,	report_type, active,	title, logical_sql_id, pageload_method_name, comments, create_date, modify_date)
	values
		(@sReportId,0,1,'Tracking',@sLogicalSqlId, 'getTrackingPageData',
		'inserted',
		getdate(), getdate());
	print concat(@sReportId, ' configuration data inserted successfully');		
end else begin
	update s_report_config
		set comments = 'updated', modify_date = getdate()
	where lower(report_id) = @sReportId;
	print concat(@sReportId,' configuration data updated successfully');		
end; 

set @nReportRowId = (select row_id from s_report_config where lower(report_id) = @sReportId);	
	
/* version 0 column defination config management */
SET @sColumnDefinations = '[
  { "headerName": "Bill No", "field": "billno",
    "columnDrilldownSpec": {
      "navigateType": "newtab",
      "navigateTag": "CreditInvoiceEntryComponent",
      "entityRowIdField": "bill_row_id",
      "entityDocIdField": "billno"
    }
  },

  { "headerName": "Bill Date", "field": "billdate" },
  { "headerName": "Billing Party", "field": "billing_party" },
  { "headerName": "Bill Amount", "field": "billamount" },
  { "headerName": "Lr No", "field": "lrno" },
  { "headerName": "Received Amount", "field": "recvdamt" },
  { "headerName": "Reference No", "field": "reference_no" },
  { "headerName": "Billing Branch", "field": "billing_branch" },
  { "headerName": "User Id", "field": "userid" },
  { "headerName": "Bill Type", "field": "bil_type" },
  { "headerName": "Description", "field": "description" }
]';
 
 
 
 

if (select count(*) 
		from s_report_config report_config, s_report_column_config report_column_config
		where report_column_config.column_config2report = report_config.row_id
		and   lower(report_config.report_id) = @sReportId
		and   report_column_config.version = 0) < 1 
begin
	insert into s_report_column_config
		(column_config2report, version, active, column_definations, report_unique_column, comments, create_date, modify_date)
	values
		(@nReportRowId, 0, 1,@sColumnDefinations, @sReportUniqueColumn,
		'columns made as std version 0 not for specific client', 
		getdate(), getdate());
	
	print 'inserted column definations with version 0 successfully';
end else begin
	set @nReportColumnsRowId = (
		select report_column_config.row_id 
		from s_report_config report_config, s_report_column_config report_column_config
		where report_column_config.column_config2report = report_config.row_id
		and   lower(report_config.report_id) = @sReportId
		and   report_column_config.version = 0);	
		
	update s_report_column_config
		set column_definations = @sColumnDefinations, report_unique_column = @sReportUniqueColumn, modify_date = getdate(), comments = concat(comments, ' updated') 
	where row_id = @nReportColumnsRowId;	
	
	print 'updated column definations with version 0 successfully';
end;	
	
	
go

