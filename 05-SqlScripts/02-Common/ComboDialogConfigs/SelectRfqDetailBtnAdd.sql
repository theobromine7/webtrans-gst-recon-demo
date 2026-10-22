


IF EXISTS (SELECT 1 FROM s_combo_dialog_config WHERE LOWER(id) = LOWER('SelectRfqDetailBtnAdd') AND version = 0)
BEGIN
    DELETE FROM s_combo_dialog_config WHERE LOWER(id) = LOWER('SelectRfqDetailBtnAdd') AND version = 0;
END
GO

INSERT INTO [dbo].[s_combo_dialog_config] 
(
 [id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], [is_combo_and_dialog], [core_element_id],
  [filter_handler], [close_Handler], [user_search_text], [umbrella_search_text], [user_search_text_min_size], [go_to_page_no], 
[data_page_size], [is_multi_select], [search_parms], [data_view_columns], [method_type], [cs_method_id], [sql_query]
) 
VALUES 
(
 N'SelectRfqDetailBtnAdd', 1, 0, 0, 1, N'Select Transporter', NULL,NULL,
 NULL, NULL, NULL, NULL, 2,    1,    200,  1,    NULL, 
N'[  { "title": "Transporter", "data": "Text", "width": 150 },
{ "title": "Email", "data": "Email", "width": 150 }

    ]',1, N'',  N'lgt_sp_SelectRfqDetail' 
);
 
--SELECT * FROM s_combo_dialog_config WHERE id = 'SelectGcListAvailableForGdm';
 --SELECT * FROM s_combo_dialog_config WHERE id = 'SelectLrForLhsDetailBtnAdd';
-- EXEC lgt_sp_SelectNewLrForLhs @nTopRows = 10, @sUserSearchText = '', @sUmbrellaSearchText = '', @sExcludeRowIds = NULL, @sLoginBranchRowId = 0;
--