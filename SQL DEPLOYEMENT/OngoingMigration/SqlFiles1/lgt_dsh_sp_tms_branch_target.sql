/* 
   Date          : 26-02-2026
   SP Name       : lgt_dsh_sp_tms_branch_target
   Description   : Branch target TMS portlet data fetching SP
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_dsh_sp_tms_branch_target' and type = 'P')
begin
   drop procedure lgt_dsh_sp_tms_branch_target;
end

go

create procedure lgt_dsh_sp_tms_branch_target(
	@nLoggedInBranchRowId int, 
	@nLoggedInUserRowId int,
	@sDateRange varchar(50)	
)   
as
begin 
	select 5600 as month_target, 4300 as achieved, (5600-4300) as remaining;	
end;

go

/*
	exec lgt_dsh_sp_tms_branch_target 	
		@nLoggedInBranchRowId = 268436333,  @nLoggedInUserRowId = 0;
*/	
