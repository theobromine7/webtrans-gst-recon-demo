
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_LOADINGSHEET_DETAILS'
	and   lower(a.name) = 'exclude_remmark'
)
begin
	alter table TBL_LOADINGSHEET_DETAILS
	add exclude_remmark varchar(max) null;
	print 'new column `exclude_remmark` added in table TBL_LOADINGSHEET_DETAILS';
end else
	print 'new column `exclude_remmark` already exists in table TBL_LOADINGSHEET_DETAILS';

go
--
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_LOADINGSHEET_DETAILS'
	and   lower(a.name) = 'is_exclude'
)
begin
	alter table TBL_LOADINGSHEET_DETAILS
	add is_exclude int null;
	print 'new column `is_exclude` added in table TBL_LOADINGSHEET_DETAILS';
end else
	print 'new column `is_exclude` already exists in table TBL_LOADINGSHEET_DETAILS';

go

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_LOADINGSHEET_HEAD'
	and   lower(a.name) = 'is_exclude'
)
begin
	alter table TBL_LOADINGSHEET_HEAD
	add is_exclude int null;
	print 'new column `is_exclude` added in table TBL_LOADINGSHEET_DETAILS';
end else
	print 'new column `is_exclude` already exists in table TBL_LOADINGSHEET_DETAILS';

go

--

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'TBL_LOADINGSHEET_HEAD'
	and   lower(a.name) = 'is_exclude'
)
begin
	alter table TBL_LOADINGSHEET_HEAD
	add is_exclude int null;
	print 'new column `is_exclude` added in table TBL_LOADINGSHEET_DETAILS';
end else
	print 'new column `is_exclude` already exists in table TBL_LOADINGSHEET_DETAILS';

go

ALTER TABLE TBL_LOADINGSHEET_HEAD
ALTER COLUMN ls_no VARCHAR(MAX);

--
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = 'tbl_lr_head'
	and   lower(a.name) = 'isincludeinls'
)
begin
	alter table tbl_lr_head
	add isincludeinls int null;
	print 'new column `isincludeinls` added in table tbl_lr_head';
end else
	print 'new column `isincludeinls` already exists in table tbl_lr_head';

go

EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_LOADINGSHEET_HEAD', @ColumnName = 'is_gdm_create', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_LOADINGSHEET_HEAD', @ColumnName = 'ls_executive2contact', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_LOADINGSHEET_HEAD', @ColumnName = 'row_id2gdm_head', @DataType   = 'int', @IsNullable = 1;
EXEC lgt_sp_AddColumnIfNotExists 'TBL_LOADINGSHEET_HEAD','ls_frmbr2branch','INT',1;



EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_Battery_Head', @ColumnName = 'battery2ledgers', @DataType   = 'INT', @IsNullable = 1;

------------------------------------------------------
-- Status (int)
------------------------------------------------------
IF NOT EXISTS (
    SELECT 1
    FROM sys.columns a
    INNER JOIN sys.objects b ON a.object_id = b.object_id
    WHERE LOWER(b.name) = 'TBL_Battery_Detail'
    AND LOWER(a.name) = 'status'
)
BEGIN
    ALTER TABLE TBL_Battery_Detail ADD status INT NULL;
    PRINT 'New column ''Status'' added in table TBL_Battery_Detail';
END
ELSE
    PRINT 'Column ''Status'' already exists in table TBL_Battery_Detail';

	EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_Battery_Head', @ColumnName = 'IsFinal', @DataType   = 'bit', @IsNullable = 1;
	

	EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_Battery_Head', @ColumnName = 'currency2app_list', @DataType   = 'int', @IsNullable = 1;
-----------------------------------------------------------------------------------------------------

	EXEC lgt_sp_AddColumnIfNotExists @TableName  = 'TBL_Battery_Head', @ColumnName = 'created2bus_dept', @DataType   = 'int', @IsNullable = 1;




