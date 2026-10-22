/* 
	Date			: 07-08-2024
	Condig Id	: SelectGdmToControllingBranch-Version-0
	Description	: Fetch controlling branch for creating hub GDM
*/
SET QUOTED_IDENTIFIER ON

if exists(select 1 from s_combo_dialog_config where lower(id) = 'SelectGdmToControllingBranch' and version = 0)
begin
   delete from s_combo_dialog_config where lower(id) = 'SelectGdmToControllingBranch' and version = 0
end

go

-- Code	Text	BranchId	BranchType
insert into s_combo_dialog_config (
	id, combo_dialog_mode, is_dual_setup, version, active, title,
	user_search_text_min_size, go_to_page_no, data_page_size, is_multi_select,
	data_view_columns,
	method_type, cs_method_id,
	sql_query
)	
values
(
	'SelectGdmToControllingBranch', 0, 0, 0, 1,'Select GDM Controlling To Branch',
	2, 1, 200, 0,
	'[
		 { "title": "To Controlling Branch", "data": "Text", "width": 150 }, 
		 { "title": "Branch Id", "data": "BranchId", "width": 180 }, 
		 { "title": "Branch Type", "data": "BranchType", "width": 120 }
	]',
	1,'',
	'lgt_sp_getControllingReportingBranches'	
);

go
