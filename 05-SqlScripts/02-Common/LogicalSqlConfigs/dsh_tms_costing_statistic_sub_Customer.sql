/*
	Webtrans migration: Tracking configurable SQL sps
	Version	: Initial
	Date		: 24-Dec-2025		
*/

-- Avoid same literal strings to be used too many times, as it is human error prone
declare @sLogicalSqlId varchar(200) = 'dsh_tms_costing_statistic_sub_Customer';

if not exists (select 1 from s_logical_sql_config where sql_logical_id='dsh_tms_costing_statistic_sub_Customer' and version = 0) begin
	insert into s_logical_sql_config
	(sql_logical_id,version,active,version_comments,sql_actual_name,sql_type,sql_query,create_date,modify_date)
	values
	(@sLogicalSqlId,0,1,'standard version not for specific client','lgt_dsh_sp_tms_costing_statistics_sub_Customer',0,null,getdate(),getdate());
	print concat(@sLogicalSqlId , ' version "', cast(0 as varchar), '" configuration data is inserted');
end else 
	print concat(@sLogicalSqlId, ' version "', cast(0 as varchar), '" already exists');



go

