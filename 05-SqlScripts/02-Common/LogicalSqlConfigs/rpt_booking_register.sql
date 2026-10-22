/*
	Webtrans migration: booking register report configurable SQL sps
	Version	: Initial
	Date		: 24-Oct-2025		
*/

-- Avoid same literal strings to be used too many times, as it is human error prone
declare @sLogicalSqlId varchar(200) = 'rpt_booking_register';

if not exists (select 1 from s_logical_sql_config where sql_logical_id='rpt_booking_register' and version = 0) begin
	insert into s_logical_sql_config
	(sql_logical_id,version,active,version_comments,sql_actual_name,sql_type,sql_query,create_date,modify_date)
	values
	(@sLogicalSqlId,0,0,'standard version org from dnx','lgt_sp_booking_register_grid',0,null,getdate(),getdate());
	print concat(@sLogicalSqlId , ' version "', cast(0 as varchar), '" configuration data is inserted');
end else 
	print concat(@sLogicalSqlId, ' version "', cast(0 as varchar), '" already exists');

if not exists (select 1 from s_logical_sql_config where sql_logical_id='rpt_booking_register' and version = 1) begin
	insert into s_logical_sql_config
	(sql_logical_id,version,active,version_comments,sql_actual_name,sql_type,sql_query,create_date,modify_date)
	values
	(@sLogicalSqlId,1,0,'BATCO version with extendeded data model','lgt_sp_booking_register_grid_custom1',0,null,getdate(),getdate());
	print concat(@sLogicalSqlId , ' version "', cast(1 as varchar), '" configuration data is inserted');
end else 
	print concat(@sLogicalSqlId, ' version "', cast(1 as varchar), '" already exists');

if not exists (select 1 from s_logical_sql_config where sql_logical_id='rpt_booking_register' and version = 2) begin
	insert into s_logical_sql_config
	(sql_logical_id,version,active,version_comments,sql_actual_name,sql_type,sql_query,create_date,modify_date)
	values
	(@sLogicalSqlId,2,0,'CTS version with extendeded data model','lgt_sp_booking_register_grid_custom2',0,null,getdate(),getdate());
	print concat(@sLogicalSqlId , ' version "', cast(2 as varchar), '" configuration data is inserted');
end else 
	print concat(@sLogicalSqlId, ' version "', cast(2 as varchar), '" already exists');

	if not exists (select 1 from s_logical_sql_config where sql_logical_id='rpt_booking_register' and version = 3) begin
	insert into s_logical_sql_config
	(sql_logical_id,version,active,version_comments,sql_actual_name,sql_type,sql_query,create_date,modify_date)
	values
	(@sLogicalSqlId,3,0,'NWC version with extendeded data model','lgt_sp_booking_register_grid_custom3',0,null,getdate(),getdate());
	print concat(@sLogicalSqlId , ' version "', cast(3 as varchar), '" configuration data is inserted');
end else 
	print concat(@sLogicalSqlId, ' version "', cast(3 as varchar), '" already exists');

if not exists (select 1 from s_logical_sql_config where sql_logical_id='rpt_booking_register' and version = 4) begin
	insert into s_logical_sql_config
	(sql_logical_id,version,active,version_comments,sql_actual_name,sql_type,sql_query,create_date,modify_date)
	values
	(@sLogicalSqlId,4,0,'JTPL version with extendeded data model','lgt_sp_booking_register_grid_custom4',0,null,getdate(),getdate());
	print concat(@sLogicalSqlId , ' version "', cast(4 as varchar), '" configuration data is inserted');
end else 
	print concat(@sLogicalSqlId, ' version "', cast(4 as varchar), '" already exists');

	
if not exists (select 1 from s_logical_sql_config where sql_logical_id='rpt_booking_register' and version = 5) begin
	insert into s_logical_sql_config
	(sql_logical_id,version,active,version_comments,sql_actual_name,sql_type,sql_query,create_date,modify_date)
	values
	(@sLogicalSqlId,5,0,'Rajkamal version with extendeded data model','lgt_sp_booking_register_grid_custom5',0,null,getdate(),getdate());
	print concat(@sLogicalSqlId , ' version "', cast(5 as varchar), '" configuration data is inserted');
end else 
	print concat(@sLogicalSqlId, ' version "', cast(5 as varchar), '" already exists');

	if not exists (select 1 from s_logical_sql_config where sql_logical_id='rpt_booking_register' and version = 6) begin
	insert into s_logical_sql_config
	(sql_logical_id,version,active,version_comments,sql_actual_name,sql_type,sql_query,create_date,modify_date)
	values
	(@sLogicalSqlId,6,0,'Pragati version with extendeded data model','lgt_sp_booking_register_grid_custom6',0,null,getdate(),getdate());
	print concat(@sLogicalSqlId , ' version "', cast(6 as varchar), '" configuration data is inserted');
end else 
	print concat(@sLogicalSqlId, ' version "', cast(6 as varchar), '" already exists');

	if not exists (select 1 from s_logical_sql_config where sql_logical_id='rpt_booking_register' and version = 7) begin
	insert into s_logical_sql_config
	(sql_logical_id,version,active,version_comments,sql_actual_name,sql_type,sql_query,create_date,modify_date)
	values
	(@sLogicalSqlId,7,0,'Jaypee version with extendeded data model','lgt_sp_booking_register_grid_custom7',0,null,getdate(),getdate());
	print concat(@sLogicalSqlId , ' version "', cast(7 as varchar), '" configuration data is inserted');
end else 
	print concat(@sLogicalSqlId, ' version "', cast(7 as varchar), '" already exists');

	if not exists (select 1 from s_logical_sql_config where sql_logical_id='rpt_booking_register' and version = 8) begin
	insert into s_logical_sql_config
	(sql_logical_id,version,active,version_comments,sql_actual_name,sql_type,sql_query,create_date,modify_date)
	values
	(@sLogicalSqlId,8,0,'SVL version with extendeded data model','lgt_sp_booking_register_grid_custom8',0,null,getdate(),getdate());
	print concat(@sLogicalSqlId , ' version "', cast(8 as varchar), '" configuration data is inserted');
end else 
	print concat(@sLogicalSqlId, ' version "', cast(8 as varchar), '" already exists');

	if not exists (select 1 from s_logical_sql_config where sql_logical_id='rpt_booking_register' and version = 9) begin
	insert into s_logical_sql_config
	(sql_logical_id,version,active,version_comments,sql_actual_name,sql_type,sql_query,create_date,modify_date)
	values
	(@sLogicalSqlId,9,0,'Bhavana version with extendeded data model','lgt_sp_booking_register_grid_custom9',0,null,getdate(),getdate());
	print concat(@sLogicalSqlId , ' version "', cast(9 as varchar), '" configuration data is inserted');
end else 
	print concat(@sLogicalSqlId, ' version "', cast(9 as varchar), '" already exists');

	if not exists (select 1 from s_logical_sql_config where sql_logical_id='rpt_booking_register' and version = 10) begin
	insert into s_logical_sql_config
	(sql_logical_id,version,active,version_comments,sql_actual_name,sql_type,sql_query,create_date,modify_date)
	values
	(@sLogicalSqlId,10,0,'BD Transport version with extendeded data model','lgt_sp_booking_register_grid_custom10',0,null,getdate(),getdate());
	print concat(@sLogicalSqlId , ' version "', cast(10 as varchar), '" configuration data is inserted');
end else 
	print concat(@sLogicalSqlId, ' version "', cast(10 as varchar), '" already exists');
go

