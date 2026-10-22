

IF EXISTS (
    SELECT 1
    FROM s_combo_dialog_config
    WHERE LOWER(id) = LOWER('SelectGcListAvailableForGdm_App')
      AND version = 0
)
BEGIN
    DELETE FROM s_combo_dialog_config
    WHERE LOWER(id) = LOWER('SelectGcListAvailableForGdm_App')
      AND version = 0;
END
GO

INSERT [dbo].[s_combo_dialog_config] (
    [id],
    [combo_dialog_mode],
    [is_dual_setup],
    [version],
    [active],
    [title],
    [is_combo_and_dialog],
    [core_element_id],
    [filter_handler],
    [close_Handler],
    [user_search_text],
    [umbrella_search_text],
    [user_search_text_min_size],
    [go_to_page_no],
    [data_page_size],
    [is_multi_select],
    [search_parms],
    [data_view_columns],
    [method_type],
    [cs_method_id],
    [sql_query]
)
VALUES (
    N'SelectGcListAvailableForGdm_App',
    0,
    0,
    0,
    1,
    N'Select GCs for GDM',
    0,   -- is_combo_and_dialog = 0
    NULL,
    NULL,
    NULL,
    NULL,
    NULL,
    2,
    1,
    200,
    0,   -- is_multi_select = 0
    NULL,
    N'[     
        { "title": "LR Id", "data": "Text", "width": 120 },
        { "title": "Referenceid", "data": "Referenceid", "width": 120 },
        { "title": "LR Created Date", "data": "LrCreatedDate", "width": 120 },
        { "title": "LR Status", "data": "LrStatus", "width": 120 },
        { "title": "LR To Branch", "data": "LrToBranch", "width": 120 },
        { "title": "LR Consignor", "data": "LrConsignor", "width": 150 },
        { "title": "LR Consignee", "data": "LrConsignee", "width": 150 },
        { "title": "LR Amount", "data": "LrAmount", "width": 150 },
        { "title": "LR Weight", "data": "LrTotalWeight", "width": 150 }
    ]',
    1,
    N'',
    N'lgt_sp_SelectGcListAvailableForGdm'
)
GO



