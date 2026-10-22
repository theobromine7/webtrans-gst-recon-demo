/* 
   Date          : 09-10-2025
   SP Name       : rwf_sp_getActualSqlSpNameOrQuery
   Description   : This SP will get all controlling branches
*/
if exists(select 1 from sys.objects where lower(name) = 'rwf_sp_getActualSqlObjectNameOrQuery' and type = 'P')
begin
   drop procedure rwf_sp_getActualSqlObjectNameOrQuery;
end

go

create procedure rwf_sp_getActualSqlObjectNameOrQuery(
	@sLogicalSqlId varchar(200)
)   
as
begin 
	select 
		row_id, sql_logical_id, version, active, sql_actual_name, sql_type, 
		isnull(version_comments,'') as version_comments, isnull(sql_query,'') as sql_query,
		create_date, modify_date
	from s_logical_sql_config 
	where sql_logical_id = @sLogicalSqlId 
	and active = 1;
end;

go

/*
	exec rwf_sp_getActualSqlObjectNameOrQuery @sLogicalSqlId='booking_register_report';
*/