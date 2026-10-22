/*
	Webtrans migration: Rafai WF combo dialogs system data model design 
	Version: Initial tables
	Date: 13-Sept-2023	
	
	We will follow below as conventions to make new product design standout to legacy data model:	
		m_ = master, t_ transaction, s_ system or configuration, v_ views
	We will not need any new masters or even views, though one or more system tables may get added.	
*/
SET QUOTED_IDENTIFIER ON

if not exists(select 1 from sys.objects where lower(name) = 's_combo_dialog_config' and upper(type) = 'U')
begin
   create table s_combo_dialog_config (
		row_id int primary key clustered identity(1,1),
		id varchar(80) not null,
		combo_dialog_mode int not null,     -- 0 = combo, 1 = dialog, 2 = view list
		is_dual_setup bit not null,	    	-- 0 = only single version record for combo and dialog 1 = vice versa
		version int not null,
		active bit not null,
		title varchar(255) null,
		is_combo_and_dialog bit null,
		core_element_id varchar(80) null,
		filter_handler varchar(255) null,
		close_Handler varchar(255) null,
		user_search_text varchar(80) null,
		umbrella_search_text varchar(80) null,
		user_search_text_min_size int not null,
		go_to_page_no int null,
		data_page_size int null,
		is_multi_select bit not null,
		search_parms varchar(2000) null,
		data_view_columns varchar(8000) not null,
		method_type int not null,
		cs_method_id varchar(2000) null,
		sql_query varchar(8000) not null		
   );
   
   if exists(select 1 from sys.indexes where lower(name) = 'unique_combo_dialog_config')
   	drop index unique_combo_dialog_config on s_combo_dialog_config;
   
	create unique index unique_combo_dialog_config on 
		s_combo_dialog_config(id,combo_dialog_mode)
		where active = 1;
end;   

go

