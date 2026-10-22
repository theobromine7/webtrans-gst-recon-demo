/*
	Webtrans migration: lhs_register report meta data configurations
	Version: Initial data insert
	Date	 : 19-Dec-2025,23-Dec-2025		
*/
-- Avoid same literal strings to be used too many times, as it is human error prone
declare @sReportId varchar(200) = 'lhs_register';	 	
declare @nReportRowId int = 0;	
declare @sLogicalSqlId varchar(200) = 'rpt_lhs_register';

declare @nReportColumnsRowId int = 0;
declare @sReportUniqueColumn varchar(200) = 'lhs_no';	 	-- mostly unique column will be same across all columns variations
declare @sColumnDefinations varchar(8000) = '';

if not exists(select 1 from s_report_config where lower(report_id) = @sReportId) begin
	insert into s_report_config
		(report_id,	report_type, active,	title, logical_sql_id, pageload_method_name, comments, create_date, modify_date)
	values
		(@sReportId,0,1,'Lhs Register',@sLogicalSqlId, 'getLhsRegisterPageData',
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
{ "headerName": "Lhs Date", "field": "lhs_date" },
{ "headerName": "From Dept", "field": "from_cntr_branch_name" },
{ "headerName": "From", "field": "from_branch_name" },
{ "headerName": "To Dept", "field": "to_cntr_branch_name" },
{ "headerName": "To", "field": "to_branch_name" },
{
  "headerName": "Lhs No",
  "field": "lhs_no",
  "columnDrilldownSpec":
  {
    "navigateType": "newtab",
    "navigateTag": "LhsEntry",
    "entityRowIdField": "lhs_row_id",
    "entityDocIdField": "lhs_no"
  }
},
{ "headerName": "Vehicle No", "field": "rto_no" },
{ "headerName": "Vehicle Type", "field": "vehicle_type_name" },
{ "headerName": "Carry Capacity", "field": "vehicle_carry_capacity" },
{ "headerName": "Total Weight", "field": "lhs_total_weight" },
{ "headerName": "Total Quantity", "field": "lhs_total_quantity" },
{ "headerName": "Remarks", "field": "remarks" },
{ "headerName": "Freight", "field": "lhs_freight_amount" },
{ "headerName": "Advance", "field": "lhs_advance_amount" },
{ "headerName": "Balance", "field": "lhs_balance_amount" },
{ "headerName": "Tbb", "field": "lhs_tbb_amount" },
{ "headerName": "Paid", "field": "lhs_paid_amount" },
{ "headerName": "To Pay", "field": "lhs_to_pay_amount" },
{ "headerName": "Total Amount", "field": "lhs_total_amount" },
{ "headerName": "Crossing Freight", "field": "lhs_crossing_freight_amount" },
{ "headerName": "Own Booking", "field": "own_booking_amount" },
{ "headerName": "%", "field": "freight_percentage" }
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
		'Initial data insert as std version 0', 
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

