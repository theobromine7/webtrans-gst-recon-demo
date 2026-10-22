

IF EXISTS (SELECT 1 FROM s_combo_dialog_config WHERE LOWER(id) = LOWER('selectchallenfordetail') AND version = 0)
BEGIN
    DELETE FROM s_combo_dialog_config WHERE LOWER(id) = LOWER('selectchallenfordetail') AND version = 0;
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
 N'selectchallenfordetail', 1, 0, 0, 1, N'Select Challen', NULL,NULL,
 NULL, NULL, NULL, NULL, 2,    1,    200,  1,    NULL, 
N'[  { "title": "Challen No", "data": "Text", "width": 100 }
,{ "title": "Lr ID", "data": "LRNumbers", "width": 100 }
     ,{ "title": "Challen Satus", "data": "ChallenStatus", "width": 100 }
     ,{ "title": "Amount", "data": "TotalAmount", "width": 100 }
     ,{ "title": "Customer", "data": "Customer", "width": 100 }
    ]',1, N'',  N'lgt_sp_selectchallenfordetail' 
);
GO
--