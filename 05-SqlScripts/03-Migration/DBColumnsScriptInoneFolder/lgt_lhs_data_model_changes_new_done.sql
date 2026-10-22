/* 
	Date			: 06-02-2024
	Description	: All changes to LHS data model as needed for migration from ASPX to new architecture
	Summary 	   : tbl_lhs_head, tbl_lhs_route_seq, tbl_lhs_charges new fields added and new table tbl_lhs_advance created
*/
set quoted_identifier on

declare @sNewFields varchar(2000) = 'load_type2app_list_elm,applied_contract2cntr_head,applied_contract_id,applied_contract_count,from_city2city,tds_percentage,demand_amount,demand_approved_amount,demand_status2app_list_elm,demand_approved_date,demand_approved_user2user';
--select lower(val) from dbo.fn_String_To_Table(@sNewFields,',',1);

/* new fields (11) in tbl_lhs_head */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_lhs_head'
	and   lower(a.name) in (select lower(val) from dbo.fn_String_To_Table(@sNewFields,',',1))
)
begin
	alter table tbl_lhs_head add 
		load_type2app_list_elm int null,
		applied_contract2cntr_head int null, 
		applied_contract_id varchar(50) null, 
		applied_contract_count int null, 
		from_city2city int null,
		tds_percentage float null,
		demand_amount float null, 
		demand_approved_amount float null, 
		demand_status2app_list_elm int null, 
		demand_approved_date datetime2 null, 
		demand_approved_user2user int null;	
	print concat('new columns `',@sNewFields,'` added in table tbl_lhs_head');	
end else
	print concat('new columns `',@sNewFields,'` already exists in table tbl_lhs_head');

/* new field (2) in tbl_lhs_charges */
set @sNewFields = 'contractual_amount,applied_charge2cntr_charge_scope';
--select lower(val) from dbo.fn_String_To_Table(@sNewFields,',',1);

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_lhs_charges'
	and   lower(a.name) in (select lower(val) from dbo.fn_String_To_Table(@sNewFields,',',1))
)
begin
	alter table tbl_lhs_charges
		add contractual_amount float null, applied_charge2cntr_charge_scope int null;
	print concat('new columns `',@sNewFields,'` added in table tbl_lhs_charges');			
end else 
	print concat('new columns `', @sNewFields,'` already exist in table tbl_lhs_charges');
	
/* new fields (5) in tbl_lhs_route_seq */
set @sNewFields = 'lhs_route_status2app_list_elm,eta_hours_mins,parked_datetime,dispatched_datetime,actual_distance_traveled';
--select lower(val) from dbo.fn_String_To_Table(@sNewFields,',',1);
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_lhs_route_seq'
	and   lower(a.name) in (select lower(val) from dbo.fn_String_To_Table(@sNewFields,',',1))
)
begin	
	alter table tbl_lhs_route_seq
	add 	
		lhs_route_status2app_list_elm int null, eta_hours_mins varchar(20) null,
		parked_datetime datetime2 null, dispatched_datetime datetime2 null, 
		actual_distance_traveled float null;	
	print concat('new columns `',@sNewFields,'` added in table tbl_lhs_route_seq');	
end else
	print concat('new columns `', @sNewFields,'` already exists in table tbl_lhs_route_seq');

/* new table tbl_lhs_advance - added */
if not exists (
	select 1	from sys.objects where type = 'U' and lower(name) = 'tbl_lhs_advance'	
) begin
	create table tbl_lhs_advance (
		row_id int primary key,
		lhs_advance2lhs_head int not null,		
		amount float null,
		pay_mode2app_list_elm int not null,
		pay_date datetime2 null,
		payable_at2branch int null,
		cheque_or_trans_id varchar(30) null,
		cheque_or_trans_date datetime2 null,
		bank_name2ledger int null,
		remark varchar(1000) null
	);
	print 'new table `tbl_lhs_advance` created';
end else
	print 'new table `tbl_lhs_advance` already exists';

/* new field for unique index on tbl_lhs_det */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_lhs_det'
	and   lower(a.name) = 'new_data'
)
begin
	alter table tbl_lhs_det add new_data bit null;
	print 'new column new_data added in table tbl_lhs_det';
end else
	print 'new column new_data already exists in table tbl_lhs_det';

go

if not exists (
	select 1
	from sys.objects t inner join sys.indexes i on t.object_id = i.object_id
	where lower(t.name) = 'tbl_lhs_det'
	and   lower(i.name) = 'unique_lhs_det_gdm'
)
begin
	create unique index unique_lhs_det_gdm 
	on tbl_lhs_det(lhs_det2lhs_head, lhs_gdm2gdm_head)
	where new_data = 1;
end else
	print 'Index unique_lhs_det_gdm on table tbl_lhs_det already exists';

go

/* tbl_lhs_head */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_lhs_head'
	and   lower(a.name) = 'petrol_pump_vendor2bus_cust'
)
begin
	alter table tbl_lhs_head 
		add petrol_pump_vendor2bus_cust int null;	
	print 'new column `petrol_pump_vendor2bus_cust` added in table tbl_lhs_head';	
end else
	print 'The column `petrol_pump_vendor2bus_cust` already present in table tbl_lhs_head';	

/* tbl_own_vehicle_inv_det */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_own_vehicle_inv_det'
	and   lower(a.name) in ('_f_row_id','_f_obj_id') 
)
begin
	alter table tbl_own_vehicle_inv_det 
		add _f_row_id int null, _f_obj_id int null;	
	print 'new column `_f_row_id, _f_obj_id` added in table tbl_own_vehicle_inv_det';	
end else
	print 'The columns `_f_row_id, _f_obj_id` already present in table tbl_own_vehicle_inv_det';	

/*
	--drop all changes to be used just during development not for deployement
	
	alter table tbl_lhs_head drop column load_type2app_list_elm;	
	alter table tbl_lhs_head drop column applied_contract2cntr_head;
	alter table tbl_lhs_head drop column applied_contract_id;
	alter table tbl_lhs_head drop column applied_contract_count;	
	alter table tbl_lhs_head drop column from_city2city;
	alter table tbl_lhs_head tds_percentage;
	alter table tbl_lhs_head drop column demand_status2app_list_elm;
	alter table tbl_lhs_head drop column demand_amount;
	alter table tbl_lhs_head drop column demand_approved_amount;
	alter table tbl_lhs_head drop column demand_approved_date;
	alter table tbl_lhs_head drop column demand_approved_user2user;
	
	alter table tbl_lhs_charges drop column contractual_amount;	
	alter table tbl_lhs_charges drop column applied_charge2cntr_charge_scope;		

	alter table tbl_lhs_route_seq drop column lhs_route_status2app_list_elm;
	alter table tbl_lhs_route_seq drop column eta_hours_mins;
	alter table tbl_lhs_route_seq drop column parked_datetime;
	alter table tbl_lhs_route_seq drop column dispatched_datetime;
	alter table tbl_lhs_route_seq drop column actual_distance_traveled;	
	
	drop table tbl_lhs_advance;
	go	
*/	

