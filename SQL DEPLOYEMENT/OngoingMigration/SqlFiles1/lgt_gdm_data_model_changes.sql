/* 
	Date			: 21-12-2023, 04-01-2024, 26-04-2024
	Index Name	: unique_gdm_details_gc
	Description	: Unique index needed on GDM details so no way one GC can be added two times in GDM
*/
set quoted_identifier on

/* tbl_vehicle_master */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_vehicle_master'
	and   lower(a.name) = 'veh_status2app_list_elm'
)
begin
	alter table tbl_vehicle_master add veh_status2app_list_elm int null;
	print 'new column veh_status2app_list_elm added in table tbl_vehicle_master';
end else
	print 'new column veh_status2app_list_elm already exists in table tbl_vehicle_master';

/* tbl_gdm_head */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_gdm_head'
	and   lower(a.name) = 'load_type2app_list_elm'
)
begin
	alter table tbl_gdm_head add load_type2app_list_elm int null;
	print 'new column load_type2app_list_elm added in table tbl_gdm_head';
end else
	print 'new column load_type2app_list_elm already exists in table tbl_gdm_head';

/* tbl_gdm_details */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_gdm_details'
	and   lower(a.name) = 'new_data'
)
begin
	alter table tbl_gdm_details add new_data bit null;
	print 'new column new_data added in table tbl_gdm_details';
end else
	print 'new column new_data already exists in table tbl_gdm_details';

go

if not exists (
	select 1	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_APP_LIST_ELM'
	and   lower(a.name) = 'IsNOnGSTItem'
)
begin	
	alter table TBL_APP_LIST_ELM 
	add IsNOnGSTItem INT null;
	print 'new column `IsNOnGSTItem` added in table TBL_APP_LIST_ELM';	
end else
	print 'new column `IsNOnGSTItem` already exists in table TBL_APP_LIST_ELM';

go



if not exists (
	select 1
	from sys.objects t inner join sys.indexes i on t.object_id = i.object_id
	where lower(t.name) = 'tbl_gdm_details'
	and   lower(i.name) = 'unique_gdm_details_gc'
)
begin
	create unique index unique_gdm_details_gc 
	on tbl_gdm_details(gdm_det2gdm_head, gdm_ref2lr_details)
	where new_data = 1;
	print 'new index unique_gdm_details_gc on table tbl_gdm_details created';
end else
	print 'Index unique_gdm_details_gc on table tbl_gdm_details already exists';

go

/* tbl_gdm_head */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_gdm_head'
	and   lower(a.name) = 'driver_amount'
)
begin
	alter table tbl_gdm_head add driver_amount float null;
	print 'new column driver_amount added in table tbl_gdm_head';
end else
	print 'new column driver_amount already exists in table tbl_gdm_head';

go
