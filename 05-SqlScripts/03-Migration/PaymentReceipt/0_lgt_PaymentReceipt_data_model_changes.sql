set quoted_identifier on

/* TBL_PAYMENT_RECEIPTS */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_PAYMENT_RECEIPTS'
	and   lower(a.name) = 'createdDate'
)
begin
	alter table TBL_PAYMENT_RECEIPTS add createdDate datetime null;
	print 'new column createdDate added in table TBL_PAYMENT_RECEIPTS';
end else
	print 'new column createdDate already exists in table TBL_PAYMENT_RECEIPTS';

go

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_PAYMENT_RECEIPTS'
	and   lower(a.name) = 'updatedDate'
)
begin
	alter table TBL_PAYMENT_RECEIPTS add updatedDate datetime null;
	print 'new column updatedDate added in table TBL_PAYMENT_RECEIPTS';
end else
	print 'new column updatedDate already exists in table TBL_PAYMENT_RECEIPTS';

go


if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_PAYMENT_RECEIPTS'
	and   lower(a.name) = 'createdBy'
)
begin
	alter table TBL_PAYMENT_RECEIPTS add createdBy int null;
	print 'new column createdBy added in table TBL_PAYMENT_RECEIPTS';
end else
	print 'new column createdBy already exists in table TBL_PAYMENT_RECEIPTS';

go

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_PAYMENT_RECEIPTS'
	and   lower(a.name) = 'updatedBy'
)
begin
	alter table TBL_PAYMENT_RECEIPTS add updatedBy int null;
	print 'new column updatedBy added in table TBL_PAYMENT_RECEIPTS';
end else
	print 'new column updatedBy already exists in table TBL_PAYMENT_RECEIPTS';

go


if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_PAYMENT_RECEIPTS'
	and   lower(a.name) = 'createdIp'
)
begin
	alter table TBL_PAYMENT_RECEIPTS add createdIp varchar null;
	print 'new column createdIp added in table TBL_PAYMENT_RECEIPTS';
end else
	print 'new column createdIp already exists in table TBL_PAYMENT_RECEIPTS';

go


if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_PAYMENT_RECEIPTS'
	and   lower(a.name) = 'updatedIp'
)
begin
	alter table TBL_PAYMENT_RECEIPTS add updatedIp varchar null;
	print 'new column updatedIp added in table TBL_PAYMENT_RECEIPTS';
end else
	print 'new column updatedIp already exists in table TBL_PAYMENT_RECEIPTS';

go



if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_PAYMENT_RECEIPTS'
	and   lower(a.name) = 'createdBranch'
)
begin
	alter table TBL_PAYMENT_RECEIPTS add createdBranch int null;
	print 'new column createdBranch added in table TBL_PAYMENT_RECEIPTS';
end else
	print 'new column createdBranch already exists in table TBL_PAYMENT_RECEIPTS';

go


if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_PAYMENT_RECEIPTS'
	and   lower(a.name) = 'updatedBranch'
)
begin
	alter table TBL_PAYMENT_RECEIPTS add updatedBranch int null;
	print 'new column updatedBranch added in table TBL_PAYMENT_RECEIPTS';
end else
	print 'new column updatedBranch already exists in table TBL_PAYMENT_RECEIPTS';

go





if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_PAYMENT_RECEIPTS'
	and   lower(a.name) = 'entry_date'
)
begin
	alter table TBL_PAYMENT_RECEIPTS add entry_date datetime null;
	print 'new column entry_date added in table TBL_PAYMENT_RECEIPTS';
end else
	print 'new column entry_date already exists in table TBL_PAYMENT_RECEIPTS';

go

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_PAYMENT_RECEIPTS'
	and   lower(a.name) = 'isFinal'
)
begin
	alter table TBL_PAYMENT_RECEIPTS add isFinal BIT null;
	print 'new column isFinal added in table TBL_PAYMENT_RECEIPTS';
