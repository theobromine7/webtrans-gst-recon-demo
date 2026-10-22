-- Delete existing entry if exists

IF EXISTS(
    SELECT 1 
    FROM s_combo_dialog_config 
    WHERE LOWER(id) = LOWER('SelectChallenNo') AND version = 0
)
BEGIN
    DELETE FROM s_combo_dialog_config 
    WHERE LOWER(id) = LOWER('SelectChallenNo') AND version = 0;
END
GO

-- Insert new config identical to SelectLHSForTollTax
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
    N'SelectChallenNo',            -- Combo dialog ID
    0, 
    0, 
    0, 
    1, 
    N'Select Challen Number',      -- Dialog title
    NULL,                     -- identical to LHS (no combo-dialog link)
    NULL, 
    NULL, 
    NULL, 
    NULL, 
    NULL, 
    2,       -- Minimum chars to start search
    1,       -- Go to page number
    200,     -- Page size
    1,       -- Single select
    NULL, 
    N'[{"title": "Challen Number", "data": "Text", "width": 170},
	{"title": "Invoice Date", "data": "InvoiceDate", "width": 170},
	{"title": "Billing Party", "data": "BillingParty_Text", "width": 170},
	{"title": "Invoice Value", "data": "InvoiceValue", "width": 170}
	
	
	]',  -- Columns
    1,       -- SP method type
    N'', 
    N'lgt_sp_SelectChallenNo'      -- Stored procedure name
)
GO

---- Optional: check the stored procedure definition
--EXEC sp_helptext lgt_sp_SelectChallenNo;
--GO

