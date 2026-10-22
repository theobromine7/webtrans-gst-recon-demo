

IF EXISTS (SELECT 1 FROM s_combo_dialog_config WHERE LOWER(id) = LOWER('SelectBillRecieptPayment') AND version = 0)
BEGIN
    DELETE FROM s_combo_dialog_config WHERE LOWER(id) = LOWER('SelectBillRecieptPayment') AND version = 0;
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
 N'SelectBillRecieptPayment', 1, 0, 0, 1, N'Select Payment', NULL,NULL,
 NULL, NULL, NULL, NULL, 2,    1,    200,  1,    NULL, 
N'[  { "title": "Invoice No", "data": "Text", "width": 100 },
      { "title": "Invoice Date", "data": "referencedate", "width": 100 },
	  	    { "title": "Bill Amount ", "data": "amount", "width": 100 },

	    { "title": "Total Paid", "data": "Amount", "width": 100 },
		{ "title": "Balance ", "data": "Balance", "width": 100 },
		{ "title": "DebitAmt ", "data": "DebitAmount", "width": 100 },
		{ "title": "Branch Name ", "data": "Chal_createdby_branch_BRANCH_NAME", "width": 100 },
		
		{ "title": "Challan Type ", "data": "ChalType", "width": 100 },
		{ "title": "Party ", "data": "party", "width": 100 }
    ]',1, N'',  N'lgt_sp_SelectReciept_payment' 
);
GO
--{ "title": "Company ", "data": "Chal_createdfor_bus_acc_NAME", "width": 100 },
--{ "title": "Challan Type ", "data": "Chal_Type", "width": 100 },