/* SWAYAMBHUUAT (WEBTRANS_SWAYAMBHUUAT) - Ionic app page access for CN and Short GC: component entries + role assignment.

   The Ionic app shows and opens a page only when it is in the user's ComponentList
   (TBL_COMPONENT_MASTER x TBL_COMPONENT_ROLE_MAPPING x TBL_USER_ROLE_MAPPING, read by
   rwf_sp_getLoginSessionData at login). This script, for the four CN / Short GC pages:
     1. ENTRY: registers the "Mobile Booking" head and the pages under it when missing
        (same names, labels and order as 03-Migration/IonicAccess/TBL_COMPONENT_MASTER_IonicPages.sql);
        an existing page is moved under the head and switched on, its label / order kept.
     2. ASSIGNMENT: maps the pages to every role of the logins in @sLoginIds (default RCPL) and to
        @nExtraRoleId when given. Other users' roles are assigned in the web Manage Role screen.
   Idempotent: re-running adds nothing that is already there. Run with sqlcmd -I on WEBTRANS_SWAYAMBHUUAT.
   The user must sign in again after this runs (the menu is read at login). */
set nocount on;
set xact_abort on;

declare @sLoginIds varchar(500) = ',RCPL,';   -- comma-wrapped login ids whose roles get the pages
declare @nExtraRoleId int = null;             -- optional extra role row_id, e.g. 268435456 (Admin)

begin tran;

-- 1. ENTRY ------------------------------------------------------------------------------------------
if not exists (select 1 from TBL_COMPONENT_MASTER where name = 'Mobile Booking')
    insert into TBL_COMPONENT_MASTER (row_id, name, description, NavManuHead, position, IsActive)
    select isnull(max(row_id), 0) + 1, 'Mobile Booking', 'Mobile Booking', null, null, 1 from TBL_COMPONENT_MASTER;
update TBL_COMPONENT_MASTER set IsActive = 1 where name = 'Mobile Booking' and IsActive <> 1;

declare @nHead int = (select top 1 row_id from TBL_COMPONENT_MASTER where name = 'Mobile Booking' order by row_id);

declare @Pages table (position int, name varchar(100), description varchar(255));
insert into @Pages (position, name, description) values
 (1, 'CnlistPage',       'CN'),
 (2, 'CnentryPage',      'CN Entry'),
 (3, 'ShortGCListPage',  'Short GC'),
 (4, 'ShortGCentryPage', 'Short GC Entry');

insert into TBL_COMPONENT_MASTER (row_id, name, description, NavManuHead, position, IsActive)
select (select isnull(max(row_id), 0) from TBL_COMPONENT_MASTER) + row_number() over (order by p.position),
       p.name, p.description, @nHead, p.position, 1
from @Pages p
where not exists (select 1 from TBL_COMPONENT_MASTER cm where cm.name = p.name);
print 'pages registered: ' + cast(@@rowcount as varchar(10));

update cm set NavManuHead = @nHead, IsActive = 1
from TBL_COMPONENT_MASTER cm join @Pages p on p.name = cm.name
where isnull(cm.NavManuHead, -1) <> @nHead or cm.IsActive <> 1;

-- 2. ASSIGNMENT -------------------------------------------------------------------------------------
declare @Roles table (role_id int primary key);
insert into @Roles (role_id)
select distinct urm.user_role_map2user_role
from tbl_user u join TBL_USER_ROLE_MAPPING urm on urm.user_role_map2user = u.row_id
where charindex(',' + u.login_id + ',', @sLoginIds) > 0 and urm.user_role_map2user_role is not null;
if @nExtraRoleId is not null and not exists (select 1 from @Roles where role_id = @nExtraRoleId)
    insert into @Roles (role_id) values (@nExtraRoleId);

if not exists (select 1 from @Roles)
    print 'WARNING: no role found for ' + @sLoginIds + ' - pages registered but not assigned.';

insert into TBL_COMPONENT_ROLE_MAPPING (row_id, comp_rol_map2user_role, comp_rol_map2component_master)
select (select isnull(max(row_id), 0) from TBL_COMPONENT_ROLE_MAPPING) + row_number() over (order by r.role_id, cm.position),
       r.role_id, cm.row_id
from @Roles r cross join TBL_COMPONENT_MASTER cm join @Pages p on p.name = cm.name
where not exists (select 1 from TBL_COMPONENT_ROLE_MAPPING m
                  where m.comp_rol_map2user_role = r.role_id and m.comp_rol_map2component_master = cm.row_id);
print 'role assignments added: ' + cast(@@rowcount as varchar(10));

commit;

-- report
select cm.name, cm.description, h.name as head, cm.IsActive,
       stuff((select ',' + cast(m.comp_rol_map2user_role as varchar(20)) from TBL_COMPONENT_ROLE_MAPPING m
              where m.comp_rol_map2component_master = cm.row_id for xml path('')), 1, 1, '') as roles
from TBL_COMPONENT_MASTER cm left join TBL_COMPONENT_MASTER h on h.row_id = cm.NavManuHead
where cm.name in ('CnlistPage', 'CnentryPage', 'ShortGCListPage', 'ShortGCentryPage')
order by cm.position;
go
