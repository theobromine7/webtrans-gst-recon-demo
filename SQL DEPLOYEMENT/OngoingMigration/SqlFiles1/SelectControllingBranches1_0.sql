/* 
	Date			: 08-08-2025
	Condig Id	: SelectControllingBranches1-Version-0  (blind copy of SelectControllingBranches due to framework limitation)
	Description	: Select single or multiple or all controlling branches generic combo - can be used any where in product
*/
SET QUOTED_IDENTIFIER ON

if exists(select 1 from s_combo_dialog_config where lower(id) = 'SelectControllingBranches1' and version = 0)
begin
   delete from s_combo_dialog_config where lower(id) = 'SelectControllingBranches1' and version = 0
end

go

-- Code	Text	BranchId
insert into s_combo_dialog_config (
	id, combo_dialog_mode, is_dual_setup, version, active, title,
	user_search_text_min_size, go_to_page_no, data_page_size, is_multi_select,
	data_view_columns,
	method_type, cs_method_id,
	sql_query
)	
values
(
	'SelectControllingBranches1', 1, 0, 0, 1,'Select Controlling Branch(s)',
	2, 1, 200, 1,
	'[
		 { "title": "Controlling Branch", "data": "Text", "width": 150 }, 
		 { "title": "Branch Id", "data": "BranchId", "width": 180 } 
	]',
	1,'',
	'lgt_sp_getControllingBranches'	
);

go
