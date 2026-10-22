/*
	Webtrans migration: Rafai WF combo dialogs system sample data for development and unit testing 
	Version: Initial data, this data can be retained for certain time and deleted
	Date: 13-Sept-2023	
*/
truncate table s_combo_dialog_config;
go

insert into s_combo_dialog_config (
	id, combo_dialog_mode, is_dual_setup, version, active, title,
	user_search_text_min_size, go_to_page_no, data_page_size, is_multi_select,
	data_view_columns,
	method_type, cs_method_id,
	sql_query
)	
values
(
	'ComboPoc', 0, 1, 0, 1,'POC Dual Config Setup for Combo',
	3, 1, 200, 0,
	'[{ "title": "Branch Name", "data": "Text", "width": 150 }, 
	 { "title": "Branch Id", "data": "BranchId", "width": 120 }, 
	 { "title": "Branch Type", "data": "BranchType", "width": 120 }]',
	1,'',
	'lgt_sp_poc_combo_sp_1'	
);

insert into s_combo_dialog_config (
	id, combo_dialog_mode, is_dual_setup, version, active, title,
	user_search_text_min_size, go_to_page_no, data_page_size, is_multi_select,
	data_view_columns,
	method_type, cs_method_id,
	sql_query
)	
values
(
	'ComboPoc', 1, 1, 0, 1,'POC Dual Config Setup for Dialog',
	2, 1, 200, 0,
	'[{ "title": "Customer Name", "data": "Text", "width": 150 }, 
	 { "title": "Type", "data": "CustType", "width": 120 }, 
	 { "title": "Address", "data": "AddressText", "width": 200 }]',
	1,'',
	'lgt_sp_poc_combo_sp_2'	
);

insert into s_combo_dialog_config (
	id, combo_dialog_mode, is_dual_setup, version, active, title,
	user_search_text_min_size, go_to_page_no, data_page_size, is_multi_select,
	data_view_columns,
	method_type, cs_method_id,
	sql_query
)	
values
(
	'SelectGcListAvailableForGdm', 1, 0, 0, 1,'POC Select Data Dialog 2',
	2, 1, 100000, 1,
	'[
		 { "title": "LR Id", "data": "Text", "width": 50 }, 
		 { "title": "LR Created Date", "data": "creation_dt", "width": 80 }, 
		 { "title": "LR Status", "data": "elm_ref", "width": 100 },
		 { "title": "LR Consinor", "data": "consinor", "width": 150 },
		 { "title": "LR Consignee", "data": "consignee", "width": 150 }
	 ]',
	1,'',
	'lgt_sp_SelectGcListAvailableForGdm'	
);

insert into s_combo_dialog_config (
	id, combo_dialog_mode, is_dual_setup, version, active, title,
	user_search_text_min_size, go_to_page_no, data_page_size, is_multi_select,
	data_view_columns,
	method_type, cs_method_id,
	sql_query
)	
values
(
	'NotUsed1', 0, 0, 0, 1,'NotUsed1',
	3, 1, 200, 0,
	'',
	1,'',
	''	
);

insert into s_combo_dialog_config (
	id, combo_dialog_mode, is_dual_setup, version, active, title,
	user_search_text_min_size, go_to_page_no, data_page_size, is_multi_select,
	data_view_columns,
	method_type, cs_method_id,
	sql_query
)	
values
(
	'NotUsed2', 0, 0, 0, 1,'NotUsed2',
	3, 1, 200, 0,
	'',
	1,'',
	''	
);

go

