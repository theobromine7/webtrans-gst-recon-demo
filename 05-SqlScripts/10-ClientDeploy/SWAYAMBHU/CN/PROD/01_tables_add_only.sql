/* WEBTRANS_SWAYAMBHU (production, 103.117.50.169,1044) - 01 tables for the Ionic CN page, ADD-ONLY. Generated 2026-10-27 19:09 from WEBTRANS_SWAYAMBHUUAT.
   Creates a table only when it is missing. The legacy app keeps writing here; nothing existing is altered. */
set nocount on;
go
if object_id('dbo.TBL_USER_ROLE','U') is null
begin
    create table dbo.[TBL_USER_ROLE]
    (
    [row_id] int not null,
    [role] varchar(100) null,
    [description] varchar(255) null,
    [isActive] int null,
    [createdBy] int null,
    [createdDate] datetime null,
    [updatedBy] int null,
    [updatedDate] datetime null,
    [createdIp] varchar(20) null,
    [updatedIp] varchar(20) null,
    constraint [PK_TBL_USER_ROLE] primary key clustered ([row_id])
    );
    print 'created table TBL_USER_ROLE';
end
go
if object_id('dbo.TBL_USER_ROLE_MAPPING','U') is null
begin
    create table dbo.[TBL_USER_ROLE_MAPPING]
    (
    [row_id] int not null,
    [user_role_map2user] int null,
    [user_role_map2user_role] int null,
    constraint [PK_TBL_USER_ROLE_MAPPING] primary key clustered ([row_id])
    );
    print 'created table TBL_USER_ROLE_MAPPING';
end
go
if object_id('dbo.TBL_COMPONENT_MASTER','U') is null
begin
    create table dbo.[TBL_COMPONENT_MASTER]
    (
    [row_id] int not null,
    [name] varchar(100) null,
    [description] varchar(255) null,
    [NavManuHead] int null,
    [position] int null,
    [IsActive] bit not null,
    constraint [PK_TBL_COMPONENT_MASTER] primary key clustered ([row_id])
    );
    print 'created table TBL_COMPONENT_MASTER';
end
go
if object_id('dbo.TBL_COMPONENT_ROLE_MAPPING','U') is null
begin
    create table dbo.[TBL_COMPONENT_ROLE_MAPPING]
    (
    [row_id] int not null,
    [comp_rol_map2user_role] int null,
    [comp_rol_map2component_master] int null,
    constraint [PK_TBL_COMPONENT_ROLE_MAPPING] primary key clustered ([row_id])
    );
    print 'created table TBL_COMPONENT_ROLE_MAPPING';
end
go
if object_id('dbo.TBL_USER_BRANCH','U') is null
begin
    create table dbo.[TBL_USER_BRANCH]
    (
    [row_id] int not null,
    [branch2user] int null,
    [usr_branch2branch] int null,
    constraint [PK_TBL_USER_BRANCH] primary key clustered ([row_id])
    );
    print 'created table TBL_USER_BRANCH';
end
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
if object_id('dbo.tbl_num_sch_forlr','U') is null
begin
    create table dbo.[tbl_num_sch_forlr]
    (
    [row_id] int not null,
    [src_tbl_id] int null,
    [des_tbl_id] int null,
    [rel_nm] varchar(50) null,
    [des_row_id] int null,
    [cntr] int null,
    [createdate] datetime2(7) null,
    [updatedate] datetime2(7) null
    );
    print 'created table tbl_num_sch_forlr';
end
go

