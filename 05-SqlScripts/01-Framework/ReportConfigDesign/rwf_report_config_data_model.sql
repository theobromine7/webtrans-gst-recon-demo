/*
	Webtrans migration: Rafai reports configuration system data model design 
	Version: Initial tables
	Date: 15-Dec-2025, 25-Feb-2026		
*/
set quoted_identifier on

if not exists(select 1 from sys.objects where lower(name) = 's_report_config' and upper(type) = 'U')
begin
   create table s_report_config (
		row_id int primary key clustered identity(1,1),
		report_id varchar(200) not null,
		report_type int not null,     		-- 0 = grid, 1 = dashboard, more can see as needed
		active bit not null,						-- 1 = framework fetch only active reports
		title varchar(255) not null,  
		logical_sql_id varchar(200) not null,
		pageload_method_name varchar(200) not null,
		comments varchar(8000) null,
		create_date datetime2 not null,
		modify_date datetime2 not null
   );
   
   if exists(select 1 from sys.indexes where lower(name) = 'unique_report_config')
   	drop index unique_report_config on s_report_config;
   
	create unique index unique_report_config on 
		s_report_config(report_id,report_type);
end;

go

if not exists(select 1 from sys.objects where lower(name) = 's_report_column_config' and upper(type) = 'U')
begin
   create table s_report_column_config (
		row_id int primary key clustered identity(1,1),
		column_config2report int not null,
		version int not null default 0,
		active bit not null,
		column_definations varchar(8000) not null,
		report_unique_column varchar(80) null,
		comments varchar(8000) null,
		create_date datetime2 not null,
		modify_date datetime2 not null		
   );
   
   if exists(select 1 from sys.indexes where lower(name) = 'unique_report_column_config')
   	drop index unique_report_column_config on s_report_column_config;
   
	create unique index unique_report_column_config on 
		s_report_column_config(column_config2report)
		where active = 1;

   if exists(select 1 from sys.indexes where lower(name) = 'unique_report_column_version')
   	drop index unique_report_column_version on s_report_column_config;
		
	create unique index unique_report_column_version on 
		s_report_column_config(column_config2report,version);		
end;

go

-- 25-Feb-2026 extended new table for dashboard management		
if not exists(select 1 from sys.objects where lower(name) = 's_dashboard_portlet_config' and upper(type) = 'U')
begin
   create table s_dashboard_portlet_config (
		row_id int primary key clustered identity(1,1),
		portlet_config2dashboard int not null,		
		portlet_id varchar(80) not null, 
		portlet_title varchar(500) not null,
		-- 0 = graph, 1 - grid, 2 - statistical info
		portlet_type int not null,                       
		--version int not null default 0,
		--active bit not null default 0,
		highlevel_drilldown_spec varchar(500) null,
		lowlevel_drilldown_spec varchar(500) null,
		logical_sql_id varchar(200) not null,
		std_sql_parms varchar(800) not null,
		column_definations varchar(8000) not null,
		comments varchar(8000) null,
		create_date datetime2 not null,
		modify_date datetime2 not null		
   );
   
   if exists(select 1 from sys.indexes where lower(name) = 'unique_portlet_config')
   	drop index unique_portlet_config on s_dashboard_portlet_config;
   
	create unique index unique_portlet_config on 
		s_dashboard_portlet_config(portlet_config2dashboard, portlet_id);
end;

go

