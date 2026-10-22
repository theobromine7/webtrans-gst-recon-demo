/* 
	Date			: 13-03-2024
	Condig Id	: SelectCommonBank-Version-0
	Description	: Generic Bank name select 
*/
SET QUOTED_IDENTIFIER ON

if exists(select 1 from s_combo_dialog_config where lower(id) = lower('SelectAdressToParty') and version = 0)
begin
   delete from s_combo_dialog_config where lower(id) =  lower('SelectAdressToParty') and version = 0;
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
	'SelectAdressToParty', 0, 0, 0, 1,'Select Adress',
	2, 1, 200, 0,
	'[{ "title": "Adress", "data": "Text", "width": 250 }
	,{ "title": "Pin Code", "data": "PinCode", "width": 250 }
	,{ "title": "State", "data": "SText", "width": 250 }]',
	1,'',
	'lgt_sp_SelectAdressToParty'	
);

go
