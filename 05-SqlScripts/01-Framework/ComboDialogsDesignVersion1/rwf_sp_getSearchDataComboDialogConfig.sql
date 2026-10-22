/* 
	Date			: 21-08-2023
	SP Name		: rwf_sp_getSearchDataComboDialogConfig
	Description	: Rafai web framework combo dialogs SP to get configurations from DB
*/
if exists(select 1 from sys.objects where lower(name) = 'rwf_sp_getSearchDataComboDialogConfig' and type = 'P')
begin
   drop procedure rwf_sp_getSearchDataComboDialogConfig;
end

go

create procedure rwf_sp_getSearchDataComboDialogConfig(
	@sConfigId varchar(80), 
	@nComboDialogMode int
)	
as
begin
	declare @nRowCount int = (select count(*) from s_combo_dialog_config where id = @sConfigId and combo_dialog_mode = @nComboDialogMode); 

	/* if no dialog configuration found then override input parm and look for combo configuration */
	if (@nRowCount = 0 and @nComboDialogMode = 1) begin
		print 'overriding input parm and will look for combo configuration ..';
		set @nComboDialogMode = 0;
	end;		
	
	select
		id, combo_dialog_mode, is_dual_setup, version, active, title,
		user_search_text_min_size, go_to_page_no, data_page_size, is_multi_select,
		data_view_columns,
		method_type, cs_method_id,
		sql_query
	from s_combo_dialog_config
	where id = @sConfigId
	and   combo_dialog_mode = @nComboDialogMode
	and   active = 1;
end;

go

/*
exec rwf_sp_getSearchDataComboDialogConfig @sConfigId='combopoc',@nComboDialogMode=1;

go
*/
