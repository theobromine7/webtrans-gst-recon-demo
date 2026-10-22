/* 
	Date			: 13-03-2024
	Condig Id	: SelectGenericNonLoginBranch1-Version-0
	Description	: Generic Non Login Branch Select 
*/
SET QUOTED_IDENTIFIER ON

if exists(select 1 from s_combo_dialog_config where lower(id) = 'SelectGenericNonLoginBranch2' and version = 0)
begin
   delete from s_combo_dialog_config where lower(id) = 'SelectGenericNonLoginBranch2' and version = 0;
end

go

insert into s_combo_dialog_config (
	id, combo_dialog_mode, is_dual_setup, version, active, title,
	user_search_text_min_size, go_to_page_no, data_page_size, is_multi_select,
	data_view_columns,
	method_type, cs_method_id,
	sql_query
)	
values
(
	'SelectGenericNonLoginBranch2', 0, 0, 0, 1,'Select Branch',
	2, 1, 200, 0,
	'[{ "title": "Branch Name", "data": "Text", "width": 150 }, 
	 { "title": "Branch Id", "data": "BranchId", "width": 120 }, 
	 { "title": "Branch Type", "data": "BranchType", "width": 120 }]',
	1,'',
	'lgt_sp_SelectGdmToBranch'	
);

go
