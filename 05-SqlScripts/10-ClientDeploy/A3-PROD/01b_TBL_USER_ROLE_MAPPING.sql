/* [A3-PROD] TBL_USER_ROLE_MAPPING - package gap: the original 01 creates TBL_USER_ROLE and
   TBL_USER_BRANCH but NOT this mapping table, which 06 (login role) and 10 (page access) need.
   Structure from A3 UAT. Add-only, idempotent. Run after 01, before 06. sqlcmd -I. */
set nocount on;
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
else print 'TBL_USER_ROLE_MAPPING already exists';
go
