/* WEBTRANS_SWAYAMBHU (production, 103.117.50.169,1044) - 06 session column + RCPL login for the Ionic app.
   - s_legacy_session_data.legacy_session_data -> varchar(max): the login session JSON for RCPL (70 branches +
     menu) is longer than 8000 characters; at 8000 the insert failed and every later call read an empty session.
   - RCPL (tbl_user 268435552) -> Admin (access class 268435456) in TBL_USER_ROLE_MAPPING, and every active
     operating branch in tbl_user_branch (the filter rwf_sp_getLoginSessionData uses). Menu rows come from 04.
   Safe to re-run. Run with sqlcmd -I. */
set nocount on;

if exists (select 1 from sys.columns where object_id = object_id('dbo.s_legacy_session_data')
           and name = 'legacy_session_data' and max_length <> -1)
begin
    alter table dbo.s_legacy_session_data alter column legacy_session_data varchar(max) null;
    print 'legacy_session_data widened to varchar(max)';
end

if not exists (select 1 from TBL_USER_ROLE_MAPPING where user_role_map2user = 268435552)
    insert into TBL_USER_ROLE_MAPPING (row_id, user_role_map2user, user_role_map2user_role)
    select isnull(max(row_id), 1999) + 1, 268435552, 268435456 from TBL_USER_ROLE_MAPPING;

insert into tbl_user_branch (row_id, branch2user, usr_branch2branch)
select isnull((select max(row_id) from tbl_user_branch), 1999) + row_number() over (order by br.branch_name),
       268435552, br.row_id
from TBL_BRANCH br
where br.branch_status2app_elm = 268435547
  and br.branch_type2app_elm in (268435524, 268435525)
  and not exists (select 1 from tbl_user_branch ub where ub.branch2user = 268435552 and ub.usr_branch2branch = br.row_id);
print 'RCPL branches added: ' + cast(@@rowcount as varchar(10));
go
