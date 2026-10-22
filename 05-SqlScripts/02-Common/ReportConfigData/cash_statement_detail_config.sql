/*
	Webtrans migration: rpt_cash_statement_detail report meta data configurations
	Version: Initial data insert
	Date: 24-Dec-2025		
*/

-- Avoid same literal strings to be used too many times, as it is human error prone
declare @sReportId varchar(200) = 'cash_statement_detail';	 	
declare @nReportRowId int = 0;	
declare @sLogicalSqlId varchar(200) = 'rpt_cash_statement_detail';

declare @nReportColumnsRowId int = 0;
declare @sReportUniqueColumn varchar(200) = 'cs_no';	 	-- mostly unique column will be same across all columns variations
declare @sColumnDefinations varchar(8000) = '';

if not exists(select 1 from s_report_config where lower(report_id) = @sReportId) begin
	insert into s_report_config
		(report_id,	report_type, active,	title, logical_sql_id, pageload_method_name, comments, create_date, modify_date)
	values
		(@sReportId,0,1,'Cash Statement',@sLogicalSqlId, 'getCashStatementPageData',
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
set @sColumnDefinations = '
[
    {
        "headerName": "CS No",
        "field": "cs_no",
        "columnDrilldownSpec": null
    },
    {
        "headerName": "CS Date",
        "field": "cs_date",
        "columnDrilldownSpec": null
    },
    {
        "headerName": "CS Branch",
        "field": "cs_branch",
        "columnDrilldownSpec": null
    },
    {
        "headerName": "Bill Branch",
        "field": "bill_branch",
        "columnDrilldownSpec": null
    },
    {
        "headerName": "Bill Date",
        "field": "bill_date",
        "columnDrilldownSpec": null
    },
    {
        "headerName": "Bill No",
        "field": "bill_no",
        "columnDrilldownSpec": null
    },
    {
        "headerName": "GC No",
        "field": "gc_no",
        "columnDrilldownSpec": null
    },
    {
        "headerName": "GC Date",
        "field": "gc_date",
        "columnDrilldownSpec": null
    },
    {
        "headerName": "Pay Type",
        "field": "pay_type",
        "columnDrilldownSpec": null
    },
    {
        "headerName": "Party Name",
        "field": "party_name",
        "columnDrilldownSpec": null
    },
    {
        "headerName": "Invoice Amount",
        "field": "invoice_amount",
        "columnDrilldownSpec": null
    },
    {
        "headerName": "Receive Amount",
        "field": "received_amount",
        "columnDrilldownSpec": null
    },
    {
        "headerName": "Deduction",
        "field": "deduction",
        "columnDrilldownSpec": null
    },
    {
        "headerName": "TDS",
        "field": "tds",
        "columnDrilldownSpec": null
    },
    {
        "headerName": "Excess Amount",
        "field": "excess_amount",
        "columnDrilldownSpec": null
    },
    {
        "headerName": "DRS Settlement No",
        "field": "drs_settlement_no",
        "columnDrilldownSpec": null
    },
    {
        "headerName": "GC Wise Settlement No",
        "field": "gc_wise_settlement_no",
        "columnDrilldownSpec": null
    }
]
';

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

