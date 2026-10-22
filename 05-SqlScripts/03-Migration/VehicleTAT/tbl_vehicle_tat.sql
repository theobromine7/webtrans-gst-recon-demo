IF NOT EXISTS (
    select 1 
    from sys.tables 
    WHERE name = 'tbl_vehicle_tat'
      AND schema_id = SCHEMA_ID('dbo')
)
BEGIN
create table tbl_vehicle_tat
(
row_id int primary key,
from_branch2branch int,
to_branch2branch int,
from_city2city int,
to_city2city int,
from_km float,
to_km float,
customer2bus_cust int,
vehicle_type2vehicle_type int,
tatdays_internal int,
tatdays_customer int,
DktFlag int
)
END





