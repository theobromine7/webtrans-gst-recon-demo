set quoted_identifier on
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_GRN_HEAD'
	and   lower(a.name) = 'item_nature2app_elm'
)
begin
	alter table TBL_GRN_HEAD add item_nature2app_elm int null;
	print 'new column item_nature2app_elm added in table TBL_GRN_HEAD';
end else
	print 'new column item_nature2app_elm already exists in table TBL_GRN_HEAD';

go

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_GRN_HEAD'
	and   lower(a.name) = 'gst_type2app_elm'
)
begin
	alter table TBL_GRN_HEAD add gst_type2app_elm int null;
	print 'new column gst_type2app_elm added in table TBL_GRN_HEAD';
end else
	print 'new column gst_type2app_elm already exists in table TBL_GRN_HEAD';

go


if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_GRN_HEAD'
	and   lower(a.name) = 'total_tcs'
)
begin
	alter table TBL_GRN_HEAD add total_tcs float null;
	print 'new column total_tcs added in table TBL_GRN_HEAD';
end else
	print 'new column total_tcs already exists in table TBL_GRN_HEAD';

go


if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'Tbl_GRN_DETAIL'
	and   lower(a.name) = 'row_id2po_details'
)
begin
	alter table Tbl_GRN_DETAIL add row_id2po_details int null;
	print 'new column row_id2po_details added in table Tbl_GRN_DETAIL';
end else
	print 'new column row_id2po_details already exists in table Tbl_GRN_DETAIL';

go


EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_INVENTORY', @ColumnName = 'inv2grndet', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_INVENTORY', @ColumnName = 'inv2grnhead', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_grn_head', @ColumnName = 'currency2cur ', @DataType   = 'int', @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_grn_head', @ColumnName = 'payment_mode2app_elm ', @DataType   = 'int', @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_grn_head', @ColumnName = 'chq_dt', @DataType   = 'datetime2', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_grn_head', @ColumnName = 'trans_no', @DataType   = 'varchar(50)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_grn_head', @ColumnName = 'chq_bank2ledgers', @DataType   = 'int', @IsNullable = 1;

















set quoted_identifier on
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_GRN_HEAD'
	and   lower(a.name) = 'item_nature2app_elm'
)
begin
	alter table TBL_GRN_HEAD add item_nature2app_elm int null;
	print 'new column item_nature2app_elm added in table TBL_GRN_HEAD';
end else
	print 'new column item_nature2app_elm already exists in table TBL_GRN_HEAD';

go

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_GRN_HEAD'
	and   lower(a.name) = 'gst_type2app_elm'
)
begin
	alter table TBL_GRN_HEAD add gst_type2app_elm int null;
	print 'new column gst_type2app_elm added in table TBL_GRN_HEAD';
end else
	print 'new column gst_type2app_elm already exists in table TBL_GRN_HEAD';

go


if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_GRN_HEAD'
	and   lower(a.name) = 'total_tcs'
)
begin
	alter table TBL_GRN_HEAD add total_tcs float null;
	print 'new column total_tcs added in table TBL_GRN_HEAD';
end else
	print 'new column total_tcs already exists in table TBL_GRN_HEAD';

go


if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'Tbl_GRN_DETAIL'
	and   lower(a.name) = 'row_id2po_details'
)
begin
	alter table Tbl_GRN_DETAIL add row_id2po_details int null;
	print 'new column row_id2po_details added in table Tbl_GRN_DETAIL';
end else
	print 'new column row_id2po_details already exists in table Tbl_GRN_DETAIL';

go


EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_INVENTORY', @ColumnName = 'inv2grndet', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_INVENTORY', @ColumnName = 'inv2grnhead', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_grn_head', @ColumnName = 'currency2cur ', @DataType   = 'int', @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_grn_head', @ColumnName = 'payment_mode2app_elm ', @DataType   = 'int', @IsNullable = 1;

EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_grn_head', @ColumnName = 'chq_dt', @DataType   = 'datetime2', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_grn_head', @ColumnName = 'trans_no', @DataType   = 'varchar(50)', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'tbl_grn_head', @ColumnName = 'chq_bank2ledgers', @DataType   = 'int', @IsNullable = 1;

















