/* 
	Date			: 08-08-2025
	Condig Id	: SelectAllBranchesForReports-Version-0
	Description	: Select single or multiple or all site branches for given controlling branches generic combo - can be used any where in product
*/
SET QUOTED_IDENTIFIER ON

if exists(select 1 from s_combo_dialog_config where lower(id) = 'selectparty_consignor_multi' and version = 0)
begin
   delete from s_combo_dialog_config where lower(id) = 'selectparty_consignor_multi' and version = 0
end

go

-- Code	Text	BranchId	BranchType	ControllingBranch
insert into s_combo_dialog_config (
	id, combo_dialog_mode, is_dual_setup, version, active, title,
	user_search_text_min_size, go_to_page_no, data_page_size, is_multi_select,
	data_view_columns,
	method_type, cs_method_id,
	sql_query
)	
values
(
	'selectparty_consignor_multi', 1, 0, 0, 1,'Select Area',
	2, 1, 200, 1,
	'[{ "title": "Consignor Name", "data": "Text", "width": 250 },
{ "title": "Address", "data": "AddressText", "width": 250 },
{ "title": "Area", "data": "AreaText", "width": 250 },
{ "title": "Supplier Type", "data": "CustType", "width": 250 }]', 1, N'', N'lgt_sp_Select_ConsignorParty')

go

