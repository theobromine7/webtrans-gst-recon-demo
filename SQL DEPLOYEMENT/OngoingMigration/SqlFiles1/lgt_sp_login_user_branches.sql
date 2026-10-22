/* 
   Date          : 26-06-2025
   SP Name       : lgt_sp_login_user_branches
   Description   : This SP will get branches assigned to login user for booking register parms form on Angular screen
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_login_user_branches' and type = 'P')
begin
   drop procedure lgt_sp_login_user_branches;
end

go

create procedure lgt_sp_login_user_branches(
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000),
	@sLoginUserRowId int
)   
as
begin 
	select top (@nTopRows)
		cast(site_branch.row_id as varchar) as Code, site_branch.branch_name as Text, login_user.login_id as LoginUser
	from tbl_user login_user 
		inner join tbl_contact contact on contact.contact_user2user = login_user.row_id 
		inner join tbl_cntct_wrkng_brnch workingbranch on workingbranch.wrkng_cntact2contact = contact.row_id  
		inner join tbl_branch site_branch on site_branch.row_id = workingbranch.wrk_branch2branch 
	where login_user.row_id = cast(@sLoginUserRowId as int)
	order by site_branch.branch_name; 
end;	

go

/*
	exec lgt_sp_login_user_branches 
		@nTopRows = 3000,
		@sUserSearchText = '%',
		@sUmbrellaSearchText ='',
		@sExcludeRowIds = '',
		@sLoginUserRowId = '268435890';
*/	
