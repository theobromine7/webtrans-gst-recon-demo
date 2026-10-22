/* 
   Date          : 24-10-2025
   SP Name       : rwf_sp_setSqlObjectVersionAsActive
   Description   : This SP will make version as active in customer DB
*/
if exists(select 1 from sys.objects where lower(name) = 'rwf_sp_setSqlObjectVersionAsActive' and type = 'P')
begin
   drop procedure rwf_sp_setSqlObjectVersionAsActive;
end

go

create procedure rwf_sp_setSqlObjectVersionAsActive(
	@sLogicalSqlId varchar(200),
	@nVersion int
)   
as
begin 
	if not exists (select 1 from s_logical_sql_config where sql_logical_id = @sLogicalSqlId and version = @nVersion) begin
		print concat('"', @sLogicalSqlId, '" with version ', cast(@nVersion as varchar), ' do not exist in DB'); 
		goto normal_exit;
	end

	update s_logical_sql_config set active = 0 where sql_logical_id = @sLogicalSqlId;
	update s_logical_sql_config set active = 1 where sql_logical_id = @sLogicalSqlId and version = @nVersion; 
	
	print concat('"', @sLogicalSqlId, '" with version ', cast(@nVersion as varchar), ' made active in DB'); 
	
normal_exit:	
	
end;

go

/*
	exec rwf_sp_setSqlObjectVersionAsActive @sLogicalSqlId='booking_register_report',@nVersion=2;	
*/