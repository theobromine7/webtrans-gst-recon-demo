/* 
   Date          : 30-06-2025
   SP Name       : lgt_sp_all_branches
   Description   : This SP will get all branches for which to branch data for booking registe to be fetched
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_all_branches' and type = 'P')
begin
   drop procedure lgt_sp_all_branches;
end

go

create procedure lgt_sp_all_branches(
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000)
)   
as
begin 
	select top (@nTopRows)
		cast(a.row_id as varchar) as Code,  a.branch_name as Text, b.elm_ref as BranchType
	from tbl_branch a, tbl_app_list_elm b
 	where a.branch_type2app_elm = b.row_id;	
end;	

go

/*
	exec lgt_sp_all_branches 
		@nTopRows = 3000,
		@sUserSearchText = '%',
		@sUmbrellaSearchText ='',
		@sExcludeRowIds = ''
*/	
