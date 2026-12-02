SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO
SET ANSI_PADDING ON;
GO
SET ANSI_WARNINGS ON;
GO
SET CONCAT_NULL_YIELDS_NULL ON;
GO
SET ARITHABORT ON;
GO
SET NUMERIC_ROUNDABORT OFF;
GO
SET NOCOUNT ON;
GO

IF EXISTS (SELECT 1 FROM dbo.s_combo_dialog_config WHERE id = 'SelectGcListAvailableForFtlLhs')
BEGIN
    UPDATE dbo.s_combo_dialog_config
    SET title = 'Select FTL LRs for LHS',
        active = 1,
        is_multi_select = 1,
        data_view_columns = '[
          { "title": "LR No", "data": "Text", "width": 200 },
          { "title": "Vehicle No", "data": "VehicleRtoNo_Text", "width": 130 },
          { "title": "Vehicle Type", "data": "VehicleType_Text", "width": 130 },
          { "title": "Vehicle Vendor", "data": "VehicleVendor_Text", "width": 180 },
          { "title": "Destination City", "data": "DestinationCity_Text", "width": 140 },
          { "title": "Grand Total", "data": "LrGrandTotal", "width": 110 },
          { "title": "LR Date", "data": "LrCreatedDate", "width": 110 },
          { "title": "Status", "data": "LrStatus", "width": 100 },
          { "title": "To Branch", "data": "LrToBranch", "width": 150 },
          { "title": "Consignor", "data": "LrConsignor", "width": 180 },
          { "title": "Consignee", "data": "LrConsignee", "width": 180 }
        ]',
        method_type = 1,
        cs_method_id = '',
        sql_query = 'lgt_sp_SelectGcListAvailableForFtlLhs'
    WHERE id = 'SelectGcListAvailableForFtlLhs';
END
ELSE
BEGIN
    INSERT INTO dbo.s_combo_dialog_config
    (
        id, combo_dialog_mode, is_dual_setup, version, active, title,
        is_combo_and_dialog, core_element_id, filter_handler, close_Handler,
        user_search_text, umbrella_search_text, user_search_text_min_size,
        go_to_page_no, data_page_size, is_multi_select, search_parms,
        data_view_columns, method_type, cs_method_id, sql_query
    )
    SELECT
        'SelectGcListAvailableForFtlLhs', combo_dialog_mode, is_dual_setup, version, 1,
        'Select FTL LRs for LHS', is_combo_and_dialog, core_element_id, filter_handler,
        close_Handler, user_search_text, umbrella_search_text, user_search_text_min_size,
        go_to_page_no, data_page_size, 1, search_parms,
        '[
          { "title": "LR No", "data": "Text", "width": 200 },
          { "title": "Vehicle No", "data": "VehicleRtoNo_Text", "width": 130 },
          { "title": "Vehicle Type", "data": "VehicleType_Text", "width": 130 },
          { "title": "Vehicle Vendor", "data": "VehicleVendor_Text", "width": 180 },
          { "title": "Destination City", "data": "DestinationCity_Text", "width": 140 },
          { "title": "Grand Total", "data": "LrGrandTotal", "width": 110 },
          { "title": "LR Date", "data": "LrCreatedDate", "width": 110 },
          { "title": "Status", "data": "LrStatus", "width": 100 },
          { "title": "To Branch", "data": "LrToBranch", "width": 150 },
          { "title": "Consignor", "data": "LrConsignor", "width": 180 },
          { "title": "Consignee", "data": "LrConsignee", "width": 180 }
        ]',
        1, '', 'lgt_sp_SelectGcListAvailableForFtlLhs'
    FROM dbo.s_combo_dialog_config
    WHERE id = 'SelectGcListAvailableForGdm';
END;
GO
