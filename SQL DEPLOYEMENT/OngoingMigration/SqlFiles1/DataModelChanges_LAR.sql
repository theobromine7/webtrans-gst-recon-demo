if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_lr_head')
	and   lower(a.name) = lower('current_branch')
)
begin
	alter table TBL_LR_HEAD 
	add  current_branch bigint
	print 'new column `current_branch` added in table TBL_LR_HEAD';
end else
	print 'new column `current_branch` already exists in table TBL_LR_HEAD';
go 

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_lr_head')
	and   lower(a.name) = lower('ops_status')
)
begin
	alter table TBL_LR_HEAD 
	add  ops_status bigint
	print 'new column `ops_status` added in table TBL_LR_HEAD';
end else
	print 'new column `ops_status` already exists in table TBL_LR_HEAD';
go 

--remark feild
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_LAR_DETAILS')
	and   lower(a.name) = lower('remark')
)
begin
	alter table TBL_LAR_DETAILS 
	add  remark varchar(max)
	print 'new column `remark` added in table TBL_LAR_DETAILS';
end else
	print 'new column `remark` already exists in table TBL_LAR_DETAILS';
go 
--PlannedTransitDays
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_LAR_HEAD')
	and   lower(a.name) = lower('PlannedTransitDays')
)
begin
	alter table TBL_LAR_HEAD 
	add  PlannedTransitDays int
	print 'new column `PlannedTransitDays` added in table TBL_LAR_HEAD';
end else
	print 'new column `PlannedTransitDays` already exists in table TBL_LAR_HEAD';
go 
--
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_LAR_HEAD')
	and   lower(a.name) = lower('UnloadingComplete')
)
begin
	alter table TBL_LAR_HEAD 
	add  UnloadingComplete datetime2
	print 'new column `UnloadingComplete` added in table TBL_LAR_HEAD';
end else
	print 'new column `UnloadingComplete` already exists in table TBL_LAR_HEAD';
go 

--
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_LAR_HEAD')
	and   lower(a.name) = lower('TransitDelay')
)
begin
	alter table TBL_LAR_HEAD 
	add  TransitDelay int
	print 'new column `TransitDelay` added in table TBL_LAR_HEAD';
end else
	print 'new column `TransitDelay` already exists in table TBL_LAR_HEAD';
go 
--
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_LAR_HEAD')
	and   lower(a.name) = lower('lar_godown2branch')
)
begin
	alter table TBL_LAR_HEAD 
	add  lar_godown2branch int
	print 'new column `lar_godown2branch` added in table TBL_LAR_HEAD';
end else
	print 'new column `lar_godown2branch` already exists in table TBL_LAR_HEAD';
go 
--
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_LAR_HEAD')
	and   lower(a.name) = lower('SaveThrAngularPage')
)
begin
	alter table TBL_LAR_HEAD 
	add  SaveThrAngularPage int
	print 'new column `SaveThrAngularPage` added in table TBL_LAR_HEAD';
end else
	print 'new column `SaveThrAngularPage` already exists in table TBL_LAR_HEAD';
go 
--
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_LAR_HEAD')
	and   lower(a.name) = lower('PenalityAmt')
)
begin
	alter table TBL_LAR_HEAD 
	add  PenalityAmt float
	print 'new column `PenalityAmt` added in table TBL_LAR_HEAD';
end else
	print 'new column `PenalityAmt` already exists in table TBL_LAR_HEAD';
go 

--detail

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_LAR_DETAILS')
	and   lower(a.name) = lower('upload_path')
)
begin
	alter table TBL_LAR_DETAILS 
	add  upload_path nvarchar(100)
	print 'new column `upload_path` added in table TBL_LAR_DETAILS';
end else
	print 'new column `upload_path` already exists in table TBL_LAR_DETAILS';
go 
--
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_LAR_EXTRA_DETAILS')
	and   lower(a.name) = lower('upload_path')
)
begin
	alter table TBL_LAR_EXTRA_DETAILS 
	add  upload_path nvarchar(100)
	print 'new column `upload_path` added in table TBL_LAR_EXTRA_DETAILS';
