/*
   Webtrans migration: 1st Cut combo and dialog lookup configurations need some thinking how to organize
   Version: Initial to be refined to maintain all configs across all customers
   Date: 12-Oct-2023 
*/
SET QUOTED_IDENTIFIER ON

/* GDM to branch select */
if not exists (select 1 from s_combo_dialog_config where lower(id) = 'selectgdmtobranch')
   insert into s_combo_dialog_config (
      id, combo_dialog_mode, is_dual_setup, version, active, title,
      user_search_text_min_size, go_to_page_no, data_page_size, is_multi_select,
      data_view_columns,
      method_type, cs_method_id,
      sql_query
   )  
   values
   (
      'SelectGdmToBranch', 0, 0, 0, 1,'Select To Branch for GDM',
      2, 1, 200, 0,
      '[{ "title": "Branch Name", "data": "Text", "width": 150 }, 
       { "title": "Branch Id", "data": "BranchId", "width": 120 }, 
       { "title": "Branch Type", "data": "BranchType", "width": 120 }]',
      1,'',
      'lgt_sp_SelectGdmToBranch' 
   );

/* GDM to city select */
if not exists (select 1 from s_combo_dialog_config where lower(id) = 'selectgdmtocity')
   insert into s_combo_dialog_config (
      id, combo_dialog_mode, is_dual_setup, version, active, title,
      user_search_text_min_size, go_to_page_no, data_page_size, is_multi_select,
      data_view_columns,
      method_type, cs_method_id,
      sql_query
   )  
   values
   (
      'SelectGdmToCity', 0, 0, 0, 1,'Select To City for GDM',
      2, 1, 200, 0,
      '[{ "title": "City Name", "data": "Text", "width": 150 }, 
       { "title": "District", "data": "District", "width": 120 }]',
      1,'',
      'lgt_sp_SelectGdmToCity'   
   );

/* GDM vehicle no select by combo */
if not exists (select 1 from s_combo_dialog_config where lower(id) = 'selectgdmvehicle')
   insert into s_combo_dialog_config (
      id, combo_dialog_mode, is_dual_setup, version, active, title,
      user_search_text_min_size, go_to_page_no, data_page_size, is_multi_select,
      data_view_columns,
      method_type, cs_method_id,
      sql_query
   )  
   values
   (
      'SelectGdmVehicle', 0, 0, 0, 1,'Select Vehicle No for GDM',
      2, 1, 200, 0,
      '[
          { "title": "RTO No", "data": "Text", "width": 150 }, 
          { "title": "Vehicle Vendor", "data": "VehicleVendor_Text", "width": 180 }, 
          { "title": "Vehicle Type", "data": "VehicleType_Text", "width": 120 }, 
          { "title": "Transit Status", "data": "VehicleStatus_Text", "width": 180 }
      ]',
      1,'',
      'lgt_sp_SelectGdmVehicleByCombo' 
   );

/* GDM select GC available to dispatch (for add new button click dialog) */
if not exists (select 1 from s_combo_dialog_config where lower(id) = 'selectgclistavailableforgdm')
   insert into s_combo_dialog_config (
      id, combo_dialog_mode, is_dual_setup, version, active, title,
      user_search_text_min_size, go_to_page_no, data_page_size, is_multi_select,
      data_view_columns,
      method_type, cs_method_id,
      sql_query
   )  
   values
   (
      'SelectGcListAvailableForGdm', 1, 0, 0, 1,'Select GCs for GDM',
      2, 1, 100000, 1,
      '[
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
      1,'',
      'lgt_sp_SelectGcListAvailableForGdm'   
   );

/* GDM select GC available to dispatch (for add new combo) */
if not exists (select 1 from s_combo_dialog_config where lower(id) = 'selectgclistavailableforgdmcombo')
   insert into s_combo_dialog_config (
      id, combo_dialog_mode, is_dual_setup, version, active, title,
      user_search_text_min_size, go_to_page_no, data_page_size, is_multi_select,
      data_view_columns,
      method_type, cs_method_id,
      sql_query
   )  
   values
   (
      'SelectGcListAvailableForGdmCombo', 0, 0, 0, 1,'Select GCs for GDM',
      4, 1, 100000, 0,
      '[
          { "title": "LR Id", "data": "Text", "width": 120 }, 
          { "title": "LR Created Date", "data": "LrCreatedDate", "width": 120 }, 
          { "title": "LR Status", "data": "LrStatus", "width": 120 },
          { "title": "LR To Branch", "data": "LrToBranch", "width": 120 },     
          { "title": "LR Consignor", "data": "LrConsignor", "width": 150 },
          { "title": "LR Consignee", "data": "LrConsignee", "width": 150 },
          { "title": "LR Amount", "data": "LrAmount", "width": 150 },
          { "title": "LR Weight", "data": "LrTotalWeight", "width": 150 }      
       ]',
      1,'',
      'lgt_sp_SelectGcListAvailableForGdm'   
   );

