create table tbl_contract_head_purchase(
[row_id] [int] NULL,
	[contract_id] [varchar](50) NULL,
	[customer2bus_cust] [int] NULL,
	[description] [varchar](100) NULL,
	[start_date] [datetime] NULL,
	[end_date] [datetime] NULL,
	[create_date] [datetime] NULL,
	[modify_date] [datetime] NULL,
	[create_user] [varchar](50) NULL,
	[modify_user] [varchar](50) NULL,
	[status2app_elm] [int] NULL,
	[isselfcontract] [bit] NULL,
	[branch2branch] [int] NULL
);
create table tbl_contract_details_purchase(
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