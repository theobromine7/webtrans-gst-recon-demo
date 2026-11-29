/* A3UAT - Angular/Ionic login for RCPL.
   RCPL = tbl_user 268435584 on A3 (268435552 on SWAYAMBHU/ONKAR); access class Admin = 268435456 (same id).
   rwf_sp_getLoginSessionData returns nothing ("Incorrect user mapping") until the user has a
   TBL_USER_ROLE_MAPPING row; tbl_user_branch drives the branch list. Menu rows come from 04.
   Safe to re-run. */
set nocount on;

-- RCPL -> Admin
if not exists (select 1 from TBL_USER_ROLE_MAPPING where user_role_map2user = 268435584)
    insert into TBL_USER_ROLE_MAPPING (row_id, user_role_map2user, user_role_map2user_role)
    select isnull(max(row_id), 1999) + 1, 268435584, 268435456 from TBL_USER_ROLE_MAPPING;

-- RCPL -> every active operating branch (the same filter rwf_sp_getLoginSessionData applies)
insert into tbl_user_branch (row_id, branch2user, usr_branch2branch)
select isnull((select max(row_id) from tbl_user_branch), 1999) + row_number() over (order by br.branch_name),
       268435584, br.row_id
from TBL_BRANCH br
where br.branch_status2app_elm = 268435547
  and br.branch_type2app_elm in (268435524, 268435525)
  and not exists (select 1 from tbl_user_branch ub where ub.branch2user = 268435584 and ub.usr_branch2branch = br.row_id);
go
