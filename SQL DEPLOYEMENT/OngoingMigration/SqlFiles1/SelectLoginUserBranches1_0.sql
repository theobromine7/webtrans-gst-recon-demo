/* 
	Date			: 13-02-2025
	Condig Id	: SelectLoginUserBranches1-Version-0
	Description	: Get branches assigned to login user for booking register parms form on Angular screen 
*/
SET QUOTED_IDENTIFIER ON

if exists(select 1 from s_combo_dialog_config where lower(id) = 'SelectLoginUserBranches1' and version = 0)
begin
   delete from s_combo_dialog_config where lower(id) = 'SelectLoginUserBranches1' and version = 0;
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
	'SelectLoginUserBranches1', 1, 0, 0, 1,'Select Branches Assigned to User',
	2, 1, 200, 1,
	'[
		 { "title": "Branch Name", "data": "Text", "width": 180 }, 
		 { "title": "Login User", "data": "LoginUser", "width": 150 } 
	]',
	1,'',
	'lgt_sp_login_user_branches'	
);

go

