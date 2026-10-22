



/* 
	Date			: 24-06-2024
	Condig Id	: SelectCommonOtherVendor-Version-0
	Description	: Get Other vendor (petrol pump)
*/
set quoted_identifier on

if exists(select 1 from s_combo_dialog_config where lower(id) = 'SelectPreCntrCntFromBranch' and version = 0)
begin
   delete from s_combo_dialog_config where lower(id) = 'SelectPreCntrCntFromBranch' and version = 0;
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
	'SelectPreCntrCntFromBranch', 0, 0, 0, 1,'Select Controlng From Branch for Pre Cntr',
	2, 1, 200, 0,
	'[{ "title": "Branch Name", "data": "Text", "width": 150 }]', 
	1,'',
	'lgt_sp_SelectPreCntrCntFromBranch'	
);

go

