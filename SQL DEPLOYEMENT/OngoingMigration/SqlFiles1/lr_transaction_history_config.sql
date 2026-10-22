/*
	Webtrans migration: lr_transaction_history report meta data configurations
	Version: Initial data insert
	Date	 : 19-Dec-2025,23-Dec-2025				
*/

-- Avoid same literal strings to be used too many times, as it is human error prone
declare @sReportId varchar(200) = 'lr_transaction_history';	 	
declare @nReportRowId int = 0;	
declare @sLogicalSqlId varchar(200) = 'rpt_lr_transaction_history';

declare @nReportColumnsRowId int = 0;
declare @sReportUniqueColumn varchar(200) = 'lr_id';	 	-- mostly unique column will be same across all columns variations
declare @sColumnDefinations varchar(8000) = '';

if not exists(select 1 from s_report_config where lower(report_id) = @sReportId) begin
	insert into s_report_config
		(report_id,	report_type, active,	title, logical_sql_id, pageload_method_name, comments, create_date, modify_date)
	values
		(@sReportId,0,1,'Lr Transaction History',@sLogicalSqlId, 'getLrTransactionHistoryPageData',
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
		{ "headerName": "From CB", "field": "from_cntr_branch_name" },
		{ "headerName": "From Branch", "field": "from_site_branch_name" },
		{ "headerName": "GC No", "field": "lr_id" },
		{ "headerName": "GC Date", "field": "lr_date" },
		{ "headerName": "To Branch", "field": "to_branch_branch_name" },
		{ "headerName": "Weight", "field": "lr_total_weight" },
		{ "headerName": "Quantity", "field": "lr_total_qty" },
		{ "headerName": "Del At", "field": "delivery_area_name" },
		{ "headerName": "Billingparty", "field": "billing_party_name" },
		{ "headerName": "Consignor", "field": "consignor_name" },
		{ "headerName": "Consignee", "field": "consignee_name" },
		{ "headerName": "Paytype", "field": "pay_type_name" },
		{ "headerName": "Inv No", "field": "invoice_no" },
		{ "headerName": "Inv Value", "field": "invoice_value" },
		{ "headerName": "Remarks", "field": "remarks" },
		{ "headerName": "GC Total", "field": "grand_total" },
		{ "headerName": "GC User", "field": "login_id" },
		{ "headerName": "Del Type", "field": "delivery_type_name" },
		{ "headerName": "GDM No", "field": "gdm_id" },
		{ "headerName": "GDM Date", "field": "gdm_date" },
		{ "headerName": "GDM Branch", "field": "gdm_from_branch_name" },
		{ "headerName": "GDM ToBranch", "field": "gdm_to_branch_name" },
		{ "headerName": "LHS No", "field": "lhs_no" },
		{ "headerName": "LHS Date", "field": "lhs_date" },
		{ "headerName": "LHS Branch", "field": "lhs_orginal_branch_name" },
		{ "headerName": "LAR No", "field": "lar_number" },
		{ "headerName": "LAR Date", "field": "lar_date" },
		{ "headerName": "LAR Branch", "field": "lar_branch_name" }		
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

