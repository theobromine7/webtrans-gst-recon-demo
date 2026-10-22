/* 
   Date          : 09-03-2026
   SP Name       : rwf_sp_getDahboardActivePortletsConfiguration
   Description   : Gets active report configuration meta data tree (1 header and 1 columns row)
*/
if exists(select 1 from sys.objects where lower(name) = 'rwf_sp_getDahboardActivePortletsConfiguration' and type = 'P')
begin
   drop procedure rwf_sp_getDahboardActivePortletsConfiguration;
end

go

create procedure rwf_sp_getDahboardActivePortletsConfiguration(
	@sDashboardId varchar(200), 
	@nReportType int	
)   
as
begin 
	declare @nReportRowId int = (select row_id from s_report_config where report_id = @sDashboardId and report_type = @nReportType and active = 1);
	
	select row_id, report_id, report_type, active, title, logical_sql_id, pageload_method_name, comments, create_date, modify_date
	from s_report_config
	where row_id = @nReportRowId;
	
	select 
		row_id, portlet_config2dashboard, portlet_id, portlet_title, portlet_type, logical_sql_id, std_sql_parms, 
		isnull(highlevel_drilldown_spec,'') as highlevel_drilldown_spec,	isnull(lowlevel_drilldown_spec,'') as lowlevel_drilldown_spec,
		column_definations, comments, create_date, modify_date
	from s_dashboard_portlet_config
	where portlet_config2dashboard = @nReportRowId;
end;

go

/*
	exec rwf_sp_getDahboardActivePortletsConfiguration	@sDashboardId = 'tms_operations', @nReportType=1; 
*/	