end else
	print 'new column isFinal already exists in table TBL_PAYMENT_RECEIPTS';

go

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_PAYMENT_RECEIPTS'
	and   lower(a.name) = 'OnAccount'
)
begin
	alter table TBL_PAYMENT_RECEIPTS add OnAccount BIT null;
	print 'new column OnAccount added in table TBL_PAYMENT_RECEIPTS';
end else
	print 'new column OnAccount already exists in table TBL_PAYMENT_RECEIPTS';

go


if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_PAYMENT_RECEIPTS'
	and   lower(a.name) = 'OnAccountAmt'
)
begin
	alter table TBL_PAYMENT_RECEIPTS add OnAccountAmt float  null;
	print 'new column OnAccountAmt added in table TBL_PAYMENT_RECEIPTS';
end else
	print 'new column OnAccountAmt already exists in table TBL_PAYMENT_RECEIPTS';
go


if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_PAYMENT_RECEIPTS'
	and   lower(a.name) = 'on_account_settled_amount'
)
begin
	alter table TBL_PAYMENT_RECEIPTS add on_account_settled_amount float  null;
	print 'new column on_account_settled_amount added in table TBL_PAYMENT_RECEIPTS';
end else
	print 'new column on_account_settled_amount already exists in table TBL_PAYMENT_RECEIPTS';
go



if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_bill_challans_det'
	and   lower(a.name) = 'cr_balance'
)
begin
	alter table tbl_bill_challans_det add cr_balance float  null;
	print 'new column cr_balance added in table tbl_bill_challans_det';
end else
	print 'new column cr_balance already exists in table tbl_bill_challans_det';
go


if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_bill_challans_det'
	and   lower(a.name) = 'dr_payed'
)
begin
	alter table tbl_bill_challans_det add dr_payed float  null;
	print 'new column dr_payed added in table tbl_bill_challans_det';
end else
	print 'new column dr_payed already exists in table tbl_bill_challans_det';
go



if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_REFERENCE'
	and   lower(a.name) = 'party2Buscust'
)
begin
	alter table TBL_REFERENCE add party2Buscust Int  NULL;
	print 'new column party2Buscust added in table TBL_REFERENCE';
end else
	print 'new column party2Buscust already exists in table TBL_REFERENCE';
go


if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_REFERENCE'
	and   lower(a.name) = 'parent_ref2Reference'
)
begin
	alter table TBL_REFERENCE add parent_ref2Reference Int  NUll;
	print 'new column parent_ref2Reference added in table TBL_REFERENCE';
end else
	print 'new column parent_ref2Reference already exists in table TBL_REFERENCE';
go


if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_REFERENCE'
	and   lower(a.name) = 'Total_Received_Amount'
)
begin
	alter table TBL_REFERENCE add Total_Received_Amount Float  NUll;
	print 'new column Total_Received_Amount added in table TBL_REFERENCE';
end else
	print 'new column Total_Received_Amount already exists in table TBL_REFERENCE';
go

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_REFERENCE'
	and   lower(a.name) = '_f_row_id'
)
begin
	alter table TBL_REFERENCE add _f_row_id int  NUll;
	print 'new column  _f_row_id added in table TBL_REFERENCE';
end else
	print 'new column  _f_row_id already exists in table TBL_REFERENCE';
go

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_REFERENCE'
	and   lower(a.name) = '_f_obj_id'
)
begin
	alter table TBL_REFERENCE add _f_obj_id int  NUll;
	print 'new column _f_obj_id added in table TBL_REFERENCE';
end else
	print 'new column _f_obj_id already exists in table TBL_REFERENCE';
go


if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_REFERENCE'
	and   lower(a.name) = 'DocumentType '
)
begin
	alter table TBL_REFERENCE add DocumentType  nvarchar(30)  NUll;
	print 'new column DocumentType  added in table TBL_REFERENCE';
end else
	print 'new column DocumentType  already exists in table TBL_REFERENCE';
go




