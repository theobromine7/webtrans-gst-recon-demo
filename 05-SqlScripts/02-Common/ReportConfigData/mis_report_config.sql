/*
	Webtrans migration: LHS tracking meta data configurations
	Version: Initial data insert
	Date: 24-Dec-2025		
*/

-- Avoid same literal strings to be used too many times, as it is human error prone
declare @sReportId varchar(200) = 'mis_report';	 	
declare @nReportRowId int = 0;	
declare @sLogicalSqlId varchar(200) = 'rpt_mis_report';

declare @nReportColumnsRowId int = 0;
declare @sReportUniqueColumn varchar(200) = 'GCno';	 	-- mostly unique column will be same across all columns variations
declare @sColumnDefinations varchar(8000) = '';

if not exists(select 1 from s_report_config where lower(report_id) = @sReportId) begin
	insert into s_report_config
		(report_id,	report_type, active,	title, logical_sql_id, pageload_method_name, comments, create_date, modify_date)
	values
		(@sReportId,0,1,'MIS Report',@sLogicalSqlId, 'getMISPageData',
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
  {
    "headerName": "LR No",
    "field": "GCno"
  },
  {
    "headerName": "LR Date",
    "field": "creation_dt"
  },
  {
    "headerName": "Consignor Name",
    "field": "Consignor_Name"
  },
  {
    "headerName": "Consignee Name",
    "field": "Consignee_name"
  },
  {
    "headerName": "From Branch",
    "field": "BookingBranch"
  },
  {
    "headerName": "To Branch",
    "field": "DeliveryBranch"
  },
  {
    "headerName": "LR Type",
    "field": "GCType"
  },
  {
    "headerName": "Qty",
    "field": "GCqty"
  },
  {
    "headerName": "Art. Type",
    "field": "PackType"
  },
  {
    "headerName": "S.T.Contain",
    "field": "ItemDesc"
  },
  {
    "headerName": "Invoice No",
    "field": "invoice_no"
  },
  {
    "headerName": "Act. Weight",
    "field": "item_act_wt"
  },
  {
    "headerName": "Chrg. Weight",
    "field": "item_charged_wt"
  },
  {
    "headerName": "Amount",
    "field": "grand_total"
  },
  {
    "headerName": "Status",
    "field": "GCStatus"
  }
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

