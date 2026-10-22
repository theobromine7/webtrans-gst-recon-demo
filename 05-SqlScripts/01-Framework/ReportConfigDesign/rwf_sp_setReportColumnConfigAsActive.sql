/* 
   Date          : 17-12-2025
   SP Name       : rwf_sp_setReportColumnConfigAsActive
   Description   : Sets report columns configuration meta data as active 
*/
if exists(select 1 from sys.objects where lower(name) = 'rwf_sp_setReportColumnConfigAsActive' and type = 'P')
begin
   drop procedure rwf_sp_setReportColumnConfigAsActive;
end

go

create procedure rwf_sp_setReportColumnConfigAsActive(
	@sReportId varchar(200),
	@nReportType int,	
	@nWhichVersion int	
)   
as
begin 
	declare @nReportRowId int = (
		select row_id from s_report_config 
		where report_id = @sReportId 
		and report_type = @nReportType 
		and active = 1
	);
	
	set @nReportRowId = isnull(@nReportRowId,-1);
	
	update s_report_column_config
	set active = 0
	where column_config2report = @nReportRowId;

	update s_report_column_config
	set active = 1
	where column_config2report = @nReportRowId
   and version = @nWhichVersion;
end;

go

/*
	exec rwf_sp_setReportColumnConfigAsActive	@sReportId='booking_register', @nReportType = 0, @nWhichVersion=0; 
*/	
