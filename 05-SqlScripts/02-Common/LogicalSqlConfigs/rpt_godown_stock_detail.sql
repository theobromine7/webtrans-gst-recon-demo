/*
	Webtrans migration: Godown Stock report configurable SQL sps
	Version	: Initial
	Date		: 24-Dec-2025		
*/

-- Avoid same literal strings to be used too many times, as it is human error prone
declare @sLogicalSqlId varchar(200) = 'rpt_godown_stock_detail';

if not exists (select 1 from s_logical_sql_config where sql_logical_id='rpt_godown_stock_detail' and version = 0) begin
	insert into s_logical_sql_config
	(sql_logical_id,version,active,version_comments,sql_actual_name,sql_type,sql_query,create_date,modify_date)
	values
	(@sLogicalSqlId,0,1,'standard version not for specific client','lgt_sp_godown_stock_detail_grid',0,null,getdate(),getdate());
	print concat(@sLogicalSqlId , ' version "', cast(0 as varchar), '" configuration data is inserted');
end else 
	print concat(@sLogicalSqlId, ' version "', cast(0 as varchar), '" already exists');

if not exists (select 1 from s_logical_sql_config where sql_logical_id='rpt_godown_stock_detail' and version = 1) begin
	insert into s_logical_sql_config
	(sql_logical_id,version,active,version_comments,sql_actual_name,sql_type,sql_query,create_date,modify_date)
	values
	(@sLogicalSqlId,1,0,'standard version not for specific client','lgt_sp_godown_stock_detail_grid_v1',0,null,getdate(),getdate());
	print concat(@sLogicalSqlId , ' version "', cast(1 as varchar), '" configuration data is inserted');
end else 
	print concat(@sLogicalSqlId, ' version "', cast(1 as varchar), '" already exists');

go

