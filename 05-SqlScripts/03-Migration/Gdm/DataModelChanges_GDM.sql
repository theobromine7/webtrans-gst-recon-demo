if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('tbl_gdm_details')
	and   lower(a.name) = lower('consolidateewaybillresult')
)
begin
	alter table tbl_gdm_details 
	add consolidateewaybillresult int null
	print 'new column `consolidateewaybillresult` added in table tbl_gdm_details';
end else
	print 'new column `consolidateewaybillresult` already exists in table tbl_gdm_details';
go


--



if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_gdm_head'
	and   lower(a.name) = 'gdm2lhs_headftl'
)
begin
	alter table tbl_gdm_head 
		add gdm2lhs_headftl int null;	
	print 'new column `gdm2lhs_headftl` added in table tbl_gdm_head';	
end else
	print 'The column `gdm2lhs_headftl` already present in table tbl_gdm_head';	





if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_gdm_head'
	and   lower(a.name) = 'drivermaster2contact'
)
begin
	alter table tbl_gdm_head 
		add drivermaster2contact int null;	
	print 'new column `drivermaster2contact` added in table tbl_gdm_head';	
end else
	print 'The column `drivermaster2contact` already present in table tbl_gdm_head';	



	
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_gdm_head'
	and   lower(a.name) = 'is_driver_master'
)
begin
	alter table tbl_gdm_head 
		add is_driver_master bit null;	
	print 'new column `is_driver_master` added in table tbl_gdm_head';	
end else
	print 'The column `is_driver_master` already present in table tbl_gdm_head';	



	if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_gdm_head'
	and   lower(a.name) = 'IsFromApp'
)
begin
	alter table tbl_gdm_head 
		add IsFromApp bit null;	
	print 'new column `IsFromApp` added in table tbl_gdm_head';	
end else
	print 'The column `IsFromApp` already present in table tbl_gdm_head';	



	EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_gdm_head',@ColumnName='load_type2app_list_elm',@DataType='int',@IsNullable=1;

		EXEC lgt_sp_AddColumnIfNotExists @TableName='tbl_gdm_head',@ColumnName='consolidateewaybills',@DataType='varchar(500)',@IsNullable=1;

	
