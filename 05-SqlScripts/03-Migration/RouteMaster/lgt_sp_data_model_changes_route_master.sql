    set quoted_identifier on
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_ROUTE_CHARGES'
	and   lower(a.name) = 'currency2country'
)
begin
	alter table TBL_ROUTE_CHARGES add currency2country int null;
	print 'new column currency added in table TBL_ROUTE_CHARGES';
end else
	print 'new column currency already exists in table TBL_ROUTE_CHARGES';

go
    
    set quoted_identifier on
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_COUNTRY'
	and   lower(a.name) = 'currency'
)
begin
	alter table TBL_COUNTRY add currency varchar(50) null;
	print 'new column currency added in table TBL_COUNTRY';
end else
	print 'new column currency already exists in table TBL_COUNTRY';

go


EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_route_master', @ColumnName = 'distance', @DataType   = 'float', @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_route_master', @ColumnName = 'tatdays', @DataType   = 'float', @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_route_master', @ColumnName = 'late_penalty_amount', @DataType   = 'float', @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_route_master', @ColumnName = 'driver_penalty_per_km', @DataType   = 'float', @IsNullable = 1;
