/*
	1) delete \05-SqlScripts\02-Common\LogicalSqlConfigs\booking_register_report_configs.sql
	2) add \05-SqlScripts\02-Common\LogicalSqlConfigs\rpt_booking_register.sql	
	3) update E:\04-MVP-Repository\05-SqlScripts\02-Common\ReportConfigData\booking_register_config.sql 
*/	
declare @nOldLogicalSqlCount int = (
	select count(*) from s_logical_sql_config where sql_logical_id = 'booking_register_report'
);
declare @nOldReportConfigRowId int = (
	select row_id from s_report_config where logical_sql_id = 'booking_register_report'
);
set @nOldReportConfigRowId = isnull(@nOldReportConfigRowId,-1);

if (@nOldLogicalSqlCount > 0) begin
	delete from s_logical_sql_config where sql_logical_id = 'booking_register_report'
	print concat('s_logical_sql_config record deleted ', cast(@@rowcount as varchar));
end;
	
if (@nOldReportConfigRowId > 0) begin	
	delete from s_report_config where row_id = @nOldReportConfigRowId;
	print concat('s_report_config record deleted ', cast(@@rowcount as varchar));
	delete from s_report_column_config where column_config2report = @nOldReportConfigRowId;
	print concat('s_report_column_config record deleted ', cast(@@rowcount as varchar));
end;
