IF EXISTS(
    SELECT 1 
    FROM s_combo_dialog_config 
    WHERE LOWER(id) = LOWER('SelectDriverForLhsTransfer') AND version = 0
)
BEGIN
    DELETE FROM s_combo_dialog_config 
    WHERE LOWER(id) = LOWER('SelectDriverForLhsTransfer') AND version = 0;
END
GO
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
    N'SelectDriverForLhsTransfer',
    0, 
    0, 
    0, 
    1, 
    N'Select Driver',
    NULL, 
    NULL, 
    NULL, 
    NULL, 
    NULL, 
    NULL, 
    2,       -- min chars
    1,       -- start page
    200,     -- page size
    0,       -- single select
    NULL, 
    -- columns shown in popup
    N'[
       {"title": "Driver", "data": "Text", "width": 150}]',
    1,       -- SP method
    N'', 
    N'lgt_sp_SelectDriverForLhsTransfer'
)


select * from tbl_branch_vasuli
select * from tbl_lr_head