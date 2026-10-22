/* 
	Date			: 13-03-2024
	Condig Id	: SelectCommonBankName-Version-0
	Description	: Generic Bank name select 
*/
SET QUOTED_IDENTIFIER on

if exists(select 1 from s_combo_dialog_config where lower(id) = lower('SelectTemposheetApp') and version = 0)
begin
   delete from s_combo_dialog_config where lower(id) =  lower('SelectTemposheetApp') and version = 0;
end

go

INSERT [dbo].[s_combo_dialog_config] ( [id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], 
[is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], 
[user_search_text_min_size], [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], 
[cs_method_id], [sql_query]) VALUES ( N'SelectTemposheetApp', 0, 0, 0, 1, N'Select Temposheet for Settlement', NULL, NULL, NULL, NULL, NULL, 
NULL, 2, 1, 200, 0, NULL,  N'[{ "title": "DRS No", "data": "Text", "width": 170 },    
{ "title": "Godown Name", "data": "GodownName", "width": 170 }, 
{ "title": "Vehicle", "data": "rto_no", "width": 150 }]', 1, N'', N'lgt_sp_SelectTemposheet_App')

go
