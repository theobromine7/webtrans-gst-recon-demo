IF EXISTS(
    SELECT 1 
    FROM s_combo_dialog_config 
    WHERE LOWER(id) = LOWER('SelectToCity') AND version = 0
)
BEGIN
    DELETE FROM s_combo_dialog_config 
    WHERE LOWER(id) = LOWER('SelectToCity') AND version = 0;
END
GO

INSERT INTO s_combo_dialog_config
(
    id,
    combo_dialog_mode,
    is_dual_setup,
    version,
    active,
    title,
    is_combo_and_dialog,
    core_element_id,
    filter_handler,
    close_Handler,
    user_search_text,
    umbrella_search_text,
    user_search_text_min_size,
    go_to_page_no,
    data_page_size,
    is_multi_select,
    search_parms,
    data_view_columns,
    method_type,
    cs_method_id,
    sql_query
)
VALUES
(
    N'SelectToCity',     -- id
    0,                     -- combo_dialog_mode
    0,                     -- is_dual_setup
    0,                     -- version
    1,                     -- active
    N'Select City',        -- title
    NULL,                  -- is_combo_and_dialog
    NULL,                  -- core_element_id
    NULL,                  -- filter_handler
    NULL,                  -- close_Handler
    NULL,                  -- user_search_text
    NULL,                  -- umbrella_search_text
    2,                     -- user_search_text_min_size
    1,                     -- go_to_page_no
    200,                   -- data_page_size
    0,                     -- is_multi_select
    NULL,                  -- search_parms
    N'[{"title": "City Name", "data": "Text", "width": 170}]', -- popup columns
    1,                     -- method_type (SP)
    N'',                   -- cs_method_id
    N'lgt_sp_SelectFromCity'  -- sql_query
);
GO

--SELECT * 
--FROM s_combo_dialog_config 
--WHERE id = 'SelectToCity';
