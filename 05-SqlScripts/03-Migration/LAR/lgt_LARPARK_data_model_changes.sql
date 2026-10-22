/* new field (1) in tbl_LHS_route_seq  */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('tbl_LHS_route_seq')
	and   lower(a.name) = lower('ActualParkSequence')
)
begin
	alter table tbl_LHS_route_seq
	add ActualParkSequence int null;
	print 'new column `ActualParkSequence` added in table tbl_LHS_route_seq';
end else
	print 'new column `ActualParkSequence` already exists in table tbl_LHS_route_seq';

go
/* new field (1) in Googel_dis_records_branchwise  */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('Googel_dis_records_branchwise')
	and   lower(a.name) = lower('Brfrow_id')
)
begin
	alter table Googel_dis_records_branchwise
	add Brfrow_id int null;
	print 'new column `Brfrow_id` added in table Googel_dis_records_branchwise';
end else
	print 'new column `Brfrow_id` already exists in table Googel_dis_records_branchwise';

go


/* new field (1) in Googel_dis_records_branchwise  */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('Googel_dis_records_branchwise')
	and   lower(a.name) = lower('Brtorow_id')
)
begin
	alter table Googel_dis_records_branchwise
	add Brtorow_id int null;
	print 'new column `Brtorow_id` added in table Googel_dis_records_branchwise';
end else
	print 'new column `Brtorow_id` already exists in table Googel_dis_records_branchwise';

go



/* new field (1) in tbl_LHS_route_seq  */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('tbl_LHS_route_seq')
	and   lower(a.name) = lower('PreviousParkedBranch2Branch')
)
begin
	alter table tbl_LHS_route_seq
	add PreviousParkedBranch2Branch int null;
	print 'new column `PreviousParkedBranch2Branch` added in table tbl_LHS_route_seq';
end else
	print 'new column `PreviousParkedBranch2Branch` already exists in table tbl_LHS_route_seq';

go

/* new field (1) in TBL_LAR_EXTRA_DETAILS  */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_LAR_EXTRA_DETAILS')
	and   lower(a.name) = lower('lar_extraitem_status2app_elm')
)
begin
	alter table TBL_LAR_EXTRA_DETAILS
	add lar_extraitem_status2app_elm int null;
	print 'new column `lar_extraitem_status2app_elm` added in table TBL_LAR_EXTRA_DETAILS';
end else
	print 'new column `lar_extraitem_status2app_elm` already exists in table TBL_LAR_EXTRA_DETAILS';

go

/* new field (1) in TBL_LAR_EXTRA_DETAILS  */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_LAR_EXTRA_DETAILS')
	and   lower(a.name) = lower('upload_path')
)
begin
	alter table TBL_LAR_EXTRA_DETAILS
	add upload_path nvarchar(1600) null;
	print 'new column `upload_path` added in table TBL_LAR_EXTRA_DETAILS';
end else
	print 'new column `upload_path` already exists in table TBL_LAR_EXTRA_DETAILS';

go

/* new field (1) in TBL_LAR_HEAD  */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_LAR_HEAD')
	and   lower(a.name) = lower('lar_godown2branch')
)
begin
	alter table TBL_LAR_HEAD
	add lar_godown2branch int null;
	print 'new column `lar_godown2branch` added in table TBL_LAR_HEAD';
end else
	print 'new column `lar_godown2branch` already exists in table TBL_LAR_HEAD';

go

/* new field (1) in TBL_LAR_HEAD  */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_LAR_HEAD')
	and   lower(a.name) = lower('SaveThrAngularPage')
)
begin
	alter table TBL_LAR_HEAD
	add SaveThrAngularPage int default 0 ;
	print 'new column `SaveThrAngularPage` added in table TBL_LAR_HEAD';
end else
	print 'new column `SaveThrAngularPage` already exists in table TBL_LAR_HEAD';

go
/* new field (1) in TBL_LAR_HEAD  */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_LAR_HEAD')
	and   lower(a.name) = lower('PlannedTransitDays')
)
begin
	alter table TBL_LAR_HEAD
	add PlannedTransitDays int null;
	print 'new column `PlannedTransitDays` added in table TBL_LAR_HEAD';
end else
	print 'new column `PlannedTransitDays` already exists in table TBL_LAR_HEAD';

go

/* new field (1) in TBL_LAR_HEAD  */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_LAR_HEAD')
	and   lower(a.name) = lower('TransitDelay')
)
begin
	alter table TBL_LAR_HEAD
	add TransitDelay int null;
	print 'new column `TransitDelay` added in table TBL_LAR_HEAD';
end else
	print 'new column `TransitDelay` already exists in table TBL_LAR_HEAD';

