
set quoted_identifier on

/* tbl_bill_receipts */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_bill_receipts'
	and   lower(a.name) = 'entry_date'
)
begin
	alter table tbl_bill_receipts add entry_date datetime null;
	print 'new column entry_date added in table tbl_bill_receipts';
end else
	print 'new column entry_date already exists in table tbl_bill_receipts';

go

