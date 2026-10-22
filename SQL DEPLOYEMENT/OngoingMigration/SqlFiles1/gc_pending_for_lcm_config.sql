/*
	Webtrans migration: gc_pending_for_lcm_config report meta data configurations
	Version: Initial data insert
	Date	 : 26-Jan-2026		
*/
-- Avoid same literal strings to be used too many times, as it is human error prone
declare @sReportId varchar(200) = 'gc_pending_for_lcm_config';
declare @nReportRowId int = 0;		 	
declare @sLogicalSqlId varchar(200) = 'rpt_gc_pending_for_lcm_config';

declare @nReportColumnsRowId int = 0;
declare @sReportUniqueColumn varchar(200) = 'particulars';	 	-- mostly unique column will be same across all columns variations
declare @sColumnDefinations varchar(8000) = '';

if not exists(select 1 from s_report_config where lower(report_id) = @sReportId) begin
	insert into s_report_config
		(report_id,	report_type, active,	title, logical_sql_id, pageload_method_name, comments, create_date, modify_date)
	values
		(@sReportId  ,0,1,'Gc Pending For LCM',@sLogicalSqlId, 'getGcPendingForLCMPageData',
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
set @sColumnDefinations = '[
			 { "headerName": "LR ID", "field": "lr_id","columnDrilldownSpec": { "navigateType": "newtab", "navigateTag": "consignmententry", "entityRowIdField" : "row_id", "entityDocIdField": "lr_id" } },
  { "headerName": "Lr Date ", "field": "creation_dt" },
   { "headerName": "Grand Total", "field": "grand_total"  },
  { "headerName": "Invoice Value", "field": "invoice_value" },
  { "headerName": "Invoice No", "field": "invoice_no" },
  { "headerName": "Total QTY", "field": "lr_total_qty" }, 
  { "headerName":"Total Weight", "field": "lr_total_weight" }, 
  { "headerName": "Reference No", "field": "reference_no" }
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
		'initial version', 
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

