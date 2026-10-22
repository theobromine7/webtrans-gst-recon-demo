
declare @sLogicalSqlId varchar(200) = 'rpt_pendingDrsForSettlement_grid';

if not exists (select 1 from s_logical_sql_config where sql_logical_id='rpt_pendingDrsForSettlement_grid' and version = 0) begin
	insert into s_logical_sql_config
	(sql_logical_id,version,active,version_comments,sql_actual_name,sql_type,sql_query,create_date,modify_date)
	values
	(@sLogicalSqlId,0,1,'standard version not for specific client','lgt_rpt_pendingDrsForSettlement',0,null,getdate(),getdate());
	print concat(@sLogicalSqlId , ' version "', cast(0 as varchar), '" configuration data is inserted');
end else 
	print concat(@sLogicalSqlId, ' version "', cast(0 as varchar), '" already exists');



go

