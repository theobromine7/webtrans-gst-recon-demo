/*
	Date			: 14-06-2026
	Config Id		: SelectFromAreaEmptyRun / SelectToAreaEmptyRun - Version 0
	Description		: Empty Run From/To area combo dialog configs for Trip Closing entry.
*/
SET QUOTED_IDENTIFIER ON

IF EXISTS (SELECT 1 FROM s_combo_dialog_config WHERE LOWER(id) = 'selectfromareaemptyrun' AND version = 0)
BEGIN
	DELETE FROM s_combo_dialog_config WHERE LOWER(id) = 'selectfromareaemptyrun' AND version = 0;
END

GO

INSERT INTO s_combo_dialog_config (
	id, combo_dialog_mode, is_dual_setup, version, active, title,
	user_search_text_min_size, go_to_page_no, data_page_size, is_multi_select,
	data_view_columns,
	method_type, cs_method_id,
	sql_query
)
VALUES
(
	'SelectFromAreaEmptyRun', 0, 0, 0, 1, 'Select From Area',
	2, 1, 200, 0,
	'[
		{ "title": "Area Name", "data": "Text", "width": 180 },
		{ "title": "Pincode", "data": "Pincode", "width": 130 },
		{ "title": "City", "data": "City_Text", "width": 150 },
		{ "title": "State", "data": "State", "width": 150 }
	]',
	1, '',
	'lgt_sp_SelectFleetArea'
);

GO

IF EXISTS (SELECT 1 FROM s_combo_dialog_config WHERE LOWER(id) = 'selecttoareaemptyrun' AND version = 0)
BEGIN
	DELETE FROM s_combo_dialog_config WHERE LOWER(id) = 'selecttoareaemptyrun' AND version = 0;
END

GO

INSERT INTO s_combo_dialog_config (
	id, combo_dialog_mode, is_dual_setup, version, active, title,
	user_search_text_min_size, go_to_page_no, data_page_size, is_multi_select,
	data_view_columns,
	method_type, cs_method_id,
	sql_query
)
VALUES
(
	'SelectToAreaEmptyRun', 0, 0, 0, 1, 'Select To Area',
	2, 1, 200, 0,
	'[
		{ "title": "Area Name", "data": "Text", "width": 180 },
		{ "title": "Pincode", "data": "Pincode", "width": 130 },
		{ "title": "City", "data": "City_Text", "width": 150 },
		{ "title": "State", "data": "State", "width": 150 }
	]',
	1, '',
	'lgt_sp_SelectFleetArea'
);

GO
