create table tbl_contract_head_franchise(
row_id int,
contract_id varchar(50),
customer2bus_cust int,
[description] varchar(100),
[start_date] datetime,
end_date datetime,
branch2branch int,
status2app_elm int,
ratetype2app_elm int,
create_date datetime,
modify_date datetime,
create_user varchar(50),
modify_user varchar(50)
);
create table tbl_contract_details_franchise(
row_id int,
contract_id2contract_head int,
geo_scope2app_elm int,
from_location int,
to_location int,
transport_mode2app_elm int,
charge2charge_head int,
km_start int,
km_end int,
weight_start int,
weight_end int,
charge_unit2app_elm int,
charge_apply_type2app_elm int,
rate_amount float,
consignor2bus_cust int,
consignee2bus_cust int	
);