/*
	Webtrans migration: TMS dashboard logical SQL ids all in one script
	Version	: Initial
	Date		: 26-Feb-2026, 02-March-2026		
*/

-- portlet = tms_base_statistics
declare @sLogicalSqlId varchar(200) = 'dsh_tms_base_statistics';

if not exists (select 1 from s_logical_sql_config where sql_logical_id=@sLogicalSqlId and version = 0) begin
	insert into s_logical_sql_config
	(sql_logical_id,version,active,version_comments,sql_actual_name,sql_type,sql_query,create_date,modify_date)
	values
	(@sLogicalSqlId,0,1,'standard version not for specific client','lgt_dsh_sp_tms_base_statistics',0,null,getdate(),getdate());
	print concat(@sLogicalSqlId , ' version "', cast(0 as varchar), '" configuration data is inserted');
end else 
	print concat(@sLogicalSqlId, ' version "', cast(0 as varchar), '" already exists');

-- portlet = tms_shipment_trend
set @sLogicalSqlId = 'dsh_tms_shipment_trend';

if not exists (select 1 from s_logical_sql_config where sql_logical_id=@sLogicalSqlId and version = 0) begin
	insert into s_logical_sql_config
	(sql_logical_id,version,active,version_comments,sql_actual_name,sql_type,sql_query,create_date,modify_date)
	values
	(@sLogicalSqlId,0,1,'standard version not for specific client','lgt_dsh_sp_tms_shipment_trend',0,null,getdate(),getdate());
	print concat(@sLogicalSqlId , ' version "', cast(0 as varchar), '" configuration data is inserted');
end else 
	print concat(@sLogicalSqlId, ' version "', cast(0 as varchar), '" already exists');

-- portlet = tms_godown_stock
set @sLogicalSqlId =  'dsh_tms_godown_stock';

if not exists (select 1 from s_logical_sql_config where sql_logical_id=@sLogicalSqlId and version = 0) begin
	insert into s_logical_sql_config
	(sql_logical_id,version,active,version_comments,sql_actual_name,sql_type,sql_query,create_date,modify_date)
	values
	(@sLogicalSqlId,0,1,'standard version not for specific client','lgt_dsh_sp_tms_godown_stock',0,null,getdate(),getdate());
	print concat(@sLogicalSqlId , ' version "', cast(0 as varchar), '" configuration data is inserted');
end else 
	print concat(@sLogicalSqlId, ' version "', cast(0 as varchar), '" already exists');

-- portlet = tms_branch_target
set @sLogicalSqlId = 'dsh_tms_branch_target';

if not exists (select 1 from s_logical_sql_config where sql_logical_id=@sLogicalSqlId and version = 0) begin
	insert into s_logical_sql_config
	(sql_logical_id,version,active,version_comments,sql_actual_name,sql_type,sql_query,create_date,modify_date)
	values
	(@sLogicalSqlId,0,1,'standard version not for specific client','lgt_dsh_sp_tms_branch_target',0,null,getdate(),getdate());
	print concat(@sLogicalSqlId , ' version "', cast(0 as varchar), '" configuration data is inserted');
end else 
	print concat(@sLogicalSqlId, ' version "', cast(0 as varchar), '" already exists');

-- portlet = tms_expected_vehicles
set @sLogicalSqlId = 'dsh_tms_expected_vehicles';

if not exists (select 1 from s_logical_sql_config where sql_logical_id=@sLogicalSqlId and version = 0) begin
	insert into s_logical_sql_config
	(sql_logical_id,version,active,version_comments,sql_actual_name,sql_type,sql_query,create_date,modify_date)
	values
	(@sLogicalSqlId,0,1,'standard version not for specific client','lgt_dsh_sp_tms_expected_vehicles',0,null,getdate(),getdate());
	print concat(@sLogicalSqlId , ' version "', cast(0 as varchar), '" configuration data is inserted');
end else 
	print concat(@sLogicalSqlId, ' version "', cast(0 as varchar), '" already exists');

-- portlet = tms_parked_vehicles
set @sLogicalSqlId = 'dsh_tms_parked_vehicles';

if not exists (select 1 from s_logical_sql_config where sql_logical_id=@sLogicalSqlId and version = 0) begin
	insert into s_logical_sql_config
	(sql_logical_id,version,active,version_comments,sql_actual_name,sql_type,sql_query,create_date,modify_date)
	values
	(@sLogicalSqlId,0,1,'standard version not for specific client','lgt_dsh_sp_tms_parked_vehicles',0,null,getdate(),getdate());
	print concat(@sLogicalSqlId , ' version "', cast(0 as varchar), '" configuration data is inserted');
