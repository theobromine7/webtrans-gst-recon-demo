/* 
   Date          : 22-12-2025
   SP Name       : rwf_sp_getAllReportTypeWiseConfigurations
   Description   : Gets all report configurations for passed report type
*/
if exists(select 1 from sys.objects where lower(name) = 'rwf_sp_getAllReportTypeWiseConfigurations' and type = 'P')
begin
   drop procedure rwf_sp_getAllReportTypeWiseConfigurations;
end

go

create procedure rwf_sp_getAllReportTypeWiseConfigurations(
	@nReportType int	
)   
as
begin 
	select row_id, report_id, report_type, active, title, logical_sql_id, pageload_method_name, comments, create_date, modify_date
	from s_report_config
	where report_type = @nReportType;
end;

go

/*
	exec rwf_sp_getAllReportTypeWiseConfigurations @nReportType=0; 
*/	
