/* 
	Date			: 21-12-2023, 04-01-2024
	Index Name	: unique_gdm_details_gc
	Description	: Unique index needed on GDM details so no way one GC can be added two times in GDM
*/
SET QUOTED_IDENTIFIER ON

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_gdm_details'
	and   lower(a.name) = 'new_data'
)
begin
	alter table tbl_gdm_details
	add new_data bit null;
	print 'new column new_data added';
end else
	print 'new column new_data already exists in table tbl_gdm_details';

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

