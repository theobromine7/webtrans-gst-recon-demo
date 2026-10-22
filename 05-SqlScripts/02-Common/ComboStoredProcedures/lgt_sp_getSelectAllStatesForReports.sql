/* 
   Date          : 08-08-2025
   SP Name       : lgt_sp_getSiteBranchesForControllingBranches
   Description   : This SP will get all site branches for passed row ids of controlling branches, optionally filters on 
	                user assigned row id (which will be normally logged in user row id)
	                22-08-2025 Updated quick way to limit site branches to user assigned branches only	                
*/
if exists(select 1 from sys.objects where lower(name) = 'lgt_sp_getSelectAllStatesForReports' and type = 'P')
begin
   drop procedure lgt_sp_getSelectAllStatesForReports;
end

go
--lgt_sp_getSelectAllBranchesForReports '25000','','',''
create procedure lgt_sp_getSelectAllStatesForReports(
	@nTopRows int,
	@sUserSearchText varchar(30),
	@sUmbrellaSearchText varchar(30),
	@sExcludeRowIds varchar(2000)
)   
as
begin 
		declare @nBranchActiveRowId  int = dbo.rwf_fn_getAppListElmRowId('OBJECT_STATUS','ACTIVE'),
		@nControllingBranchTypeRowId int = dbo.rwf_fn_getAppListElmRowId('BRANCH_TYPES','CONTROLLING_BRANCH')
		
			select top (@nTopRows)
				cast(a.row_id as varchar) as Code, a.state_name as Text
			from TBL_STATE a 
			where state_name like @sUserSearchText 
			order by a.state_name;		
		
end;

go

