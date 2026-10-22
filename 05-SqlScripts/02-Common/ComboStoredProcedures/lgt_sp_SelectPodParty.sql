-- Delete existing entry if exists
IF EXISTS(
    SELECT 1 
    FROM s_combo_dialog_config 
    WHERE LOWER(id) = LOWER('SelectPodParty') AND version = 0
)
BEGIN
    DELETE FROM s_combo_dialog_config 
    WHERE LOWER(id) = LOWER('SelectPodParty') AND version = 0;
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
    N'SelectPodParty',            -- Combo dialog ID
    0, 
    0, 
    0, 
    1, 
    N'Select Party',      -- Dialog title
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
    N'[{"title": "Party", "data": "Text", "width": 170}]',  -- Columns
    1,       -- SP method type
    N'', 
    N'lgt_sp_SelectPodParty'      -- Stored procedure name
)
GO
CREATE OR ALTER PROCEDURE [dbo].[lgt_sp_SelectPodParty]  
(  
    @nTopRows INT = 200,                   -- default to 200 rows (not used for OFFSET)  
    @sUserSearchText VARCHAR(30) = '%',    -- default: match all  
    @sUmbrellaSearchText VARCHAR(30) = NULL,  
    @sExcludeRowIds VARCHAR(2000) = NULL  
)  
AS  
BEGIN TRY  
    SELECT  Top(100)
        row_id AS Code,  
        cust_name AS Text  
    FROM tbl_bus_cust  
    WHERE (cust_name LIKE @sUserSearchText + '%' OR cust_name IS NULL)
      AND (@sExcludeRowIds IS NULL OR row_id NOT IN (SELECT TRY_CAST(value AS INT) FROM STRING_SPLIT(@sExcludeRowIds, ',')))
   
 ; -- return next 15 rows (26–40)
END TRY  
BEGIN CATCH  
    DECLARE @ErrMsg NVARCHAR(1000), @ErrSeverity SMALLINT, @ErrState SMALLINT;  
    SELECT @ErrMsg = ERROR_MESSAGE(), @ErrSeverity = ERROR_SEVERITY(), @ErrState = ERROR_STATE();  
    RAISERROR (@ErrMsg, @ErrSeverity, @ErrState) WITH NOWAIT;  
END CATCH
--exec lgt_sp_SelectLRNo
---- Optional: check the stored procedure definition
--EXEC sp_helptext lgt_sp_SelectLRNo;
--GO
