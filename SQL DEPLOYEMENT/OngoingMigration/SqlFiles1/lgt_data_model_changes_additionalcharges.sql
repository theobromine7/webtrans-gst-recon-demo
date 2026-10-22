if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_additional_charge_head'
	and   lower(a.name) = 'uploadimg_cnt'
)
begin
	alter table tbl_additional_charge_head add uploadimg_cnt int null;
	print 'new column uploadimg_cnt added in table tbl_additional_charge_head';
end else
	print 'new column uploadimg_cnt already exists in table tbl_additional_charge_head';

go



if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_additional_charge_head'
	and   lower(a.name) = 'attachment_id'
)
begin
	alter table tbl_additional_charge_head add attachment_id varchar(300) null;
	print 'new column attachment_id added in table tbl_additional_charge_head';
end else
	print 'new column attachment_id already exists in table tbl_additional_charge_head';

go


EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_additional_charge_head', @ColumnName = 'IsFinal', @DataType   = 'bit', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_additional_charge_head', @ColumnName = 'tdspercent', @DataType   = 'float', @IsNullable = 1;
