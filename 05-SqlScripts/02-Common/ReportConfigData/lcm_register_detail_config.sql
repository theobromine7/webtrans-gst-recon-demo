/*
	Webtrans migration: rpt_lcm_register_detail report meta data configurations
	Version: Initial data insert
	Date: 24-Dec-2025		
*/

-- Avoid same literal strings to be used too many times, as it is human error prone
declare @sReportId varchar(200) = 'lcm_register_detail';	 	
declare @nReportRowId int = 0;	
declare @sLogicalSqlId varchar(200) = 'rpt_lcm_register_detail';

declare @nReportColumnsRowId int = 0;
declare @sReportUniqueColumn varchar(200) = 'ts_no';	 	-- mostly unique column will be same across all columns variations
declare @sColumnDefinations varchar(8000) = '';

if not exists(select 1 from s_report_config where lower(report_id) = @sReportId) begin
	insert into s_report_config
		(report_id,	report_type, active,	title, logical_sql_id, pageload_method_name, comments, create_date, modify_date)
	values
		(@sReportId,0,1,'LCM Register',@sLogicalSqlId, 'getLCMRegisterPageData',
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
  { "headerName": "LCM No", "field": "lcm_no" },
  { "headerName": "LCM Date", "field": "lcm_date" },
   { "headerName": "Entry Time", "field": "entry_time" },
  { "headerName": "From Branch", "field": "from_branch" },
    { "headerName": "CN No", "field": "cn_no" },  
  { "headerName": "CN Date", "field": "cn_date" },
   { "headerName": "Consignor", "field": "consignor" }, 
    { "headerName": "Consignee", "field": "consignee" }, 
  { "headerName": "Pincode", "field": "pincode" },
  { "headerName": "Collection Address", "field": "coll_address" }, 
  { "headerName": "Collection Area", "field": "coll_area" },
  { "headerName": "Distance", "field": "distance" },
  { "headerName": "Vehicle Type", "field": "vehicle_type" }, 
  { "headerName": "Vehicle No", "field": "vehilce_no" },
  { "headerName": "Vehilce Vendor", "field": "vehilce_vendor" },
    { "headerName": "Driver", "field": "driver" }, 
  { "headerName": "Total WT", "field": "total_wt" },
  { "headerName": "STD Freight", "field": "std_frt" },
  { "headerName": "Basic Freight", "field": "basic_frt" },
    { "headerName": "Total Purchase Charges", "field": "total_pur_chrg" }, 
  { "headerName": "Total Freight", "field": "total_frt" },
  { "headerName": "Advance", "field": "advance" },
  { "headerName": "Balance Freight", "field": "bal_frt" }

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

