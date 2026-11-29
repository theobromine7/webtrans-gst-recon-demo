/* [PRCMUAT-CN] 01 - the 3 framework tables PRCMUAT lacks (from the A3 CN package, step 01). Add-only. sqlcmd -I. */
set nocount on;
go

if object_id('dbo.tbl_business_unit','U') is null
begin
    create table dbo.[tbl_business_unit]
    (
    [business_unit] varchar(500) null,
    [location2location] int null,
    [address2address] int null,
    [unit_code] nvarchar(100) null,
    [Location_code] varchar(200) null,
    [row_id] int identity(1,1) not null
    );
    print 'created table tbl_business_unit';
end
go

if object_id('dbo.tbl_location','U') is null
begin
    create table dbo.[tbl_location]
    (
    [location] varchar(100) null,
    [location_address2address] int null,
    [billing_party] int null,
    [branch_id2branch] int null,
    [CT_Email_Add] nvarchar(200) null,
    [Address] varchar(1000) null,
    [party] int null,
    [dept2bus_dept] int null,
    [location2state] int null,
    [Fleetx_username] varchar(100) null,
    [Fleetx_password] varchar(100) null,
    [Fleetx_token] varchar(200) null,
    [row_id] int null
    );
    print 'created table tbl_location';
end
go

if object_id('dbo.tbl_lr_tracking','U') is null
begin
    create table dbo.[tbl_lr_tracking]
    (
    [row_id] int identity(1,1) not null,
    [lr_id2lr_head] int null,
    [status2app_elm] int null,
    [status] varchar(50) null,
    [_f_row_id] int null,
    [_f_obj_id] int null,
    [doc_type] varchar(100) null,
    [branch2branch] int null,
    [createDate] datetime default (getdate()) null,
    [createBy] varchar(100) null,
    [updateDate] datetime null,
    [updateBy] varchar(100) null,
    constraint [PK_tbl_lr_tracking] primary key clustered ([row_id])
    );
    print 'created table tbl_lr_tracking';
end
go
