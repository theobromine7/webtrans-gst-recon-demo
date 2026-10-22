/*
	Webtrans migration: Logical SQL design to allow many versions of same logical functionality (like report, 
		CRUD save logic, serious business logic like costing, contract apply etc)
	Version	: Initial table
	Date		: 08-Oct-2025		
*/
set quoted_identifier on
go

if not exists(select 1 from sys.objects where lower(name) = 's_logical_sql_config' and upper(type) = 'U')
	create table s_logical_sql_config (
		row_id int primary key clustered identity(1,1),
		sql_logical_id varchar(200) not null,						-- 'booking register report', 'DRS save' etc
		version int not null,
		active bit not null,												-- active = 1 only for one version in each DB
		version_comments varchar(200) null,							-- make good use for documentation column
		sql_actual_name varchar(200) not null,						-- mostly actual SP name in theory it can be view also
		sql_type int not null,                                -- 0 = SP, 1 = SQL text, 2 = view etc will define 
		sql_query varchar(8000) null,                         -- sql_type = 1 then SQL query text is stored here
		create_date datetime2 not null,
		modify_date datetime2 not null
	);
else 
	print concat('Table ', 's_logical_sql_config', ' already exists');		

if exists(select 1 from sys.indexes where lower(name) = 'unique_logical_sql_config1')
	drop index unique_logical_sql_config1 on s_logical_sql_config;

create unique index unique_logical_sql_config1 
	on s_logical_sql_config(sql_logical_id)
	where active = 1;														-- only 1 version active unique index

if exists(select 1 from sys.indexes where lower(name) = 'unique_logical_sql_config2')
	drop index unique_logical_sql_config2 on s_logical_sql_config;
	
create unique index unique_logical_sql_config2 					-- one logical id cannot have same version across rows
	on s_logical_sql_config(sql_logical_id,version);
	
if exists(select 1 from sys.indexes where lower(name) = 'unique_logical_sql_config3')
	drop index unique_logical_sql_config3 on s_logical_sql_config;				
	
create unique index unique_logical_sql_config3 					-- SP or SQL object name cannot have same name across 2 rows 
	on s_logical_sql_config(sql_logical_id,sql_actual_name);	-- in same logical id
	
go

