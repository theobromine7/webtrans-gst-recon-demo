
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_BUS_ACC'
	and   lower(a.name) = 'Company_id'
)
begin
	alter table TBL_BUS_ACC add Company_id nvarchar(50) null;
	print 'new column Company_id added in table TBL_BUS_ACC';
end else
	print 'new column Company_id already exists in table TBL_BUS_ACC';

go

