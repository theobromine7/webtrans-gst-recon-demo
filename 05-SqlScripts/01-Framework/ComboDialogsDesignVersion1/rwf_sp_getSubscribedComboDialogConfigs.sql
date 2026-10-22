/* 
	Date			: 21-08-2023
	SP Name		: rwf_sp_getSubscribedComboDialogConfigs
	Description	: Rafai web framework combo dialogs SP to get configurations from DB
*/
if exists(select 1 from sys.objects where lower(name) = 'rwf_sp_getSubscribedComboDialogConfigs' and type = 'P')
begin
   drop procedure rwf_sp_getSubscribedComboDialogConfigs;
end

go

create procedure rwf_sp_getSubscribedComboDialogConfigs(
	@sConfigIds varchar(500)
)	
as
begin
	declare @aConfigIds table (config_id varchar(200)); 
	
	insert into @aConfigIds (config_id)
	select * from dbo.fn_String_To_Table(@sConfigIds,',',1);
	
	select
		id, combo_dialog_mode, is_dual_setup, version, active, title,
		user_search_text_min_size, go_to_page_no, data_page_size, is_multi_select,
		data_view_columns,
		method_type, cs_method_id,
		sql_query
	from s_combo_dialog_config a, @aConfigIds b
	where a.id = b.config_id
	and   a.active = 1
	order by a.id, a.combo_dialog_mode;
end;

go

/*
exec rwf_sp_getSubscribedComboDialogConfigs @sConfigIds='combopoc,notused1';

go
*/
