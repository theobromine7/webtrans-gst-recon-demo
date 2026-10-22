


if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_USER'
	and   lower(a.name) = 'createdate'
)
begin
	alter table TBL_USER 
		add createdate datetime null;	
	print 'new column createdate added in table TBL_USER';	
end else
	print 'The column createdate already present in table TBL_USER';


if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_USER'
	and   lower(a.name) = 'updatedate'
)
begin
	alter table TBL_USER 
		add updatedate datetime null;	
	print 'new column updatedate added in table TBL_USER';	
end else
	print 'The column updatedate already present in table TBL_USER';

	EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_USER', @ColumnName = 'party2bus_cust', @DataType   = 'int', @IsNullable = 1;




