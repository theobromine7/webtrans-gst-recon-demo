/* 
	Date			: 28-02-2024
	Condig Id	: SelectGdmListAvailableForLhs-Version-0
	Description	: Fetch GDMs available for loading into LHS 
*/
SET QUOTED_IDENTIFIER ON

if exists(select 1 from s_combo_dialog_config where lower(id) = 'selectgdmlistavailableforlhsApp' and version = 0)
begin
   delete from s_combo_dialog_config where lower(id) = 'selectgdmlistavailableforlhsApp' and version = 0;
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
	N'selectgdmlistavailableforlhsApp', 1, 0, 0, 1,N'Select GDMs for LHS',
	2, 1, 100000, 1,
	N'[
		 { "title": "Gdm Id", "data": "Text", "width": 120 }, 
		 { "title": "Gdm Type", "data": "GdmType", "width": 120 }, 
		 { "title": "From Branch", "data": "GdmFromBranch_Text", "width": 120 },		 
		 { "title": "To Branch", "data": "GdmToBranch_Text", "width": 150 },
		 { "title": "Gdm Weight", "data": "GdmWeight", "width": 150 },		 		 
		 { "title": "Gdm Quantity", "data": "GdmQuantity", "width": 150 },
		 { "title": "Gdm ETA", "data": "GdmEta", "width": 150 }
	 ]',
	1,N'',
	N'lgt_sp_SelectGdmListAvailableForLhsApp'	
);

go