/* Select contact common for all contact selection in all product? */
if not exists (select 1 from s_combo_dialog_config where lower(id) = 'selectcommoncontactloader')
   insert into s_combo_dialog_config (
      id, combo_dialog_mode, is_dual_setup, version, active, title,
      user_search_text_min_size, go_to_page_no, data_page_size, is_multi_select,
      data_view_columns,
      method_type, cs_method_id,
      sql_query
   )  
   values
   (
      'SelectCommonContactLoader', 0, 0, 0, 1,'Select Loader for GDM',
      2, 1, 200, 0,
      '[{ "title": "Contact Name", "data": "Text", "width": 170 }, 
       { "title": "Branch", "data": "Branch", "width": 150 }]', 
      1,'',
      'lgt_sp_SelectCommonContact'  
   );

if not exists (select 1 from s_combo_dialog_config where lower(id) = 'selectcommoncontactsupervisor')
   insert into s_combo_dialog_config (
      id, combo_dialog_mode, is_dual_setup, version, active, title,
      user_search_text_min_size, go_to_page_no, data_page_size, is_multi_select,
      data_view_columns,
      method_type, cs_method_id,
      sql_query
   )  
   values
   (
      'SelectCommonContactSupervisor', 0, 0, 0, 1,'Select Supervisor for GDM',
      2, 1, 200, 0,
      '[
         { "title": "Supervisor Name", "data": "Text", "width": 230 },
         { "title": "Branch Name", "data": "Branch", "width": 200 }     
      ]', 
      1,'',
      'lgt_sp_SelectCommonSupervisor'  
   );

/* Select vehicle vendor  common for all vehicle agent selection in all product? */
if not exists (select 1 from s_combo_dialog_config where lower(id) = 'selectcommonvehiclevendor')
   insert into s_combo_dialog_config (
      id, combo_dialog_mode, is_dual_setup, version, active, title,
      user_search_text_min_size, go_to_page_no, data_page_size, is_multi_select,
      data_view_columns,
      method_type, cs_method_id,
      sql_query
   )  
   values
   (
      'SelectCommonVehicleVendor', 0, 0, 0, 1,'Common config for select vehicle agent for screens',
      2, 1, 200, 0,
      '[{ "title": "Vendor Name", "data": "Text", "width": 170 }, 
       { "title": "Account", "data": "Account", "width": 200 }]', 
      1,'',
      'lgt_sp_SelectCommonVehicleVendor'  
   );

/* Select vehicle type  common for all vehicle type selection in all product? */
if not exists (select 1 from s_combo_dialog_config where lower(id) = 'selectcommonvehicletype')
   insert into s_combo_dialog_config (
      id, combo_dialog_mode, is_dual_setup, version, active, title,
      user_search_text_min_size, go_to_page_no, data_page_size, is_multi_select,
      data_view_columns,
      method_type, cs_method_id,
      sql_query
   )  
   values
   (
      'SelectCommonVehicleType', 0, 0, 0, 1,'Common config for select type for screens',
      2, 1, 200, 0,
      '[{ "title": "Vendor Name", "data": "Text", "width": 170 }, 
       { "title": "Capacity", "data": "Capacity", "width": 170 }]', 
      1,'',
      'lgt_sp_SelectCommonVehicleType' 
   );

/* POC records to be removed */
if not exists (select 1 from s_combo_dialog_config where lower(id) = 'combopoc')
   insert into s_combo_dialog_config (
      id, combo_dialog_mode, is_dual_setup, version, active, title,
      user_search_text_min_size, go_to_page_no, data_page_size, is_multi_select,
      data_view_columns,
      method_type, cs_method_id,
      sql_query
   )  
   values
   (
      'ComboPoc', 0, 0, 0, 1,'POC Dual Config Setup for Combo',
      3, 1, 200, 0,
      '[{ "title": "Branch Name", "data": "Text", "width": 150 }, 
       { "title": "Branch Id", "data": "BranchId", "width": 120 }, 
       { "title": "Branch Type", "data": "BranchType", "width": 120 }]',
      1,'',
      'lgt_sp_poc_combo_sp_1' 
   );

go