go

/* new field (1) in TBL_LAR_HEAD  */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_LAR_HEAD')
	and   lower(a.name) = lower('UnloadingComplete')
)
begin
	alter table TBL_LAR_HEAD
	add UnloadingComplete datetime2 null;
	print 'new column `UnloadingComplete` added in table TBL_LAR_HEAD';
end else
	print 'new column `UnloadingComplete` already exists in table TBL_LAR_HEAD';

go

/* new field (1) in TBL_LAR_HEAD  */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_LAR_HEAD')
	and   lower(a.name) = lower('PenalityAmt')
)
begin
	alter table TBL_LAR_HEAD
	add PenalityAmt float null;
	print 'new column `PenalityAmt` added in table TBL_LAR_HEAD';
end else
	print 'new column `PenalityAmt` already exists in table TBL_LAR_HEAD';

go

/* new field (1) in TBL_LAR_HEAD  */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_LAR_HEAD')
	and   lower(a.name) = lower('PenalityAmt')
)
begin
	alter table TBL_LAR_HEAD
	add PenalityAmt float null;
	print 'new column `PenalityAmt` added in table TBL_LAR_HEAD';
end else
	print 'new column `PenalityAmt` already exists in table TBL_LAR_HEAD';

go
--SELECT compatibility_level
--FROM sys.databases WHERE name = 'webtrans_batcoangular';
--USE master
--GO
--ALTER DATABASE webtrans_batcoangular
--SET COMPATIBILITY_LEVEL = 120;


/* new field (1) in TBL_LAR_DETAILS  */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_LAR_DETAILS')
	and   lower(a.name) = lower('ShortQuantity')
)
begin
	alter table TBL_LAR_DETAILS
	add ShortQuantity float null;
	print 'new column `ShortQuantity` added in table TBL_LAR_DETAILS';
end else
	print 'new column `ShortQuantity` already exists in table TBL_LAR_DETAILS';

go

/* new field (1) in TBL_LAR_DETAILS  */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_LAR_DETAILS')
	and   lower(a.name) = lower('upload_path')
)
begin
	alter table TBL_LAR_DETAILS
	add upload_path nvarchar(1600) null;
	print 'new column `upload_path` added in table TBL_LAR_DETAILS';
end else
	print 'new column `upload_path` already exists in table TBL_LAR_DETAILS';

go


/* new field (1) in TBL_LAR_DETAILS  */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_LAR_DETAILS')
	and   lower(a.name) = lower('IsImageUpload')
)
begin
	alter table TBL_LAR_DETAILS
	add IsImageUpload int null;
	print 'new column `IsImageUpload` added in table TBL_LAR_DETAILS';
end else
	print 'new column `IsImageUpload` already exists in table TBL_LAR_DETAILS';

go

/* new field (1) in TBL_LAR_DETAILS  */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_LAR_DETAILS')
	and   lower(a.name) = lower('IsPodUpload')
)
begin
	alter table TBL_LAR_DETAILS
	add IsPodUpload int null;
	print 'new column `IsPodUpload` added in table TBL_LAR_DETAILS';
end else
	print 'new column `IsPodUpload` already exists in table TBL_LAR_DETAILS';

go

/* new field (1) in TBL_LAR_EXTRA_DETAILS  */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_LAR_EXTRA_DETAILS')
	and   lower(a.name) = lower('IsImageUpload')
)
begin
	alter table TBL_LAR_EXTRA_DETAILS
	add IsImageUpload int null;
	print 'new column `IsImageUpload` added in table TBL_LAR_EXTRA_DETAILS';
end else
	print 'new column `IsImageUpload` already exists in table TBL_LAR_EXTRA_DETAILS';

go

/* new field (1) in TBL_LR_HEAD  */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_LR_HEAD')
	and   lower(a.name) = lower('is_pod_upload')
)
begin
	alter table TBL_LR_HEAD
	add is_pod_upload bit null;
	print 'new column `is_pod_upload` added in table TBL_LR_HEAD';
end else
	print 'new column `is_pod_upload` already exists in table TBL_LR_HEAD';

go


/* new field (1) in TBL_LR_HEAD  */
if not exists (
	select 1
	from sys.columns a, sys.objects b
	where a.object_id = b.object_id
	and   lower(b.name) = lower('TBL_LR_HEAD')
	and   lower(a.name) = lower('pod_upload_dt')
)
begin
	alter table TBL_LR_HEAD
	add pod_upload_dt datetime2 null;
	print 'new column `pod_upload_dt` added in table TBL_LR_HEAD';
end else
	print 'new column `pod_upload_dt` already exists in table TBL_LR_HEAD';

go
