/*
	Webtrans migration: 1st Cut combo and dialog lookup configurations need some thinking how to organize
	Version: Initial to be refined to maintain all configs across all customers
	Date: 12-Oct-2023 - initial version 
	Date: 04-Jul-2025 - Updated with a) removed trancate b) added not exist around each insert for 
	safer	run any no of times
*/
SET QUOTED_IDENTIFIER ON

/* GDM to branch select */
if not exists(select 1 from s_combo_dialog_config where lower(id) = 'SelectGdmToBranch' and version = 0) begin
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
	print concat('SelectGdmToBranch', ' configuration created');
end else 
	print concat('SelectGdmToBranch', ' configuration already exist');

/* GDM to city select */
if not exists(select 1 from s_combo_dialog_config where lower(id) = 'SelectGdmToCity' and version = 0) begin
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
	print concat('SelectGdmToCity', ' configuration created');
end else 
	print concat('SelectGdmToCity', ' configuration already exist');

/* GDM vehicle no select by combo */
if not exists(select 1 from s_combo_dialog_config where lower(id) = 'SelectGdmVehicle' and version = 0) begin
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
	print concat('SelectGdmVehicle', ' configuration created');
end else 
	print concat('SelectGdmVehicle', ' configuration already exist');

/* GDM select GC available to dispatch (for add new button click dialog) */
if not exists(select 1 from s_combo_dialog_config where lower(id) = 'SelectGcListAvailableForGdm' and version = 0) begin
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
			 { "title": "LR Created Date", "data": "LrCreatedDate", "width": 120 }, 
			 { "title": "LR Status", "data": "LrStatus", "width": 120 },
			 { "title": "LR To Branch", "data": "LrToBranch", "width": 120 },		 
			 { "title": "LR Consinor", "data": "LrConsinor", "width": 150 },
			 { "title": "LR Consignee", "data": "LrConsignee", "width": 150 },
			 { "title": "LR Amount", "data": "LrAmount", "width": 150 },
			 { "title": "LR Weight", "data": "LrTotalWeight", "width": 150 }		 
		 ]',
		1,'',
		'lgt_sp_SelectGcListAvailableForGdm'	
	);
	print concat('SelectGcListAvailableForGdm', ' configuration created');
end else 
	print concat('SelectGcListAvailableForGdm', ' configuration already exist');

/* GDM select GC available to dispatch (for add new combo) */
if not exists(select 1 from s_combo_dialog_config where lower(id) = 'SelectGcListAvailableForGdmCombo' and version = 0) begin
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
			 { "title": "LR Consinor", "data": "LrConsinor", "width": 150 },
			 { "title": "LR Consignee", "data": "LrConsignee", "width": 150 },
			 { "title": "LR Amount", "data": "LrAmount", "width": 150 },
			 { "title": "LR Weight", "data": "LrTotalWeight", "width": 150 }		 
		 ]',
		1,'',
		'lgt_sp_SelectGcListAvailableForGdm'	
	);
	print concat('SelectGcListAvailableForGdmCombo', ' configuration created');
end else 
	print concat('SelectGcListAvailableForGdmCombo', ' configuration already exist');

/* Select contact common for all contact selection in all product? */
if not exists(select 1 from s_combo_dialog_config where lower(id) = 'SelectCommonContactLoader' and version = 0) begin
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
	print concat('SelectCommonContactLoader', ' configuration created');
end else 
	print concat('SelectCommonContactLoader', ' configuration already exist');

if not exists(select 1 from s_combo_dialog_config where lower(id) = 'SelectCommonContactSupervisor' and version = 0) begin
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
	print concat('SelectCommonContactSupervisor', ' configuration created');
end else 
	print concat('SelectCommonContactSupervisor', ' configuration already exist');

/* Select vehicle vendor  common for all vehicle agent selection in all product? */
if not exists(select 1 from s_combo_dialog_config where lower(id) = 'SelectCommonVehicleVendor' and version = 0) begin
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
	print concat('SelectCommonVehicleVendor', ' configuration created');
end else 
	print concat('SelectCommonVehicleVendor', ' configuration already exist');

/* Select vehicle type  common for all vehicle type selection in all product? */
if not exists(select 1 from s_combo_dialog_config where lower(id) = 'SelectCommonVehicleType' and version = 0) begin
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
	print concat('SelectCommonVehicleType', ' configuration created');
end else 
	print concat('SelectCommonVehicleType', ' configuration already exist');

go

