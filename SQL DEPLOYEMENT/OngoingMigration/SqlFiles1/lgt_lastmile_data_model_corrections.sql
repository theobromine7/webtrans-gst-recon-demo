/* 
	Date        : 10-06-2025 
	Description	: Pradeep - Corrected few errors as addendum data model changes and made entry in base line list file  
	
*/
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_challen_details_sales'
	and   lower(a.name) = '_f_obj_id'
)
begin
	alter table tbl_challen_details_sales
	add _f_obj_id int null;
	print 'new column `_f_obj_id` added in table tbl_challen_details_sales';
end else
	print 'new column `_f_obj_id` already exists in table tbl_challen_details_sales';

go

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_challen_head_sales'
	and   lower(a.name) = '_f_obj_id'
)
begin
	alter table tbl_challen_head_sales
	add _f_obj_id int null;
	print 'new column `_f_obj_id` added in table tbl_challen_head_sales';
end else
	print 'new column `_f_obj_id` already exists in table tbl_challen_head_sales';

go