end else
	print 'new column `upload_path` already exists in table TBL_LAR_EXTRA_DETAILS';
go 


--

if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_LAR_DETAILS')
	and   lower(a.name) = lower('ShortQuantity')
)
begin
	alter table TBL_LAR_DETAILS 
	add  ShortQuantity float
	print 'new column `ShortQuantity` added in table TBL_LAR_DETAILS';
end else
	print 'new column `ShortQuantity` already exists in table TBL_LAR_DETAILS';
go 
--
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_LAR_DETAILS')
	and   lower(a.name) = lower('IsImageUpload')
)
begin
	alter table TBL_LAR_DETAILS 
	add  IsImageUpload int
	print 'new column `IsImageUpload` added in table TBL_LAR_DETAILS';
end else
	print 'new column `IsImageUpload` already exists in table TBL_LAR_DETAILS';
go 
--
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_LAR_DETAILS')
	and   lower(a.name) = lower('IsPodUpload')
)
begin
	alter table TBL_LAR_DETAILS 
	add  IsPodUpload int
	print 'new column `IsPodUpload` added in table TBL_LAR_DETAILS';
end else
	print 'new column `IsPodUpload` already exists in table TBL_LAR_DETAILS';
go
--boolean
--
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_LAR_DETAILS')
	and   lower(a.name) = lower('isdeliverd')
)
begin
	alter table TBL_LAR_DETAILS 
	add  isdeliverd bit
	print 'new column `isdeliverd` added in table TBL_LAR_DETAILS';
end else
	print 'new column `isdeliverd` already exists in table TBL_LAR_DETAILS';
go
--
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_LAR_EXTRA_DETAILS')
	and   lower(a.name) = lower('lar_extraitem_status2app_elm')
)
begin
	alter table TBL_LAR_EXTRA_DETAILS 
	add  lar_extraitem_status2app_elm int
	print 'new column `lar_extraitem_status2app_elm` added in table TBL_LAR_EXTRA_DETAILS';
end else
	print 'new column `lar_extraitem_status2app_elm` already exists in table TBL_LAR_EXTRA_DETAILS';
go 
--
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_LAR_EXTRA_DETAILS')
	and   lower(a.name) = lower('IsImageUpload')
)
begin
	alter table TBL_LAR_EXTRA_DETAILS 
	add  IsImageUpload int
	print 'new column `IsImageUpload` added in table TBL_LAR_EXTRA_DETAILS';
end else
	print 'new column `IsImageUpload` already exists in table TBL_LAR_EXTRA_DETAILS';
go
--
IF NOT EXISTS (
    SELECT 1 
    FROM TBL_APP_CONFIG_VAR 
    WHERE var_name = 'UPDATETRANSPORTER_EWAYBILLUTILITY'
)
BEGIN
    INSERT INTO TBL_APP_CONFIG_VAR 
    (
        row_id,
        var_name,
        datatype,
        scope,
        var_type,
        def_value,
        datatypes2app_elm,
        scope2app_elm,
        var_type2app_elm,
        remark,
        createdate,
        updatedate,
        used_in_pgname
    ) 
    VALUES
    (
        (SELECT ISNULL(MAX(row_id), 0) + 1 FROM TBL_APP_CONFIG_VAR),
        'UPDATETRANSPORTER_EWAYBILLUTILITY',
        0,
        0,
        0,
        1,
        268435604,
        268435612,
        268435610,
        '',
        NULL,
        NULL,
        'LarEntry'
    );
END
else
begin
	print 'new value `UPDATETRANSPORTER_EWAYBILLUTILITY` already exists in table TBL_APP_CONFIG_VAR';

