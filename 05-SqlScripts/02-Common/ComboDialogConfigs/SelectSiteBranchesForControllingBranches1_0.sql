/* 
	Date			: 08-08-2025
	Condig Id	: SelectSiteBranchesForControllingBranches1-Version-0  (Blind copy of SelectSiteBranchesForControllingBranches)
	Description	: Select single or multiple or all site branches for given controlling branches generic combo - can be used any where in product
*/
SET QUOTED_IDENTIFIER ON

if exists(select 1 from s_combo_dialog_config where lower(id) = 'SelectSiteBranchesForControllingBranches1' and version = 0)
begin
   delete from s_combo_dialog_config where lower(id) = 'SelectSiteBranchesForControllingBranches1' and version = 0
end

go

-- Code	Text	BranchId	BranchType	ControllingBranch
insert into s_combo_dialog_config (
	id, combo_dialog_mode, is_dual_setup, version, active, title,
	user_search_text_min_size, go_to_page_no, data_page_size, is_multi_select,
	data_view_columns,
	method_type, cs_method_id,
	sql_query
)	
values
(
	'SelectSiteBranchesForControllingBranches1', 1, 0, 0, 1,'Select Branch(s) Under Controlling Branch(s)',
	2, 1, 200, 1,
	'[
		 { "title": "Site Branch", "data": "Text", "width": 180 }, 
		 { "title": "Branch Id", "data": "BranchId", "width": 130 }, 
		 { "title": "Branch Type", "data": "BranchType", "width": 180 }, 
		 { "title": "Controlling Branch", "data": "ControllingBranchText", "width": 180 } 
	]',
	1,'',
	'lgt_sp_getSiteBranchesForControllingBranches'	
);

go
