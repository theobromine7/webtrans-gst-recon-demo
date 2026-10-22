
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_TRANSFER_HEAD'
	and   lower(a.name) = 'isFinal'
)
begin
	alter table TBL_TRANSFER_HEAD add isFinal BIT null;
	print 'new column isFinal added in table TBL_TRANSFER_HEAD';
end else
	print 'new column isFinal already exists in table TBL_TRANSFER_HEAD';

go



if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_TRANSFER_HEAD'
	and   lower(a.name) = 'receive_date'
)
begin
	alter table TBL_TRANSFER_HEAD add receive_date datetime2 null;
	print 'new column receive_date added in table TBL_TRANSFER_HEAD';
end else
	print 'new column receive_date already exists in table TBL_TRANSFER_HEAD';

go


if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_TRANSFER_HEAD'
	and   lower(a.name) = 'isReceived'
)
begin
	alter table TBL_TRANSFER_HEAD add isReceived BIT null;
	print 'new column isReceived added in table TBL_TRANSFER_HEAD';
end else
	print 'new column isReceived already exists in table TBL_TRANSFER_HEAD';

go