end
--
IF NOT EXISTS (
    SELECT 1 
    FROM TBL_APP_CONFIG_VAR 
    WHERE var_name = 'lgt_Is_deliverd_det_column'
)
BEGIN
    INSERT INTO TBL_APP_CONFIG_VAR 
    (
        row_id,
        var_name,
        datatype,
        scope,
        var_type,
        def_value,
        datatypes2app_elm,
        scope2app_elm,
        var_type2app_elm,
        remark,
        createdate,
        updatedate,
        used_in_pgname
    ) 
    VALUES
    (
        (SELECT ISNULL(MAX(row_id), 0) + 1 FROM TBL_APP_CONFIG_VAR),
        'lgt_Is_deliverd_det_column',
        0,
        0,
        0,
        1,
        268435604,
        268435612,
        268435610,
        '',
        NULL,
        NULL,
        'LarEntry'
    );
		print 'new value `lgt_Is_deliverd_det_column` added  in table TBL_APP_CONFIG_VAR';

END
else
begin
	print 'new value `lgt_Is_deliverd_det_column` already exists in table TBL_APP_CONFIG_VAR';

end

--select * from CaseStatus
IF NOT EXISTS (
    SELECT 1 
    FROM CaseStatus 
    WHERE Status = 'Open'
)
BEGIN
insert into CaseStatus (	Status,	CreateDate,	CreatedBy,	ModifyDate,	ModifiedBy)
values(
'Open',	NULL,	NULL,	NULL,	NULL)
END
else
begin
	print 'new value `Open` already exists in table CaseStatus';

end
-- Add 'donumber' column if not exists
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('tbl_lar_details')
	and   lower(a.name) = lower('donumber')
)
begin
	alter table tbl_lar_details 
	add donumber varchar(100) null;
	print 'New column `donumber` added in table tbl_lar_details.';
end
else
	print 'Column `donumber` already exists in table tbl_lar_details.';
go

-- Add 'datetime' column if not exists
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('tbl_lar_details')
	and   lower(a.name) = lower('datetime')
)
begin
	alter table tbl_lar_details 
	add datetime datetime2 null;
	print 'New column `datetime` added in table tbl_lar_details.';
end
else
	print 'Column `datetime` already exists in table tbl_lar_details.';
go

-- Add 'receivername' column if not exists
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('tbl_lar_details')
	and   lower(a.name) = lower('receivername')
)
begin
	alter table tbl_lar_details 
	add receivername varchar(100) null;
	print 'New column `receivername` added in table tbl_lar_details.';
end
else
	print 'Column `receivername` already exists in table tbl_lar_details.';
go
-- Arrival date column in tbl_lar_head
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('tbl_lar_head')
	and   lower(a.name) = lower('arrivaldate')
)
begin
	alter table tbl_lar_head 
	add arrivaldate datetime2 null;
	print 'New column `arrivaldate` added in table tbl_lar_head.';
end
else
	print 'Column `arrivaldate` already exists in table tbl_lar_head.';
go

IF NOT EXISTS (
    SELECT 1
    FROM sys.columns
    WHERE object_id = OBJECT_ID('TBL_LAR_HEAD')
      AND name = 'isfinal'
)
BEGIN
    ALTER TABLE TBL_LAR_HEAD
    ADD isfinal bit NULL;
    
    PRINT 'isfinal Column added successfully';
END
ELSE
BEGIN
    PRINT  'isfinal Column already exists';
END
--seq no
go

IF NOT EXISTS (
    SELECT 1
    FROM sys.columns
    WHERE object_id = OBJECT_ID('tbl_lar_details')
      AND name = 'sequenceno'
)
BEGIN
    ALTER TABLE tbl_lar_details
    ADD sequenceno int NULL;
    
    PRINT 'sequenceno Column added successfully';
END
ELSE
BEGIN
    PRINT  'sequenceno Column already exists';
END
--
go

IF NOT EXISTS (
    SELECT 1
    FROM sys.columns
    WHERE object_id = OBJECT_ID('tbl_lar_details')
      AND name = 'balance_qty'
)
BEGIN
    ALTER TABLE tbl_lar_details
    ADD balance_qty float NULL;
    
    PRINT 'balance_qty Column added successfully';
END
ELSE
BEGIN
    PRINT  'balance_qty Column already exists';
END
