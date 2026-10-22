Alter table tbl_contract_head_purchase
Add status2app_elm int Null;
Alter table tbl_contract_head_purchase
Add isselfcontract bit Null;
Alter table tbl_contract_head_purchase
Add branch2branch int Null;
Alter table tbl_contract_details_purchase
Add minimum_weight int Null;
Alter table tbl_contract_head_franchise
Add isselfcontract bit Null;
Alter table tbl_contract_details_franchise
Add minimum_weight int Null;
Alter table tbl_contract_details_franchise
Add ratetype2app_elm int Null;

Alter table tbl_contract_head_sales 
Add status2app_elm int Null;
Alter table tbl_contract_head_sales 
Add branch2branch int Null;
Alter table tbl_contract_head_sales 
Add isselfcontract bit Null;
Alter table tbl_contract_details_sales
Add minimum_weight int Null;