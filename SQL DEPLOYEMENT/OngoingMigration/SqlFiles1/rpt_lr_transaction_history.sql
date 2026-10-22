/*
	Webtrans migration: LR transaction history report configurable SQL sp(s)
	Version	: Initial
	Date		: 17-Dec-2025		
*/
-- Avoid same literal strings to be used too many times, as it is human error prone
declare @sLogicalSqlId varchar(200) = 'rpt_lr_transaction_history';

if not exists (select 1 from s_logical_sql_config where sql_logical_id='rpt_lr_transaction_history' and version = 0) begin
	insert into s_logical_sql_config
	(sql_logical_id,version,active,version_comments,sql_actual_name,sql_type,sql_query,create_date,modify_date)
	values
	(@sLogicalSqlId,0,1,'initial version','lgt_sp_lr_tracking_grid',0,null,getdate(),getdate());
	print concat(@sLogicalSqlId, ' version "', cast(0 as varchar), '" configuration data is inserted');
end else 
	print concat(@sLogicalSqlId, ' version "', cast(0 as varchar), '" already exists');

