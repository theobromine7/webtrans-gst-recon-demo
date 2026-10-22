/*
	Webtrans migration: TMS dashboard portlet ids all in this script
	Version	: Initial
	Date		: 26-Feb-2026, 02-March-2026		
*/

-- portlet = tms_base_statistics
-- portlet = tms_shipment_trend
-- portlet = tms_godown_stock
-- portlet = tms_branch_target
-- portlet = tms_expected_vehicles
-- portlet = tms_parked_vehicles
-- portlet = tms_operational_alerts

declare @sDasboardId varchar(200) = 'tms_operations', @nDasboardRowId int = -1, @sPortlerId varchar(200) = '';
declare @sLogicalSqlId varchar(200) = '', @sTitle varchar(500) = '';
declare @sStdSqlParms varchar(800) = '{ "nLoggedInBranchRowId": "{0}",   "nLoggedInUserRowId": "{1}", "sDateRange": "8" }';

/* begin one time portion for root level dashboard row */
if not exists (select 1 from s_report_config where report_id = @sDasboardId and report_type	= 1 and active = 1) begin
	insert into s_report_config
		(report_id,	report_type, active,	title, logical_sql_id, pageload_method_name, comments, create_date, modify_date)
	values
		(@sDasboardId, 1, 1, 'tms_operations', '', 'getTmsDashboardPageData',
		'inserted',
		getdate(), getdate());
	print concat(@sDasboardId, ' dashboard data inserted in s_report_config successfully');		
end;

set @nDasboardRowId = (select row_id from s_report_config where report_id = @sDasboardId and report_type = 1 and active = 1);
-- portlet type 0 = graph, 1 - grid, 2 - statistical info
/* end one time portion for root level dashboard row */

-- portlet #1
set @sPortlerId = 'tms_base_statistics';
set @sTitle = 'Tms Base Statistics';
set @sLogicalSqlId = 'dsh_tms_base_statistics';

if not exists (select 1 from s_dashboard_portlet_config where portlet_id=@sPortlerId) begin
	insert into s_dashboard_portlet_config
	(portlet_config2dashboard, portlet_id, portlet_title, portlet_type, logical_sql_id, std_sql_parms, column_definations, comments, create_date,modify_date)
	values
	(@nDasboardRowId , @sPortlerId, @sTitle, 2, @sLogicalSqlId, @sStdSqlParms,	'', 'insereted', getdate(), getdate());
	print concat(@sDasboardId, ' Dashboard Portlet id = ', @sPortlerId , ' configuration data is inserted');
end;

-- portlet #2
set @sPortlerId = 'tms_shipment_trend';
set @sTitle = 'Shipment Trend';
set @sLogicalSqlId = 'dsh_tms_shipment_trend';

if not exists (select 1 from s_dashboard_portlet_config where portlet_id=@sPortlerId) begin
	insert into s_dashboard_portlet_config
	(portlet_config2dashboard, portlet_id, portlet_title, portlet_type, logical_sql_id, std_sql_parms, column_definations, comments, create_date,modify_date)
	values
	(@nDasboardRowId , @sPortlerId, @sTitle, 1, @sLogicalSqlId, @sStdSqlParms, '', 'insereted', getdate(), getdate());
	print concat(@sDasboardId, ' Dashboard Portlet id = ', @sPortlerId , ' configuration data is inserted');
end;

-- portlet #3
set @sPortlerId = 'tms_godown_stock';
set @sTitle = 'Godown Stock';
set @sLogicalSqlId = 'dsh_tms_godown_stock';

if not exists (select 1 from s_dashboard_portlet_config where portlet_id=@sPortlerId) begin
	insert into s_dashboard_portlet_config
	(portlet_config2dashboard, portlet_id, portlet_title, portlet_type, logical_sql_id, std_sql_parms, column_definations, comments, create_date,modify_date)
	values
	(@nDasboardRowId , @sPortlerId, @sTitle, 1, @sLogicalSqlId, @sStdSqlParms, '', 'insereted', getdate(), getdate());
	print concat(@sDasboardId, ' Dashboard Portlet id = ', @sPortlerId , ' configuration data is inserted');
end;

-- portlet #4
set @sPortlerId = 'tms_branch_target';
set @sTitle = 'Branch Target';
set @sLogicalSqlId = 'dsh_tms_branch_target';

if not exists (select 1 from s_dashboard_portlet_config where portlet_id=@sPortlerId) begin
	insert into s_dashboard_portlet_config
	(portlet_config2dashboard, portlet_id, portlet_title, portlet_type, logical_sql_id, std_sql_parms, column_definations, comments, create_date,modify_date)
	values
	(@nDasboardRowId , @sPortlerId, @sTitle, 2, @sLogicalSqlId, @sStdSqlParms, '', 'insereted', getdate(), getdate());
	print concat(@sDasboardId, ' Dashboard Portlet id = ', @sPortlerId , ' configuration data is inserted');
end;

-- portlet #5
set @sPortlerId = 'tms_expected_vehicles';
set @sTitle = 'Expected Vehicles';
set @sLogicalSqlId = 'dsh_tms_expected_vehicles';

if not exists (select 1 from s_dashboard_portlet_config where portlet_id=@sPortlerId) begin
	insert into s_dashboard_portlet_config
	(portlet_config2dashboard, portlet_id, portlet_title, portlet_type, logical_sql_id, std_sql_parms, column_definations, comments, create_date,modify_date)
	values
	(@nDasboardRowId , @sPortlerId, @sTitle, 2, @sLogicalSqlId, @sStdSqlParms, '', 'insereted', getdate(), getdate());
	print concat(@sDasboardId, ' Dashboard Portlet id = ', @sPortlerId , ' configuration data is inserted');
