/*
	Webtrans migration: receivable_outstanding_detail_custom report meta data configurations
	Version: Initial data insert
	Date: 24-Dec-2025		
*/

-- Avoid same literal strings to be used too many times, as it is human error prone
declare @sReportId varchar(200) = 'receivable_outstanding_detail_custom';	 	
declare @nReportRowId int = 0;	
declare @sLogicalSqlId varchar(200) = 'rpt_receivable_outstanding_detail_custom';

declare @nReportColumnsRowId int = 0;
declare @sReportUniqueColumn varchar(200) = 'referenceid';	 	-- mostly unique column will be same across all columns variations
declare @sColumnDefinations varchar(8000) = '';

if not exists(select 1 from s_report_config where lower(report_id) = @sReportId) begin
	insert into s_report_config
		(report_id,	report_type, active,	title, logical_sql_id, pageload_method_name, comments, create_date, modify_date)
	values
		(@sReportId,0,1,'Receivable Outstanding Detail',@sLogicalSqlId, 'getReceivableOutstandingCustomPageData',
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
{ "headerName" : "Name", "field" : "sub_name" }, 
{ "headerName" : "Code ", "field" : "ledger_code" },
{ "headerName" : "Division ", "field" : "division" },
{ "headerName" : "Zone ", "field" : "zone" },
{ "headerName" : "Clusture ", "field" : "clusture" },
{ "headerName" : "OU Code ", "field" : "oucode" },
  { "headerName" : "OU Name ", "field" : "branch_name" },
  { "headerName" : "Reference Type", "field" : "ref_type" },
  { "headerName" : "Reference No", "field" : "referenceid" },
   { "headerName" : "Reference Date", "field" : "ref_date" },
   { "headerName" : "Credit Period", "field" : "credit_period" },
  { "headerName" : "Debit", "field" : "drAmount" },
  { "headerName" : "Credit", "field" : "crAmount" },  
  { "headerName" : "Total Outstanding", "field" : "total_outstanding" },
    
	{ "headerName" : "Due Date", "field" : "due_date" },
  { "headerName" : "No Due", "field" : "no_due" },
  { "headerName" : "On Account", "field" : "on_account" },
  { "headerName" : "Age 0 to 30", "field" : "age_0_30" },
  { "headerName" : "Age 31 to 60", "field" : "age_31_60" },
  { "headerName" : "Age 61 to 90", "field" : "age_61_90" },
  { "headerName" : "Age 91 to 120", "field" : "age_91_120" },
  { "headerName" : "Age 121 to 150", "field" : "age_121_150" },
  { "headerName" : "Age 151 to 180", "field" : "age_151_180" },
  { "headerName" : "Age 181 to 360", "field" : "age_181_360" },
  { "headerName" : "Above 361", "field" : "plus_361" }
]'
;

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

