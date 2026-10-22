-- Delete existing entry if exists
IF EXISTS(
    SELECT 1 
    FROM s_combo_dialog_config 
    WHERE LOWER(id) = LOWER('SelectReceiver') AND version = 0
)
BEGIN
    DELETE FROM s_combo_dialog_config 
    WHERE LOWER(id) = LOWER('SelectReceiver') AND version = 0;
END
GO

-- Insert new config for sender combo dialog
INSERT [dbo].[s_combo_dialog_config] 
(
    [id], [combo_dialog_mode], [is_dual_setup], [version], [active], [title], 
    [is_combo_and_dialog], [core_element_id], [filter_handler], [close_Handler], 
    [user_search_text], [umbrella_search_text], [user_search_text_min_size], 
    [go_to_page_no], [data_page_size], [is_multi_select], [search_parms], 
    [data_view_columns], [method_type], [cs_method_id], [sql_query]
)
VALUES 
(
    N'SelectReceiver',           -- Combo dialog ID
    0, 
    0, 
    0, 
    1, 
    N'Select Sender',          -- Dialog title
    NULL,                     -- identical to LHS (no combo-dialog link)
    NULL, 
    NULL, 
    NULL, 
    NULL, 
    NULL, 
    2,       -- Minimum chars to start search
    1,       -- Go to page number
    200,     -- Page size
    0,       -- Single select
    NULL, 
    N'[{"title": "Receiver Name", "data": "Text", "width": 170}]',  -- Columns (Text will be fname + mname)
    1,       -- SP method type
    N'', 
    N'lgt_sp_SelectSender'      -- Stored procedure name
)
GO