end;

-- portlet #6
set @sPortlerId = 'tms_parked_vehicles';
set @sTitle = 'Parked Vehicles';
set @sLogicalSqlId = 'dsh_tms_parked_vehicles';

if not exists (select 1 from s_dashboard_portlet_config where portlet_id=@sPortlerId) begin
	insert into s_dashboard_portlet_config
	(portlet_config2dashboard, portlet_id, portlet_title, portlet_type, logical_sql_id, std_sql_parms, column_definations, comments, create_date,modify_date)
	values
	(@nDasboardRowId , @sPortlerId, @sTitle, 2, @sLogicalSqlId, @sStdSqlParms, '', 'insereted', getdate(), getdate());
	print concat(@sDasboardId, ' Dashboard Portlet id = ', @sPortlerId , ' configuration data is inserted');
end;

-- portlet #7
set @sPortlerId = 'tms_operational_alerts';
set @sTitle = 'Operational Alerts';
set @sLogicalSqlId = 'dsh_tms_operational_alerts';

if not exists (select 1 from s_dashboard_portlet_config where portlet_id=@sPortlerId) begin
	insert into s_dashboard_portlet_config
	(portlet_config2dashboard, portlet_id, portlet_title, portlet_type, logical_sql_id, std_sql_parms, column_definations, comments, create_date,modify_date)
	values
	(@nDasboardRowId , @sPortlerId, @sTitle, 2, @sLogicalSqlId, @sStdSqlParms, '', 'insereted', getdate(), getdate());
	print concat(@sDasboardId, ' Dashboard Portlet id = ', @sPortlerId , ' configuration data is inserted');
end;


-- portlet #8
set @sPortlerId = 'tms_billing_statistics';
set @sTitle = 'Billing Statistics';
set @sLogicalSqlId = 'dsh_tms_billing_statistics';

if not exists (select 1 from s_dashboard_portlet_config where portlet_id=@sPortlerId) begin
	insert into s_dashboard_portlet_config
	(portlet_config2dashboard, portlet_id, portlet_title, portlet_type, logical_sql_id, std_sql_parms, column_definations, comments, create_date,modify_date)
	values
	(@nDasboardRowId , @sPortlerId, @sTitle, 2, @sLogicalSqlId, @sStdSqlParms,	'', 'insereted', getdate(), getdate());
	print concat(@sDasboardId, ' Dashboard Portlet id = ', @sPortlerId , ' configuration data is inserted');
end;

-- portlet #9
set @sPortlerId = 'tms_recovery_statistics';
set @sTitle = 'Recovery Statistics';
set @sLogicalSqlId = 'dsh_tms_recovery_statistics';

if not exists (select 1 from s_dashboard_portlet_config where portlet_id=@sPortlerId) begin
	insert into s_dashboard_portlet_config
	(portlet_config2dashboard, portlet_id, portlet_title, portlet_type, logical_sql_id, std_sql_parms, column_definations, comments, create_date,modify_date)
	values
	(@nDasboardRowId , @sPortlerId, @sTitle, 2, @sLogicalSqlId, @sStdSqlParms,	'', 'insereted', getdate(), getdate());
	print concat(@sDasboardId, ' Dashboard Portlet id = ', @sPortlerId , ' configuration data is inserted');


end;

set @sPortlerId = 'tms_kpi_statistics';
set @sTitle = 'KPI Statistics';
set @sLogicalSqlId = 'dsh_tms_kpi_statistics';

if not exists (select 1 from s_dashboard_portlet_config where portlet_id=@sPortlerId) begin
	insert into s_dashboard_portlet_config
	(portlet_config2dashboard, portlet_id, portlet_title, portlet_type, logical_sql_id, std_sql_parms, column_definations, comments, create_date,modify_date)
	values
	(@nDasboardRowId , @sPortlerId, @sTitle, 2, @sLogicalSqlId, @sStdSqlParms,	'', 'insereted', getdate(), getdate());
	print concat(@sDasboardId, ' Dashboard Portlet id = ', @sPortlerId , ' configuration data is inserted');

end;

set @sPortlerId = 'tms_costing_statistics';
set @sTitle = 'Costing Statistics';
set @sLogicalSqlId = 'dsh_tms_costing_statistics';

if not exists (select 1 from s_dashboard_portlet_config where portlet_id=@sPortlerId) begin
	insert into s_dashboard_portlet_config
	(portlet_config2dashboard, portlet_id, portlet_title, portlet_type, logical_sql_id, std_sql_parms, column_definations, comments, create_date,modify_date)
	values
	(@nDasboardRowId , @sPortlerId, @sTitle, 2, @sLogicalSqlId, @sStdSqlParms,	'', 'insereted', getdate(), getdate());
	print concat(@sDasboardId, ' Dashboard Portlet id = ', @sPortlerId , ' configuration data is inserted');

end;

set @sPortlerId = 'tms_payable_statistics';

set @sTitle = 'Payable Statistics';
set @sLogicalSqlId = 'dsh_tms_payable_statistics';

if not exists (select 1 from s_dashboard_portlet_config where portlet_id=@sPortlerId) begin
	insert into s_dashboard_portlet_config
	(portlet_config2dashboard, portlet_id, portlet_title, portlet_type, logical_sql_id, std_sql_parms, column_definations, comments, create_date,modify_date)
	values
	(@nDasboardRowId , @sPortlerId, @sTitle, 2, @sLogicalSqlId, @sStdSqlParms,	'', 'insereted', getdate(), getdate());
	print concat(@sDasboardId, ' Dashboard Portlet id = ', @sPortlerId , ' configuration data is inserted');

end;
go

