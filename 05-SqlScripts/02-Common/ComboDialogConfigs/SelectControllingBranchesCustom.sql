/* 
	Date			: 08-08-2025
	Condig Id	: SelectControllingBranchesCustom-Version-0
	Description	: Select single or multiple or all controlling branches generic combo - can be used any where in product
*/
SET QUOTED_IDENTIFIER ON

if exists(select 1 from s_combo_dialog_config where lower(id) = 'SelectControllingBranchesCustom' and version = 0)
begin
   delete from s_combo_dialog_config where lower(id) = 'SelectControllingBranchesCustom' and version = 0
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
	'SelectControllingBranchesCustom', 1, 0, 0, 1,'Select Clusture OU(s)',
	2, 1, 200, 1,
	'[
		 { "title": "Clusture Branch", "data": "Text", "width": 150 }, 
		 { "title": "Clusture Id", "data": "BranchId", "width": 180 } ,
		 { "title": "Zone", "data": "ZoneText", "width": 180 } ,
		 { "title": "Division", "data": "DivisionText", "width": 180 } 

	]',
	1,'',
	'lgt_sp_getControllingBranchesCustom'	
);

go
