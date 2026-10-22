/* 
	Date			: 09-05-2025
	Condig Id	: SelectGcListAvailableForDrsCommonCombo-Version-0
	Description	: Select GC list a) Combo b) Select via Dialog too. Just two files for technical reasons
	View Columns: [Text,LrCreatedDate,LrConsignee,LrAmount]
*/
SET QUOTED_IDENTIFIER ON

if exists(select 1 from s_combo_dialog_config where lower(id) = 'SelectGcListAvailableForDrsCommonModal' and version = 0)
begin
   delete from s_combo_dialog_config where lower(id) = 'SelectGcListAvailableForDrsCommonModal' and version = 0;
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
	'SelectGcListAvailableForDrsCommonModal', 0, 0, 0, 1,'Select GC List for DRS',
	2, 1, 200, 0,
	'[
	{ "title": "LR ID", "data": "Text", "width": 120 }, 
	{ "title": "LR Created Date", "data": "LrCreatedDate", "width": 120 },
	{ "title": "LR Consignee", "data": "LrConsignee", "width": 150 },
	{ "title": "LR Amount", "data": "LrAmount", "width": 150 }
	]',
	1,'',
	'lgt_sp_SelectGcListAvailableForDrsCommon'	
);

go


