/*
	Webtrans migration: General Ledger report meta data configurations
	Version: Initial data insert
	Date: 24-Dec-2025		
*/

-- Avoid same literal strings to be used too many times, as it is human error prone
declare @sReportId varchar(200) = 'tracking_cn';	 	
declare @nReportRowId int = 0;	
declare @sLogicalSqlId varchar(200) = 'rpt_tracking';

declare @nReportColumnsRowId int = 0;
declare @sReportUniqueColumn varchar(200) = 'lr_no';	 	-- mostly unique column will be same across all columns variations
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
  
  { "headerName": "LR No", "field": "lr_no",
    "columnDrilldownSpec": {
      "navigateType": "newtab",
      "navigateTag": "JwfLrEntry_BD",
      "entityRowIdField": "lr_row_id",
      "entityDocIdField": "lr_no"
    }
  },
  { "headerName": "LR Date", "field": "lr_date" },
 
  { "headerName": "Consignor", "field": "consignor" },
  { "headerName": "Consignee", "field": "consignee" },
  { "headerName": "Billing Party", "field": "billing_party" },
  { "headerName": "Booking Branch", "field": "booking_branch" },
  { "headerName": "Current Branch", "field": "current_branch" },
  { "headerName": "To Branch", "field": "to_branch" },
  { "headerName": "Delivery At", "field": "delivery_at" },
  { "headerName": "City", "field": "city" },
 
  { "headerName": "Del Type", "field": "del_type" },
  { "headerName": "Pay Type", "field": "pay_type" },
  { "headerName": "Invno", "field": "invno" },
  { "headerName": "Qty", "field": "qty" },
  { "headerName": "Weight", "field": "weight" },
  { "headerName": "Booking Amount", "field": "booking_amount" },
  { "headerName": "Reference No", "field": "reference_no" },
  { "headerName": "Updated Status", "field": "updated_status" },
  { "headerName": "Delivery Mark", "field": "delivery_mark" },
  { "headerName": "Is Pod Upload", "field": "is_pod_upload" },
  { "headerName": "Pod Upload Date", "field": "pod_upload_date" },
  { "headerName": "Del Date", "field": "del_date" },
  { "headerName": "POD Status", "field": "pod_status" }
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

