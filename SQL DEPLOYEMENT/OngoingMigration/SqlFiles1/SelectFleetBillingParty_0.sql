/* 
	Date			: 13-02-2025
	Condig Id	: SelectFleetBillingParty-Version-0
	Description	: Select Fleet Billing Party 
*/
SET QUOTED_IDENTIFIER ON

if exists(select 1 from s_combo_dialog_config where lower(id) = 'SelectFleetBillingParty' and version = 0)
begin
   delete from s_combo_dialog_config where lower(id) = 'SelectFleetBillingParty' and version = 0;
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
	'SelectFleetBillingParty', 0, 0, 0, 1,'Select Billing Party',
	2, 1, 200, 0,
	'[
		 { "title": "Party Name", "data": "Text", "width": 180 }, 
		 { "title": "Type", "data": "Type", "width": 150 } 
	]',
	1,'',
	'lgt_sp_SelectFleetBillingParty'	
);

go

