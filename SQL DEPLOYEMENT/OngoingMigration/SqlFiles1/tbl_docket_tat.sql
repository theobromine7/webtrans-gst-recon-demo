
create table tbl_docket_tat
(
row_id int primary key,
from_branch2branch int,
to_branch2branch int,
from_city2city int,
to_city2city int,
from_km float,
to_km float,
customer2bus_cust int,
tatdays_internal int,
tatdays_customer int,
cutoff_time time,
DktFlag int

constraint fk_from_branch foreign key(from_branch2branch) references TBL_BRANCH(row_id),
constraint fk_to_branch foreign key(to_branch2branch) references TBL_BRANCH(row_id),
constraint fk_from_city foreign key(from_city2city) references TBL_CITY(row_id),
constraint fk_to_city foreign key(to_city2city) references TBL_CITY(row_id),
constraint fk_customer foreign key(customer2bus_cust) references TBL_BUS_CUST(row_id)  
)









 