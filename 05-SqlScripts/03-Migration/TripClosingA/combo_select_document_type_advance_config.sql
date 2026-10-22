/*
	Date			: 14-06-2026
	Config Id		: SelectDocumentTypeAdvance - Version 0
	Description		: Document Number combo dialog config for Trip Closing Advance entry.
*/
SET QUOTED_IDENTIFIER ON

IF EXISTS (SELECT 1 FROM s_combo_dialog_config WHERE LOWER(id) = 'selectdocumenttypeadvance' AND version = 0)
BEGIN
	DELETE FROM s_combo_dialog_config WHERE LOWER(id) = 'selectdocumenttypeadvance' AND version = 0;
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
	'SelectDocumentTypeAdvance', 0, 0, 0, 1, 'Select Document Number',
	0, 1, 200, 0,
	'[
		{ "title": "Document Number", "data": "DocNo", "width": 180 },
		{ "title": "Document Type", "data": "DocType", "width": 130 }
	]',
	1, '',
	'lgt_sp_SelectDocumentTypeAdvance'
);

GO
