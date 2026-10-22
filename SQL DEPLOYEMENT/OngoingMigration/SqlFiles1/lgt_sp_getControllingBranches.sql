/* 
   Date          : 08-08-2025
   SP Name       : lgt_sp_getControllingBranches
   Description   : This SP will get all controlling branches
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getControllingBranches' and type = 'P')
begin
   drop procedure lgt_sp_getControllingBranches;
end

go

create procedure lgt_sp_getControllingBranches(
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000)
)   
as
begin 
	declare @nBranchActiveRowId  int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE'),
		@nControllingBranchTypeRowId int = dbo.rwf_fn_getAppListElmRowId('BRANCH_TYPES','CONTROLLING_BRANCH'); 

	select top (@nTopRows)
		cast(a.row_id as varchar) as Code, a.branch_name as Text, a.branch_id as BranchId, 
			case when a.branch_status2app_elm = @nBranchActiveRowId then 1 else 0 end as ActiveStatus			
	from tbl_branch a
	where a.branch_type2app_elm = @nControllingBranchTypeRowId
	order by a.branch_name;
end;

go

/*
	exec lgt_sp_getControllingBranches
		@nTopRows = 3000,
		@sUserSearchText = '%',
		@sUmbrellaSearchText ='',
		@sExcludeRowIds = '';	
*/