/* 
	Date			: 06-02-2024
	Description	: All changes to LHS data model as needed for migration from ASPX to new architecture
	Summary 	   : tbl_lhs_head = 8 new fields, tbl_lhs_route_seq = 5 new fields. tbl_lhs_advance = new table
*/
set quoted_identifier on

/* new field (1) in tbl_lhs_head */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_lhs_head'
	and   lower(a.name) = 'load_type2app_list_elm'
)
begin
	alter table tbl_lhs_head
	add load_type2app_list_elm int null;
	print 'new column `load_type2app_list_elm` added in table tbl_lhs_head';
end else
	print 'new column `load_type2app_list_elm` already exists in table tbl_lhs_head';

go

/* new fields in tbl_lhs_head (2) */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_lhs_head'
	and   lower(a.name) in ('applied_contract2cntr_head','applied_contract_id','applied_contract_count', 'from_city2city')
)
begin
	alter table tbl_lhs_head
	add applied_contract2cntr_head int null, applied_contract_id varchar(50) null, 
		 applied_contract_count int null, from_city2city int null;
	print 'new columns `applied_contract2cntr_head, applied_contract_id, applied_contract_count, from_city2city` added in table tbl_lhs_head';
end else
	print 'new columns `applied_contract2cntr_head, applied_contract_id, applied_contract_count, from_city2city` already exists in table tbl_lhs_head';

go

/* new fields in tbl_lhs_head (3) */
declare @sDemandColumns varchar(300) = '`demand_amount, demand_approved_amount, demand_status2app_list_elm, demand_approved_date, demand_approved_user`';
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_lhs_head'
	and   lower(a.name) in ('demand_amount', 'demand_approved_amount', 'demand_status2app_list_elm', 'demand_approved_date', 'demand_approved_user')
)
begin
	alter table tbl_lhs_head
	add 
		demand_amount float null, demand_approved_amount float null, demand_status2app_list_elm int null, 
		demand_approved_date datetime2 null, demand_approved_user2user int null;
	print concat('new columns ', @sDemandColumns,' added in table tbl_lhs_head');
end else
	print concat('new columns ', @sDemandColumns,' already exists in table tbl_lhs_head');

go

/* new field (4) in tbl_lhs_charges */
declare @sChargeColumns varchar(300) = '`contractual_amount,applied_charge2cntr_charge_scope`';
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_lhs_charges'
	and   lower(a.name) in ('contractual_amount','applied_charge2cntr_charge_scope')
)
begin
	alter table tbl_lhs_charges
	add contractual_amount float null, applied_charge2cntr_charge_scope int null;
	print concat('new columns ', @sChargeColumns,' added in table tbl_lhs_charges');
end else 
	print concat('new columns ', @sChargeColumns,' already exist in table tbl_lhs_charges');
	
/* new fields (5) in tbl_lhs_route_seq */
declare @sRouteColumns varchar(300) = '`lhs_route_status2app_list_elm, eta_hours_mins, parked_datetime, dispatched_datetime, actual_distance_traveled`';
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_lhs_route_seq'
	and   lower(a.name) in ('lhs_route_status2app_list_elm', 'eta_hours_mins', 'parked_datetime', 'dispatched_datetime', 'actual_distance_traveled')
)
begin
	alter table tbl_lhs_route_seq
	add 	
		lhs_route_status2app_list_elm int null, eta_hours_mins varchar(20) null,
		parked_datetime datetime2 null, dispatched_datetime datetime2 null, 
		actual_distance_traveled float null;	
	print concat('new columns ', @sRouteColumns,' added in tbl_lhs_route_seq');
end else
	print concat('new columns ', @sRouteColumns,' already exists in table tbl_lhs_route_seq');

go

/* tbl_lhs_advance - pay_mode2app_list_elm, amount, pay_date, payable_at2branch,  cheque_amount, cheque_no, cheque_date, bank_name2ledger */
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
		
go

/*
	--drop all changes to be used just during development not for deployement
	
	alter table tbl_lhs_head drop column load_type2app_list_elm;
	
	alter table tbl_lhs_head drop column applied_contract2cntr_head;
	alter table tbl_lhs_head drop column applied_contract_id;
	alter table tbl_lhs_head drop column applied_contract_count;	
	alter table tbl_lhs_head drop column from_city2city;	

	alter table tbl_lhs_head drop column demand_status2app_list_elm;
	alter table tbl_lhs_head drop column demand_amount;
	alter table tbl_lhs_head drop column demand_approved_amount;
	alter table tbl_lhs_head drop column demand_approved_date;
	alter table tbl_lhs_head drop column demand_approved_user2user;

	alter table tbl_lhs_route_seq drop column lhs_route_status2app_list_elm;
	alter table tbl_lhs_route_seq drop column eta_hours_mins;
	alter table tbl_lhs_route_seq drop column parked_datetime;
	alter table tbl_lhs_route_seq drop column dispatched_datetime;
	alter table tbl_lhs_route_seq drop column actual_distance_traveled;
	
	alter table tbl_lhs_charges drop column contractual_amount;	
	alter table tbl_lhs_charges drop column applied_charge2cntr_charge_scope;	
	
	drop table tbl_lhs_advance;
	go
	
	tbl_lhs_head, tbl_lhs_det, tbl_lhs_charges, tbl_lhs_route_seq, t_lhs_advance
	--Not-Raised, Raised, Pending, Approved 
*/	

