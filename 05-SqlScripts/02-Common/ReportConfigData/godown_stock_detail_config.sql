/*
	Webtrans migration: godown_stock report meta data configurations
	Version: Initial data insert
	Date: 24-Dec-2025		
*/

-- Avoid same literal strings to be used too many times, as it is human error prone
declare @sReportId varchar(200) = 'godown_stock_detail';	 	
declare @nReportRowId int = 0;	
declare @sLogicalSqlId varchar(200) = 'rpt_godown_stock_detail';

declare @nReportColumnsRowId int = 0;
declare @sReportUniqueColumn varchar(200) = 'GcNo';	 	-- mostly unique column will be same across all columns variations
declare @sColumnDefinations varchar(8000) = '';

if not exists(select 1 from s_report_config where lower(report_id) = @sReportId) begin
	insert into s_report_config
		(report_id,	report_type, active,	title, logical_sql_id, pageload_method_name, comments, create_date, modify_date)
	values
		(@sReportId,0,1,'Godown Stock Detail',@sLogicalSqlId, 'getGodownStockPageData',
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
  { "headerName": "Lr Status", "field": "lr_status" },
  { "headerName": "From Branch", "field": "from_branch" },
  { "headerName": "To Branch", "field": "to_branch" },
  { "headerName": "Current Branch", "field": "currunt_branch" },
  { "headerName": "Current Lr Status", "field": "currunt_lr_status" },
  { "headerName": "Lr Id", "field": "GcNo" },
  { "headerName": "Lr Create Date", "field": "lr_create_date" },
  { "headerName": "Consignee", "field": "consignee" },
  { "headerName": "Consignee Contact No", "field": "consignee_contact_no" },
  { "headerName": "Consignor", "field": "consignor" },
  { "headerName": "Consignor Contact No", "field": "consignor_contact_no" },
  { "headerName": "Packaging Type", "field": "packaging_type" },
  { "headerName": "Pay Type", "field": "pay_type" },
  { "headerName": "Booking Type", "field": "booking_type" },
  { "headerName": "Delivery Type", "field": "delivery_type" },
  { "headerName": "Quantity", "field": "item_qty" },
  { "headerName": "Actual Wt", "field": "actual_wt" },
  { "headerName": "Charged Wt", "field": "charged_wt" },
  { "headerName": "Invoice No", "field": "invoice_no" },
  { "headerName": "Invoice Value", "field": "invoice_value" },
  { "headerName": "Lr Total Amount", "field": "lr_total_amount" },
    { "headerName": "Eway Bills", "field": "eway_bills" },
	{ "headerName": "LAR NO", "field": "lar_no" },
	 { "headerName": "LAR Date", "field": "lar_date" },
	  { "headerName": "Aging Days", "field": "aging_days" },
	{ "headerName": "Local Route", "field": "LocalRoute" },
	  { "headerName": "Short Qty", "field": "shortqty" },
	  { "headerName": "Extra Qty", "field": "extraqty" },
	   { "headerName": "DRS Status", "field": "DRS_Status" }
]';
--LocalRoute shortqty  extraqty	DRS_Status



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
	
	/* version 1 column defination config management */
	set @nReportRowId = (select row_id from s_report_config where lower(report_id) = @sReportId);	
set @sColumnDefinations = '[
  { "headerName": "Lr Status", "field": "lr_status" },
  { "headerName": "From Branch", "field": "from_branch" },
  { "headerName": "To Branch", "field": "to_branch" },
  { "headerName": "Current Branch", "field": "currunt_branch" },
 
  { "headerName": "Lr Id", "field": "GcNo" },
  { "headerName": "Lr Create Date", "field": "lr_create_date" },
  { "headerName": "Consignee", "field": "consignee" },
  { "headerName": "Consignee Contact No", "field": "consignee_contact_no" },
  { "headerName": "Consignor", "field": "consignor" },
  { "headerName": "Consignor Contact No", "field": "consignor_contact_no" },
  
  { "headerName": "Pay Type", "field": "pay_type" },
  { "headerName": "Booking Type", "field": "booking_type" },
   { "headerName": "Bkg Delivery Type", "field": "delivery_type" },
  { "headerName": "LAR Delivery Type", "field": "lar_delivery_type" },
  { "headerName": "Quantity", "field": "item_qty" },
  { "headerName": "Weight", "field": "wt" },
 
  { "headerName": "Invoice No", "field": "invoice_no" },
  { "headerName": "Invoice Value", "field": "invoice_value" },
  { "headerName": "Lr Total Amount", "field": "lr_total_amount" },
    { "headerName": "Eway Bills", "field": "eway_bills" },
	{ "headerName": "LAR NO", "field": "lar_no" },
	 { "headerName": "LAR Date", "field": "lar_date" },
	  { "headerName": "Aging Days", "field": "aging_days" },
	  { "headerName": "Case ID", "field": "case_id" }
]';

if (select count(*) 
		from s_report_config report_config, s_report_column_config report_column_config
		where report_column_config.column_config2report = report_config.row_id
		and   lower(report_config.report_id) = @sReportId
		and   report_column_config.version = 1) < 1 
begin
	insert into s_report_column_config
		(column_config2report, version, active, column_definations, report_unique_column, comments, create_date, modify_date)
	values
		(@nReportRowId, 1, 0,@sColumnDefinations, @sReportUniqueColumn,
		'Made for JTPL version 1 ', 
		getdate(), getdate());
	
	print 'inserted column definations with version 1 successfully';
end else begin
	set @nReportColumnsRowId = (
		select report_column_config.row_id 
		from s_report_config report_config, s_report_column_config report_column_config
		where report_column_config.column_config2report = report_config.row_id
		and   lower(report_config.report_id) = @sReportId
		and   report_column_config.version = 1);	
		
	update s_report_column_config
		set column_definations = @sColumnDefinations, report_unique_column = @sReportUniqueColumn, modify_date = getdate(), comments = concat(comments, ' updated') 
	where row_id = @nReportColumnsRowId;	
	
	print 'updated column definations with version 0 successfully';
end;
	
go