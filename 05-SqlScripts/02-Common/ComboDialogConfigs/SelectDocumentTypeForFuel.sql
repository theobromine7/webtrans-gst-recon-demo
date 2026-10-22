
--select * from s_combo_dialog_config where id='SelectDocumentType'
IF EXISTS(
    SELECT 1 
    FROM s_combo_dialog_config 
    WHERE LOWER(id) = LOWER('SelectDocumentTypeForFuel') AND version = 0
)
BEGIN
    DELETE FROM s_combo_dialog_config 
    WHERE LOWER(id) = LOWER('SelectDocumentTypeForFuel') AND version = 0;
END
GO

INSERT INTO [dbo].[s_combo_dialog_config]
(
    [id], [combo_dialog_mode], [is_dual_setup], [version], [active], 
    [title], [is_combo_and_dialog], [core_element_id], [filter_handler], 
    [close_Handler], [user_search_text], [umbrella_search_text], 
    [user_search_text_min_size], [go_to_page_no], [data_page_size], 
    [is_multi_select], [search_parms], [data_view_columns], 
    [method_type], [cs_method_id], [sql_query]
)
VALUES
(
    N'SelectDocumentTypeForFuel',
    0,
    0,
    0,
    1,
    N'Select Document',
    NULL,
    NULL,
    NULL,
    NULL,
    NULL,
    NULL,
    2,
    1,
    200,
    0,
  NULL,
    N'[
        {"title":"Doc No",  "data":"DocNo",  "width":150},
        {"title":"Type",    "data":"DocType","width":100}
     ]',
    1,
    N'',
    N'lgt_sp_SelectDocumentTypeForFuel'
)
GO