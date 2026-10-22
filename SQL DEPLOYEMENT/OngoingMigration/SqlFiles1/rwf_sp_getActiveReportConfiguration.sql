/* 
   Date          : 16-12-2025
   SP Name       : rwf_sp_getActiveReportConfiguration
   Description   : Gets active report configuration meta data tree (1 header and 1 columns row)
*/
if exists(select 1 from sys.objects where lower(name) = 'rwf_sp_getActiveReportConfiguration' and type = 'P')
begin
   drop procedure rwf_sp_getActiveReportConfiguration;
end

go

create procedure rwf_sp_getActiveReportConfiguration(
	@sReportId varchar(200), 
	@nReportType int	
)   
as
begin 
	declare @nReportRowId int = (select row_id from s_report_config	where report_id = @sReportId and report_type = @nReportType and active = 1);
	
	select row_id, report_id, report_type, active, title, logical_sql_id, pageload_method_name, comments, create_date, modify_date
	from s_report_config
	where row_id = @nReportRowId;
	
	select row_id, column_config2report, version, active, column_definations, report_unique_column, comments, create_date, modify_date
	from s_report_column_config
	where column_config2report = @nReportRowId
	and   active = 1;		
end;

go

/*
	exec rwf_sp_getActiveReportConfiguration	@sReportId='booking_register', @nReportType=0; 
*/	