end else 
	print concat(@sLogicalSqlId, ' version "', cast(0 as varchar), '" already exists');

-- portlet = tms_operational_alerts
set @sLogicalSqlId = 'dsh_tms_operational_alerts';

if not exists (select 1 from s_logical_sql_config where sql_logical_id=@sLogicalSqlId and version = 0) begin
	insert into s_logical_sql_config
	(sql_logical_id,version,active,version_comments,sql_actual_name,sql_type,sql_query,create_date,modify_date)
	values
	(@sLogicalSqlId,0,1,'standard version not for specific client','lgt_dsh_sp_tms_operational_alerts',0,null,getdate(),getdate());
	print concat(@sLogicalSqlId , ' version "', cast(0 as varchar), '" configuration data is inserted');
end else 
	print concat(@sLogicalSqlId, ' version "', cast(0 as varchar), '" already exists');

	set @sLogicalSqlId = 'dsh_tms_billing_statistics'
if not exists (select 1 from s_logical_sql_config where sql_logical_id=@sLogicalSqlId and version = 0) begin
	insert into s_logical_sql_config
	(sql_logical_id,version,active,version_comments,sql_actual_name,sql_type,sql_query,create_date,modify_date)
	values
	(@sLogicalSqlId,0,1,'standard version not for specific client','lgt_dsh_sp_tms_billing_statistics',0,null,getdate(),getdate());
	print concat(@sLogicalSqlId , ' version "', cast(0 as varchar), '" configuration data is inserted');
end else 
	print concat(@sLogicalSqlId, ' version "', cast(0 as varchar), '" already exists');

	
	set @sLogicalSqlId = 'dsh_tms_recovery_statistics'
if not exists (select 1 from s_logical_sql_config where sql_logical_id=@sLogicalSqlId and version = 0) begin
	insert into s_logical_sql_config
	(sql_logical_id,version,active,version_comments,sql_actual_name,sql_type,sql_query,create_date,modify_date)
	values
	(@sLogicalSqlId,0,1,'standard version not for specific client','lgt_dsh_sp_tms_recovery_statistics',0,null,getdate(),getdate());
	print concat(@sLogicalSqlId , ' version "', cast(0 as varchar), '" configuration data is inserted');
end else 
	print concat(@sLogicalSqlId, ' version "', cast(0 as varchar), '" already exists');

	set @sLogicalSqlId = 'dsh_tms_kpi_statistics'
if not exists (select 1 from s_logical_sql_config where sql_logical_id=@sLogicalSqlId and version = 0) begin
	insert into s_logical_sql_config
	(sql_logical_id,version,active,version_comments,sql_actual_name,sql_type,sql_query,create_date,modify_date)
	values
	(@sLogicalSqlId,0,1,'standard version not for specific client','lgt_dsh_sp_tms_kpi_statistics',0,null,getdate(),getdate());
	print concat(@sLogicalSqlId , ' version "', cast(0 as varchar), '" configuration data is inserted');
end else 
	print concat(@sLogicalSqlId, ' version "', cast(0 as varchar), '" already exists');

	set @sLogicalSqlId = 'dsh_tms_costing_statistics'
if not exists (select 1 from s_logical_sql_config where sql_logical_id=@sLogicalSqlId and version = 0) begin
	insert into s_logical_sql_config
	(sql_logical_id,version,active,version_comments,sql_actual_name,sql_type,sql_query,create_date,modify_date)
	values
	(@sLogicalSqlId,0,1,'standard version not for specific client','lgt_dsh_sp_tms_costing_statistics',0,null,getdate(),getdate());
	print concat(@sLogicalSqlId , ' version "', cast(0 as varchar), '" configuration data is inserted');
end else 
	print concat(@sLogicalSqlId, ' version "', cast(0 as varchar), '" already exists');

	set @sLogicalSqlId = 'dsh_tms_payable_statistics'
if not exists (select 1 from s_logical_sql_config where sql_logical_id=@sLogicalSqlId and version = 0) begin
	insert into s_logical_sql_config
	(sql_logical_id,version,active,version_comments,sql_actual_name,sql_type,sql_query,create_date,modify_date)
	values
	(@sLogicalSqlId,0,1,'standard version not for specific client','lgt_dsh_sp_tms_payable_statistics',0,null,getdate(),getdate());
	print concat(@sLogicalSqlId , ' version "', cast(0 as varchar), '" configuration data is inserted');
end else 
	print concat(@sLogicalSqlId, ' version "', cast(0 as varchar), '" already exists');
go
